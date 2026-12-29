`timescale 1ns/1ps
// Two-flop synchroniser for one bit.
module sync_2ff (
    input  wire clk,
    input  wire rst_n,
    input  wire d,
    output reg  q
);
    (* ASYNC_REG = "TRUE" *) reg meta;      // may go metastable
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 1'b0; q <= 1'b0; end
        else        begin meta <= d;    q <= meta; end
endmodule
