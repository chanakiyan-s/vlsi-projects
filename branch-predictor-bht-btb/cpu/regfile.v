`timescale 1ns/1ps
// 32 x 32 register file, x0 hard-wired to zero.
// Internal write-to-read bypass: a register written in WB is visible to the
// instruction reading it in ID during the same cycle (removes the WB->ID hazard).
module regfile (
    input  wire        clk,
    input  wire        we,
    input  wire [4:0]  waddr,
    input  wire [31:0] wdata,
    input  wire [4:0]  raddr1,
    input  wire [4:0]  raddr2,
    output wire [31:0] rdata1,
    output wire [31:0] rdata2
);
    reg [31:0] rf [1:31];
    integer k;
    initial for (k = 1; k < 32; k = k + 1) rf[k] = 32'b0;

    always @(posedge clk)
        if (we && waddr != 5'd0) rf[waddr] <= wdata;

    assign rdata1 = (raddr1 == 5'd0) ? 32'b0 :
                    (we && waddr == raddr1) ? wdata : rf[raddr1];
    assign rdata2 = (raddr2 == 5'd0) ? 32'b0 :
                    (we && waddr == raddr2) ? wdata : rf[raddr2];
endmodule
