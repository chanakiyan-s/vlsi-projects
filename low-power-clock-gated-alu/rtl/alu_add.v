// Add, subtract and compare. One adder does all four: a - b = a + ~b + 1.
module alu_add #(parameter W = 32) (
    input  wire [1:0]   op,     // 0 ADD, 1 SUB, 2 SLT (signed), 3 SLTU
    input  wire [W-1:0] a, b,
    output wire [W-1:0] y,
    output wire         c, v    // carry and overflow, 0 for the compares
);
    wire         sub = (op != 2'd0);
    wire [W-1:0] bx  = b ^ {W{sub}};
    wire [W:0]   s   = {1'b0, a} + {1'b0, bx} + {{W{1'b0}}, sub};
    wire         ovf = (a[W-1] == bx[W-1]) && (s[W-1] != a[W-1]);
    // signed: the sign of a-b, corrected when it overflowed. unsigned: no carry = borrow
    wire         lt  = op[0] ? ~s[W] : (s[W-1] ^ ovf);
    assign y = op[1] ? {{(W-1){1'b0}}, lt} : s[W-1:0];
    assign c = s[W] & ~op[1];
    assign v = ovf  & ~op[1];
endmodule
