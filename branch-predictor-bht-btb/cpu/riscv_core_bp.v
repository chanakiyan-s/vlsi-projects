`timescale 1ns/1ps
`include "rv_defs.vh"
`include "bp_types.vh"
// =============================================================================
//  RV32I 5-stage in-order pipeline:  IF | ID | EX | MEM | WB
// -----------------------------------------------------------------------------
//  Hazard handling
//   * Data hazards  : full forwarding EX/MEM -> EX and MEM/WB -> EX,
//                     plus a register-file internal bypass (WB -> ID).
//   * Load-use      : 1-cycle stall (PC + IF/ID frozen, bubble into ID/EX).
//   * Control       : the branch predictor chooses the next PC in IF. EX checks
//                     it, and a wrong guess flushes 2 instructions.
//  This is the core of ../riscv-rv32i-5stage-pipeline. Changed parts: "BP".
// =============================================================================
module riscv_core_bp #(
    parameter RESET_PC = 32'h0000_0000,
    parameter PRED = 2, BHT_AW = 8, GHR_W = 8, BTB_SET_AW = 4, BTB_WAYS = 2, RAS_AW = 3   // BP
) (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        bp_en,        // BP: 0 = always fetch PC + 4, like the original core
    // instruction memory
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_rdata,
    // data memory
    output wire        dmem_we,
    output wire [2:0]  dmem_funct3,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    input  wire [31:0] dmem_rdata,
    // debug / performance
    output reg  [31:0] cycle_cnt,
    output reg  [31:0] instret_cnt
);
    // =========================================================================
    // Pipeline registers
    // =========================================================================
    // IF/ID
    reg [31:0] ifid_pc, ifid_instr;
    reg        ifid_valid;
    // BP: the prediction travels with its instruction to EX
    localparam META_W = 2 + GHR_W + RAS_AW + (RAS_AW + 1) + 30;
    reg              ifid_pt, idex_pt;
    reg [31:0]       ifid_ptgt, idex_ptgt;
    reg [META_W-1:0] ifid_meta, idex_meta;
    reg [2:0]        idex_kind;
    // ID/EX
    reg [31:0] idex_pc, idex_rs1v, idex_rs2v, idex_imm;
    reg [4:0]  idex_rs1, idex_rs2, idex_rd;
    reg [3:0]  idex_alu_op;
    reg [2:0]  idex_f3;
    reg        idex_a_pc, idex_a_zero, idex_b_imm;
    reg        idex_rw, idex_mr, idex_mw, idex_br, idex_jal, idex_jalr, idex_valid;
    reg [1:0]  idex_wb;
    // EX/MEM
    reg [31:0] exmem_alu, exmem_rs2v, exmem_pc4;
    reg [4:0]  exmem_rd;
    reg [2:0]  exmem_f3;
    reg        exmem_rw, exmem_mr, exmem_mw, exmem_valid;
    reg [1:0]  exmem_wb;
    // MEM/WB
    reg [31:0] memwb_alu, memwb_mem, memwb_pc4;
    reg [4:0]  memwb_rd;
    reg        memwb_rw, memwb_valid;
    reg [1:0]  memwb_wb;

    // =========================================================================
    // IF
    // =========================================================================
    reg  [31:0] pc;
    wire        stall;          // load-use
    wire        redirect;       // BP: the prediction was wrong
    wire [31:0] redirect_pc;

    assign imem_addr = pc;

    // BP: prediction unit. Its fetch side works on `pc`, its resolve side on EX.
    wire              pred_taken;
    wire [31:0]       pred_target, pred_next_pc;
    wire [META_W-1:0] pred_meta;
    wire              ex_taken;
    wire [31:0]       ex_target;
    branch_predictor #(.PCW(32), .PRED(PRED), .BHT_AW(BHT_AW), .GHR_W(GHR_W),
                       .BTB_SET_AW(BTB_SET_AW), .BTB_WAYS(BTB_WAYS), .RAS_AW(RAS_AW)) u_bp (
        .clk(clk), .rst_n(rst_n), .en(bp_en),
        .if_valid(!stall && !redirect), .if_pc(pc),
        .pred_taken(pred_taken), .pred_target(pred_target),
        .pred_next_pc(pred_next_pc), .pred_meta(pred_meta),
        .ex_valid(idex_valid), .ex_pc(idex_pc), .ex_type(idex_kind),
        .ex_taken(ex_taken), .ex_target(ex_target),
        .ex_pred_taken(idex_pt), .ex_pred_target(idex_ptgt), .ex_meta(idex_meta),
        .mispredict(redirect), .redirect_pc(redirect_pc));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)          pc <= RESET_PC;
        else if (redirect)   pc <= redirect_pc;
        else if (!stall)     pc <= pred_next_pc;      // BP
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ifid_pc <= 0; ifid_instr <= 32'h13; ifid_valid <= 0;
            ifid_pt <= 0; ifid_ptgt <= 0; ifid_meta <= 0;
        end else if (redirect) begin          // flush
            ifid_instr <= 32'h13; ifid_valid <= 0;
        end else if (!stall) begin
            ifid_pc <= pc; ifid_instr <= imem_rdata; ifid_valid <= 1'b1;
            ifid_pt <= pred_taken; ifid_ptgt <= pred_target; ifid_meta <= pred_meta;
        end
    end

    // =========================================================================
    // ID
    // =========================================================================
    wire [4:0] id_rs1 = ifid_instr[19:15];
    wire [4:0] id_rs2 = ifid_instr[24:20];
    wire [4:0] id_rd  = ifid_instr[11:7];
    wire [31:0] id_imm, id_rs1v, id_rs2v;
    wire [3:0]  id_alu_op;
    wire [1:0]  id_wb;
    wire id_a_pc, id_a_zero, id_b_imm, id_rw, id_mr, id_mw, id_br, id_jal, id_jalr;
    wire id_use1, id_use2, id_illegal;

    decoder u_dec (
        .instr(ifid_instr), .imm(id_imm), .alu_op(id_alu_op),
        .alu_a_pc(id_a_pc), .alu_a_zero(id_a_zero), .alu_b_imm(id_b_imm),
        .reg_write(id_rw), .mem_read(id_mr), .mem_write(id_mw), .wb_sel(id_wb),
        .branch(id_br), .jal(id_jal), .jalr(id_jalr),
        .uses_rs1(id_use1), .uses_rs2(id_use2), .illegal(id_illegal));

    wire [2:0] id_kind;                         // BP
    bp_classify u_kind (.instr(ifid_instr), .kind(id_kind));

    wire [31:0] wb_data;
    regfile u_rf (
        .clk(clk), .we(memwb_rw & memwb_valid), .waddr(memwb_rd), .wdata(wb_data),
        .raddr1(id_rs1), .raddr2(id_rs2), .rdata1(id_rs1v), .rdata2(id_rs2v));

    // Load-use hazard detection
    assign stall = idex_valid && idex_mr && (idex_rd != 5'd0) &&
                   ((id_use1 && id_rs1 == idex_rd) || (id_use2 && id_rs2 == idex_rd));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            idex_valid <= 0; idex_rw <= 0; idex_mr <= 0; idex_mw <= 0;
            idex_br <= 0; idex_jal <= 0; idex_jalr <= 0;
            idex_pc <= 0; idex_rs1v <= 0; idex_rs2v <= 0; idex_imm <= 0;
            idex_rs1 <= 0; idex_rs2 <= 0; idex_rd <= 0; idex_alu_op <= 0; idex_f3 <= 0;
            idex_pt <= 0; idex_ptgt <= 0; idex_meta <= 0; idex_kind <= 0;
            idex_a_pc <= 0; idex_a_zero <= 0; idex_b_imm <= 0; idex_wb <= 0;
        end else if (redirect || stall) begin   // insert bubble
            idex_valid <= 0; idex_rw <= 0; idex_mr <= 0; idex_mw <= 0;
            idex_br <= 0; idex_jal <= 0; idex_jalr <= 0;
        end else begin
            idex_valid  <= ifid_valid;
            idex_pc     <= ifid_pc;
            idex_rs1v   <= id_rs1v;     idex_rs2v <= id_rs2v;   idex_imm <= id_imm;
            idex_rs1    <= id_use1 ? id_rs1 : 5'd0;
            idex_rs2    <= id_use2 ? id_rs2 : 5'd0;
            idex_rd     <= id_rd;
            idex_alu_op <= id_alu_op;   idex_f3 <= ifid_instr[14:12];
            idex_a_pc   <= id_a_pc;     idex_a_zero <= id_a_zero; idex_b_imm <= id_b_imm;
            idex_rw     <= id_rw & ifid_valid;
            idex_mr     <= id_mr & ifid_valid;
            idex_mw     <= id_mw & ifid_valid;
            idex_br     <= id_br & ifid_valid;
            idex_jal    <= id_jal & ifid_valid;
            idex_jalr   <= id_jalr & ifid_valid;
            idex_wb     <= id_wb;
            idex_pt     <= ifid_pt;     idex_ptgt <= ifid_ptgt;             // BP
            idex_meta   <= ifid_meta;   idex_kind <= id_kind;
        end
    end

    // =========================================================================
    // EX  (forwarding unit, ALU, branch unit)
    // =========================================================================
    wire [31:0] exmem_fwd = (exmem_wb == `WB_PC4) ? exmem_pc4 : exmem_alu;

    wire fwdA_mem = exmem_valid && exmem_rw && exmem_rd != 0 && exmem_rd == idex_rs1;
    wire fwdA_wb  = memwb_valid && memwb_rw && memwb_rd != 0 && memwb_rd == idex_rs1;
    wire fwdB_mem = exmem_valid && exmem_rw && exmem_rd != 0 && exmem_rd == idex_rs2;
    wire fwdB_wb  = memwb_valid && memwb_rw && memwb_rd != 0 && memwb_rd == idex_rs2;

    wire [31:0] ex_rs1 = fwdA_mem ? exmem_fwd : fwdA_wb ? wb_data : idex_rs1v;
    wire [31:0] ex_rs2 = fwdB_mem ? exmem_fwd : fwdB_wb ? wb_data : idex_rs2v;

    wire [31:0] alu_a = idex_a_zero ? 32'b0 : idex_a_pc ? idex_pc : ex_rs1;
    wire [31:0] alu_b = idex_b_imm  ? idex_imm : ex_rs2;
    wire [31:0] alu_y;
    alu u_alu (.op(idex_alu_op), .a(alu_a), .b(alu_b), .y(alu_y));

    reg br_taken;
    always @(*) begin
        case (idex_f3)
            3'b000: br_taken = (ex_rs1 == ex_rs2);                    // BEQ
            3'b001: br_taken = (ex_rs1 != ex_rs2);                    // BNE
            3'b100: br_taken = ($signed(ex_rs1) <  $signed(ex_rs2));  // BLT
            3'b101: br_taken = ($signed(ex_rs1) >= $signed(ex_rs2));  // BGE
            3'b110: br_taken = (ex_rs1 <  ex_rs2);                    // BLTU
            3'b111: br_taken = (ex_rs1 >= ex_rs2);                    // BGEU
            default:br_taken = 1'b0;
        endcase
    end

    // BP: only the facts. The predictor compares them with its guess.
    assign ex_taken  = (idex_br && br_taken) || idex_jal || idex_jalr;
    assign ex_target = idex_jalr ? ((ex_rs1 + idex_imm) & ~32'd1) : (idex_pc + idex_imm);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            exmem_valid <= 0; exmem_rw <= 0; exmem_mr <= 0; exmem_mw <= 0;
            exmem_alu <= 0; exmem_rs2v <= 0; exmem_pc4 <= 0; exmem_rd <= 0;
            exmem_f3 <= 0; exmem_wb <= 0;
        end else begin
            exmem_valid <= idex_valid;
            exmem_alu   <= alu_y;
            exmem_rs2v  <= ex_rs2;
            exmem_pc4   <= idex_pc + 32'd4;
            exmem_rd    <= idex_rd;
            exmem_f3    <= idex_f3;
            exmem_rw    <= idex_rw;
            exmem_mr    <= idex_mr;
            exmem_mw    <= idex_mw;
            exmem_wb    <= idex_wb;
        end
    end

    // =========================================================================
    // MEM
    // =========================================================================
    assign dmem_we     = exmem_valid & exmem_mw;
    assign dmem_addr   = exmem_alu;
    assign dmem_wdata  = exmem_rs2v;
    assign dmem_funct3 = exmem_f3;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            memwb_valid <= 0; memwb_rw <= 0; memwb_alu <= 0; memwb_mem <= 0;
            memwb_pc4 <= 0; memwb_rd <= 0; memwb_wb <= 0;
        end else begin
            memwb_valid <= exmem_valid;
            memwb_rw    <= exmem_rw;
            memwb_alu   <= exmem_alu;
            memwb_mem   <= dmem_rdata;
            memwb_pc4   <= exmem_pc4;
            memwb_rd    <= exmem_rd;
            memwb_wb    <= exmem_wb;
        end
    end

    // =========================================================================
    // WB
    // =========================================================================
    assign wb_data = (memwb_wb == `WB_MEM) ? memwb_mem :
                     (memwb_wb == `WB_PC4) ? memwb_pc4 : memwb_alu;

    // performance counters
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin cycle_cnt <= 0; instret_cnt <= 0; end
        else begin
            cycle_cnt <= cycle_cnt + 1;
            if (memwb_valid) instret_cnt <= instret_cnt + 1;
        end
    end
endmodule
