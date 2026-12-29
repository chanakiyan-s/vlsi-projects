`timescale 1ns/1ps
// One of each crossing between the same two clocks, with a shared reset pair.
// Used for simulation, lint and synthesis. In a real chip, pick the ones you need.
module cdc_lib_top #(
    parameter DW     = 8,       // data width
    parameter CW     = 8,       // width of the watched counter
    parameter EW     = 4,       // width of the event counter
    parameter STAGES = 2
)(
    input  wire          s_clk, s_arst_n,
    output wire          s_rst_n,
    input  wire          d_clk, d_arst_n,
    output wire          d_rst_n,
    // plain level
    input  wire          s_level,       // must come from a flip-flop on s_clk
    output wire          d_level,
    // pulses
    input  wire          p_pulse,
    output wire          p_out,
    input  wire          f_pulse,
    output wire          f_busy,
    output wire          f_out,
    // words: index 0 = four-phase, 1 = two-phase, 2 = two-word mailbox
    input  wire [2:0]    s_valid,
    output wire [2:0]    s_ready,
    input  wire [3*DW-1:0] s_data,
    output wire [2:0]    d_valid,
    input  wire [2:0]    d_ready,
    output wire [3*DW-1:0] d_data,
    // counter and events
    input  wire [CW-1:0] s_bin,
    output wire [CW-1:0] d_bin,
    input  wire          e_event,
    output wire          e_ready,
    output wire          e_out
);
    cdc_reset_pair #(.STAGES(STAGES)) u_rst (.s_clk(s_clk), .s_arst_n(s_arst_n), .s_rst_n(s_rst_n),
                                             .d_clk(d_clk), .d_arst_n(d_arst_n), .d_rst_n(d_rst_n));
    cdc_sync #(.STAGES(STAGES)) u_level (.clk(d_clk), .rst_n(d_rst_n), .d(s_level), .q(d_level));
    cdc_pulse #(.STAGES(STAGES)) u_pulse (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_pulse(p_pulse),
        .d_clk(d_clk), .d_rst_n(d_rst_n), .d_pulse(p_out));
    cdc_pulse_fb #(.STAGES(STAGES)) u_pulse_fb (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_pulse(f_pulse), .s_busy(f_busy),
        .d_clk(d_clk), .d_rst_n(d_rst_n), .d_pulse(f_out));
    cdc_hs4 #(.DW(DW), .STAGES(STAGES)) u_hs4 (.s_clk(s_clk), .s_rst_n(s_rst_n),
        .s_valid(s_valid[0]), .s_ready(s_ready[0]), .s_data(s_data[0*DW +: DW]), .d_clk(d_clk), .d_rst_n(d_rst_n),
        .d_valid(d_valid[0]), .d_ready(d_ready[0]), .d_data(d_data[0*DW +: DW]));
    cdc_hs2 #(.DW(DW), .STAGES(STAGES)) u_hs2 (.s_clk(s_clk), .s_rst_n(s_rst_n),
        .s_valid(s_valid[1]), .s_ready(s_ready[1]), .s_data(s_data[1*DW +: DW]), .d_clk(d_clk), .d_rst_n(d_rst_n),
        .d_valid(d_valid[1]), .d_ready(d_ready[1]), .d_data(d_data[1*DW +: DW]));
    cdc_fifo2 #(.DW(DW), .STAGES(STAGES)) u_fifo2 (.s_clk(s_clk), .s_rst_n(s_rst_n),
        .s_valid(s_valid[2]), .s_ready(s_ready[2]), .s_data(s_data[2*DW +: DW]), .d_clk(d_clk), .d_rst_n(d_rst_n),
        .d_valid(d_valid[2]), .d_ready(d_ready[2]), .d_data(d_data[2*DW +: DW]));
    cdc_gray #(.W(CW), .STAGES(STAGES)) u_gray (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_bin(s_bin),
        .d_clk(d_clk), .d_rst_n(d_rst_n), .d_bin(d_bin));
    cdc_event #(.W(EW), .STAGES(STAGES)) u_event (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_event(e_event), .s_ready(e_ready),
        .d_clk(d_clk), .d_rst_n(d_rst_n), .d_event(e_out));
endmodule
