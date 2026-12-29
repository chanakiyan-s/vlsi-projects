`timescale 1ns/1ps
// =============================================================================
// Synchronous RAM: one write port with byte enables, one read port.
// Written so that it can be replaced by an FPGA block RAM or an SRAM macro.
//  * Read data appears one clock after ren, and is held while ren = 0.
//  * Reading a word in the same clock that writes it has no agreed result: real
//    macros may return old data, new data or garbage. With RAM_COLLISION_X
//    defined (simulation only) the written bytes read as X, so that any design
//    relying on a particular answer fails the tests.
// =============================================================================
module cache_ram #(
    parameter DW = 32,               // a multiple of 8
    parameter AW = 6
)(
    input  wire            clk,
    input  wire [DW/8-1:0] wbe,
    input  wire [AW-1:0]   waddr,
    input  wire [DW-1:0]   wdata,
    input  wire            ren,
    input  wire [AW-1:0]   raddr,
    output reg  [DW-1:0]   rdata
);
    reg [DW-1:0] mem [0:(1<<AW)-1];
    integer b;

    always @(posedge clk) begin
        for (b = 0; b < DW/8; b = b + 1)
            if (wbe[b]) mem[waddr][8*b +: 8] <= wdata[8*b +: 8];
        if (ren) begin
            rdata <= mem[raddr];
`ifdef RAM_COLLISION_X
            for (b = 0; b < DW/8; b = b + 1)
                if (wbe[b] && waddr == raddr) rdata[8*b +: 8] <= 8'hxx;
`endif
        end
    end
endmodule
