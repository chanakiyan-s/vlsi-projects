`timescale 1ns/1ps
// =============================================================================
// Shift the smaller significand right by `diff` (combinational)
// -----------------------------------------------------------------------------
// Keeps three extra bits: guard, round and sticky. Sticky is 1 when any 1 was
// shifted out further right. That is all the rounding needs to know.
// =============================================================================
module fp_align #(
    parameter EW = 8,
    parameter FW = 23
)(
    input  wire [EW-1:0] diff,
    input  wire [FW:0]   in,
    output wire [FW+3:0] out         // {significand, guard, round, sticky}
);
    localparam P  = FW + 1;
    localparam CW = $clog2(P + 3);
    localparam [31:0]   MAX  = P + 2;     // further than this, only sticky is left
    localparam [CW-1:0] MAXC = MAX[CW-1:0];

    wire [31:0]    d32 = {{(32-EW){1'b0}}, diff};
    wire [CW-1:0]  sh  = (d32 > MAX) ? MAXC : d32[CW-1:0];
    wire [2*P+1:0] w   = {in, {(P+2){1'b0}}} >> sh;
    assign out = {w[2*P+1:P], |w[P-1:0]};
endmodule
