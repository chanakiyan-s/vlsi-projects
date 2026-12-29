// One AES round, encrypt or decrypt (combinational).
//   encrypt: SubBytes, ShiftRows, MixColumns, AddRoundKey
//   decrypt: InvShiftRows, InvSubBytes, AddRoundKey, InvMixColumns
// The last round leaves out (Inv)MixColumns.
//
// Byte order follows FIPS-197: s[127:120] is byte 0 (row 0, column 0),
// s[119:112] is byte 1 (row 1, column 0). Byte n is in row n%4, column n/4.
module aes_round #(
    parameter COMPOSITE = 1
) (
    input  wire         dec,
    input  wire         last,
    input  wire [127:0] s,
    input  wire [127:0] round_key,
    output reg  [127:0] next
);
    // ShiftRows moves row r left by r, InvShiftRows moves it right by r.
    // Shifting bytes and substituting bytes can be done in either order.
    wire [127:0] shifted, sub;
    genvar r, c;
    generate
        for (c = 0; c < 4; c = c + 1) begin : g_col
            for (r = 0; r < 4; r = r + 1) begin : g_row
                localparam DST = 127 - 8 * (4 * c + r);
                localparam ENC = 127 - 8 * (4 * ((c + r) % 4) + r);
                localparam DEC = 127 - 8 * (4 * ((c + 4 - r) % 4) + r);
                assign shifted[DST -: 8] = dec ? s[DEC -: 8] : s[ENC -: 8];
                aes_sbox #(.COMPOSITE(COMPOSITE)) u (.inv(dec), .x(shifted[DST -: 8]), .y(sub[DST -: 8]));
            end
        end
    endgenerate

    function [7:0] xtime(input [7:0] a);        // multiply by 2 in GF(2^8)
        xtime = {a[6:0], 1'b0} ^ (8'h1B & {8{a[7]}});
    endfunction

    function [31:0] mix(input [31:0] a);        // rows of {02 03 01 01}
        reg [7:0] a0, a1, a2, a3, all;
        begin
            {a0, a1, a2, a3} = a;
            all = a0 ^ a1 ^ a2 ^ a3;
            mix = {a0 ^ all ^ xtime(a0 ^ a1), a1 ^ all ^ xtime(a1 ^ a2),
                   a2 ^ all ^ xtime(a2 ^ a3), a3 ^ all ^ xtime(a3 ^ a0)};
        end
    endfunction

    // InvMixColumns = MixColumns after this small pre-multiplication, because
    // {0e 0b 0d 09} = {02 03 01 01} x {05 00 04 00}. One MixColumns serves both.
    function [31:0] pre(input [31:0] a);
        reg [7:0] u, v;
        begin
            u = xtime(xtime(a[31:24] ^ a[15:8]));
            v = xtime(xtime(a[23:16] ^ a[7:0]));
            pre = a ^ {u, v, u, v};
        end
    endfunction

    reg [127:0] keyed, mix_in, mixed;
    integer k;
    always @(*) begin
        keyed = sub ^ round_key;                // decrypt adds the key before mixing
        for (k = 0; k < 4; k = k + 1) begin
            mix_in[32*k +: 32] = dec ? pre(keyed[32*k +: 32]) : sub[32*k +: 32];
            mixed[32*k +: 32]  = mix(mix_in[32*k +: 32]);
        end
        // The last round is the same circuit in both directions: sub ^ key.
        next = last ? keyed : dec ? mixed : (mixed ^ round_key);
    end
endmodule
