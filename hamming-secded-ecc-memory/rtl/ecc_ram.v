`timescale 1ns/1ps
// Single-port synchronous RAM. In a chip this is an SRAM macro, and the contents
// are random after power-up. rdata is valid one clock after a read.
module ecc_ram #(
    parameter WIDTH = 39,
    parameter AW    = 8
)(
    input  wire             clk,
    input  wire             en,
    input  wire             we,
    input  wire [AW-1:0]    addr,
    input  wire [WIDTH-1:0] wdata,
    output reg  [WIDTH-1:0] rdata
);
    reg [WIDTH-1:0] mem [0:(1<<AW)-1];
    always @(posedge clk)
        if (en) begin
            if (we) mem[addr] <= wdata;
            else    rdata <= mem[addr];
        end
endmodule
