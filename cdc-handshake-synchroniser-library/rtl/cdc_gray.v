`timescale 1ns/1ps
// Lets another clock domain watch a counter. s_bin may stay, go up by one or go
// down by one in each s_clk cycle (wrapping is fine). d_bin follows a few cycles
// late and may skip values, but it only ever shows values the counter really had.
module cdc_gray #(parameter W = 8, parameter STAGES = 2) (
    input  wire         s_clk, s_rst_n,
    input  wire [W-1:0] s_bin,
    input  wire         d_clk, d_rst_n,
    output reg  [W-1:0] d_bin
);
    // The Gray value is registered: XOR gates glitch while their inputs change.
    reg  [W-1:0] g;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) g <= {W{1'b0}};
        else          g <= s_bin ^ (s_bin >> 1);

    wire [W-1:0] g_x, g_d, b;
    cdc_net  #(.W(W), .GRAY(1)) u_net (.i(g), .o(g_x));
    cdc_sync #(.W(W), .STAGES(STAGES)) u_sync (.clk(d_clk), .rst_n(d_rst_n), .d(g_x), .q(g_d));

    genvar i;
    generate for (i = 0; i < W; i = i + 1) begin : g_b assign b[i] = ^(g_d >> i); end endgenerate
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) d_bin <= {W{1'b0}};
        else          d_bin <= b;
endmodule
