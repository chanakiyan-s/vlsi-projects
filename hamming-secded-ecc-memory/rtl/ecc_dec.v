`timescale 1ns/1ps
// =============================================================================
// SECDED decoder, second half: syndrome in, verdict out.
//   syndrome 0                      no error
//   odd weight, equal to a column   one bit is wrong: that bit
//   anything else                   more than one bit is wrong, do not touch
// All columns have odd weight, so two wrong bits always give an even syndrome
// that is not 0. This is the whole trick behind "double error detecting".
// =============================================================================
module ecc_dec #(
    parameter K     = 32,
    parameter CW    = 7,
    parameter HSIAO = 1
)(
    input  wire [CW-1:0] synd,
    output wire [K-1:0]  flip,     // one-hot: data bit to invert
    output wire          ce,       // correctable error, in a data or a check bit
    output wire          ue        // uncorrectable error
);
    `include "ecc_cols.vh"

    genvar i;
    generate
        for (i = 0; i < K; i = i + 1) begin : g_match
            assign flip[i] = synd == COLS[i*CW +: CW];
        end
    endgenerate

    wire check_bit = synd != 0 && (synd & (synd - 1'b1)) == 0;   // a single 1
    assign ce = |flip || check_bit;
    assign ue = synd != 0 && !ce;
endmodule
