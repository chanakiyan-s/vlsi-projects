`timescale 1ns/1ps
// =============================================================================
// Asks: is there any input for which the two sides differ?
//   SPEC = 1 : adder against fp_spec          SPEC = 0 : dual path against single path
// tools/prove.sh replaces every register by a wire. That is allowed here because
// the pipeline has no feedback: with no stalls, each result depends on one input only.
// =============================================================================
module fp_miter #(
    parameter EW = 5, parameter FW = 10, parameter DUAL = 1, parameter SPEC = 1
)(
    input  wire clk, input wire [EW+FW:0] a, input wire [EW+FW:0] b, input wire sub, input wire [2:0] rm,
    output wire differ
);
    wire [EW+FW:0] r0, r1; wire [4:0] f0, f1;
    fp_adder #(.EW(EW), .FW(FW), .DUAL(DUAL)) dut (.clk(clk), .rst_n(1'b1), .in_valid(1'b1), .in_ready(),
        .a(a), .b(b), .sub(sub), .rm(rm), .out_valid(), .out_ready(1'b1), .result(r1), .flags(f1));
    generate if (SPEC != 0)
        fp_spec #(.EW(EW), .FW(FW)) spec (.a(a), .b(b), .sub(sub), .rm(rm), .result(r0), .flags(f0));
    else
        fp_adder #(.EW(EW), .FW(FW), .DUAL(1 - DUAL)) other (.clk(clk), .rst_n(1'b1), .in_valid(1'b1), .in_ready(),
            .a(a), .b(b), .sub(sub), .rm(rm), .out_valid(), .out_ready(1'b1), .result(r0), .flags(f0));
    endgenerate
    assign differ = {r0, f0} != {r1, f1};
endmodule
