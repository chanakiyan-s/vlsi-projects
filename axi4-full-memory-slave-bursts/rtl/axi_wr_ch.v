// Write half: AW queue -> W data straight into the memory -> B queue.
`timescale 1ns/1ps
module axi_wr_ch #(
    parameter DATA_W = 64,
    parameter ADDR_W = 32,
    parameter ID_W   = 4,
    parameter MEM_AW = 14,
    parameter SIZE_M = 3,
    parameter Q_AW   = 2,            // 2^Q_AW waiting bursts
    parameter EXCL   = 1
)(
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire [ID_W-1:0]          awid,
    input  wire [ADDR_W-1:0]        awaddr,
    input  wire [7:0]               awlen,
    input  wire [2:0]               awsize,
    input  wire [1:0]               awburst,
    input  wire                     awlock,
    input  wire                     awvalid,
    output wire                     awready,
    input  wire [DATA_W-1:0]        wdata,
    input  wire [DATA_W/8-1:0]      wstrb,
    input  wire                     wlast,
    input  wire                     wvalid,
    output wire                     wready,
    output wire [ID_W-1:0]          bid,
    output wire [1:0]               bresp,
    output wire                     bvalid,
    input  wire                     bready,
    // memory
    output wire [DATA_W/8-1:0]      ram_we,
    output wire [MEM_AW-SIZE_M-1:0] ram_addr,
    output wire [DATA_W-1:0]        ram_d,
    // exclusive monitor
    output wire                     mon_wr,
    output wire [MEM_AW-1:0]        mon_addr,
    output wire [ID_W-1:0]          chk_id,
    output wire [6:0]               chk_mask,
    output wire [2:0]               chk_size,
    output wire                     consume,
    input  wire                     chk_hit
);
    localparam B_AW = 2;                      // response queue: 4 entries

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
    assign awready = !q_full;
    sync_fifo #(.W(ID_W+ADDR_W+14), .AW(Q_AW)) u_q (.clk(clk), .rst_n(rst_n),
        .wr(awvalid && awready), .din({awid, awaddr, awlen, awsize, awburst, awlock}),
        .rd(load), .dout({h_id, h_addr, h_len, h_size, h_burst, h_lock}), .empty(q_empty), .full(q_full), .count(q_count));

    axi_burst_check #(.ADDR_W(ADDR_W), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M)) u_chk (
        .addr(h_addr), .len(h_len), .size(h_size), .burst(h_burst), .bad(h_bad), .ex_ok(h_ex_ok), .ex_mask(h_mask));

    // ---- the burst in work ----
    reg               busy, bad, lock, ex_ok, first, pass_r, last_err;
    reg  [ID_W-1:0]   id;
    reg  [MEM_AW-1:0] addr;
    reg  [7:0]        left;                   // beats after this one
    reg  [3:0]        len;
    reg  [2:0]        size;
    reg  [1:0]        burst;
    reg  [6:0]        mask;
    reg  [B_AW:0]     places;                 // free places in the response queue
    wire [11:0]       next;
    wire              beat = wvalid && wready;
    wire              last = (left == 8'd0);
    wire              pop  = bvalid && bready;

    axi_burst_next u_next (.addr(addr[11:0]), .len(len), .size(size), .burst(burst), .next(next));

    // A burst starts only if there is a place for its response
    assign load   = !q_empty && (places != 0) && (!busy || (beat && last));
    assign wready = busy;

    always @(posedge clk)
        if (!rst_n)             busy <= 1'b0;
        else if (load)          busy <= 1'b1;
        else if (beat && last)  busy <= 1'b0;

    always @(posedge clk)
        if (load) begin
            id       <= h_id;
            addr     <= h_addr[MEM_AW-1:0];
            left     <= h_len;
            len      <= h_len[3:0];
            size     <= h_size;
            burst    <= h_burst;
            mask     <= h_mask;
            bad      <= h_bad;
            lock     <= h_lock && (EXCL != 0);
            ex_ok    <= h_ex_ok;
            first    <= 1'b1;
            last_err <= 1'b0;
        end else if (beat) begin
            addr[11:0] <= next;
            left       <= left - 8'd1;
            first      <= 1'b0;
            last_err   <= last_err || wlast;  // WLAST too early
        end

    always @(posedge clk)
        if (!rst_n) places <= {1'b1, {B_AW{1'b0}}};
        else        places <= places - {{B_AW{1'b0}}, load} + {{B_AW{1'b0}}, pop};

    // ---- exclusive write: decided with the first beat, then valid for the whole burst ----
    wire pass = first ? (ex_ok && chk_hit) : pass_r;
    always @(posedge clk) if (beat) pass_r <= pass;
    assign consume  = beat && first && lock;
    assign chk_id   = id;
    assign chk_mask = mask;
    assign chk_size = size;

    // ---- memory ----
    wire store = beat && !bad && (!lock || pass);
    assign ram_we   = wstrb & {(DATA_W/8){store}};
    assign ram_addr = addr[MEM_AW-1:SIZE_M];
    assign ram_d    = wdata;
    assign mon_wr   = |ram_we;
    assign mon_addr = addr;

    // ---- response ----
    wire       err  = bad || last_err || !wlast;     // only used with the last beat
    wire [1:0] resp = err ? 2'b10 : {1'b0, lock && pass};
    wire       b_empty, b_full;
    wire [B_AW:0] filled;
    sync_fifo #(.W(ID_W+2), .AW(B_AW)) u_b (.clk(clk), .rst_n(rst_n),
        .wr(beat && last), .din({id, resp}), .rd(pop), .dout({bid, bresp}), .empty(b_empty), .full(b_full), .count(filled));
    assign bvalid = !b_empty;

`ifdef FORMAL
    // Every place is free, promised to the burst in work, or filled
    reg past = 0;
    always @(posedge clk) past <= 1;
    always @* if (!past) assume (!rst_n);
    always @(posedge clk) if (past && rst_n) begin
        a_places: assert (places + filled + busy == (1 << B_AW));
        a_range:  assert (places <= (1 << B_AW) && filled <= (1 << B_AW));
        a_queue:  assert (q_count <= (1 << Q_AW));
        a_room:   assert (!(beat && last && b_full));
        if ($past(rst_n) && $past(bvalid && !bready))
            a_hold: assert (bvalid && {bid, bresp} == $past({bid, bresp}));
        if ($past(rst_n) && $past(wready && !wvalid)) a_ready: assert (wready);
        c_full: cover (b_full && !q_empty);
    end
`endif
endmodule
