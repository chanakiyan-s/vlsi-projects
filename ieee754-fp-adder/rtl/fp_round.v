`timescale 1ns/1ps
// =============================================================================
// Last step: round, detect overflow, insert special values (combinational)
// =============================================================================
module fp_round #(
    parameter EW = 8,
    parameter FW = 23
)(
    input  wire           sign,
    input  wire [EW-1:0]  exp,
    input  wire [FW+3:0]  sig,       // {hidden, fraction, guard, round, sticky}
    input  wire [2:0]     rm,
    input  wire [1:0]     kind,      // from fp_prep
    output wire [EW+FW:0] result,
    output wire [4:0]     flags
);
    localparam [2:0] RTZ = 3'd1, RDN = 3'd2, RUP = 3'd3, RMM = 3'd4;

    wire odd     = sig[3];
    wire guard   = sig[2];               // worth half of the last bit
    wire rest    = |sig[1:0];            // anything below that
    wire inexact = guard || rest;

    wire up = (rm == RTZ) ? 1'b0                    :
              (rm == RDN) ? sign  && inexact        :
              (rm == RUP) ? !sign && inexact        :
              (rm == RMM) ? guard                   :
                            guard && (rest || odd);

    // No hidden 1 means subnormal or zero: exponent field 0.
    // Exponent and fraction are incremented as one number. If the fraction is all
    // ones, the carry moves into the exponent, and that is the right answer.
    wire [EW-1:0]    ef = sig[FW+3] ? exp : {EW{1'b0}};
    wire [EW+FW-1:0] r  = {ef, sig[FW+2:3]} + {{(EW+FW-1){1'b0}}, up};
    wire             of = &r[EW+FW-1:FW];

    // Overflow gives infinity, or the largest number if rm rounds towards zero
    wire stay = (rm == RTZ) || (rm == RDN && !sign) || (rm == RUP && sign);
    wire [EW+FW-1:0] inf = {{EW{1'b1}}, {FW{1'b0}}};
    wire [EW+FW-1:0] num = !of ? r : stay ? inf - 1'b1 : inf;

    assign result = kind[1] ? {1'b0, {EW{1'b1}}, 1'b1, {(FW-1){1'b0}}} :   // quiet NaN
                    kind[0] ? {sign, inf} : {sign, num};
    wire   number = (kind == 2'd0);
    assign flags  = {kind == 2'd3, 1'b0, number && of, 1'b0, number && (inexact || of)};
endmodule
