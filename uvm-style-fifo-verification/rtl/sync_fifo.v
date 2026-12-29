// Synchronous FIFO: the design under test of this project.
//
// Rules the testbench checks:
//  - A write is accepted when wr_en = 1, full = 0 and flush = 0.
//  - A read  is accepted when rd_en = 1, empty = 0 and flush = 0.
//  - A write to a full FIFO is dropped, even if a read happens in the same clock,
//    and overflow pulses for one clock. underflow works the same way for reads.
//  - flush empties the FIFO. Reads and writes in the same clock are ignored
//    and do not raise overflow or underflow.
//  - FWFT = 0: rdata and rvalid come one clock after an accepted read.
//    FWFT = 1: the oldest word is already on rdata while rvalid (= !empty) is 1.
//  - DEPTH can be any number from 2 up, not only a power of two.
module sync_fifo #(
    parameter DW       = 8,
    parameter DEPTH    = 16,
    parameter AF_LEVEL = DEPTH - 2,   // almost_full  when count >= AF_LEVEL
    parameter AE_LEVEL = 2,           // almost_empty when count <= AE_LEVEL
    parameter FWFT     = 0,           // 1 = first-word fall-through
    parameter CW       = $clog2(DEPTH + 1)
) (
    input  wire          clk,
    input  wire          rst_n,       // asynchronous, active low
    input  wire          flush,
    input  wire          wr_en,
    input  wire [DW-1:0] wdata,
    input  wire          rd_en,
    output wire [DW-1:0] rdata,
    output wire          rvalid,
    output wire          full,
    output wire          empty,
    output wire          almost_full,
    output wire          almost_empty,
    output reg           overflow,
    output reg           underflow,
    output reg  [CW-1:0] count
);
    localparam AW = $clog2(DEPTH);
    localparam [AW-1:0] LAST    = AW'(DEPTH - 1);
    localparam [CW-1:0] DEPTH_C = CW'(DEPTH);
    localparam [CW-1:0] AF_C    = CW'(AF_LEVEL);
    localparam [CW-1:0] AE_C    = CW'(AE_LEVEL);

    reg [DW-1:0] mem [0:DEPTH-1];
    reg [AW-1:0] wptr, rptr;

    assign full         = (count == DEPTH_C);
    assign empty        = (count == {CW{1'b0}});
    assign almost_full  = (count >= AF_C);
    assign almost_empty = (count <= AE_C);

    wire do_wr = wr_en && !full  && !flush;
    wire do_rd = rd_en && !empty && !flush;

    always @(posedge clk)
        if (do_wr) mem[wptr] <= wdata;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            wptr      <= {AW{1'b0}};
            rptr      <= {AW{1'b0}};
            count     <= {CW{1'b0}};
            overflow  <= 1'b0;
            underflow <= 1'b0;
        end else begin
            overflow  <= wr_en && full  && !flush;
            underflow <= rd_en && empty && !flush;
            if (flush) begin
                wptr  <= {AW{1'b0}};
                rptr  <= {AW{1'b0}};
                count <= {CW{1'b0}};
            end else begin
                if (do_wr) wptr <= (wptr == LAST) ? {AW{1'b0}} : wptr + 1'b1;
                if (do_rd) rptr <= (rptr == LAST) ? {AW{1'b0}} : rptr + 1'b1;
                case ({do_wr, do_rd})
                    2'b10:   count <= count + 1'b1;
                    2'b01:   count <= count - 1'b1;
                    default: count <= count;
                endcase
            end
        end

    generate
        if (FWFT != 0) begin : g_fwft
            assign rdata  = mem[rptr];
            assign rvalid = !empty;
        end else begin : g_std
            reg [DW-1:0] rdata_q;
            reg          rvalid_q;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) begin
                    rdata_q  <= {DW{1'b0}};
                    rvalid_q <= 1'b0;
                end else begin
                    rvalid_q <= do_rd;
                    if (do_rd) rdata_q <= mem[rptr];
                end
            assign rdata  = rdata_q;
            assign rvalid = rvalid_q;
        end
    endgenerate
endmodule
