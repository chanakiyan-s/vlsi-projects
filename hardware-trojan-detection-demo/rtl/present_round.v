// One PRESENT-80 encryption round and one step of its key schedule (combinational).
//   data: add round key, 16 S-boxes, bit permutation (bit i goes to 16*i mod 63)
//   key : rotate left by 61, S-box on the top 4 bits, XOR the round number into 19:15
module present_round (
    input  wire [63:0] state,
    input  wire [79:0] rk,
    input  wire [4:0]  round,       // 1..31
    output wire [63:0] state_next,
    output wire [79:0] rk_next
);
    // The bit permutation sends bit j of S-box i to position 16*j + i. That is the
    // same as collecting bit j of all 16 S-boxes in one 16-bit slice, so the
    // permutation is only the order of the slices below.
    reg  [63:0] added;
    reg  [15:0] a, b, c, d;
    integer i;
    always @(*) begin
        added = state ^ rk[79:16];
        for (i = 0; i < 16; i = i + 1)
            {d[i], c[i], b[i], a[i]} = added[4*i +: 4];
    end
    present_sbox #(.N(16)) u_layer (.a(a), .b(b), .c(c), .d(d),
        .y0(state_next[15:0]), .y1(state_next[31:16]), .y2(state_next[47:32]), .y3(state_next[63:48]));

    wire [79:0] rot = {rk[18:0], rk[79:19]};
    wire [3:0]  top;
    present_sbox u_key (.a(rot[76]), .b(rot[77]), .c(rot[78]), .d(rot[79]),
                        .y0(top[0]), .y1(top[1]), .y2(top[2]), .y3(top[3]));
    assign rk_next = {top, rot[75:20], rot[19:15] ^ round, rot[14:0]};
endmodule
