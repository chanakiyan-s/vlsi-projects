`timescale 1ns/1ps
// =============================================================================
// Serial form: one multiplier and one accumulator do all taps, one per clock
// -----------------------------------------------------------------------------
// One result every N clocks, latency N+4. Samples stay where they are in a small
// memory (circular buffer) and only a pointer moves, so nothing shifts.
//   accept -> [ read memory and coefficient -> multiply -> accumulate ] x N -> round
// The next sample may enter in the clock of the last read. It overwrites exactly
// the word that is being read, which is safe because a read returns the old value.
// =============================================================================
module fir_serial #(
    parameter N  = 32,
    parameter DW = 16,
    parameter CW = 16,
    parameter [N*CW-1:0] COEFS = 0
)(
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire                 in_valid,
    output wire                 in_ready,
    input  wire signed [DW-1:0] in_data,
    output reg                  out_valid,
    input  wire                 out_ready,
    output reg  signed [DW-1:0] out_data,
    output reg                  out_sat
);
    localparam AW = DW + CW + $clog2(N);
    localparam KW = $clog2(N);
    localparam [KW-1:0] LAST = KW'(N - 1);

    // ---- control: which tap is being read ----
    reg          run;
    reg [KW-1:0] k;                         // tap number
    reg [KW-1:0] wp, rp;                    // write and read position in the memory
    reg [KW:0]   fill;                      // samples received since reset, stops at N
    reg          a_v, a_first, a_last, a_blank;
    reg          b_v, b_first, b_last;
    reg          c_v;                       // the accumulator holds a finished sum

    wire en     = !(c_v && out_valid && !out_ready);    // stop only if a result would be lost
    assign in_ready = en && (!run || k == LAST);
    wire accept = in_valid && in_ready;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            run <= 1'b0; k <= {KW{1'b0}}; wp <= {KW{1'b0}}; rp <= {KW{1'b0}}; fill <= {(KW+1){1'b0}};
        end else if (en) begin
            if (accept) begin
                run <= 1'b1;
                k   <= {KW{1'b0}};
                rp  <= wp;                              // start with the newest sample
                wp  <= (wp == LAST) ? {KW{1'b0}} : wp + 1'b1;
                if (fill != (KW+1)'(N)) fill <= fill + 1'b1;
            end else if (run) begin
                run <= (k != LAST);
                k   <= k + 1'b1;
                rp  <= (rp == {KW{1'b0}}) ? LAST : rp - 1'b1;
            end
        end

    always @(posedge clk or negedge rst_n)
        if (!rst_n)  {a_v, b_v, c_v} <= 3'b0;
        else if (en) {a_v, b_v, c_v} <= {run, a_v, b_v && b_last};

    // ---- data path ----
    // A memory cannot be reset. Words not written since reset are read as 0 instead.
    wire signed [CW-1:0] rom [0:N-1];       // coefficient table
    genvar g;
    generate
        for (g = 0; g < N; g = g + 1) begin : g_rom
            assign rom[g] = COEFS[g*CW +: CW];
        end
    endgenerate
    reg signed [DW-1:0] mem [0:N-1];
    reg signed [DW-1:0] xr;
    reg signed [CW-1:0] cr;
    always @(posedge clk) begin
        if (accept)    mem[wp] <= in_data;
        if (en && run) xr <= mem[rp];
    end
    always @(posedge clk)
        if (en && run) begin
            cr      <= rom[k];
            a_first <= (k == {KW{1'b0}});
            a_last  <= (k == LAST);
            a_blank <= ({1'b0, k} >= fill);
        end

    // The product needs its own signed wire. Written directly inside the ?: below,
    // the unsigned constant {..{1'b0}} would turn the multiplication unsigned too.
    wire signed [DW+CW-1:0] product = xr * cr;
    reg signed [DW+CW-1:0] p;
    reg signed [AW-1:0]    acc;
    always @(posedge clk) begin
        if (en && a_v) begin
            p       <= a_blank ? {(DW+CW){1'b0}} : product;
            b_first <= a_first;
            b_last  <= a_last;
        end
        if (en && b_v) acc <= (b_first ? {AW{1'b0}} : acc) + AW'(p);
    end

    wire signed [DW-1:0] r;
    wire                 s;
    fir_round #(.IW(AW), .SH(CW-1), .OW(DW)) u_round (.in(acc), .out(r), .sat(s));
    always @(posedge clk or negedge rst_n)
        if (!rst_n)                       out_valid <= 1'b0;
        else if (c_v)                     out_valid <= 1'b1;
        else if (out_ready)               out_valid <= 1'b0;
    always @(posedge clk)
        if (en && c_v) begin out_data <= r; out_sat <= s; end
endmodule
