`timescale 1ns/1ps
// Closed-loop pulse synchroniser. The level comes back to the source, and s_busy
// is high until it does. A pulse given while s_busy = 0 is never lost, whatever
// the two clock speeds are. A pulse given while s_busy = 1 is ignored.
module cdc_pulse_fb #(parameter STAGES = 2) (
    input  wire s_clk, s_rst_n,
    input  wire s_pulse,
    output wire s_busy,
    input  wire d_clk, d_rst_n,
    output wire d_pulse
);
    reg  tgl;
    wire tgl_d, tgl_back;
    reg  tgl_q;
    assign s_busy = tgl ^ tgl_back;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n)                tgl <= 1'b0;
        else if (s_pulse && !s_busy) tgl <= ~tgl;

    cdc_sync #(.STAGES(STAGES)) u_fwd  (.clk(d_clk), .rst_n(d_rst_n), .d(tgl),   .q(tgl_d));
    cdc_sync #(.STAGES(STAGES)) u_back (.clk(s_clk), .rst_n(s_rst_n), .d(tgl_q), .q(tgl_back));
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) tgl_q <= 1'b0;
        else          tgl_q <= tgl_d;
    assign d_pulse = tgl_d ^ tgl_q;
endmodule
