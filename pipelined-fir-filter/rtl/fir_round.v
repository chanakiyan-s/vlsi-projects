`timescale 1ns/1ps
// =============================================================================
// Final step: remove the SH fraction bits, then limit to OW bits (combinational)
// -----------------------------------------------------------------------------
// Rounds to the nearest value. An exact tie (x.5) goes to the EVEN neighbour, so
// ties go up as often as down and add no DC offset.
// A result that does not fit is clamped to the largest or smallest value.
// =============================================================================
module fir_round #(
    parameter IW = 37,                      // input width
    parameter SH = 15,                      // fraction bits to remove, at least 2
    parameter OW = 16                       // output width, less than IW-SH+1
)(
    input  wire signed [IW-1:0] in,
    output wire signed [OW-1:0] out,
    output wire                 sat         // 1: the result was clamped
);
    localparam RW = IW - SH + 1;            // one more bit, so that +1 cannot overflow

    wire half = in[SH-1];                   // the fraction is at least 1/2
    wire rest = |in[SH-2:0];                // and there is something below that
    wire odd  = in[SH];
    wire up   = half && (rest || odd);

    wire signed [RW-1:0] r = $signed({in[IW-1], in[IW-1:SH]}) + $signed({{(RW-1){1'b0}}, up});

    // it fits when all bits from the sign down to the new sign are equal
    assign sat = !((&r[RW-1:OW-1]) || !(|r[RW-1:OW-1]));
    assign out = sat ? {r[RW-1], {(OW-1){!r[RW-1]}}} : r[OW-1:0];
endmodule
