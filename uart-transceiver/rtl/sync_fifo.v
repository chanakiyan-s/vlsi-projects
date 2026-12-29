`timescale 1ns/1ps
// Synchronous FIFO, power-of-2 depth, extra pointer bit for full/empty detection
module sync_fifo #(parameter DW = 8, parameter DEPTH = 16) (
    input  wire          clk,
    input  wire          rst_n,
    input  wire          wr_en,
    input  wire [DW-1:0] wr_data,
    input  wire          rd_en,
    output wire [DW-1:0] rd_data,   // first-word-fall-through
    output wire          full,
    output wire          empty,
    output wire [$clog2(DEPTH):0] count
);
    localparam AW = $clog2(DEPTH);
    reg [DW-1:0] mem [0:DEPTH-1];
    reg [AW:0]   wp, rp;

    assign full    = (wp[AW] != rp[AW]) && (wp[AW-1:0] == rp[AW-1:0]);
    assign empty   = (wp == rp);
    assign count   = wp - rp;
    assign rd_data = mem[rp[AW-1:0]];

    always @(posedge clk) if (wr_en && !full) mem[wp[AW-1:0]] <= wr_data;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin wp <= 0; rp <= 0; end
        else begin
            if (wr_en && !full)  wp <= wp + 1'b1;
            if (rd_en && !empty) rp <= rp + 1'b1;
        end
    end
endmodule
