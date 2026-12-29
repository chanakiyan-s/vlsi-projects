`timescale 1ns/1ps
// One input of clkmux_safe: the request enters the clock's own domain, and the
// gate enable changes only on the falling edge, while clk is already low.
module clkmux_ch (
    input  wire clk,
    input  wire rst_n,      // low also cuts off a clock that has stopped
    input  wire req,        // from the control domain
    output reg  en,
    output wire gclk
);
    wire s;
    sync_2ff u_req (.clk(clk), .rst_n(rst_n), .d(req), .q(s));
    always @(negedge clk or negedge rst_n)
        if (!rst_n) en <= 1'b0;
        else        en <= s;
    clk_and2 u_and (.a(clk), .b(en), .y(gclk));
endmodule
