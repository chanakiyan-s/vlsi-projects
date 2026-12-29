// Memory with one write port and one read port, both on the same clock, and one
// write enable for each byte. This is the shape of an FPGA block RAM.
// If both ports use the same word in the same clock, the read returns the OLD word.
`timescale 1ns/1ps
module sdp_ram #(
    parameter DATA_W  = 64,
    parameter WORD_AW = 11,          // 2^WORD_AW words
    parameter OUT_REG = 0            // 1: extra output register, for a faster clock
)(
    input  wire                clk,
    input  wire [DATA_W/8-1:0] we,
    input  wire [WORD_AW-1:0]  waddr,
    input  wire [DATA_W-1:0]   wdata,
    input  wire                re,
    input  wire [WORD_AW-1:0]  raddr,
    output wire [DATA_W-1:0]   rdata // 1 + OUT_REG clocks after re
);
    (* ram_style = "block" *) reg [DATA_W-1:0] mem [0:(1<<WORD_AW)-1];
    reg [DATA_W-1:0] q;

    genvar b;
    generate for (b = 0; b < DATA_W/8; b = b + 1) begin : lane
        always @(posedge clk)
            if (we[b]) mem[waddr][8*b +: 8] <= wdata[8*b +: 8];
    end endgenerate

    always @(posedge clk)
        if (re) q <= mem[raddr];

    generate if (OUT_REG != 0) begin : g_reg
        reg [DATA_W-1:0] q2;
        always @(posedge clk) q2 <= q;
        assign rdata = q2;
    end else begin : g_noreg
        assign rdata = q;
    end endgenerate
endmodule
