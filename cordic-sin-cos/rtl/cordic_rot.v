`timescale 1ns/1ps
// =============================================================================
// One CORDIC step: turn (x, y) by +atan(2^-i) or -atan(2^-i)
// -----------------------------------------------------------------------------
// Two shifts and three additions, no multiplier. The sign of z, the angle still
// to go, picks the direction. Combinational. With a constant i the shifts are
// only wires. With a variable i they are barrel shifters.
// =============================================================================
module cordic_rot #(
    parameter XW = 22,
    parameter ZW = 20
)(
    input  wire [5:0]           i,
    input  wire [ZW-1:0]        angle,      // atan(2^-i)
    input  wire signed [XW-1:0] x,
    input  wire signed [XW-1:0] y,
    input  wire signed [ZW-1:0] z,
    output wire signed [XW-1:0] xn,
    output wire signed [XW-1:0] yn,
    output wire signed [ZW-1:0] zn
);
    wire                 back = z[ZW-1];    // went too far, turn back
    wire signed [XW-1:0] xs   = x >>> i;
    wire signed [XW-1:0] ys   = y >>> i;
    wire signed [ZW-1:0] a    = $signed(angle);

    assign xn = back ? x + ys : x - ys;
    assign yn = back ? y - xs : y + xs;
    assign zn = back ? z + a  : z - a;
endmodule
