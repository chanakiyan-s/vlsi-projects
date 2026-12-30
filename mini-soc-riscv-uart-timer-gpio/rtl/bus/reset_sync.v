`timescale 1ns/1ps
// The reset starts at once, without a clock, but ends on a clock edge
module reset_sync (input wire clk, input wire arst_n, output wire rst_n);
    (* ASYNC_REG = "TRUE" *) reg [1:0] s;
    always @(posedge clk or negedge arst_n)
        if (!arst_n) s <= 2'b00; else s <= {s[0], 1'b1};
    assign rst_n = s[1];
endmodule
