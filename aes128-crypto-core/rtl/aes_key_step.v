// One step of the AES-128 key schedule, in either direction (combinational).
//   back = 0 : round key i -> round key i+1, rcon = Rcon[i+1]
//   back = 1 : round key i -> round key i-1, rcon = Rcon[i]
// Both directions share the four S-boxes, always used forwards.
module aes_key_step #(
    parameter COMPOSITE = 1
) (
    input  wire         back,
    input  wire [7:0]   rcon,
    input  wire [127:0] key,
    output wire [127:0] next
);
    wire [31:0] w0 = key[127:96], w1 = key[95:64], w2 = key[63:32], w3 = key[31:0];

    // Backwards, the last word of the previous key is w3 ^ w2, and that is the
    // word the forward step had sent through the S-boxes.
    wire [31:0] src = back ? (w3 ^ w2) : w3;
    wire [31:0] rot = {src[23:0], src[31:24]};
    wire [31:0] sub;
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_sbox
            aes_sbox #(.COMPOSITE(COMPOSITE)) u (.inv(1'b0), .x(rot[8*i +: 8]), .y(sub[8*i +: 8]));
        end
    endgenerate

    wire [31:0] n0 = w0 ^ sub ^ {rcon, 24'h0};
    wire [31:0] f1 = w1 ^ n0;
    wire [31:0] f2 = w2 ^ f1;
    wire [31:0] f3 = w3 ^ f2;

    assign next = back ? {n0, w1 ^ w0, w2 ^ w1, w3 ^ w2} : {n0, f1, f2, f3};
endmodule
