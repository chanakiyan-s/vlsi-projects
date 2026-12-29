// 2:2 counter: x + y = 2*c + s
module half_adder (
    input  wire x, y,
    output wire s, c
);
    assign s = x ^ y;
    assign c = x & y;
endmodule
