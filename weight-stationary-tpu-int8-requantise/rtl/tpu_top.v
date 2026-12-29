// Weight-stationary TPU for fully connected INT8 layers.
// All activations live in one "unified buffer": the output of a layer is the input of the next,
// so a whole network runs from the command queue without moving data.
module tpu_top #(
    parameter N    = 8,         // array size: 4, 8, 16, ...  (power of two, at least 4)
    parameter FAST = 1,         // weight loading: 0 = shift chain, 1 = tagged (see pe.v)
    parameter UAW  = 8,         // unified buffer: 2^UAW words of N bytes
    parameter WAW  = 9,         // weight memory:  2^WAW words of N bytes
    parameter QAW  = 5,         // scaling memory: 2^QAW words for N output channels
    parameter MAW  = 6,         // accumulators:   2^MAW rows, the largest batch
    parameter BW   = 6          // bits of a block count
) (
    input  wire              clk, rst_n,
    // unified buffer, host side. The engine has priority: a transfer happens when ready is high
    input  wire              ub_we,
    output wire              ub_wready,
    input  wire [UAW-1:0]    ub_waddr,
    input  wire [8*N-1:0]    ub_wdata,
    input  wire              ub_re,
    output wire              ub_rready,
    input  wire [UAW-1:0]    ub_raddr,
    output reg               ub_rvalid,
    output wire [8*N-1:0]    ub_rdata,
    // weights: word = one row of a tile, byte c = column c
    input  wire              wt_we,
    input  wire [WAW-1:0]    wt_waddr,
    input  wire [8*N-1:0]    wt_wdata,
    // bias and scale of one output channel: {shift, mult, bias}
    input  wire              q_we,
    input  wire [QAW-1:0]    q_waddr,
    input  wire [$clog2(N)-1:0] q_wcol,
    input  wire [53:0]       q_wdata,
    // layer commands
    input  wire              cmd_valid,
    output wire              cmd_ready,
    input  wire [UAW-1:0]    cmd_in, cmd_out,
    input  wire [WAW-1:0]    cmd_wt,
    input  wire [QAW-1:0]    cmd_q,
    input  wire [MAW:0]      cmd_m,         // rows (batch size), 1 to 2^MAW
    input  wire [BW-1:0]     cmd_kb, cmd_pb,// input and output blocks of N channels
    input  wire [7:0]        cmd_zp, cmd_lo, cmd_hi,
    output wire              busy,          // a layer runs or waits
    output reg               done,          // one clock per finished or refused command
    output reg               err            // together with done: command refused, nothing written
);
    localparam RW = $clog2(N);
    localparam SW = 16 + RW;                // N products of up to 2^14: exactly enough
    localparam CW = 2*UAW + WAW + QAW + MAW+1 + 2*BW + 24;

    // ---------------- command queue and layer control ----------------
    wire          q_valid, q_take;
    wire [CW-1:0] q_cmd;
    cmd_fifo #(.W(CW), .AW(2)) u_cmd (.clk(clk), .rst_n(rst_n), .in_valid(cmd_valid), .in_ready(cmd_ready),
        .in_data({cmd_in, cmd_out, cmd_wt, cmd_q, cmd_m, cmd_kb, cmd_pb, cmd_zp, cmd_lo, cmd_hi}),
        .out_valid(q_valid), .out_ready(q_take), .out_data(q_cmd));

    reg [UAW-1:0]  r_in, r_out;
    reg [WAW-1:0]  r_wt;
    reg [QAW-1:0]  r_q;
    reg [MAW:0]    r_m;
    reg [BW-1:0]   r_kb, r_pb;
    reg [7:0]      r_zp, r_lo, r_hi;
    reg [2*BW-1:0] tiles;
    reg [MAW+BW:0] in_words, out_words;

    localparam IDLE = 2'd0, SIZE = 2'd1, CHECK = 2'd2, RUN = 2'd3;
    reg [1:0] state;
    assign q_take = (state == IDLE) && q_valid;
    assign busy   = (state != IDLE) || q_valid;

    // 32-bit arithmetic: no overflow for any legal parameter set
    wire bad = (r_m == 0) || (r_kb == 0) || (r_pb == 0) || (32'(r_m) > (1 << MAW))
            || (32'(r_in)  + 32'(in_words)  > (1 << UAW))
            || (32'(r_out) + 32'(out_words) > (1 << UAW))
            || (32'(r_wt)  + 32'(tiles) * N > (1 << WAW))
            || (32'(r_q)   + 32'(r_pb)      > (1 << QAW));
    wire start = (state == CHECK) && !bad;

    wire             res_we;
    reg  [UAW-1:0]   res_addr;
    reg  [MAW+BW:0]  res_left;
    wire             res_end = res_we && (res_left == 1);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= IDLE;
            done  <= 1'b0;
            err   <= 1'b0;
        end else begin
            done <= 1'b0;
            err  <= 1'b0;
            case (state)
                IDLE:    if (q_valid) state <= SIZE;
                SIZE:    state <= CHECK;
                CHECK:   begin
                             state <= bad ? IDLE : RUN;
                             done  <= bad;
                             err   <= bad;
                         end
                default: if (res_end) begin
                             state <= IDLE;
                             done  <= 1'b1;
                         end
            endcase
        end

    always @(posedge clk) begin
        if (q_take) {r_in, r_out, r_wt, r_q, r_m, r_kb, r_pb, r_zp, r_lo, r_hi} <= q_cmd;
        tiles     <= r_kb * r_pb;
        in_words  <= r_m * r_kb;
        out_words <= r_m * r_pb;
        if (start) begin
            res_addr <= r_out;
            res_left <= out_words;
        end else if (res_we) begin
            res_addr <= res_addr + 1'b1;
            res_left <= res_left - 1'b1;
        end
    end

    // ---------------- scheduler ----------------
    wire           ld_act, iss_act, iss_swap, iss_first, iss_last;
    wire [WAW-1:0] ld_addr;
    wire [RW-1:0]  ld_row;
    wire [UAW-1:0] iss_addr;
    wire [MAW-1:0] iss_m;
    wire [QAW-1:0] iss_q;
    sched #(.N(N), .FAST(FAST), .RW(RW), .UAW(UAW), .WAW(WAW), .QAW(QAW), .MAW(MAW), .BW(BW)) u_sched (
        .clk(clk), .rst_n(rst_n), .start(start),
        .in_base(r_in), .wt_base(r_wt), .q_base(r_q), .m_m1(MAW'(r_m - 1'b1)), .kb_m1(r_kb - 1'b1), .tiles(tiles),
        .ld_act(ld_act), .ld_addr(ld_addr), .ld_row(ld_row),
        .iss_act(iss_act), .iss_addr(iss_addr), .iss_swap(iss_swap), .iss_first(iss_first),
        .iss_last(iss_last), .iss_m(iss_m), .iss_q(iss_q));

    // ---------------- memories ----------------
    wire [8*N-1:0] res_data, wt_rdata;
    assign ub_wready = !res_we;
    assign ub_rready = !iss_act;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) ub_rvalid <= 1'b0;
        else        ub_rvalid <= ub_re && ub_rready;

    ram_1r1w #(.W(8*N), .AW(UAW)) u_ub (.clk(clk),
        .we(res_we || ub_we), .waddr(res_we ? res_addr : ub_waddr), .wdata(res_we ? res_data : ub_wdata),
        .re(iss_act || ub_re), .raddr(iss_act ? iss_addr : ub_raddr), .rdata(ub_rdata));
    ram_1r1w #(.W(8*N), .AW(WAW)) u_wt (.clk(clk), .we(wt_we), .waddr(wt_waddr), .wdata(wt_wdata),
        .re(ld_act), .raddr(ld_addr), .rdata(wt_rdata));

    // ---------------- array ----------------
    wire          swap_d, wv_d;
    wire [RW-1:0] wr_d;
    wire [SW*N-1:0] s_col;
    delay #(.W(2), .D(1), .RST(1)) u_d1 (.clk(clk), .rst_n(rst_n), .d({iss_swap, ld_act}), .q({swap_d, wv_d}));
    delay #(.W(RW), .D(1))         u_d2 (.clk(clk), .rst_n(rst_n), .d(ld_row), .q(wr_d));
    ws_array #(.N(N), .FAST(FAST), .RW(RW), .SW(SW)) u_arr (.clk(clk), .rst_n(rst_n),
        .swap(swap_d), .a_row(ub_rdata), .wv(wv_d), .wr(wr_d), .w_row(wt_rdata), .s_col(s_col));

    // ---------------- lanes ----------------
    localparam KW = 2 + MAW + QAW;
    wire          cv [0:N];
    wire [KW-1:0] cc [0:N];
    wire          ov [0:N-1];
    delay #(.W(1),  .D(N+1), .RST(1)) u_cv (.clk(clk), .rst_n(rst_n), .d(iss_act), .q(cv[0]));
    delay #(.W(KW), .D(N+1))          u_cc (.clk(clk), .rst_n(rst_n),
                                            .d({iss_first, iss_last, iss_m, iss_q}), .q(cc[0]));
    genvar c;
    generate
        for (c = 0; c < N; c = c + 1) begin : g_lane
            wire [7:0] od;
            lane #(.SW(SW), .MAW(MAW), .QAW(QAW)) u_lane (.clk(clk), .rst_n(rst_n),
                .c_v(cv[c]), .c_first(cc[c][KW-1]), .c_last(cc[c][KW-2]), .c_m(cc[c][QAW +: MAW]), .c_q(cc[c][QAW-1:0]),
                .n_v(cv[c+1]), .n_first(cc[c+1][KW-1]), .n_last(cc[c+1][KW-2]), .n_m(cc[c+1][QAW +: MAW]), .n_q(cc[c+1][QAW-1:0]),
                .psum(s_col[SW*c +: SW]),
                .q_we(q_we && q_wcol == c[RW-1:0]), .q_waddr(q_waddr), .q_wdata(q_wdata),
                .zp(r_zp), .lo(r_lo), .hi(r_hi), .o_v(ov[c]), .o_d(od));
            // line the bytes up again: 8 bits per stage here, 19 before the scaling
            delay #(.W(8), .D(N-1-c)) u_dk (.clk(clk), .rst_n(rst_n), .d(od), .q(res_data[8*c +: 8]));
        end
    endgenerate
    assign res_we = ov[N-1];
endmodule
