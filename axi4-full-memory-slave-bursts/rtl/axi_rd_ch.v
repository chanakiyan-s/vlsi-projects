// Read half: AR queue -> one memory read per clock -> small output queue -> R channel.
`timescale 1ns/1ps
module axi_rd_ch #(
    parameter DATA_W  = 64,
    parameter ADDR_W  = 32,
    parameter ID_W    = 4,
    parameter MEM_AW  = 14,
    parameter SIZE_M  = 3,
    parameter Q_AW    = 2,           // 2^Q_AW waiting bursts
    parameter OUT_REG = 0,
    parameter EXCL    = 1
)(
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire [ID_W-1:0]          arid,
    input  wire [ADDR_W-1:0]        araddr,
    input  wire [7:0]               arlen,
    input  wire [2:0]               arsize,
    input  wire [1:0]               arburst,
    input  wire                     arlock,
    input  wire                     arvalid,
    output wire                     arready,
    output wire [ID_W-1:0]          rid,
    output wire [DATA_W-1:0]        rdata,
    output wire [1:0]               rresp,
    output wire                     rlast,
    output wire                     rvalid,
    input  wire                     rready,
    // memory
    output wire                     ram_re,
    output wire [MEM_AW-SIZE_M-1:0] ram_addr,
    input  wire [DATA_W-1:0]        ram_q,
    // exclusive monitor
    output wire                     arm,
    output wire [ID_W-1:0]          arm_id,
    output wire [MEM_AW-1:0]        arm_addr,
    output wire [6:0]               arm_mask,
    output wire [2:0]               arm_size
);
    localparam LAT  = 1 + (OUT_REG != 0);     // clocks from ram_re to ram_q
    localparam R_AW = 2;                      // output queue: 4 beats

    // ---- waiting bursts ----
    wire              q_empty, q_full, load;
    wire [Q_AW:0]     q_count;
    wire [ID_W-1:0]   h_id;
    wire [ADDR_W-1:0] h_addr;
    wire [7:0]        h_len;
    wire [2:0]        h_size;
    wire [1:0]        h_burst;
    wire              h_lock, h_bad, h_ex_ok;
    wire [6:0]        h_mask;
    assign arready = !q_full;
    sync_fifo #(.W(ID_W+ADDR_W+14), .AW(Q_AW)) u_q (.clk(clk), .rst_n(rst_n),
        .wr(arvalid && arready), .din({arid, araddr, arlen, arsize, arburst, arlock}),
        .rd(load), .dout({h_id, h_addr, h_len, h_size, h_burst, h_lock}), .empty(q_empty), .full(q_full), .count(q_count));

    axi_burst_check #(.ADDR_W(ADDR_W), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M)) u_chk (
        .addr(h_addr), .len(h_len), .size(h_size), .burst(h_burst), .bad(h_bad), .ex_ok(h_ex_ok), .ex_mask(h_mask));

    // ---- the burst in work ----
    reg               busy, bad, ex;
    reg  [ID_W-1:0]   id;
    reg  [MEM_AW-1:0] addr;
    reg  [7:0]        left;                   // beats after this one
    reg  [3:0]        len;
    reg  [2:0]        size;
    reg  [1:0]        burst;
    reg  [R_AW:0]     credit;                 // free places in the output queue
    wire [11:0]       next;
    wire              issue = busy && (credit != 0);
    wire              last  = (left == 8'd0);

    axi_burst_next u_next (.addr(addr[11:0]), .len(len), .size(size), .burst(burst), .next(next));

    // The next burst follows without a gap
    assign load = !q_empty && (!busy || (issue && last));

    always @(posedge clk)
        if (!rst_n)              busy <= 1'b0;
        else if (load)           busy <= 1'b1;
        else if (issue && last)  busy <= 1'b0;

    always @(posedge clk)
        if (load) begin
            id    <= h_id;
            addr  <= h_addr[MEM_AW-1:0];
            left  <= h_len;
            len   <= h_len[3:0];
            size  <= h_size;
            burst <= h_burst;
            bad   <= h_bad;
            ex    <= arm;
        end else if (issue) begin
            addr[11:0] <= next;
            left       <= left - 8'd1;
        end

    // Reserve before the first memory read. A write from now on breaks the reservation.
    assign arm      = load && h_lock && h_ex_ok && (EXCL != 0);
    assign arm_id   = h_id;
    assign arm_addr = h_addr[MEM_AW-1:0];
    assign arm_mask = h_mask;
    assign arm_size = h_size;

    assign ram_re   = issue && !bad;
    assign ram_addr = addr[MEM_AW-1:SIZE_M];

    // ---- memory latency: the rest of the beat travels next to the data ----
    localparam MW = ID_W + 3;
    reg  [LAT-1:0]    pv;
    reg  [LAT*MW-1:0] pm;
    wire [ID_W-1:0]   m_id;
    wire              m_bad, m_ex, m_last;
    wire              push = pv[LAT-1];
    wire              pop  = rvalid && rready;
    generate if (LAT == 1) begin : g_lat1
        always @(posedge clk) pv <= rst_n && issue;
        always @(posedge clk) pm <= {id, bad, ex, last};
    end else begin : g_lat2
        always @(posedge clk) pv <= rst_n ? {pv[LAT-2:0], issue} : {LAT{1'b0}};
        always @(posedge clk) pm <= {pm[(LAT-1)*MW-1:0], id, bad, ex, last};
    end endgenerate
    assign {m_id, m_bad, m_ex, m_last} = pm[(LAT-1)*MW +: MW];

    // A memory read can't be stopped once it is started. So a read starts only if a
    // place in the output queue is reserved for it.
    always @(posedge clk)
        if (!rst_n) credit <= {1'b1, {R_AW{1'b0}}};
        else        credit <= credit - {{R_AW{1'b0}}, issue} + {{R_AW{1'b0}}, pop};

    wire          r_empty, r_full;
    wire [R_AW:0] filled;
    sync_fifo #(.W(ID_W+DATA_W+3), .AW(R_AW)) u_r (.clk(clk), .rst_n(rst_n),
        .wr(push), .din({m_id, m_bad ? {DATA_W{1'b0}} : ram_q, m_bad ? 2'b10 : {1'b0, m_ex}, m_last}),
        .rd(pop), .dout({rid, rdata, rresp, rlast}), .empty(r_empty), .full(r_full), .count(filled));
    assign rvalid = !r_empty;

`ifdef FORMAL
    // Every place is free, on its way, or filled
    integer k;
    reg [R_AW:0] on_way;
    always @* begin
        on_way = 0;
        for (k = 0; k < LAT; k = k + 1) on_way = on_way + {{R_AW{1'b0}}, pv[k]};
    end
    reg past = 0;
    always @(posedge clk) past <= 1;
    always @* if (!past) assume (!rst_n);
    always @(posedge clk) if (past && rst_n) begin
        a_places: assert (credit + on_way + filled == (1 << R_AW));
        a_range:  assert (credit <= (1 << R_AW) && filled <= (1 << R_AW));
        a_queue:  assert (q_count <= (1 << Q_AW));
        a_room:   assert (!(push && r_full));
        if ($past(rst_n) && $past(rvalid && !rready))
            a_hold: assert (rvalid && {rid, rdata, rresp, rlast} == $past({rid, rdata, rresp, rlast}));
        c_full: cover (r_full && busy && !q_empty);
    end
`endif
endmodule
