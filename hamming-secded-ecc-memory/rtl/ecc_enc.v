`timescale 1ns/1ps
// =============================================================================
// SECDED encoder: each check bit is the XOR of the data bits in its row of H.
// Purely combinational. Valid sizes: 1 <= K <= 2^(CW-1) - CW, CW = 4 to 9.
// =============================================================================
module ecc_enc #(
    parameter K     = 32,
    parameter CW    = 7,
    parameter HSIAO = 1            // 1 = Hsiao code, 0 = extended Hamming code
)(
    input  wire [K-1:0]  d,
    output wire [CW-1:0] c
);
    `include "ecc_cols.vh"

    genvar i, j;
    generate
        for (j = 0; j < CW; j = j + 1) begin : g_row
            wire [K-1:0] mask;
            for (i = 0; i < K; i = i + 1) begin : g_bit
                assign mask[i] = COLS[i*CW + j];
            end
            assign c[j] = ^(d & mask);
        end
    endgenerate
endmodule
