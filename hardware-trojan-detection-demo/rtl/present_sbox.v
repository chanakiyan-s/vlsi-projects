// N PRESENT 4-bit S-boxes side by side, written as XOR-of-ANDs equations.
// Bit-sliced: `a` holds bit 0 of every S-box, `d` holds bit 3.
// The testbenches use the published table instead, so a slip in one shows up.
module present_sbox #(parameter N = 1) (
    input  wire [N-1:0] a, b, c, d,           // input bits 0, 1, 2, 3
    output wire [N-1:0] y0, y1, y2, y3
);
    assign y0 = a ^ c ^ d ^ (b & c);
    assign y1 = b ^ d ^ (b & d) ^ (c & d) ^ (a & b & c) ^ (a & b & d) ^ (a & c & d);
    assign y2 = ~(c ^ d ^ (a & b) ^ (a & d) ^ (b & d) ^ (a & b & d) ^ (a & c & d));
    assign y3 = ~(a ^ b ^ d ^ (b & c) ^ (a & b & c) ^ (a & b & d) ^ (a & c & d));
endmodule
