`timescale 1ns/1ps
// Two-word mailbox: the smallest asynchronous FIFO. While one word is crossing,
// the source can already load the next one. The pointers are 2-bit Gray counters:
// 00 01 11 10. Bit 1 xor bit 0 selects the slot.
module cdc_fifo2 #(parameter DW = 8, parameter STAGES = 2) (
    input  wire          s_clk, s_rst_n,
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [DW-1:0] s_data,
    input  wire          d_clk, d_rst_n,
    output reg           d_valid,
    input  wire          d_ready,
    output reg  [DW-1:0] d_data
);
    // ------------------------------------------------------------ source side
    reg  [1:0]    wg;                       // write pointer, Gray
    wire [1:0]    rg_s;                     // read pointer seen by the source
    reg  [DW-1:0] slot0, slot1;
    assign s_ready = (wg != ~rg_s);         // full = two steps apart
    wire put = s_valid && s_ready;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) wg <= 2'b00;
        else if (put) wg <= {wg[0], ~wg[1]};
    always @(posedge s_clk) if (put && !(^wg)) slot0 <= s_data;
    always @(posedge s_clk) if (put &&  (^wg)) slot1 <= s_data;

    // ------------------------------------------------------- destination side
    reg  [1:0]    rg;                       // read pointer, Gray
    wire [1:0]    wg_x, rg_x, wg_d;
    wire [DW-1:0] c0, c1;
    cdc_net #(.W(DW)) u_data0 (.i(slot0), .o(c0));
    cdc_net #(.W(DW)) u_data1 (.i(slot1), .o(c1));
    wire sel  = ^rg;
    wire take = (wg_d != rg) && (!d_valid || d_ready);
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) begin
            rg <= 2'b00; d_valid <= 1'b0;
        end else begin
            if (take) rg <= {rg[0], ~rg[1]};
            if (take)         d_valid <= 1'b1;
            else if (d_ready) d_valid <= 1'b0;
        end
    always @(posedge d_clk) if (take) d_data <= sel ? c1 : c0;

    cdc_net  #(.W(2), .GRAY(1)) u_wgx (.i(wg), .o(wg_x));
    cdc_net  #(.W(2), .GRAY(1)) u_rgx (.i(rg), .o(rg_x));
    cdc_sync #(.W(2), .STAGES(STAGES)) u_wg (.clk(d_clk), .rst_n(d_rst_n), .d(wg_x), .q(wg_d));
    cdc_sync #(.W(2), .STAGES(STAGES)) u_rg (.clk(s_clk), .rst_n(s_rst_n), .d(rg_x), .q(rg_s));
endmodule
