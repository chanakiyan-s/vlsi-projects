// Picks one of two S-boxes with identical behaviour.
//   COMPOSITE = 0 : lookup table,  COMPOSITE = 1 : composite-field arithmetic
module aes_sbox #(
    parameter COMPOSITE = 1
) (
    input  wire       inv,      // 0: SubBytes, 1: InvSubBytes
    input  wire [7:0] x,
    output wire [7:0] y
);
    generate
        if (COMPOSITE != 0) begin : g_cf
            aes_sbox_cf u (.inv(inv), .x(x), .y(y));
        end else begin : g_table
            aes_sbox_table u (.inv(inv), .x(x), .y(y));
        end
    endgenerate
endmodule
