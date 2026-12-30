`timescale 1ns/1ps
// =============================================================================
// Synchronous FIFO with valid/ready on both sides. This is the device under proof.
//  * Any depth from 1 up, not only powers of two.
//  * out_data is valid whenever out_valid = 1 (first-word fall-through).
//  * in_ready does not depend on out_ready, so a full FIFO refuses a word even
//    if one leaves in the same clock.
// =============================================================================
module sync_fifo #(
    parameter DW    = 8,
    parameter DEPTH = 4,
    parameter LW    = $clog2(DEPTH + 1)       // width of level, do not override
)(
    input  wire          clk,
    input  wire          rst_n,               // synchronous, active low
    input  wire          in_valid,
    output wire          in_ready,
    input  wire [DW-1:0] in_data,
    output wire          out_valid,
    input  wire          out_ready,
    output wire [DW-1:0] out_data,
    output wire [LW-1:0] level
);
    localparam PW = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    localparam integer LAST_I = DEPTH - 1;
    localparam [PW-1:0] LAST  = LAST_I[PW-1:0];
    localparam [LW-1:0] FULL  = DEPTH[LW-1:0];

    reg [DW-1:0] mem [0:DEPTH-1];
    reg [PW-1:0] wptr, rptr;
    reg [LW-1:0] count;

    wire push = in_valid  && in_ready;
    wire pop  = out_valid && out_ready;

    assign in_ready  = (count != FULL);
    assign out_valid = (count != 0);
    assign out_data  = mem[rptr];
    assign level     = count;

    always @(posedge clk) if (push) mem[wptr] <= in_data;

    always @(posedge clk)
        if (!rst_n) begin
            wptr <= 0; rptr <= 0; count <= 0;
        end else begin
            if (push) wptr <= (wptr == LAST) ? {PW{1'b0}} : wptr + 1'b1;
            if (pop)  rptr <= (rptr == LAST) ? {PW{1'b0}} : rptr + 1'b1;
            if (push && !pop) count <= count + 1'b1;
            if (pop && !push) count <= count - 1'b1;
        end

`ifdef FIFO_LEMMAS
    `include "fifo_lemmas.vh"                 // only for the k-induction runs
`endif
endmodule
