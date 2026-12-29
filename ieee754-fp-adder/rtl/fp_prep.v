`timescale 1ns/1ps
// =============================================================================
// Step 1: unpack, sort by size, find special cases (combinational)
// -----------------------------------------------------------------------------
// After sorting, |large| >= |small|. So the exponent difference and the later
// subtraction can never be negative, and the result has the sign of `large`.
// =============================================================================
module fp_prep #(
    parameter EW = 8,
    parameter FW = 23
)(
    input  wire [EW+FW:0] a,
    input  wire [EW+FW:0] b,
    input  wire           sub,
    input  wire [2:0]     rm,
    output wire [EW-1:0]  exp,       // exponent of the larger number
    output wire [EW-1:0]  diff,      // exponent difference
    output wire [FW:0]    big,       // significands with the hidden bit
    output wire [FW:0]    little,    // (`small` is a Verilog keyword)
    output wire           eff_sub,   // the magnitudes must be subtracted
    output wire           sign,      // final sign of the result
    output wire [1:0]     kind       // 0 number, 1 infinity, 2 NaN, 3 NaN + invalid
);
    localparam W = EW + FW + 1;
    localparam [2:0] RDN = 3'd2;

    // a - b is a + (-b)
    wire         sb = b[W-1] ^ sub;
    // Without the sign bit, a float can be compared like an integer
    wire         swap = b[W-2:0] > a[W-2:0];
    wire [W-1:0] l = swap ? {sb, b[W-2:0]} : a;
    wire [W-1:0] s = swap ? a : {sb, b[W-2:0]};

    wire [EW-1:0] el = l[W-2:FW], es = s[W-2:FW];
    wire          nl = |el,       ns = |es;          // 0: zero or subnormal

    // Exponent field 0 has no hidden 1, but the same scale as exponent field 1
    wire [EW-1:0] es_eff = {es[EW-1:1], es[0] | !ns};
    assign exp   = {el[EW-1:1], el[0] | !nl};
    assign diff  = exp - es_eff;
    assign big    = {nl, l[FW-1:0]};
    assign little = {ns, s[FW-1:0]};
    assign eff_sub = l[W-1] ^ s[W-1];

    // x - x is +0, or -0 when rounding down
    wire   cancel = eff_sub && (a[W-2:0] == b[W-2:0]);
    assign sign = cancel ? (rm == RDN) : l[W-1];

    // NaN > infinity > numbers in the integer order, so `large` is enough to
    // find out that something is special
    wire l_max = &el, s_max = &es;
    wire l_nan = l_max && (|l[FW-1:0]);
    wire s_nan = s_max && (|s[FW-1:0]);
    wire l_snan = l_nan && !l[FW-1];                 // quiet bit clear: signalling
    wire s_snan = s_nan && !s[FW-1];
    wire inf_minus_inf = l_max && s_max && !l_nan && eff_sub;
    assign kind = (l_snan || s_snan || inf_minus_inf) ? 2'd3 :
                  l_nan                               ? 2'd2 :
                  l_max                               ? 2'd1 : 2'd0;
endmodule
