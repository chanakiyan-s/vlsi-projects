// H-matrix columns for K data bits and CW check bits. Include inside a module
// that has the parameters K, CW and HSIAO.
//
// Data bit i has the column COLS[i*CW +: CW]: the set of check bits that cover it.
// Check bit j has a column with a single 1, in row j.
/* verilator lint_off UNUSEDPARAM */
/* verilator lint_off WIDTHEXPAND */
/* verilator lint_off WIDTHTRUNC */
`include "ecc_tables.vh"

// HSIAO = 0, extended Hamming: number the positions 1, 2, 3, ... and give the
// powers of two to the check bits. The column of a data bit is its position. The
// top row is the overall parity bit. It covers all data AND all check bits, so in
// terms of data bits alone it is 1 for each position with an even number of ones.
// Result: every column has odd weight, exactly as in a Hsiao code.
function [K*CW-1:0] ham_cols(input integer unused);
    integer i, pos;
    begin
        ham_cols = 0;
        pos = 2;
        for (i = 0; i < K; i = i + 1) begin
            pos = pos + 1;
            if ((pos & (pos - 1)) == 0) pos = pos + 1;      // skip powers of two
            ham_cols[i*CW +: CW-1] = pos[CW-2:0];
            ham_cols[i*CW + CW-1]  = ~^pos[CW-2:0];
        end
    end
endfunction

localparam [K*CW-1:0] COLS =
    HSIAO == 0 ? ham_cols(0) :
    CW == 4 ? HS4 : CW == 5 ? HS5 : CW == 6 ? HS6 :
    CW == 7 ? HS7 : CW == 8 ? HS8 : HS9;
/* verilator lint_on WIDTHTRUNC */
/* verilator lint_on WIDTHEXPAND */
/* verilator lint_on UNUSEDPARAM */
