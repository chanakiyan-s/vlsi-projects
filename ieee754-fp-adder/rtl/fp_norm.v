`timescale 1ns/1ps
// =============================================================================
// Shift left until the top bit is 1 (combinational)
// -----------------------------------------------------------------------------
// The exponent cannot go below 1. If it would, the shift stops early, the top
// bit stays 0 and the result is subnormal.
// =============================================================================
module fp_norm #(
    parameter EW = 8,
    parameter N  = 27                   // width of the number
)(
    input  wire [EW-1:0] exp_in,        // at least 1
    input  wire [N-1:0]  in,
    output wire [EW-1:0] exp_out,
    output wire [N-1:0]  out
);
    localparam L = $clog2(N + 1);
    localparam F = (1 << L) - N;        // fill with ones: a zero input counts as N

    wire [L-1:0] lz;
    /* verilator lint_off UNUSEDSIGNAL */
    wire         none;                  // never 1, because of the fill
    /* verilator lint_on UNUSEDSIGNAL */
    fp_lzc #(.L(L)) u_lzc (.in({in, {F{1'b1}}}), .cnt(lz), .zero(none));

    wire [31:0] room = {{(32-EW){1'b0}}, exp_in - 1'b1};
    wire [31:0] want = {{(32-L){1'b0}}, lz};
    /* verilator lint_off UNUSEDSIGNAL */
    wire [31:0] sh   = (want > room) ? room : want;     // upper bits always 0
    /* verilator lint_on UNUSEDSIGNAL */
    assign out     = in << sh[L-1:0];
    assign exp_out = exp_in - sh[EW-1:0];
endmodule
