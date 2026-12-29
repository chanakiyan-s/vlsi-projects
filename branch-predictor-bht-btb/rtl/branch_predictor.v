`timescale 1ns/1ps
`include "bp_types.vh"
// =============================================================================
//  Branch prediction unit for a pipelined CPU
//    fetch side  : if_pc in, predicted next PC out, same clock (combinational)
//    resolve side: the real outcome comes back from EX a few clocks later. The
//                  unit compares, asks for a redirect, repairs its speculative
//                  state and trains its tables.
//  Everything the unit must remember about one prediction is packed in `meta`.
//  The CPU carries it down the pipeline and hands it back untouched.
// =============================================================================
module branch_predictor #(
    parameter PCW        = 32,
    parameter PRED       = 2,           // 0 bimodal, 1 gshare, 2 tournament
    parameter BHT_AW     = 8,           // 2**BHT_AW counters per table
    parameter GHR_W      = 8,           // global history bits, 1 .. BHT_AW
    parameter BTB_SET_AW = 4,           // 2**BTB_SET_AW sets
    parameter BTB_WAYS   = 2,
    parameter BTB_TAG_W  = PCW - 2 - BTB_SET_AW,
    parameter RAS_AW     = 3,           // 2**RAS_AW return addresses
    parameter META_W     = 2 + GHR_W + RAS_AW + (RAS_AW + 1) + (PCW - 2)   // do not set
) (
    input  wire              clk,
    input  wire              rst_n,
    input  wire              en,        // 0: always predict PC + 4, learn nothing

    // fetch
    input  wire              if_valid,  // this fetch is accepted at the coming clock edge
    input  wire [PCW-1:0]    if_pc,
    output wire              pred_taken,
    output wire [PCW-1:0]    pred_target,
    output wire [PCW-1:0]    pred_next_pc,
    output wire [META_W-1:0] pred_meta,

    // resolve: every instruction that is really executed, branch or not, in order
    input  wire              ex_valid,
    input  wire [PCW-1:0]    ex_pc,
    input  wire [2:0]        ex_type,
    input  wire              ex_taken,
    input  wire [PCW-1:0]    ex_target,
    input  wire              ex_pred_taken,
    input  wire [PCW-1:0]    ex_pred_target,
    input  wire [META_W-1:0] ex_meta,
    output wire              mispredict,    // flush everything younger ...
    output wire [PCW-1:0]    redirect_pc    // ... and fetch from here
);
    localparam AW = PCW - 2;                // instructions are 4 bytes: word addresses inside

    wire [AW-1:0] f_pc   = if_pc[PCW-1:2];
    wire [AW-1:0] f_link = f_pc + 1'b1;
    wire [AW-1:0] x_pc   = ex_pc[PCW-1:2];
    wire [AW-1:0] x_link = x_pc + 1'b1;
    wire unused = &{1'b0, if_pc[1:0]};

    // ---------------- unpack what the instruction carried ----------------
    wire              m_bim, m_gsh;
    wire [GHR_W-1:0]  m_ghr;
    wire [RAS_AW-1:0] m_ptr;
    wire [RAS_AW:0]   m_cnt;
    wire [AW-1:0]     m_top;
    assign {m_bim, m_gsh, m_ghr, m_ptr, m_cnt, m_top} = ex_meta;

    // ---------------- resolve ----------------
    assign mispredict  = ex_valid && ((ex_taken != ex_pred_taken) ||
                                      (ex_taken && ex_target != ex_pred_target));
    assign redirect_pc = ex_taken ? ex_target : {x_link, ex_pc[1:0]};
    wire   train  = ex_valid && en;
    wire   repair = mispredict && en;
    wire   x_cond = (ex_type == `BP_COND);

    // ---------------- fetch ----------------
    wire          hit, dir_taken, p_bim, p_gsh;
    wire [2:0]    kind;
    wire [AW-1:0] btb_target, ras_top;
    wire [RAS_AW-1:0] ras_ptr;
    wire [RAS_AW:0]   ras_cnt;
    reg  [GHR_W-1:0]  ghr;

    wire is_cond = hit && kind == `BP_COND;
    wire use_ras = (kind == `BP_RET || kind == `BP_RETCALL) && ras_cnt != 0;

    assign pred_taken   = en && hit && (!is_cond || dir_taken);
    assign pred_target  = {use_ras ? ras_top : btb_target, 2'b00};
    assign pred_next_pc = pred_taken ? pred_target : {f_link, 2'b00};
    assign pred_meta    = {p_bim, p_gsh, ghr, ras_ptr, ras_cnt, ras_top};

    // ---------------- global history ----------------
    // Shifted with the PREDICTED direction at fetch, so the next branch sees it at
    // once. A misprediction rebuilds it from the snapshot and the real direction.
    wire [GHR_W:0] ghr_spec = {ghr,   dir_taken};
    wire [GHR_W:0] ghr_fix  = {m_ghr, ex_taken};
    always @(posedge clk or negedge rst_n)
        if (!rst_n)                        ghr <= {GHR_W{1'b0}};
        else if (repair)                   ghr <= x_cond ? ghr_fix[GHR_W-1:0] : m_ghr;
        else if (if_valid && en && is_cond) ghr <= ghr_spec[GHR_W-1:0];
    wire unused_ghr = &{1'b0, ghr_spec[GHR_W], ghr_fix[GHR_W]};

    // ---------------- tables ----------------
    bp_direction #(.PRED(PRED), .BHT_AW(BHT_AW), .GHR_W(GHR_W)) u_dir (
        .clk(clk), .rst_n(rst_n),
        .p_pc(f_pc[BHT_AW-1:0]), .p_ghr(ghr),
        .p_taken(dir_taken), .p_bim(p_bim), .p_gsh(p_gsh),
        .u_valid(train && x_cond), .u_pc(x_pc[BHT_AW-1:0]), .u_ghr(m_ghr),
        .u_taken(ex_taken), .u_bim(m_bim), .u_gsh(m_gsh));

    bp_btb #(.AW(AW), .SET_AW(BTB_SET_AW), .WAYS(BTB_WAYS), .TAG_W(BTB_TAG_W)) u_btb (
        .clk(clk), .rst_n(rst_n),
        .p_pc(f_pc), .p_hit(hit), .p_type(kind), .p_target(btb_target),
        .u_valid(train), .u_mispredict(mispredict), .u_pc(x_pc), .u_type(ex_type),
        .u_taken(ex_taken), .u_target(ex_target[PCW-1:2]));

    bp_ras #(.AW(AW), .PTR_W(RAS_AW)) u_ras (
        .clk(clk), .rst_n(rst_n), .ptr_o(ras_ptr), .cnt_o(ras_cnt), .top_o(ras_top),
        .f_valid(if_valid && en && hit), .f_type(kind), .f_link(f_link),
        .r_valid(repair), .r_ptr(m_ptr), .r_cnt(m_cnt), .r_top(m_top),
        .r_type(ex_type), .r_link(x_link));
endmodule
