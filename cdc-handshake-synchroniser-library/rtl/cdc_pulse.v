`timescale 1ns/1ps
// Open-loop pulse synchroniser. Each source pulse flips a level, and a level can't
// be missed by a slow clock. The source gets no feedback, so pulses must be at
// least two destination periods apart. Closer pulses can cancel each other.
module cdc_pulse #(parameter STAGES = 2) (
    input  wire s_clk, s_rst_n,
    input  wire s_pulse,
    input  wire d_clk, d_rst_n,
    output wire d_pulse             // one d_clk cycle for each source pulse
);
    reg  tgl;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) tgl <= 1'b0;
        else          tgl <= tgl ^ s_pulse;

    wire tgl_d;
    reg  tgl_q;
    cdc_sync #(.STAGES(STAGES)) u_sync (.clk(d_clk), .rst_n(d_rst_n), .d(tgl), .q(tgl_d));
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) tgl_q <= 1'b0;
        else          tgl_q <= tgl_d;
    assign d_pulse = tgl_d ^ tgl_q;
endmodule
