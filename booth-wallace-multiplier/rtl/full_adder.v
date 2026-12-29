// 3:2 compressor: three bits in, x + y + z = 2*c + s
module full_adder (
    input  wire x, y, z,
    output wire s, c
);
    assign s = x ^ y ^ z;
    assign c = (x & y) | (z & (x ^ y));
endmodule
