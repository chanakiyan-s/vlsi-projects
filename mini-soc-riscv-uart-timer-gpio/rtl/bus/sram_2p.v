`timescale 1ns/1ps
// =============================================================================
// Synchronous memory with two ports, written so that FPGA tools map it to block RAM.
//   port A : read                     port B : read, or write with byte enables
// Reading a word on port A in the clock in which port B writes it is not defined on real
// block RAMs. Software has to avoid it with FENCE.I (new code) - see the README.
// =============================================================================
module sram_2p #(
    parameter WORDS = 4096,
    parameter INIT  = "",              // hex file with one word per line, "" = zeros
    parameter AW    = $clog2(WORDS)
) (
    input  wire          clk,
    input  wire [AW-1:0] a_addr,
    output reg  [31:0]   a_q,
    input  wire          b_en,
    input  wire [3:0]    b_we,
    input  wire [AW-1:0] b_addr,
    input  wire [31:0]   b_d,
    output reg  [31:0]   b_q
);
    reg [31:0] mem [0:WORDS-1];
    integer k;
    initial begin
        for (k = 0; k < WORDS; k = k + 1) mem[k] = 32'd0;
        if (INIT != "") $readmemh(INIT, mem);
    end
    always @(posedge clk) a_q <= mem[a_addr];
    always @(posedge clk)
        if (b_en) begin
            if (b_we[0]) mem[b_addr][7:0]   <= b_d[7:0];
            if (b_we[1]) mem[b_addr][15:8]  <= b_d[15:8];
            if (b_we[2]) mem[b_addr][23:16] <= b_d[23:16];
            if (b_we[3]) mem[b_addr][31:24] <= b_d[31:24];
            if (b_we == 4'd0) b_q <= mem[b_addr];
        end
endmodule
