// Eight steps of the textbook serial CRC-32 register (polynomial 04C11DB7,
// shifting left), with the bit order swapped at both ends. Used only to prove
// that crc32_d8 computes the same function for all 2^40 inputs.
module crc32_serial_ref (input [31:0] crc_in, input [7:0] data, output reg [31:0] crc_out);
    reg [31:0] r; reg fb; integer k;
    always @* begin
        for (k = 0; k < 32; k = k + 1) r[31-k] = crc_in[k];
        for (k = 0; k < 8; k = k + 1) begin
            fb = r[31] ^ data[k];
            r = {r[30:0], 1'b0} ^ ({32{fb}} & 32'h04C11DB7);
        end
        for (k = 0; k < 32; k = k + 1) crc_out[k] = r[31-k];
    end
endmodule
