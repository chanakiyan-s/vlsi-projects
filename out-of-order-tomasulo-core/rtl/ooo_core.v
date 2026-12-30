// RV32IM core with Tomasulo's algorithm, a reorder buffer and speculative execution.
//   fetch -> dispatch (in order) -> issue, execute, write result (any order) -> commit (in order)
`include "ooo_defs.vh"
module ooo_core #(
    parameter ROB_AW  = 4,         // reorder buffer: 2^ROB_AW entries
    parameter ALU_RS  = 4,         // reservation stations of the integer unit
    parameter MD_RS   = 2,         // reservation stations of multiplier and divider
    parameter LSQ_AW  = 3,         // load/store queue: 2^LSQ_AW entries
    parameter LBUF    = 4,         // loads on their way to memory, at most 8
    parameter CKPTS   = 4,         // branch checkpoints, at most 8; 0: recover at commit
    parameter BHT_AW  = 6,         // branch history table: 2^BHT_AW counters
    parameter INORDER = 0,         // 1: an instruction waits in dispatch for its operands
    parameter RESET_PC    = 32'h0000_0000,
    parameter TRAP_VECTOR = 32'h0000_0010
) (
    input  wire        clk,
    input  wire        rst,
    // instruction memory: data for imem_addr in the same clock when imem_valid = 1
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_data,
    input  wire        imem_valid,
    // data memory: requests take effect in order, answers may come back in any order
    output wire        dmem_valid,
    input  wire        dmem_ready,
    output wire        dmem_we,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire [3:0]  dmem_wstrb,
    output wire [2:0]  dmem_id,
    input  wire        dmem_rvalid,
    input  wire [2:0]  dmem_rid,
    input  wire [31:0] dmem_rdata,
    // what leaves the reorder buffer
    output wire        commit_valid,
    output wire [31:0] commit_pc,
    output wire        commit_we,
    output wire [4:0]  commit_rd,
    output wire [31:0] commit_data,
    output wire        trap_valid,
    output wire [3:0]  trap_cause
);
    localparam TW = ROB_AW;

    // ------------------------------------------------------------------ common data bus
    wire          cdb_valid, cdb_exc;
    wire [TW-1:0] cdb_tag;
    wire [31:0]   cdb_data;
    wire [3:0]    cdb_cause;

    // ------------------------------------------------------------------ control
    wire          flush;           // trap, or late branch recovery: everything goes
    wire          kill;            // mispredicted branch: everything younger goes
    wire [TW-1:0] kill_tag, head_tag;
    wire          jalr_go;         // JALR executed, fetch continues
    wire          sys_go;          // MRET dispatched
    wire [31:0]   com_value, com_pc, mtvec, mepc;
    wire          com_trap, com_late, com_branch, com_taken, com_mem;
    wire [31:0]   br_next, jalr_target;

    // ------------------------------------------------------------------ fetch
    wire        ib_valid, ib_taken, ib_take;
    wire [31:0] ib_pc, ib_instr;
    fetch_unit #(.BHT_AW(BHT_AW), .RESET_PC(RESET_PC)) u_fetch (
        .clk(clk), .rst(rst),
        .imem_addr(imem_addr), .imem_data(imem_data), .imem_valid(imem_valid),
        .ib_valid(ib_valid), .ib_pc(ib_pc), .ib_instr(ib_instr), .ib_taken(ib_taken), .ib_take(ib_take),
        .redirect(flush | kill | jalr_go | sys_go),
        .redirect_pc(com_trap ? mtvec : com_late ? com_value :     // the oldest event wins
                     kill ? br_next : jalr_go ? jalr_target : mepc),
        .tr_valid(com_branch), .tr_pc(com_pc), .tr_taken(com_taken));

    // ------------------------------------------------------------------ dispatch
    wire [2:0]  d_unit;
    wire        d_wr, d_use1, d_use2, d_exc, d_mret, d_fencei;
    wire [31:0] d_imm, d_value;
    wire [3:0]  d_aluop, d_cause;
    decoder u_dec (.instr(ib_instr), .pc(ib_pc), .unit(d_unit), .wr_rd(d_wr), .use_rs1(d_use1),
        .use_rs2(d_use2), .imm(d_imm), .alu_op(d_aluop), .exc(d_exc), .cause(d_cause),
        .value(d_value), .is_mret(d_mret), .is_fencei(d_fencei));
    wire [4:0] d_rd = ib_instr[11:7], d_rs1 = ib_instr[19:15], d_rs2 = ib_instr[24:20];
    wire [2:0] d_f3 = ib_instr[14:12];

    wire          rob_full, rob_empty, alu_full, md_full, lsq_full, ck_full;
    wire [TW-1:0] new_tag;
    wire [2:0]    ck_id;

    // Where is each operand? Register file, reorder buffer, bus, or not computed yet.
    wire          b1, b2, r1_done, r2_done;
    wire [TW-1:0] t1, t2;
    wire [31:0]   rf1, rf2, r1_value, r2_value;
    wire hit1 = cdb_valid & (cdb_tag == t1);
    wire hit2 = cdb_valid & (cdb_tag == t2);
    wire rdy1 = ~d_use1 | ~b1 | r1_done | hit1;
    wire rdy2 = ~d_use2 | ~b2 | r2_done | hit2;
    wire [31:0] val1 = ~b1 ? rf1 : r1_done ? r1_value : cdb_data;
    wire [31:0] val2 = ~b2 ? rf2 : r2_done ? r2_value : cdb_data;
    wire [31:0] op1 = d_use1 ? val1 : 32'd0;
    wire [31:0] op2 = d_use2 ? val2 : 32'd0;

    wire is_alu = (d_unit == `U_ALU), is_br = (d_unit == `U_BR), is_jalr = (d_unit == `U_JALR);
    wire is_int = is_alu | is_br | is_jalr;
    wire is_md  = (d_unit == `U_MD);
    wire is_ld  = (d_unit == `U_LOAD), is_st = (d_unit == `U_STORE);
    wire is_mem = is_ld | is_st;
    wire is_sys = (d_unit == `U_SYS);
    wire wait_op = (INORDER != 0) & ~(rdy1 & rdy2);
    wire can = ~rob_full & ~wait_op
             & ~(is_int & alu_full) & ~(is_md & md_full) & ~(is_mem & lsq_full)
             & ~(is_br & ck_full & (CKPTS != 0)) & ~(is_sys & ~rob_empty);
    wire disp = ib_valid & can & ~flush & ~kill;
    assign ib_take = disp;

    // CSR access, MRET and FENCE.I run alone, so nothing older can still trap or redirect
    wire        is_csr = is_sys & ~d_mret & ~d_fencei;
    wire        csr_legal;
    wire [31:0] csr_rdata;
    wire        csr_bad = is_csr & ~csr_legal;
    // FENCE.I needs no redirect: while it waits here, nothing behind it has been fetched, and
    // all older stores have reached memory. A longer fetch queue would have to be emptied.
    assign sys_go = disp & d_mret;

    // ------------------------------------------------------------------ rename
    wire          res_valid, res_miss;
    wire [2:0]    res_id;
    wire [TW-1:0] int_tag;
    wire          com_we;
    wire [4:0]    com_rd;
    rename_table #(.TW(TW), .CKPTS(CKPTS)) u_rat (.clk(clk), .rst(rst),
        .rs1(d_rs1), .rs2(d_rs2), .busy1(b1), .tag1(t1), .busy2(b2), .tag2(t2),
        .ren_we(disp & d_wr & ~csr_bad), .ren_rd(d_rd), .ren_tag(new_tag),
        .com_we(com_we), .com_rd(com_rd), .com_tag(head_tag),
        .ck_take(disp & is_br & (CKPTS != 0)), .ck_tag(new_tag), .ck_id(ck_id), .ck_full(ck_full),
        .res_valid(res_valid & (CKPTS != 0)), .res_id(res_id), .res_miss(kill), .res_tag(int_tag),
        .head(head_tag), .flush(flush));
    regfile u_rf (.clk(clk), .rst(rst), .we(com_we), .wa(com_rd), .wd(com_value),
        .ra1(d_rs1), .ra2(d_rs2), .rd1(rf1), .rd2(rf2));

    // ------------------------------------------------------------------ integer unit
    localparam PW = 2 + 4 + 32 + 32 + 1 + 3;
    wire          int_valid, int_cls, i_br, i_jalr, i_pred, i_taken;
    wire [PW-1:0] int_pay;
    wire [31:0]   ia, ib, i_imm, i_pc, i_y, i_btgt;
    wire [3:0]    i_op;
    wire          bus_free;        // no other unit wants the bus in this clock
    reservation_station #(.N(ALU_RS), .PW(PW), .TW(TW)) u_rs_int (.clk(clk), .rst(rst),
        .in_valid(disp & is_int), .full(alu_full),
        .in_pay({is_br, is_jalr, d_aluop, d_imm, ib_pc, ib_taken, ck_id}), .in_class(is_br), .in_tag(new_tag),
        .in_rdy1(rdy1), .in_src1(t1), .in_val1(op1),
        // the second operand of an immediate instruction is known already
        .in_rdy2(rdy2), .in_src2(t2), .in_val2((is_alu & ~ib_instr[5]) ? d_imm : op2),
        .cdb_valid(cdb_valid), .cdb_tag(cdb_tag), .cdb_data(cdb_data),
        .class_ok({1'b1, bus_free}),       // a branch does not need the bus
        .out_valid(int_valid), .out_pay(int_pay), .out_class(int_cls), .out_tag(int_tag),
        .out_val1(ia), .out_val2(ib),
        .flush(flush), .kill(kill), .kill_tag(kill_tag), .head(head_tag));
    assign {i_br, i_jalr, i_op, i_imm, i_pc, i_pred, res_id} = int_pay;
    alu u_alu (.op(i_op), .a(ia), .b(ib), .pc(i_pc), .imm(i_imm), .y(i_y), .taken(i_taken),
        .br_target(i_btgt), .jalr_target(jalr_target));

    wire i_miss = (i_taken != i_pred);
    wire br_bad = i_taken & i_btgt[1];                     // misaligned target: trap at commit
    assign res_valid = int_valid & i_br;
    assign res_miss  = res_valid & i_miss & ~br_bad;
    assign kill      = res_miss & (CKPTS != 0) & ~flush;
    assign kill_tag  = int_tag;
    assign br_next   = i_taken ? i_btgt : i_pc + 32'd4;
    wire jalr_bad    = jalr_target[1];
    assign jalr_go   = int_valid & i_jalr & ~jalr_bad & ~flush;

    // ------------------------------------------------------------------ multiplier, divider
    wire          md_valid, md_isdiv, mul_ready, div_ready, mul_v, div_v, mul_take, div_take;
    wire [1:0]    md_op;
    wire [TW-1:0] md_tag, mul_t, div_t;
    wire [31:0]   ma, mb, mul_d, div_d;
    reservation_station #(.N(MD_RS), .PW(2), .TW(TW)) u_rs_md (.clk(clk), .rst(rst),
        .in_valid(disp & is_md), .full(md_full), .in_pay(d_f3[1:0]), .in_class(d_f3[2]), .in_tag(new_tag),
        .in_rdy1(rdy1), .in_src1(t1), .in_val1(op1), .in_rdy2(rdy2), .in_src2(t2), .in_val2(op2),
        .cdb_valid(cdb_valid), .cdb_tag(cdb_tag), .cdb_data(cdb_data),
        .class_ok({div_ready, mul_ready}),
        .out_valid(md_valid), .out_pay(md_op), .out_class(md_isdiv), .out_tag(md_tag),
        .out_val1(ma), .out_val2(mb),
        .flush(flush), .kill(kill), .kill_tag(kill_tag), .head(head_tag));
    mul_unit #(.TW(TW)) u_mul (.clk(clk), .rst(rst), .start(md_valid & ~md_isdiv), .ready(mul_ready),
        .op(md_op), .a(ma), .b(mb), .tag(md_tag), .flush(flush), .kill(kill), .kill_tag(kill_tag), .head(head_tag),
        .out_valid(mul_v), .out_tag(mul_t), .out_data(mul_d), .out_take(mul_take));
    div_unit #(.TW(TW)) u_div (.clk(clk), .rst(rst), .start(md_valid & md_isdiv), .ready(div_ready),
        .op(md_op), .a(ma), .b(mb), .tag(md_tag), .flush(flush), .kill(kill), .kill_tag(kill_tag), .head(head_tag),
        .out_valid(div_v), .out_tag(div_t), .out_data(div_d), .out_take(div_take));

    // ------------------------------------------------------------------ loads and stores
    wire          ld_v, ld_exc, st_v, st_exc, store_req, store_ack;
    wire [TW-1:0] ld_t, st_t;
    wire [31:0]   ld_d, st_a;
    load_store_queue #(.AW(LSQ_AW), .TW(TW), .LBUF(LBUF)) u_lsq (.clk(clk), .rst(rst),
        .al_valid(disp & is_mem), .full(lsq_full), .al_store(is_st), .al_f3(d_f3), .al_imm(d_imm), .al_tag(new_tag),
        .al_rdy1(rdy1), .al_src1(t1), .al_val1(op1), .al_rdy2(rdy2), .al_src2(t2), .al_val2(op2),
        .cdb_valid(cdb_valid), .cdb_tag(cdb_tag), .cdb_data(cdb_data),
        .ld_valid(ld_v), .ld_tag(ld_t), .ld_data(ld_d), .ld_exc(ld_exc), .ld_take(ld_v),
        .st_valid(st_v), .st_tag(st_t), .st_exc(st_exc), .st_addr(st_a),
        .store_req(store_req), .store_ack(store_ack), .pop(com_mem),
        .flush(flush), .kill(kill), .kill_tag(kill_tag), .head_tag(head_tag),
        .dmem_valid(dmem_valid), .dmem_ready(dmem_ready), .dmem_we(dmem_we), .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata), .dmem_wstrb(dmem_wstrb), .dmem_id(dmem_id),
        .dmem_rvalid(dmem_rvalid), .dmem_rid(dmem_rid), .dmem_rdata(dmem_rdata));

    // ------------------------------------------------------------------ bus arbiter
    // Fixed priority: load, divider, multiplier, integer unit. It cannot starve anyone for
    // long: when the reorder buffer is full, no new competitors arrive.
    assign div_take = div_v & ~ld_v;
    assign mul_take = mul_v & ~ld_v & ~div_v;
    assign bus_free = ~ld_v & ~div_v & ~mul_v;
    wire   int_bus  = int_valid & ~int_cls;
    assign cdb_valid = ~bus_free | int_bus;
    assign cdb_tag   = ld_v ? ld_t : div_v ? div_t : mul_v ? mul_t : int_tag;
    assign cdb_data  = ld_v ? ld_d : div_v ? div_d : mul_v ? mul_d :
                       ~i_jalr ? i_y : jalr_bad ? jalr_target : i_pc + 32'd4;
    assign cdb_exc   = ld_v ? ld_exc : (bus_free & i_jalr & jalr_bad);
    assign cdb_cause = ld_v ? `EXC_LALIGN : `EXC_IALIGN;

    // ------------------------------------------------------------------ reorder buffer
    wire [3:0] com_cause;
    reorder_buffer #(.TW(TW)) u_rob (.clk(clk), .rst(rst),
        .al_valid(disp), .al_tag(new_tag), .full(rob_full), .empty(rob_empty),
        .al_pc(ib_pc), .al_rd(d_rd), .al_wr(d_wr & ~csr_bad), .al_done((d_unit == `U_NONE) | is_sys),
        .al_exc(d_exc | csr_bad), .al_cause(csr_bad ? `EXC_ILLEGAL : d_cause),
        .al_value(csr_bad ? ib_instr : is_sys ? csr_rdata : d_value),
        .al_load(is_ld), .al_store(is_st), .al_branch(is_br),
        .cdb_valid(cdb_valid), .cdb_tag(cdb_tag), .cdb_data(cdb_data), .cdb_exc(cdb_exc), .cdb_cause(cdb_cause),
        .br_valid(res_valid), .br_tag(int_tag), .br_taken(i_taken), .br_exc(br_bad),
        .br_late(res_miss & (CKPTS == 0)), .br_target(br_next),
        .st_valid(st_v), .st_tag(st_t), .st_exc(st_exc), .st_addr(st_a),
        .r1_tag(t1), .r1_done(r1_done), .r1_value(r1_value), .r2_tag(t2), .r2_done(r2_done), .r2_value(r2_value),
        .kill(kill), .kill_tag(kill_tag),
        .head_tag(head_tag), .store_req(store_req), .store_ack(store_ack),
        .com_valid(commit_valid), .com_we(com_we), .com_mem(com_mem), .com_branch(com_branch),
        .com_taken(com_taken), .com_late(com_late), .com_trap(com_trap),
        .com_pc(com_pc), .com_rd(com_rd), .com_value(com_value), .com_cause(com_cause));
    assign flush = com_trap | com_late;

    csr_file #(.TRAP_VECTOR(TRAP_VECTOR)) u_csr (.clk(clk), .rst(rst),
        .addr(ib_instr[31:20]), .f3(d_f3), .rs1(d_rs1), .rs1_val(op1), .go(disp & is_csr),
        .rdata(csr_rdata), .legal(csr_legal),
        .trap(com_trap), .trap_pc(com_pc), .trap_cause(com_cause), .trap_val(com_value),
        .retire(commit_valid), .mtvec(mtvec), .mepc(mepc));

    assign commit_pc   = com_pc;
    assign commit_we   = com_we;
    assign commit_rd   = com_rd;
    assign commit_data = com_value;
    assign trap_valid  = com_trap;
    assign trap_cause  = com_cause;
endmodule
