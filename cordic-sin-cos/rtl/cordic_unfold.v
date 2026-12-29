`timescale 1ns/1ps
// =============================================================================
// Round away the guard bits, then add the multiple of 90 degrees back
// -----------------------------------------------------------------------------
// Turning by 90 degrees is (cos, sin) -> (-sin, cos): a swap and a sign change,
// with no error at all. Rounding comes first, so the four quadrants are exact
// mirror images of each other and the output has no DC offset.
// =============================================================================
module cordic_unfold #(
    parameter W = 16,
    parameter G = 6                 // at least 1
)(
    input  wire signed [W+G-1:0] x,
    input  wire signed [W+G-1:0] y,
    input  wire [1:0]            quad,
    output wire signed [W-1:0]   cos,
    output wire signed [W-1:0]   sin
);
    localparam [W+G-1:0] HALF = {{W{1'b0}}, 1'b1, {(G-1){1'b0}}};
    /* verilator lint_off UNUSEDSIGNAL */   // the guard bits are dropped here
    wire [W+G-1:0] xr = x + HALF;
    wire [W+G-1:0] yr = y + HALF;
    /* verilator lint_on UNUSEDSIGNAL */
    wire signed [W-1:0] c = $signed(xr[W+G-1:G]);
    wire signed [W-1:0] s = $signed(yr[W+G-1:G]);

    wire signed [W-1:0] cm = quad[0] ? s : c;
    wire signed [W-1:0] sm = quad[0] ? c : s;
    assign cos = (quad[1] ^ quad[0]) ? -cm : cm;    // 90 and 180 degrees
    assign sin =  quad[1]            ? -sm : sm;    // 180 and 270 degrees
endmodule
