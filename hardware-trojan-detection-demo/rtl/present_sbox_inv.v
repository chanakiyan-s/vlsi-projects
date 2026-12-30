// N inverse PRESENT S-boxes side by side (used only by the guard).
module present_sbox_inv #(parameter N = 1) (
    input  wire [N-1:0] a, b, c, d,           // input bits 0, 1, 2, 3
    output wire [N-1:0] y0, y1, y2, y3
);
    assign y0 = ~(a ^ c ^ (b & d));
    assign y1 = a ^ b ^ d ^ (a & c) ^ (b & d) ^ (c & d) ^ (a & b & c) ^ (a & b & d) ^ (a & c & d);
    assign y2 = ~(d ^ (a & b) ^ (a & c) ^ (b & c) ^ (a & d) ^ (b & d) ^ (a & b & c) ^ (a & b & d) ^ (a & c & d));
    assign y3 = a ^ b ^ c ^ d ^ (a & b) ^ (a & b & c) ^ (a & c & d);
endmodule
