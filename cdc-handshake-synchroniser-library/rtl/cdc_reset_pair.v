`timescale 1ns/1ps
// Joins the resets of the two sides of a crossing: if either side is reset, both
// are. Resetting only one side leaves the handshake flags disagreeing, which
// invents, repeats or loses a word (see the README experiment).
module cdc_reset_pair #(parameter STAGES = 2) (
    input  wire s_clk,
    input  wire s_arst_n,       // reset request of the source side
    output wire s_rst_n,
    input  wire d_clk,
    input  wire d_arst_n,       // reset request of the destination side
    output wire d_rst_n
);
    wire both_n = s_arst_n & d_arst_n;
    cdc_reset_sync #(.STAGES(STAGES)) u_s (.clk(s_clk), .arst_n(both_n), .rst_n(s_rst_n));
    cdc_reset_sync #(.STAGES(STAGES)) u_d (.clk(d_clk), .arst_n(both_n), .rst_n(d_rst_n));
endmodule
