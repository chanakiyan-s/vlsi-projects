// Radix-4 Booth encoder. Looks at three neighbouring bits of the multiplier and
// picks one digit from {-2, -1, 0, +1, +2}:  digit = -2*t[2] + t[1] + t[0]
module booth_enc (
    input  wire [2:0] t,
    output wire       one,   // digit is +1 or -1
    output wire       two,   // digit is +2 or -2
    output wire       neg    // digit is negative (111 means 0, so not negative)
);
    assign one = t[1] ^ t[0];
    assign two = (t == 3'b011) || (t == 3'b100);
    assign neg = t[2] && !(t[1] && t[0]);
endmodule
