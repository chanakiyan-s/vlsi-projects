`timescale 1ns/1ps
// Two-flop synchroniser. For a multi-bit bus this is only safe when at most one
// bit changes at a time, which is why the FIFO sends Gray-coded pointers.
module sync_2ff #(parameter W = 1) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    (* ASYNC_REG = "TRUE" *) reg [W-1:0] meta;   // may go metastable
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; q <= 0; end
        else        begin meta <= d; q <= meta; end
endmodule
