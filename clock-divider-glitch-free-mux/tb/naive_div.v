`timescale 1ns/1ps
// What not to do: the output clock comes straight out of a comparator.
// RTL simulation shows a clean clock. The gate-level simulation shows glitches.
module naive_div (input wire clk, input wire rst_n, input wire [3:0] n, output wire clk_o);
    reg [3:0] cnt;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)            cnt <= 0;
        else if (cnt == n - 1) cnt <= 0;
        else                   cnt <= cnt + 1'b1;
    assign clk_o = (cnt < (n >> 1));
endmodule
