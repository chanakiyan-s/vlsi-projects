// Single-cycle multiplier, the biggest and most power-hungry unit.
// One extra sign bit per operand lets a signed multiplier do all four.
module alu_mul #(parameter W = 32) (
    input  wire [1:0]   op,     // 0 MUL (low half), 1 MULHU, 2 MULH, 3 MULHSU
    input  wire [W-1:0] a, b,
    output wire [W-1:0] y
);
    wire                  sa = op[1] & a[W-1];              // a signed: MULH, MULHSU
    wire                  sb = (op == 2'd2) & b[W-1];       // b signed: MULH only
    wire signed [2*W+1:0] ax = {{(W+2){sa}}, a};
    wire signed [2*W+1:0] bx = {{(W+2){sb}}, b};
    wire signed [2*W+1:0] p  = ax * bx;
    assign y = (op == 2'd0) ? p[W-1:0] : p[2*W-1:W];
    wire unused = &{1'b0, p[2*W+1:2*W]};
endmodule
