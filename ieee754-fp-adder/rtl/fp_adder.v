`timescale 1ns/1ps
// =============================================================================
// IEEE 754 floating-point adder / subtractor, one result per clock
// -----------------------------------------------------------------------------
//   result = a + b   (sub = 0)      result = a - b   (sub = 1)
//   Any format: EW exponent bits, FW fraction bits (8, 23 = float32).
//   Subnormal numbers, signed zeros, infinities and NaNs are all supported.
//
//   DUAL = 0  classic single path, 5 clocks
//   DUAL = 1  separate near and far paths, 4 clocks, same results bit for bit
//
//   rm (RISC-V encoding)              flags
//     0 RNE nearest, ties to even       [4] NV invalid operation
//     1 RTZ towards zero                [3] DZ divide by zero, always 0 here
//     2 RDN down, towards -infinity     [2] OF overflow
//     3 RUP up, towards +infinity       [1] UF underflow, always 0 here (README)
//     4 RMM nearest, ties away from 0   [0] NX inexact, the result was rounded
//     5-7 are reserved and behave like RNE
// =============================================================================
module fp_adder #(
    parameter EW   = 8,
    parameter FW   = 23,
    parameter DUAL = 1
)(
    input  wire           clk,
    input  wire           rst_n,
    input  wire           in_valid,
    output wire           in_ready,
    input  wire [EW+FW:0] a,
    input  wire [EW+FW:0] b,
    input  wire           sub,
    input  wire [2:0]     rm,
    output wire           out_valid,
    input  wire           out_ready,
    output wire [EW+FW:0] result,
    output wire [4:0]     flags
);
    // The whole pipeline moves, or none of it does
    wire go = out_ready || !out_valid;
    assign in_ready = go;

    generate if (DUAL != 0) begin : g_dual
        fp_add_dual #(.EW(EW), .FW(FW)) u_core (.clk(clk), .rst_n(rst_n), .go(go),
            .in_valid(in_valid), .a(a), .b(b), .sub(sub), .rm(rm),
            .out_valid(out_valid), .result(result), .flags(flags));
    end else begin : g_single
        fp_add_single #(.EW(EW), .FW(FW)) u_core (.clk(clk), .rst_n(rst_n), .go(go),
            .in_valid(in_valid), .a(a), .b(b), .sub(sub), .rm(rm),
            .out_valid(out_valid), .result(result), .flags(flags));
    end endgenerate
endmodule
