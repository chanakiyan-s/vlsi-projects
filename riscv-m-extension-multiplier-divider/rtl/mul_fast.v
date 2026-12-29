`timescale 1ns/1ps
// Multiplier, fast version: one big combinational multiplier and one register.
// The synthesis tool picks the structure (DSP blocks on an FPGA, a Booth/Wallace
// tree on an ASIC). One extra top bit per operand makes signed and unsigned the same.
module mul_fast #(parameter XLEN = 32) (
    input  wire            clk,
    input  wire            rst_n,
    input  wire            start,
    input  wire            kill,
    input  wire [XLEN-1:0] a,
    input  wire [XLEN-1:0] b,
    input  wire            a_signed,
    input  wire            b_signed,
    output wire            busy,
    output wire            done,      // the result is ready after this clock edge
    output wire [XLEN-1:0] hi,
    output wire [XLEN-1:0] lo
);
    wire signed [XLEN:0]     xa = {a_signed & a[XLEN-1], a};
    wire signed [XLEN:0]     xb = {b_signed & b[XLEN-1], b};
    wire signed [2*XLEN+1:0] y  = xa * xb;
    reg  [2*XLEN-1:0] prod;

    always @(posedge clk or negedge rst_n)
        if (!rst_n)     prod <= {2*XLEN{1'b0}};
        else if (start) prod <= y[2*XLEN-1:0];

    assign busy     = 1'b0;
    assign done     = start & ~kill;
    assign {hi, lo} = prod;
endmodule
