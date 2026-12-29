// INT8 convolution layer engine: 3x3 kernel, many channels, padding, stride 1
// or 2, depthwise mode, per-channel requantisation, ReLU and 2x2 max pooling.
//
// Image order on both streams: for each row, for each pixel, for each channel.
// Weight word for input ci and output co: lane co % PO, address (co / PO) * cin + ci.
//   Bits [8*(3*r+k) +: 8] = weight of kernel row r, column k.
//   Depthwise: lane 0, address ci.
module conv_engine #(
    parameter PO      = 4,              // output channels computed in parallel (power of 2)
    parameter MAXCIN  = 32,
    parameter MAXCOUT = 32,
    parameter LBD     = 1024,           // line memory: w * cin must fit
    parameter WDEPTH  = 256,            // weight words per lane
    parameter PLD     = 512,            // pool memory: (out_w / 2) * cout must fit
    parameter DIMW    = 12,
    parameter CW      = $clog2(MAXCIN + 1),
    parameter OW      = $clog2(MAXCOUT + 1),
    parameter WA      = $clog2(WDEPTH),
    parameter LNW     = (PO > 1) ? $clog2(PO) : 1,
    parameter OA      = (MAXCOUT > 1) ? $clog2(MAXCOUT) : 1
) (
    input  wire              clk,
    input  wire              rst_n,

    input  wire              start,     // taken when busy = 0
    output reg               busy,
    output reg               done,      // one-clock pulse
    output wire [1:0]        err,       // [0] settings rejected, [1] s_last misplaced

    input  wire [DIMW-1:0]   cfg_w,
    input  wire [DIMW-1:0]   cfg_h,
    input  wire [CW-1:0]     cfg_cin,
    input  wire [OW-1:0]     cfg_cout,
    input  wire              cfg_pad,
    input  wire              cfg_stride2,
    input  wire              cfg_dw,
    input  wire              cfg_pool,
    input  wire signed [7:0] cfg_zp_in,
    input  wire signed [7:0] cfg_zp_out,
    input  wire signed [7:0] cfg_act_min,
    input  wire signed [7:0] cfg_act_max,

    input  wire              wt_we,     // ignored while busy
    input  wire [LNW-1:0]    wt_lane,
    input  wire [WA-1:0]     wt_addr,
    input  wire [71:0]       wt_data,
    input  wire              q_we,      // ignored while busy
    input  wire [OA-1:0]     q_addr,
    input  wire [53:0]       q_data,

    input  wire              s_valid,
    output wire              s_ready,
    input  wire signed [7:0] s_data,
    input  wire              s_last,

    output wire              m_valid,
    input  wire              m_ready,
    output wire signed [7:0] m_data,
    output wire              m_last
);
    localparam BA  = (MAXCIN > 1) ? $clog2(MAXCIN) : 1;
    localparam NW  = $clog2(PO + 1);
    localparam AW  = 20 + BA;                       // nine products (20 bits) times MAXCIN
    localparam FD  = (PO > 8) ? 4 * PO : 32;
    localparam PRW = DIMW + ((OW > CW) ? OW : CW);  // width of the size products

    // ------------------------------------------------------------- settings
    reg [DIMW-1:0]   w, h;
    reg [CW-1:0]     cin;
    reg [OW-1:0]     cout;
    reg              pad, stride2, dw, pool;
    reg signed [7:0] zp_in, zp_out, act_min, act_max;

    wire take = start && !busy;
    always @(posedge clk) if (take) begin
        w <= cfg_w; h <= cfg_h; cin <= cfg_cin; cout <= cfg_cout;
        pad <= cfg_pad; stride2 <= cfg_stride2; dw <= cfg_dw; pool <= cfg_pool;
        zp_in <= cfg_zp_in; zp_out <= cfg_zp_out;
        act_min <= cfg_act_min; act_max <= cfg_act_max;
    end

    // Output size: (n + 2*pad - 3) / stride + 1
    function [DIMW-1:0] out_size(input [DIMW-1:0] n, input p, input s2);
        out_size = ((p ? n - DIMW'(1) : n - DIMW'(3)) >> s2) + DIMW'(1);
    endfunction
    reg [DIMW-1:0] ow, oh;

    // Five check clocks share one small multiplier
    reg  [2:0]     chk;                 // 1..5 while checking
    reg            bad, cfg_err, go;
    reg  [PRW-1:0] prod;
    wire [OW-1:0]  groups = OW'((32'(cout) + PO - 1) / PO);
    reg  [DIMW-1:0]    ma;
    reg  [PRW-DIMW-1:0] mb;
    always @(posedge clk) case (chk)
        3'd1:    begin ma <= w;             mb <= (PRW-DIMW)'(cin);  end    // prod in clock 3
        3'd2:    begin ma <= DIMW'(groups); mb <= (PRW-DIMW)'(cin);  end    // prod in clock 4
        default: begin ma <= ow >> 1;       mb <= (PRW-DIMW)'(cout); end    // prod in clock 5
    endcase
    always @(posedge clk) begin
        prod <= ma * mb;
        ow   <= out_size(w, pad, stride2);
        oh   <= out_size(h, pad, stride2);
    end

    wire drained, last_err, ld_busy;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            busy <= 1'b0; done <= 1'b0; chk <= 3'd0; bad <= 1'b0; cfg_err <= 1'b0; go <= 1'b0;
        end else begin
            done <= 1'b0;
            go   <= 1'b0;
            if (take) begin
                busy <= 1'b1; chk <= 3'd1; cfg_err <= 1'b0;
            end
            case (chk)
                3'd1: begin
                    chk <= 3'd2;
                    // If MAXCIN is 1, 3, 7... its test is always false. That is fine.
                    // verilator lint_off CMPCONST
                    bad <= w == 0 || h == 0 || cin == 0 || cout == 0
                        || 32'(cin) > MAXCIN || 32'(cout) > MAXCOUT
                        || (!pad && (w < 3 || h < 3))
                        || (dw && 32'(cin) != 32'(cout));
                    // verilator lint_on CMPCONST
                end
                3'd2: chk <= 3'd3;
                3'd3: begin chk <= 3'd4; if (32'(prod) > LBD) bad <= 1'b1; end
                3'd4: begin
                    chk <= 3'd5;
                    if ((dw ? 32'(cin) : 32'(prod)) > WDEPTH) bad <= 1'b1;
                end
                3'd5: begin
                    chk <= 3'd0;
                    if (bad || (pool && (ow < 2 || oh < 2 || 32'(prod) > PLD))) begin
                        cfg_err <= 1'b1; busy <= 1'b0; done <= 1'b1;
                    end else go <= 1'b1;
                end
                default: ;
            endcase
            // Finished: every output taken and every input read (a stride can leave
            // input rows that no window needs).
            if (busy && chk == 0 && !go && drained && !ld_busy) begin
                busy <= 1'b0; done <= 1'b1;
            end
        end
    end
    assign err = {last_err && !cfg_err, cfg_err};

    // ----------------------------------------------- loader and column banks
    wire          col_we, win_valid, win_take, win_skip;
    wire [1:0]    col_bank, win_bank;
    wire [BA-1:0] col_addr;
    wire [23:0]   col_data;
    wire [3:0]    win_mask;

    conv_loader #(.DIMW(DIMW), .MAXCIN(MAXCIN), .LBD(LBD)) u_load (
        .clk(clk), .rst_n(rst_n), .go(go), .w(w), .h(h), .cin(cin), .pad(pad), .stride2(stride2),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data), .s_last(s_last), .last_err(last_err), .busy(ld_busy),
        .col_we(col_we), .col_bank(col_bank), .col_addr(col_addr), .col_data(col_data),
        .win_valid(win_valid), .win_take(win_take), .win_skip(win_skip),
        .win_bank(win_bank), .win_mask(win_mask));

    // ------------------------------------------------------------- sequencer
    wire          i_v, i_first, i_last, fifo_pop;
    wire [NW-1:0] i_lanes;
    wire [BA-1:0] i_ci;
    wire [WA-1:0] i_wa;
    wire [1:0]    i_bank;
    wire [3:0]    i_mask;

    conv_seq #(.PO(PO), .MAXCIN(MAXCIN), .MAXCOUT(MAXCOUT), .WDEPTH(WDEPTH), .FD(FD)) u_seq (
        .clk(clk), .rst_n(rst_n), .cin(cin), .cout(cout), .dw(dw),
        .win_valid(win_valid), .win_take(win_take), .win_skip(win_skip),
        .win_bank(win_bank), .win_mask(win_mask), .fifo_pop(fifo_pop),
        .iss_valid(i_v), .iss_first(i_first), .iss_last(i_last), .iss_lanes(i_lanes),
        .iss_ci(i_ci), .iss_wa(i_wa), .iss_bank(i_bank), .iss_mask(i_mask));

    // Stage 1: memories
    wire [23:0] bank_q [0:3];
    genvar g;
    generate for (g = 0; g < 4; g = g + 1) begin : bank
        ram_1r1w #(.W(24), .D(MAXCIN)) u_col (
            .clk(clk), .we(col_we && col_bank == g), .waddr(col_addr), .wdata(col_data),
            .re(i_v), .raddr(i_ci), .rdata(bank_q[g]));
    end endgenerate

    // Control pipeline: valid, first, last, lanes for stages 1 to 6
    reg [5:0]    pv, pl;
    reg [4:0]    pf;
    reg [NW-1:0] pn [1:6];
    reg [1:0]    bank1;
    reg [3:0]    mask1;
    integer      i;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) pv <= 6'd0;
        else        pv <= {pv[4:0], i_v};
    always @(posedge clk) begin
        pf <= {pf[3:0], i_first};
        pl <= {pl[4:0], i_last};
        pn[1] <= i_lanes;
        for (i = 2; i <= 6; i = i + 1) pn[i] <= pn[i-1];
        bank1 <= i_bank;
        mask1 <= i_mask;
    end

    // Stage 2: put the columns in order, remove the zero point, blank the padding
    wire [71:0] raw;                        // [8*(3*row+col)]
    reg  [80:0] px;
    generate for (g = 0; g < 3; g = g + 1) begin : col
        wire [23:0] cq = bank_q[bank1 + 2'(g) + 2'd2];      // left = right-2 = right+2 mod 4
        assign raw[8*g      +: 8] = cq[23:16];
        assign raw[8*(3+g)  +: 8] = cq[15:8];
        assign raw[8*(6+g)  +: 8] = cq[7:0];
    end endgenerate
    // mask1 = {left, right, top, bottom}
    wire [8:0] blank = {{3{mask1[0]}}, 3'b000, {3{mask1[1]}}}
                     | {3{mask1[2], 1'b0, mask1[3]}};
    always @(posedge clk)
        for (i = 0; i < 9; i = i + 1)
            px[9*i +: 9] <= blank[i] ? 9'd0 : {raw[8*i+7], raw[8*i +: 8]} - {zp_in[7], zp_in};

    // ----------------------------------------------------------- MAC lanes
    wire [PO*AW-1:0] acc;
    generate for (g = 0; g < PO; g = g + 1) begin : lane
        wire [71:0] wq;
        reg  [71:0] wq2;
        ram_1r1w #(.W(72), .D(WDEPTH)) u_wt (
            .clk(clk), .we(wt_we && !busy && 32'(wt_lane) == g), .waddr(wt_addr), .wdata(wt_data),
            .re(i_v), .raddr(i_wa), .rdata(wq));
        always @(posedge clk) wq2 <= wq;
        mac_lane #(.AW(AW)) u_mac (
            .clk(clk), .px(px), .wt(wq2),
            .acc_en(pv[4]), .acc_first(pf[4]), .acc(acc[AW*g +: AW]));
    end endgenerate

    // -------------------------------- one result per clock to the requantiser
    reg [PO*AW-1:0] ser;
    reg [NW-1:0]    ser_n;
    reg [OA-1:0]    ser_ch, ch_last;
    always @(posedge clk) ch_last <= OA'(cout - 1'b1);
    wire            land = pv[5] && pl[5];
    wire            ser_v = (ser_n != 0);
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            ser_n <= 0; ser_ch <= 0;
        end else begin
            if (land)       ser_n <= pn[6];
            else if (ser_v) ser_n <= ser_n - 1'b1;
            if (go)         ser_ch <= 0;
            else if (ser_v) ser_ch <= (ser_ch == ch_last) ? {OA{1'b0}} : ser_ch + 1'b1;
        end
    always @(posedge clk)
        if (land)       ser <= acc;
        else if (ser_v) ser <= ser >> AW;

    wire       rq_v;
    wire [7:0] rq_d;
    requant #(.AW(AW), .MAXCOUT(MAXCOUT)) u_rq (
        .clk(clk), .rst_n(rst_n), .q_we(q_we && !busy), .q_addr(q_addr), .q_data(q_data),
        .zp_out(zp_out), .act_min(act_min), .act_max(act_max),
        .in_valid(ser_v), .in_acc(ser[AW-1:0]), .in_ch(ser_ch),
        .out_valid(rq_v), .out_data(rq_d));

    // -------------------------------------------------------- FIFO and pooling
    wire       f_v, f_r;
    wire [7:0] f_d;
    out_fifo #(.D(FD)) u_fifo (
        .clk(clk), .rst_n(rst_n), .wr(rq_v), .din(rq_d),
        .valid(f_v), .ready(f_r), .dout(f_d));
    assign fifo_pop = f_v && f_r;

    maxpool2x2 #(.DIMW(DIMW), .MAXCOUT(MAXCOUT), .PLD(PLD)) u_pool (
        .clk(clk), .rst_n(rst_n), .go(go), .pool(pool), .w(ow), .h(oh), .cout(cout),
        .in_valid(f_v), .in_ready(f_r), .in_data(f_d),
        .m_valid(m_valid), .m_ready(m_ready), .m_data(m_data), .m_last(m_last), .drained(drained));
endmodule
