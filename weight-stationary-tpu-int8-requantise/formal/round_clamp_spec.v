// What round_clamp must compute, written as directly as possible: full width, no early saturation.
//   2*prod + 2^shift, floor-divided by 2^(shift+1), is "round half up"; an exact half with an odd
//   result goes back down to the even number.
module spec (
    input  wire signed [47:0] prod,
    input  wire        [5:0]  shift,
    input  wire signed [7:0]  zp, lo, hi,
    output wire signed [7:0]  out
);
    wire signed [119:0] p2   = {{71{prod[47]}}, prod, 1'b0};
    wire signed [119:0] num  = p2 + (120'sd1 << shift);
    wire signed [119:0] up   = num >>> (shift + 7'd1);
    wire                tie  = ((up << (shift + 7'd1)) == num);
    wire signed [119:0] r    = (tie && up[0]) ? up - 120'sd1 : up;
    wire signed [119:0] z    = r + zp;
    wire signed [119:0] lo_x = lo, hi_x = hi;
    assign out = (z < lo_x) ? lo : (z > hi_x) ? hi : z[7:0];
endmodule

module miter (
    input  wire               clk,
    input  wire signed [47:0] prod,
    input  wire        [5:0]  shift,
    input  wire signed [7:0]  zp, lo, hi,
    output wire               same
);
    wire signed [7:0] a, b;
    round_clamp dut (.clk(clk), .prod(prod), .shift(shift), .zp(zp), .lo(lo), .hi(hi), .out(a));
    spec        ref (.prod(prod), .shift(shift), .zp(zp), .lo(lo), .hi(hi), .out(b));
    assign same = (a == b);
endmodule
