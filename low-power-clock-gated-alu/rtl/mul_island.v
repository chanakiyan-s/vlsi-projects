// Everything in here loses its supply when the multiplier is power-gated:
// the operand registers and the multiplier itself. The ICG that makes gclk
// and the clamp on y are outside, in the always-on domain.
(* keep_hierarchy *)
module mul_island #(parameter W = 32) (
    input  wire         gclk,
    input  wire [1:0]   d_op,
    input  wire [W-1:0] d_a, d_b,
    output wire [W-1:0] y
);
    reg [1:0]   op;
    reg [W-1:0] a, b;
    always @(posedge gclk) {op, a, b} <= {d_op, d_a, d_b};
    alu_mul #(.W(W)) u_mul (.op(op), .a(a), .b(b), .y(y));
endmodule
