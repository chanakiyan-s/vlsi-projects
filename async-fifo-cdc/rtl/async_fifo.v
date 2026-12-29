`timescale 1ns/1ps
// =============================================================================
// Asynchronous FIFO: write and read sides run on unrelated clocks
// -----------------------------------------------------------------------------
//  * Depth is 2**AW. Pointers are AW+1 bits, so full and empty can be told apart.
//  * Only Gray-coded pointers cross between the clock domains.
//  * full and empty are registered. They are pessimistic: they may stay high a
//    few cycles too long, but they are never low when they should be high.
//  * Read data is first-word fall-through: valid whenever empty = 0.
// =============================================================================
module async_fifo #(
    parameter DW     = 8,
    parameter AW     = 4,
    parameter AFULL  = 2     // almost_full when this many or fewer slots remain
)(
    input  wire          arst_n,        // asynchronous, clears both sides
    // write side
    input  wire          wclk,
    input  wire          wr_en,
    input  wire [DW-1:0] wdata,
    output reg           full,
    output reg           almost_full,
    // read side
    input  wire          rclk,
    input  wire          rd_en,
    output wire [DW-1:0] rdata,
    output reg           empty
);
    localparam DEPTH = 1 << AW;
    reg [DW-1:0] mem [0:DEPTH-1];

    wire wrst_n, rrst_n;
    reset_sync u_wrst (.clk(wclk), .arst_n(arst_n), .rst_n(wrst_n));
    reset_sync u_rrst (.clk(rclk), .arst_n(arst_n), .rst_n(rrst_n));

    reg  [AW:0] wbin, wgray, rbin, rgray;
    wire [AW:0] wq_rgray, rq_wgray;      // pointers after crossing

    // ---------------------------------------------------------- write domain
    wire        do_wr      = wr_en && !full;
    wire [AW:0] wbin_next  = wbin + {{AW{1'b0}}, do_wr};
    wire [AW:0] wgray_next = (wbin_next >> 1) ^ wbin_next;

    sync_2ff #(.W(AW+1)) u_r2w (.clk(wclk), .rst_n(wrst_n), .d(rgray), .q(wq_rgray));

    // Gray to binary, needed only for the fill level
    reg [AW:0] wq_rbin;
    integer k;
    always @(*) begin
        wq_rbin[AW] = wq_rgray[AW];
        for (k = AW - 1; k >= 0; k = k - 1) wq_rbin[k] = wq_rbin[k+1] ^ wq_rgray[k];
    end
    wire [AW:0] level_next = wbin_next - wq_rbin;

    localparam integer AF_LEVEL = DEPTH - AFULL;

    always @(posedge wclk) if (do_wr) mem[wbin[AW-1:0]] <= wdata;

    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) begin
            wbin <= 0; wgray <= 0;
            full <= 1'b1; almost_full <= 1'b1;       // refuse writes during reset
        end else begin
            wbin  <= wbin_next;
            wgray <= wgray_next;
            // Full: write pointer is exactly one lap ahead. In Gray code that
            // means the top two bits differ and all the others match.
            full  <= (wgray_next == {~wq_rgray[AW:AW-1], wq_rgray[AW-2:0]});
            almost_full <= (level_next >= AF_LEVEL[AW:0]);
        end

    // ----------------------------------------------------------- read domain
    wire        do_rd      = rd_en && !empty;
    wire [AW:0] rbin_next  = rbin + {{AW{1'b0}}, do_rd};
    wire [AW:0] rgray_next = (rbin_next >> 1) ^ rbin_next;

    sync_2ff #(.W(AW+1)) u_w2r (.clk(rclk), .rst_n(rrst_n), .d(wgray), .q(rq_wgray));

    assign rdata = mem[rbin[AW-1:0]];

    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) begin
            rbin <= 0; rgray <= 0; empty <= 1'b1;
        end else begin
            rbin  <= rbin_next;
            rgray <= rgray_next;
            empty <= (rgray_next == rq_wgray);
        end
endmodule
