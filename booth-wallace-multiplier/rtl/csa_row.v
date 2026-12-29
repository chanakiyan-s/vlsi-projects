// Carry-save adder: a row of N full adders. It turns three numbers into two in one
// full-adder delay, whatever the width, because no carry travels sideways.
// x + y + z = s + c, modulo 2^N
module csa_row #(
    parameter N = 32
) (
    input  wire [N-1:0] x, y, z,
    output wire [N-1:0] s, c
);
    wire [N-1:0] k = (x & y) | (z & (x ^ y));
    assign s = x ^ y ^ z;
    assign c = {k[N-2:0], 1'b0};
endmodule
