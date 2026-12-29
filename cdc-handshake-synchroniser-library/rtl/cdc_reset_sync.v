`timescale 1ns/1ps
// Reset asserts at once, even with a stopped clock, and releases in step with clk.
module cdc_reset_sync #(parameter STAGES = 2) (
    input  wire clk,
    input  wire arst_n,
    output wire rst_n
);
    (* ASYNC_REG = "TRUE" *) reg [STAGES-1:0] r;
    always @(posedge clk or negedge arst_n)
        if (!arst_n) r <= {STAGES{1'b0}};
        else         r <= {r[STAGES-2:0], 1'b1};
    assign rst_n = r[STAGES-1];
endmodule
