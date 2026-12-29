// Memory to stream: AXI4 read master in, AXI4-Stream master out.
//
//   command -> address generator -> AR
//                    |  (space in the buffer is reserved BEFORE the request)
//   R -> buffer -> realigner -> stream
//
// Bursts always end at a multiple of MAX_BURST words. 4096 is a multiple of
// that size, so no burst can ever cross a 4 KB boundary.
module dma_mm2s #(
    parameter ADDR_W    = 32,
    parameter DATA_W    = 64,
    parameter LEN_W     = 24,
    parameter MAX_BURST = 16,           // power of two, 1..256
    parameter FIFO_AW   = 6,            // buffer = 2**FIFO_AW words >= MAX_BURST
    parameter MAX_OUT   = 4,            // bursts in flight
    parameter Q_AW      = 2             // at most 2**Q_AW commands in progress
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire                run,
    output wire                quiet,   // nothing open on the AXI bus
    // command
    input  wire                cmd_valid,
    output wire                cmd_ready,
    input  wire [ADDR_W-1:0]   cmd_addr,
    input  wire [LEN_W-1:0]    cmd_len,     // bytes, not 0
    input  wire                cmd_eop,     // end the packet after this transfer
    // completion, one clock per command
    output wire                cpl_valid,
    output wire [LEN_W-1:0]    cpl_len,
    output wire                cpl_eop,
    output wire                cpl_err,
    // AXI4 read
    output reg                 m_arvalid,
    input  wire                m_arready,
    output reg  [ADDR_W-1:0]   m_araddr,
    output reg  [7:0]          m_arlen,
    input  wire                m_rvalid,
    output wire                m_rready,
    input  wire [DATA_W-1:0]   m_rdata,
    input  wire [1:0]          m_rresp,
    input  wire                m_rlast,
    // AXI4-Stream
    output reg                 m_tvalid,
    input  wire                m_tready,
    output reg  [DATA_W-1:0]   m_tdata,
    output reg  [DATA_W/8-1:0] m_tkeep,
    output reg                 m_tlast,
    output reg                 m_tuser      // with tlast: packet has bad data
);
    localparam B   = DATA_W / 8;
    localparam BW  = $clog2(B);
    localparam WLW = LEN_W + 1 - BW;        // width of a word count
    localparam OW  = $clog2(MAX_OUT + 1);

    // ---------------------------------------------------------------- requests
    reg               busy;
    reg  [ADDR_W-1:0] addr;                 // word aligned
    reg  [WLW-1:0]    left;                 // words still to request
    reg  [FIFO_AW:0]  used;                 // words in the buffer or on the way
    reg  [OW-1:0]     n_out;

    // Words needed = bytes from the start of the first word, rounded up
    function [WLW-1:0] words_of(input [BW-1:0] off, input [LEN_W-1:0] len);
        reg [LEN_W:0] t;
        begin
            t = {1'b0, len} + {{(LEN_W+1-BW){1'b0}}, off} + B[LEN_W:0] - 1'b1;
            words_of = t[LEN_W:BW];
        end
    endfunction

    wire [WLW-1:0] cmd_words = words_of(cmd_addr[BW-1:0], cmd_len);

    // Distance to the next MAX_BURST boundary, then limited by what is left
    wire [ADDR_W-1:0] wordno = addr >> BW;
    wire [8:0] idx    = wordno[8:0] & (MAX_BURST[8:0] - 9'd1);
    wire [8:0] room   = MAX_BURST[8:0] - idx;
    wire       ends   = (left <= {{(WLW-9){1'b0}}, room});
    wire [8:0] burst  = ends ? left[8:0] : room;
    wire [31:0] fill  = {{(31-FIFO_AW){1'b0}}, used} + {23'd0, burst};
    wire       fits   = (fill <= (32'd1 << FIFO_AW));
    wire       issue  = busy && run && (!m_arvalid || m_arready) && fits
                        && (n_out != MAX_OUT[OW-1:0]);
    wire       r_end  = m_rvalid && m_rlast;
    wire       pop;

    assign cmd_ready = run && (!busy || (issue && ends));
    wire   take      = cmd_valid && cmd_ready;
    assign quiet     = !m_arvalid && (n_out == 0);

    always @(posedge clk)
        if (!rst_n) begin
            busy      <= 1'b0;
            m_arvalid <= 1'b0;
            used      <= 0;
            n_out     <= 0;
        end else begin
            if (m_arready) m_arvalid <= 1'b0;
            if (issue) begin
                m_arvalid <= 1'b1;
                if (ends) busy <= 1'b0;
            end
            if (take) busy <= 1'b1;
            used  <= (issue ? fill[FIFO_AW:0] : used) - {{FIFO_AW{1'b0}}, pop};
            n_out <= n_out + {{(OW-1){1'b0}}, issue} - {{(OW-1){1'b0}}, r_end};
        end

    wire [8:0] burst_m1 = burst - 9'd1;
    always @(posedge clk) begin
        if (issue) begin
            m_araddr <= addr;
            m_arlen  <= burst_m1[7:0];
            addr     <= addr + ({{(ADDR_W-9){1'b0}}, burst} << BW);
            left     <= left - {{(WLW-9){1'b0}}, burst};
        end
        if (take) begin
            addr <= {cmd_addr[ADDR_W-1:BW], {BW{1'b0}}};
            left <= cmd_words;
        end
    end

    // ------------------------------------------------------------ read buffer
    // Space was reserved, so the bus never has to wait for the stream.
    assign m_rready = 1'b1;
    wire              f_empty, f_err;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [FIFO_AW:0]  f_level;               // only the formal proof looks at it
    /* verilator lint_on UNUSEDSIGNAL */
    wire [DATA_W-1:0] f_data;
    sync_fifo #(.W(DATA_W+1), .AW(FIFO_AW)) u_buf (
        .clk(clk), .rst_n(rst_n), .wr(m_rvalid), .wdata({m_rresp[1], m_rdata}),
        .rd(pop), .rdata({f_err, f_data}), .empty(f_empty), .full(), .level(f_level));

    // -------------------------------------- transfers waiting for the realigner
    wire             i_empty, i_eop, load;
    wire [BW-1:0]    i_off;
    wire [LEN_W-1:0] i_len;
    sync_fifo #(.W(BW+LEN_W+1), .AW(Q_AW)) u_info (
        .clk(clk), .rst_n(rst_n), .wr(take), .wdata({cmd_addr[BW-1:0], cmd_len, cmd_eop}),
        .rd(load), .rdata({i_off, i_len, i_eop}), .empty(i_empty), .full(), .level());

    // --------------------------------------------------------------- realigner
    reg              act, primed, a_eop, a_err, pkt_err;
    reg [BW-1:0]     a_off;
    reg [LEN_W-1:0]  a_len, a_left;         // bytes
    reg [WLW-1:0]    a_words;               // words still to come from the buffer
    reg [DATA_W-1:0] hold;                  // previous word
    reg              o_fin, o_eop, o_err;
    reg [LEN_W-1:0]  o_len;

    wire [WLW-1:0] i_words = words_of(i_off, i_len);
    wire need  = (a_words != 0);
    wire fin   = (a_left <= B[LEN_W-1:0]);
    wire prime = act && (a_off != 0) && !primed && !f_empty;
    wire step  = act && (a_off == 0 || primed) && (!need || !f_empty)
                 && (!m_tvalid || m_tready);
    assign pop  = prime || (step && need);
    assign load = !i_empty && (!act || (step && fin));

    wire              err_now = a_err || (need && f_err);
    wire [DATA_W-1:0] lo      = (a_off == 0) ? f_data : hold;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [2*DATA_W-1:0] pair  = {f_data, lo} >> {a_off, 3'b000};
    /* verilator lint_on UNUSEDSIGNAL */
    wire [B-1:0]      keep    = fin ? ~({B{1'b1}} << a_left[BW:0]) : {B{1'b1}};

    always @(posedge clk)
        if (!rst_n) begin
            act      <= 1'b0;
            primed   <= 1'b0;
            m_tvalid <= 1'b0;
            pkt_err  <= 1'b0;
        end else begin
            if (m_tready) m_tvalid <= 1'b0;
            if (prime) primed <= 1'b1;
            if (step) begin
                m_tvalid <= 1'b1;
                if (fin) begin
                    act     <= 1'b0;
                    primed  <= 1'b0;
                    pkt_err <= !a_eop && (pkt_err || err_now);
                end
            end
            if (load) act <= 1'b1;
        end

    always @(posedge clk) begin
        if (pop) begin
            hold    <= f_data;
            a_words <= a_words - 1'b1;
            a_err   <= a_err || f_err;
        end
        if (step) begin
            m_tdata <= pair[DATA_W-1:0];
            m_tkeep <= keep;
            m_tlast <= fin && a_eop;
            m_tuser <= fin && a_eop && (pkt_err || err_now);
            a_left  <= a_left - B[LEN_W-1:0];
            o_fin   <= fin;
            o_len   <= a_len;
            o_eop   <= a_eop;
            o_err   <= err_now;
        end
        if (load) begin
            a_off   <= i_off;
            a_len   <= i_len;
            a_left  <= i_len;
            a_eop   <= i_eop;
            a_words <= i_words;
            a_err   <= 1'b0;
        end
    end

    // A command is complete when the stream has taken its last beat
    assign cpl_valid = m_tvalid && m_tready && o_fin;
    assign cpl_len   = o_len;
    assign cpl_eop   = o_eop;
    assign cpl_err   = o_err;

`ifdef FORMAL
    // Proof for any memory and any stream partner (make formal).
    // Two assumptions: the memory sends only words that were requested, and a
    // command is never empty (dma_regs refuses those).
    reg  [31:0] owed = 0;                   // words that the memory still has to send
    reg  [31:0] have = 0;                   // words in the buffer
    reg         past = 0;
    wire [31:0] asked = m_arvalid ? {24'd0, m_arlen} + 32'd1 : 32'd0;
    always @(posedge clk) begin
        past <= 1'b1;
        if (!rst_n) begin
            owed <= 0;
            have <= 0;
        end else begin
            owed <= owed + ((m_arvalid && m_arready) ? asked : 32'd0) - {31'd0, m_rvalid};
            have <= have + {31'd0, m_rvalid} - {31'd0, pop};
        end
    end
    always @* begin
        if (!past) assume (!rst_n);
        if (owed == 0) assume (!m_rvalid);
        if (cmd_valid) assume (cmd_len != 0);
    end
    always @(posedge clk) if (past && rst_n) begin
        a_count:    assert ({{(31-FIFO_AW){1'b0}}, used} == have + owed + asked);
        a_fits:     assert (used <= (1 << FIFO_AW));
        a_small:    assert (have <= (1 << FIFO_AW) && owed <= (1 << FIFO_AW));
        a_overflow: assert (!(m_rvalid && have == (1 << FIFO_AW)));
        a_empty:    assert (f_empty == (have == 0));
        a_model:    assert (have[FIFO_AW:0] == f_level);
        a_work:     assert (!busy || left != 0);
        a_align:    assert (addr[BW-1:0] == 0 || !busy);
        a_4k:       assert (!m_arvalid || (m_araddr[BW-1:0] == 0 && m_araddr[31:12]
                            == ((m_araddr + ({24'd0, m_arlen} << BW) + B - 1) >> 12)));
        c_full:     cover (have == (1 << FIFO_AW));
    end
`endif
endmodule
