`timescale 1ns/1ps
// =============================================================================
// SDR SDRAM controller with bank look-ahead
// -----------------------------------------------------------------------------
//  Host side  one request = one whole burst of BL words
//    req_valid/req_ready handshake. req_addr counts bursts, not bytes.
//    rsp_valid is high for one clock per read, in request order. No back-pressure.
//  Chip side  all outputs come straight from flip-flops
//
//  Each clock the scheduler sends at most one command, the first that is legal:
//    1. READ or WRITE for the oldest request            (data stays in order)
//    2. ACTIVATE  for any request whose bank is closed  (look-ahead)
//    3. PRECHARGE for any request whose bank has the wrong row open
//  2 and 3 skip a request if an older one still needs the same bank.
// =============================================================================
module sdram_ctrl #(
    parameter CLK_PS    = 10000,            // clock period in picoseconds
    // geometry of the chip
    parameter DW        = 16,               // data pins, a multiple of 8
    parameter BA_W      = 2,
    parameter ROW_W     = 13,               // 11 or more, A10 has a special job
    parameter COL_W     = 9,                // 10 or less
    // behaviour
    parameter BL        = 4,                // burst length 1, 2, 4 or 8
    parameter CL        = 2,                // CAS latency 2 or 3
    parameter DEPTH     = 4,                // requests seen at once, 1 = no look-ahead
    parameter OPEN_PAGE = 1,                // 0: close the row after every burst
    parameter ADDR_MAP  = 0,                // 0: row,bank,column  1: bank,row,column
    parameter REF_MAX   = 4,                // refreshes that may be postponed, 1 to 8
    // datasheet times in picoseconds, here the Micron -75 speed grade
    parameter INIT_PS   = 100_000_000,
    parameter RCD_PS    = 20000,
    parameter RP_PS     = 20000,
    parameter RAS_PS    = 44000,
    parameter RC_PS     = 66000,
    parameter RFC_PS    = 66000,
    parameter RRD_PS    = 15000,
    parameter WR_PS     = 15000,
    parameter REFI_PS   = 7_812_500,        // 64 ms / 8192 rows
    parameter INIT_REF  = 8
)(
    input  wire                 clk,
    input  wire                 rst_n,
    // host
    input  wire                 req_valid,
    output wire                 req_ready,
    input  wire                 req_we,
    input  wire [BA_W+ROW_W+COL_W-$clog2(BL)-1:0] req_addr,
    input  wire [DW*BL-1:0]     req_wdata,  // first word of the burst in the low bits
    input  wire [DW/8*BL-1:0]   req_wstrb,  // 1 = write this byte
    output wire                 rsp_valid,
    output wire [DW*BL-1:0]     rsp_rdata,
    output wire                 init_done,
    // SDRAM pins
    output reg                  sd_cke,
    output reg                  sd_cs_n,
    output reg                  sd_ras_n,
    output reg                  sd_cas_n,
    output reg                  sd_we_n,
    output reg  [BA_W-1:0]      sd_ba,
    output reg  [ROW_W-1:0]     sd_a,
    output wire [DW/8-1:0]      sd_dqm,
    output wire [DW-1:0]        sd_dq_o,
    output wire                 sd_dq_oe,
    input  wire [DW-1:0]        sd_dq_i
);
    // ------------------------------------------------------------- times in clocks
    function integer up(input integer ps);  // round up: waiting longer is always legal
        up = (ps + CLK_PS - 1) / CLK_PS;
    endfunction
    localparam T_INIT = up(INIT_PS), T_RCD = up(RCD_PS), T_RP = up(RP_PS), T_RAS = up(RAS_PS);
    localparam T_RC   = up(RC_PS),   T_RFC = up(RFC_PS), T_RRD = up(RRD_PS), T_MRD = 2;
    localparam T_WR   = (up(WR_PS) < 2) ? 2 : up(WR_PS);   // auto precharge asks for 1 clock + a few ns
    localparam T_REFI = REFI_PS / CLK_PS;   // round down: refreshing earlier is always legal

    localparam NB  = 1 << BA_W;
    localparam LB  = $clog2(BL);
    localparam AW  = BA_W + ROW_W + COL_W - LB;
    localparam FW  = BA_W + ROW_W + COL_W;
    localparam EW  = 1 + FW + DW*BL + DW/8*BL;
    localparam [31:0] W_RD_RD = BL - 1, W_WR_WR = BL - 1, W_RRD = T_RRD - 1;
    localparam [31:0] W_RD_WR = CL + BL;    // one empty clock while the bus changes direction

    // ------------------------------------------------------------- request queue
    /* verilator lint_off UNUSEDSIGNAL */   // some of the padding is cut off again
    wire [AW+2:0]    padded = {req_addr, 3'b000};
    /* verilator lint_on UNUSEDSIGNAL */
    wire [FW-1:0]    full   = padded[AW+2 : 3-LB];         // word address
    wire [COL_W-1:0] in_col = full[COL_W-1:0];
    wire [BA_W-1:0]  in_ba  = (ADDR_MAP == 0) ? full[COL_W +: BA_W]         : full[COL_W+ROW_W +: BA_W];
    wire [ROW_W-1:0] in_row = (ADDR_MAP == 0) ? full[COL_W+BA_W +: ROW_W]   : full[COL_W +: ROW_W];
    wire [EW*DEPTH-1:0] q;
    wire [DEPTH-1:0]    q_valid;
    wire                do_rd, do_wr;
    sdram_queue #(.W(EW), .DEPTH(DEPTH)) u_queue (.clk(clk), .rst_n(rst_n),
        .push(req_valid), .din({req_we, in_ba, in_row, in_col, req_wdata, req_wstrb}),
        .pop(do_rd || do_wr), .ready(req_ready), .valid(q_valid), .entries(q));

    wire [BA_W-1:0]  e_ba  [0:DEPTH-1];
    wire [ROW_W-1:0] e_row [0:DEPTH-1];
    genvar i, j;
    generate for (i = 0; i < DEPTH; i = i + 1) begin : g_entry
        assign e_ba[i]  = q[i*EW + DW*BL + DW/8*BL + COL_W + ROW_W +: BA_W];
        assign e_row[i] = q[i*EW + DW*BL + DW/8*BL + COL_W +: ROW_W];
    end endgenerate
    wire             h_we   = q[EW-1];                     // h_ = head, the oldest request
    wire [COL_W-1:0] h_col  = q[DW*BL + DW/8*BL +: COL_W];
    wire [BA_W-1:0]  h_ba   = e_ba[0];

    // ------------------------------------------------------------- power-up and refresh
    wire i_pre, i_ref, i_mode;
    sdram_init #(.T_INIT(T_INIT), .T_RP(T_RP), .T_RFC(T_RFC), .T_MRD(T_MRD), .INIT_REF(INIT_REF)) u_init (
        .clk(clk), .rst_n(rst_n), .pre_all(i_pre), .refresh(i_ref), .load_mode(i_mode), .done(init_done));

    wire [3:0] debt;
    wire       urgent, do_ref, do_pall;
    reg        ref_mode;                    // no new work until the debt is paid
    sdram_refresh #(.T_REFI(T_REFI), .REF_MAX(REF_MAX)) u_refresh (
        .clk(clk), .rst_n(rst_n), .run(init_done), .done_one(do_ref), .debt(debt), .urgent(urgent));
    always @(posedge clk or negedge rst_n)
        if (!rst_n)      ref_mode <= 1'b0;
        else if (do_ref) ref_mode <= (debt > 4'd1);
        else if (urgent || (debt != 0 && !q_valid[0])) ref_mode <= 1'b1;

    // ------------------------------------------------------------- banks
    wire [NB-1:0] b_open, b_act_ok, b_rd_ok, b_wr_ok, b_pre_ok;
    wire [ROW_W-1:0] b_row [0:NB-1];
    wire            do_act, do_pre;
    wire [BA_W-1:0] act_ba, pre_ba;
    wire [ROW_W-1:0] act_row;
    generate for (i = 0; i < NB; i = i + 1) begin : g_bank
        localparam [BA_W-1:0] ME = i;
        sdram_bank #(.ROW_W(ROW_W), .BL(BL), .AUTO_PRE(OPEN_PAGE == 0), .T_RCD(T_RCD), .T_RP(T_RP),
                     .T_RAS(T_RAS), .T_RC(T_RC), .T_RFC(T_RFC), .T_WR(T_WR)) u_bank (
            .clk(clk), .rst_n(rst_n),
            .act(do_act && act_ba == ME), .rd(do_rd && h_ba == ME), .wr(do_wr && h_ba == ME),
            .pre(do_pall || (do_pre && pre_ba == ME)), .refresh(do_ref), .row_in(act_row),
            .open(b_open[i]), .row(b_row[i]),
            .act_ok(b_act_ok[i]), .rd_ok(b_rd_ok[i]), .wr_ok(b_wr_ok[i]), .pre_ok(b_pre_ok[i]));
    end endgenerate

    // ------------------------------------------------------------- rules shared by all banks
    reg [3:0] c_rd, c_wr, c_rrd;            // clocks until READ, WRITE, ACTIVATE of another bank
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            c_rd <= 0;  c_wr <= 0;  c_rrd <= 0;
        end else begin
            c_rd  <= do_rd ? W_RD_RD[3:0] : do_wr ? W_WR_WR[3:0] : c_rd - {3'b0, c_rd != 0};
            c_wr  <= do_rd ? W_RD_WR[3:0] : do_wr ? W_WR_WR[3:0] : c_wr - {3'b0, c_wr != 0};
            c_rrd <= do_act ? W_RRD[3:0] : c_rrd - {3'b0, c_rrd != 0};
        end

    // ------------------------------------------------------------- scheduler
    wire run = init_done && !ref_mode && !urgent;

    wire h_hit = q_valid[0] && b_open[h_ba] && (b_row[h_ba] == e_row[0]);
    assign do_rd = run && h_hit && !h_we && b_rd_ok[h_ba] && (c_rd == 0);
    assign do_wr = run && h_hit &&  h_we && b_wr_ok[h_ba] && (c_wr == 0);

    wire [DEPTH-1:0] can_act, can_pre;
    generate for (i = 0; i < DEPTH; i = i + 1) begin : g_look
        wire [DEPTH-1:0] clash;             // an older request uses the same bank
        for (j = 0; j < DEPTH; j = j + 1) begin : g_older
            assign clash[j] = (j < i) && (e_ba[j] == e_ba[i]);
        end
        wire mine = q_valid[i] && (clash == 0);
        assign can_act[i] = mine && !b_open[e_ba[i]] && b_act_ok[e_ba[i]] && (c_rrd == 0);
        assign can_pre[i] = mine &&  b_open[e_ba[i]] && b_pre_ok[e_ba[i]] && (b_row[e_ba[i]] != e_row[i]);
    end endgenerate

    integer k;
    reg [BA_W-1:0]  s_act_ba, s_pre_ba;
    reg [ROW_W-1:0] s_act_row;
    always @(*) begin                       // the oldest one wins: it is assigned last
        s_act_ba = e_ba[0];  s_act_row = e_row[0];  s_pre_ba = e_ba[0];
        for (k = DEPTH-1; k >= 0; k = k - 1) begin
            if (can_act[k]) begin s_act_ba = e_ba[k];  s_act_row = e_row[k]; end
            if (can_pre[k]) s_pre_ba = e_ba[k];
        end
    end
    assign act_ba = s_act_ba;
    assign act_row = s_act_row;
    assign pre_ba = s_pre_ba;
    assign do_act = run && !do_rd && !do_wr && (can_act != 0);
    assign do_pre = run && !do_rd && !do_wr && (can_act == 0) && (can_pre != 0);

    // Refresh needs every bank closed
    assign do_pall = ref_mode && (b_open != 0) && (&b_pre_ok);
    assign do_ref  = ref_mode && (b_open == 0) && (&b_act_ok);

    // ------------------------------------------------------------- command pins
    localparam [31:0] BL_CODE = LB, CL_CODE = CL;
    localparam [ROW_W-1:0] MODE_REG = {{(ROW_W-7){1'b0}}, CL_CODE[2:0], 1'b0, BL_CODE[2:0]};   // sequential bursts
    localparam [ROW_W-1:0] A10      = {{(ROW_W-11){1'b0}}, 1'b1, 10'b0};
    localparam [2:0] NOP = 3'b111, ACT = 3'b011, RD = 3'b101, WR = 3'b100, PRE = 3'b010, REF = 3'b001, LMR = 3'b000;
    wire [ROW_W-1:0] col_a = {{(ROW_W-COL_W){1'b0}}, h_col} | ((OPEN_PAGE == 0) ? A10 : {ROW_W{1'b0}});

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            sd_cke <= 1'b1;  sd_cs_n <= 1'b1;  {sd_ras_n, sd_cas_n, sd_we_n} <= NOP;
        end else begin
            sd_cke <= 1'b1;
            sd_cs_n <= 1'b0;
            {sd_ras_n, sd_cas_n, sd_we_n} <=
                do_rd ? RD : do_wr ? WR : do_act ? ACT : (do_pre || do_pall || i_pre) ? PRE :
                (do_ref || i_ref) ? REF : i_mode ? LMR : NOP;
        end
    always @(posedge clk) begin
        sd_ba <= i_mode ? {BA_W{1'b0}} : do_act ? act_ba : do_pre ? pre_ba : h_ba;
        sd_a  <= i_mode ? MODE_REG : do_act ? act_row : (do_rd || do_wr) ? col_a :
                 (do_pall || i_pre) ? A10 : {ROW_W{1'b0}};
    end

    sdram_data #(.DW(DW), .BL(BL), .CL(CL)) u_data (.clk(clk), .rst_n(rst_n), .quiet(!init_done),
        .wr_go(do_wr), .rd_go(do_rd), .wdata(q[DW/8*BL +: DW*BL]), .wstrb(q[0 +: DW/8*BL]),
        .rsp_valid(rsp_valid), .rsp_rdata(rsp_rdata),
        .dq_o(sd_dq_o), .dq_oe(sd_dq_oe), .dqm(sd_dqm), .dq_i(sd_dq_i));
endmodule
