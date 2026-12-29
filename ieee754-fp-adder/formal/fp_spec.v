`timescale 1ns/1ps
// =============================================================================
// Specification of the adder for the formal proof, written to be obvious, not small
// -----------------------------------------------------------------------------
// Both numbers become wide integers (unit: the smallest subnormal), are added as
// signed numbers without error, and are rounded once. NB bits hold any exact sum.
// Practical for small formats only: 42 bits for float16, 279 for float32.
// =============================================================================
module fp_spec #(
    parameter EW = 5,
    parameter FW = 10
)(
    input  wire [EW+FW:0] a,
    input  wire [EW+FW:0] b,
    input  wire           sub,
    input  wire [2:0]     rm,
    output reg  [EW+FW:0] result,
    output reg  [4:0]     flags
);
    localparam W  = EW + FW + 1;
    localparam NB = (1 << EW) + FW;

    function [NB-1:0] to_int(input [W-2:0] x);
        to_int = (x[W-2:FW] == 0) ? x[FW-1:0] : {1'b1, x[FW-1:0]} << (x[W-2:FW] - 1'b1);
    endfunction
    function nan(input [W-1:0] x); nan = x[W-2:0] >  {{EW{1'b1}}, {FW{1'b0}}}; endfunction
    function inf(input [W-1:0] x); inf = x[W-2:0] == {{EW{1'b1}}, {FW{1'b0}}}; endfunction

    wire          sa = a[W-1], sb = b[W-1] ^ sub;
    wire [NB:0]   ia = {1'b0, to_int(a[W-2:0])}, ib = {1'b0, to_int(b[W-2:0])};
    wire [NB:0]   t  = (sa ? -ia : ia) + (sb ? -ib : ib);
    wire [NB-1:0] m  = t[NB] ? -t[NB-1:0] : t[NB-1:0];
    wire          s  = (m == 0) ? (sa == sb ? sa : rm == 2) : t[NB];

    integer i;
    reg [EW:0]   e;                      // exponent field before rounding
    reg [FW-1:0] f;
    reg          half, rest, up, of, bad;
    reg [EW+FW:0] r;
    always @(*) begin
        // subnormal unless a higher bit is set. One case for each possible top bit
        e = 0; f = m[FW-1:0]; half = 0; rest = 0;
        for (i = FW; i < NB; i = i + 1) if (m[i]) begin
            e    = i - FW + 1;
            f    = m >> (i - FW);
            half = |(m & ((1 << (i-FW)) >> 1));
            rest = |(m & ((1 << (i-FW)) >> 1) - 1'b1) && (i > FW);
        end
        case (rm)
            1: up = 0;
            2: up = s && (half || rest);
            3: up = !s && (half || rest);
            4: up = half;
            default: up = half && (rest || f[0]);
        endcase
        r  = {e, f} + up;
        of = r >= {1'b0, {EW{1'b1}}, {FW{1'b0}}};
        result = {s, r[W-2:0]};
        flags  = {2'b00, of, 1'b0, of || half || rest};
        if (of) result = {s, {EW{1'b1}}, {FW{1'b0}}}
                         - ((rm == 1) || (rm == 2 && !s) || (rm == 3 && s));
        bad = nan(a) || nan(b) || (inf(a) && inf(b) && sa != sb);
        if (inf(a) || inf(b)) begin
            result = {inf(a) ? sa : sb, {EW{1'b1}}, {FW{1'b0}}}; flags = 0;
        end
        if (bad) begin
            result = {1'b0, {(EW+1){1'b1}}, {(FW-1){1'b0}}};
            flags  = {!(nan(a) || nan(b)) || (nan(a) && !a[FW-1]) || (nan(b) && !b[FW-1]), 4'b0};
        end
    end
endmodule
