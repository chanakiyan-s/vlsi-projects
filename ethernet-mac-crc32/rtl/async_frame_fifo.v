`timescale 1ns/1ps
// Store-and-forward FIFO between two clocks. A frame becomes visible to the
// reader only after its last byte is accepted, so a frame can still be thrown
// away at the very end by moving the write pointer back.
//
//   DROP_WHEN_FULL = 0 : a full FIFO makes the source wait (transmit side)
//   DROP_WHEN_FULL = 1 : a full FIFO loses the whole frame (receive side,
//                        because nobody can tell a cable to wait)
//   MAX_LEN            : longer frames are dropped. Must be <= 2**AW, otherwise a
//                        frame bigger than the FIFO would block it for ever.
module async_frame_fifo #(
    parameter AW = 12,
    parameter MAX_LEN = 1518,
    parameter DROP_WHEN_FULL = 0
)(
    input  wire        wclk,
    input  wire        wrst_n,
    input  wire [7:0]  s_tdata,
    input  wire        s_tvalid,
    input  wire        s_tlast,
    input  wire        s_tdrop,      // with s_tlast: discard this frame
    output wire        s_tready,
    output reg         w_overflow,   // pulse: a good frame was lost (full or too long)
    output wire [AW:0] w_level,      // bytes stored, seen from the write side

    input  wire        rclk,
    input  wire        rrst_n,
    output wire [7:0]  m_tdata,
    output reg         m_tvalid,
    output wire        m_tlast,
    input  wire        m_tready
);
    localparam [AW:0] MAXL = MAX_LEN[AW:0];

    reg [8:0] mem [0:(1<<AW)-1];

    // ---------------- write side ----------------
    reg  [AW:0] wptr, wcommit;
    reg         dropping, commit_v;
    wire [AW:0] rgray_w;
    reg  [AW:0] rbin_w;
    integer i;
    always @* begin                              // Gray to binary
        rbin_w[AW] = rgray_w[AW];
        for (i = AW-1; i >= 0; i = i - 1) rbin_w[i] = rbin_w[i+1] ^ rgray_w[i];
    end

    assign w_level = wptr - rbin_w;
    wire full     = w_level[AW];                 // level can never exceed 2**AW
    wire too_long = (wptr - wcommit) == MAXL;
    wire cannot   = too_long | ((DROP_WHEN_FULL != 0) & full);
    assign s_tready = (DROP_WHEN_FULL != 0) | !full | dropping | too_long;
    wire beat = s_tvalid & s_tready;
    wire lose = dropping | cannot;

    always @(posedge wclk)
        if (beat & !lose) mem[wptr[AW-1:0]] <= {s_tlast, s_tdata};

    always @(posedge wclk or negedge wrst_n)
        if (!wrst_n) begin
            wptr <= 0; wcommit <= 0; dropping <= 1'b0; commit_v <= 1'b0; w_overflow <= 1'b0;
        end else begin
            commit_v   <= 1'b0;
            w_overflow <= 1'b0;
            if (beat) begin
                if (lose) begin
                    wptr       <= wcommit;       // roll back
                    dropping   <= !s_tlast;
                    w_overflow <= s_tlast & !s_tdrop;
                end else if (s_tlast & s_tdrop) begin
                    wptr <= wcommit;             // roll back
                end else begin
                    wptr <= wptr + 1'b1;
                    if (s_tlast) begin
                        wcommit  <= wptr + 1'b1; // make the frame visible
                        commit_v <= 1'b1;
                    end
                end
            end
        end

    // The commit pointer jumps by a whole frame, so Gray code would NOT protect
    // it (many bits change at once). It crosses with a handshake instead.
    wire [AW:0] rcommit;
    wire        unused_v;
    cdc_latest #(.W(AW+1)) u_commit (
        .src_clk(wclk), .src_rst_n(wrst_n), .src_valid(commit_v), .src_data(wcommit),
        .dst_clk(rclk), .dst_rst_n(rrst_n), .dst_valid(unused_v), .dst_data(rcommit));

    // ---------------- read side ----------------
    // The read pointer moves one step at a time, so Gray code is fine here.
    reg  [AW:0] rptr, rgray;
    reg  [8:0]  rdata;
    wire        empty = (rptr == rcommit);
    wire        pop   = !empty & (!m_tvalid | m_tready);
    wire [AW:0] rnext = rptr + 1'b1;

    always @(posedge rclk)
        if (pop) rdata <= mem[rptr[AW-1:0]];     // registered read: maps to block RAM

    always @(posedge rclk or negedge rrst_n)
        if (!rrst_n) begin
            rptr <= 0; rgray <= 0; m_tvalid <= 1'b0;
        end else begin
            if (pop) begin
                rptr  <= rnext;
                rgray <= rnext ^ (rnext >> 1);
            end
            if (!m_tvalid | m_tready) m_tvalid <= !empty;
        end
    assign {m_tlast, m_tdata} = rdata;

    sync_2ff #(.W(AW+1)) u_rptr (.clk(wclk), .rst_n(wrst_n), .d(rgray), .q(rgray_w));
endmodule
