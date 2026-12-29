// Stream to memory: AXI4-Stream slave in, AXI4 write master out.
//
//   stream -> realigner -> buffer -------------> W
//                 |-> finished bursts -> AW
//                                        B -> completion
//
// The length of a packet is unknown until TLAST, so a burst is requested only
// after all its data has arrived. The write data then never makes the bus wait.
// A transfer ends at TLAST or when its memory buffer is full. In the second
// case the packet goes on in the buffer of the next command.
module dma_s2mm #(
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
    input  wire [LEN_W-1:0]    cmd_len,     // buffer size, multiple of the word size
    // completion, one clock per command
    output wire                cpl_valid,
    output wire [LEN_W-1:0]    cpl_len,     // bytes received
    output wire                cpl_eop,     // ended by TLAST
    output wire                cpl_err,     // memory reported an error
    output wire                cpl_kerr,    // TKEEP had a hole
    output wire                cpl_user,    // TUSER at TLAST
    // AXI4 write
    output reg                 m_awvalid,
    input  wire                m_awready,
    output reg  [ADDR_W-1:0]   m_awaddr,
    output reg  [7:0]          m_awlen,
    output wire                m_wvalid,
    input  wire                m_wready,
    output wire [DATA_W-1:0]   m_wdata,
    output wire [DATA_W/8-1:0] m_wstrb,
    output wire                m_wlast,
    input  wire                m_bvalid,
    output wire                m_bready,
    input  wire [1:0]          m_bresp,
    // AXI4-Stream
    input  wire                s_tvalid,
    output wire                s_tready,
    input  wire [DATA_W-1:0]   s_tdata,
    input  wire [DATA_W/8-1:0] s_tkeep,
    input  wire                s_tlast,
    input  wire                s_tuser
);
    localparam B    = DATA_W / 8;
    localparam BW   = $clog2(B);
    localparam BLW  = LEN_W - BW;           // width of a beat count
    localparam OW   = $clog2(MAX_OUT + 1);
    localparam OQ   = (MAX_OUT > 2) ? $clog2(MAX_OUT) : 1;

    // --------------------------------------------------------------- realigner
    reg              act, flush;
    reg [BW-1:0]     off;
    reg [BLW-1:0]    beats;                 // free words in the memory buffer
    reg [LEN_W-1:0]  bytes;                 // received so far
    reg              kerr;
    reg [DATA_W-1:0] hold;
    reg [B-1:0]      hold_strb;
    reg [ADDR_W-1:0] waddr;                 // address of the next word
    reg [ADDR_W-1:0] baddr;                 // address of the open burst
    reg [7:0]        bcnt;                  // words already in the open burst
    reg              f_eop, f_kerr, f_user;

    wire f_full, bq_full, bq_empty;
    wire room = !f_full && !bq_full;
    assign s_tready = act && !flush && room;
    wire beat = s_tvalid && s_tready;

    wire [2*DATA_W-1:0] d2 = {{DATA_W{1'b0}}, s_tdata} << {off, 3'b000};
    wire [2*B-1:0]      k2 = {{B{1'b0}}, s_tkeep} << off;

    wire ends  = s_tlast || (beats == 1);   // last beat of this transfer
    wire spill = (k2[2*B-1:B] != 0);        // some bytes need one more word
    wire push  = beat || (flush && room);
    wire fin   = flush ? room : (beat && ends && !spill);   // last word

    wire [DATA_W-1:0] p_data;
    wire [B-1:0]      p_strb = hold_strb | (flush ? {B{1'b0}} : k2[B-1:0]);
    genvar g;
    generate
        for (g = 0; g < B; g = g + 1) begin : g_mux
            assign p_data[8*g +: 8] = hold_strb[g] ? hold[8*g +: 8] : d2[8*g +: 8];
        end
    endgenerate

    // TKEEP must be 1 for all bytes, only the last beat may end early
    wire bad_keep = ((s_tkeep & (s_tkeep + 1'b1)) != 0) || (!s_tlast && !(&s_tkeep));
    integer i;
    reg [BW:0] nkeep;
    always @* begin
        nkeep = 0;
        for (i = 0; i < B; i = i + 1) nkeep = nkeep + {{BW{1'b0}}, s_tkeep[i]};
    end
    wire [LEN_W-1:0] bytes_n = bytes + {{(LEN_W-BW-1){1'b0}}, nkeep};

    // A burst ends with the transfer or at a multiple of MAX_BURST words
    wire [ADDR_W-1:0] wordno = waddr >> BW;
    wire at_end = ((wordno[8:0] & (MAX_BURST[8:0] - 9'd1)) == (MAX_BURST[8:0] - 9'd1));
    wire close  = push && (fin || at_end);

    assign cmd_ready = run && (!act || fin);
    wire   take      = cmd_valid && cmd_ready;

    always @(posedge clk)
        if (!rst_n) begin
            act       <= 1'b0;
            flush     <= 1'b0;
            hold_strb <= 0;
            bcnt      <= 0;
        end else begin
            if (beat) begin
                hold_strb <= k2[2*B-1:B];
                if (ends && spill) flush <= 1'b1;
            end
            if (push) bcnt <= close ? 8'd0 : bcnt + 8'd1;
            if (fin) begin
                act       <= 1'b0;
                flush     <= 1'b0;
                hold_strb <= 0;
            end
            if (take) act <= 1'b1;
        end

    always @(posedge clk) begin
        if (beat) begin
            hold   <= d2[2*DATA_W-1:DATA_W];
            beats  <= beats - 1'b1;
            bytes  <= bytes_n;
            kerr   <= kerr || bad_keep;
            f_eop  <= s_tlast;
            f_kerr <= kerr || bad_keep;
            f_user <= s_tlast && s_tuser;
        end
        if (push) begin
            waddr <= waddr + B[ADDR_W-1:0];
            if (bcnt == 0) baddr <= waddr;
        end
        if (take) begin
            waddr <= {cmd_addr[ADDR_W-1:BW], {BW{1'b0}}};
            off   <= cmd_addr[BW-1:0];
            beats <= cmd_len[LEN_W-1:BW];
            bytes <= 0;
            kerr  <= 1'b0;
        end
    end

    // ----------------------------------------------- write buffer and W channel
    reg  [OW-1:0] n_rel;                    // bursts whose data may be sent
    wire w_hs = m_wvalid && m_wready;
    assign m_wvalid = (n_rel != 0);
    sync_fifo #(.W(DATA_W+B+1), .AW(FIFO_AW)) u_buf (
        .clk(clk), .rst_n(rst_n), .wr(push), .wdata({close, p_strb, p_data}),
        .rd(w_hs), .rdata({m_wlast, m_wstrb, m_wdata}), .empty(), .full(f_full), .level());

    // --------------------------------------------- finished bursts, AW channel
    wire              q_fin;
    wire [ADDR_W-1:0] q_addr;
    wire [7:0]        q_len;
    reg  [OW-1:0]     n_out;
    wire issue = !bq_empty && run && (!m_awvalid || m_awready) && (n_out != MAX_OUT[OW-1:0]);
    sync_fifo #(.W(ADDR_W+9), .AW(2)) u_bq (
        .clk(clk), .rst_n(rst_n), .wr(close),
        .wdata({fin, bcnt, (bcnt == 0) ? waddr : baddr}),
        .rd(issue), .rdata({q_fin, q_len, q_addr}), .empty(bq_empty), .full(bq_full), .level());

    wire b_hs = m_bvalid && m_bready;
    assign quiet = !m_awvalid && (n_out == 0);

    always @(posedge clk)
        if (!rst_n) begin
            m_awvalid <= 1'b0;
            n_rel     <= 0;
            n_out     <= 0;
        end else begin
            if (issue)          m_awvalid <= 1'b1;
            else if (m_awready) m_awvalid <= 1'b0;
            n_rel <= n_rel + {{(OW-1){1'b0}}, issue} - {{(OW-1){1'b0}}, w_hs && m_wlast};
            n_out <= n_out + {{(OW-1){1'b0}}, issue} - {{(OW-1){1'b0}}, b_hs};
        end

    always @(posedge clk)
        if (issue) begin
            m_awaddr <= q_addr;
            m_awlen  <= q_len;
        end

    // --------------------------------------------- write responses, completion
    // Data counts as written only when the memory has answered on B.
    assign m_bready = 1'b1;
    wire b_fin;
    reg  berr;
    sync_fifo #(.W(1), .AW(OQ)) u_oq (
        .clk(clk), .rst_n(rst_n), .wr(issue), .wdata(q_fin),
        .rd(b_hs), .rdata(b_fin), .empty(), .full(), .level());

    wire [LEN_W-1:0] i_len = flush ? bytes  : bytes_n;
    wire             i_eop = flush ? f_eop  : s_tlast;
    wire             i_ker = flush ? f_kerr : (kerr || bad_keep);
    wire             i_usr = flush ? f_user : (s_tlast && s_tuser);
    sync_fifo #(.W(LEN_W+3), .AW(Q_AW)) u_info (
        .clk(clk), .rst_n(rst_n), .wr(fin), .wdata({i_usr, i_ker, i_eop, i_len}),
        .rd(cpl_valid), .rdata({cpl_user, cpl_kerr, cpl_eop, cpl_len}), .empty(), .full(), .level());

    assign cpl_valid = b_hs && b_fin;
    assign cpl_err   = berr || m_bresp[1];
    always @(posedge clk)
        if (!rst_n)    berr <= 1'b0;
        else if (b_hs) berr <= !b_fin && (berr || m_bresp[1]);
endmodule
