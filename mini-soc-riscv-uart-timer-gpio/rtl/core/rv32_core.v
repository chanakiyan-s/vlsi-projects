`timescale 1ns/1ps
`include "rv_defs.vh"
// =============================================================================
// RV32I + Zicsr + Zifencei, machine mode, 5 stages:  IF | ID | EX | MEM | WB
//
//  Instruction port : synchronous memory. iaddr goes out one clock before the instruction
//                     is needed, so it is the address of the NEXT instruction in IF.
//  Data port        : AHB-Lite master. Address phase in EX, data phase in MEM. A slave
//                     without wait states costs no extra clock.
//
//  Stalls    go = 0    data phase not finished: all stages stand still
//            load_use  an instruction in ID needs the load that is in EX: 1 clock
//            csr_wait  mstatus or mie is being written in EX: 1 clock
//            ex_wait   WFI sleeps, FENCE.I waits for the last store: EX, ID and IF stand still
//  Jumps     resolved in EX, the 2 younger instructions are flushed
//  Traps     precise. Everything is detected in EX, except a bus error, which comes back in
//            MEM. The two-cycle ERROR response gives time to cancel the instruction in EX.
//  Interrupt an instruction is marked when it moves from ID to EX and then traps in EX instead
//            of executing. So an AHB address phase never has to be taken back.
// =============================================================================
module rv32_core #(
    parameter [31:0] RESET_PC = 32'h0000_0000,
    parameter [31:0] HARTID   = 0
) (
    input  wire        clk, rst_n,
    // instruction memory
    output wire [31:0] iaddr,
    input  wire [31:0] irdata,         // the word at the iaddr of the last clock
    input  wire        ierr,           // no memory at that address
    // AHB-Lite master, single transfers only
    output wire [31:0] haddr,
    output wire [1:0]  htrans,
    output wire        hwrite,
    output wire [2:0]  hsize,
    output wire [3:0]  hprot,
    output wire [31:0] hwdata,
    input  wire [31:0] hrdata,
    input  wire        hready, hresp,
    // interrupts, level, synchronous to clk
    input  wire        irq_timer, irq_ext,
    output wire        sleeping        // in WFI, nothing on the bus
);
    localparam [31:0] NOP = 32'h0000_0013;

    // ------------------------------------------------------------------ pipeline registers
    reg         if_valid;
    reg  [31:0] pc;
    reg         ifid_valid, ifid_err;
    reg  [31:0] ifid_pc, ifid_instr;
    reg         idex_valid, idex_irq, idex_irq_ext, idex_err, idex_ill;
    reg  [31:0] idex_pc, idex_instr, idex_a, idex_b, idex_imm;
    reg  [4:0]  idex_rs1, idex_rs2;
    reg  [3:0]  idex_op;
    reg         idex_a_pc, idex_a_zero, idex_b_imm, idex_rw, idex_load, idex_store, idex_br, idex_jal,
                idex_jalr, idex_csr, idex_mret, idex_wfi, idex_fencei, idex_ecall, idex_ebreak;
    reg         exmem_valid, exmem_rw, exmem_load, exmem_store;
    reg  [31:0] exmem_pc, exmem_res, exmem_wdata;
    reg  [4:0]  exmem_rd;
    reg  [2:0]  exmem_f3;
    reg         memwb_rw;
    reg  [4:0]  memwb_rd;
    reg  [31:0] memwb_val;

    // ------------------------------------------------------------------ control
    wire        go = hready;           // the data phase in MEM ends (or there is none)
    reg         mem_fault;             // second clock of an ERROR response
    wire        load_use, csr_wait, ex_wait, ex_jump;
    wire [31:0] ex_target, mtvec, mepc;
    wire        hold    = !go || load_use || csr_wait || ex_wait;    // IF and ID keep their instruction
    wire        ex_live = idex_valid && !mem_fault;      // not cancelled by an older fault
    wire        ex_done = ex_live && go && !ex_wait;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) mem_fault <= 1'b0;
        else        mem_fault <= hresp && !hready;

    // ------------------------------------------------------------------ IF
    wire flush = mem_fault || (ex_done && ex_jump);
    assign iaddr = mem_fault ? mtvec : flush ? ex_target : hold ? pc : pc + 32'd4;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin pc <= RESET_PC - 32'd4; if_valid <= 1'b0; end
        else        begin pc <= iaddr;            if_valid <= 1'b1; end

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            ifid_valid <= 1'b0; ifid_err <= 1'b0; ifid_pc <= 32'd0; ifid_instr <= NOP;
        end else if (flush) ifid_valid <= 1'b0;
        else if (!hold) begin
            ifid_valid <= if_valid; ifid_err <= ierr; ifid_pc <= pc;
            ifid_instr <= ierr ? NOP : irdata;
        end

    // ------------------------------------------------------------------ ID
    wire [31:0] id_imm, id_a, id_b;
    wire [3:0]  id_op;
    wire        id_a_pc, id_a_zero, id_b_imm, id_rw, id_load, id_store, id_br, id_jal, id_jalr, id_csr,
                id_mret, id_wfi, id_fencei, id_ecall, id_ebreak, id_use1, id_use2, id_ill;
    decoder u_dec (
        .instr(ifid_instr), .imm(id_imm), .alu_op(id_op), .a_pc(id_a_pc), .a_zero(id_a_zero),
        .b_imm(id_b_imm), .reg_write(id_rw), .load(id_load), .store(id_store), .branch(id_br),
        .jal(id_jal), .jalr(id_jalr), .csr(id_csr), .mret(id_mret), .wfi(id_wfi), .fence_i(id_fencei),
        .ecall(id_ecall), .ebreak(id_ebreak), .uses_rs1(id_use1), .uses_rs2(id_use2), .illegal(id_ill));

    wire [4:0] id_rs1 = ifid_instr[19:15];
    wire [4:0] id_rs2 = ifid_instr[24:20];
    regfile u_rf (
        .clk(clk), .we(memwb_rw), .waddr(memwb_rd), .wdata(memwb_val),
        .raddr1(id_rs1), .raddr2(id_rs2), .rdata1(id_a), .rdata2(id_b));

    assign load_use = ifid_valid && idex_valid && idex_load && (idex_instr[11:7] != 5'd0) &&
                      ((id_use1 && id_rs1 == idex_instr[11:7]) || (id_use2 && id_rs2 == idex_instr[11:7]));

    // The interrupt decision for the instruction in ID uses mstatus and mie. If the instruction
    // in EX writes one of them, ID waits one clock. The specification demands that an interrupt
    // is taken directly behind the instruction that enables it.
    wire irq_take, irq_is_ext, irq_wake;
    assign csr_wait = ifid_valid && idex_valid && idex_csr &&
                      (idex_instr[31:20] == 12'h300 || idex_instr[31:20] == 12'h304);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            idex_valid <= 1'b0; idex_irq <= 1'b0; idex_irq_ext <= 1'b0; idex_err <= 1'b0; idex_ill <= 1'b0;
            idex_pc <= 32'd0; idex_instr <= NOP; idex_a <= 32'd0; idex_b <= 32'd0; idex_imm <= 32'd0;
            idex_rs1 <= 5'd0; idex_rs2 <= 5'd0; idex_op <= 4'd0;
            {idex_a_pc, idex_a_zero, idex_b_imm, idex_rw, idex_load, idex_store, idex_br, idex_jal, idex_jalr,
             idex_csr, idex_mret, idex_wfi, idex_fencei, idex_ecall, idex_ebreak} <= 15'd0;
        end else if (flush || (go && !ex_wait && (load_use || csr_wait))) idex_valid <= 1'b0;       // bubble
        else if (!hold) begin
            idex_valid <= ifid_valid; idex_irq <= irq_take; idex_irq_ext <= irq_is_ext;
            idex_err <= ifid_err; idex_ill <= id_ill;
            idex_pc <= ifid_pc; idex_instr <= ifid_instr; idex_a <= id_a; idex_b <= id_b; idex_imm <= id_imm;
            idex_rs1 <= id_rs1; idex_rs2 <= id_rs2; idex_op <= id_op;
            idex_a_pc <= id_a_pc; idex_a_zero <= id_a_zero; idex_b_imm <= id_b_imm; idex_rw <= id_rw;
            idex_load <= id_load; idex_store <= id_store; idex_br <= id_br; idex_jal <= id_jal; idex_jalr <= id_jalr;
            idex_csr <= id_csr; idex_mret <= id_mret; idex_wfi <= id_wfi; idex_fencei <= id_fencei;
            idex_ecall <= id_ecall; idex_ebreak <= id_ebreak;
        end

    // ------------------------------------------------------------------ EX: operands
    // A load in MEM never forwards: load_use has put a bubble in between.
    wire fwd_a_mem = exmem_valid && exmem_rw && exmem_rd != 5'd0 && exmem_rd == idex_rs1;
    wire fwd_b_mem = exmem_valid && exmem_rw && exmem_rd != 5'd0 && exmem_rd == idex_rs2;
    wire fwd_a_wb  = memwb_rw && memwb_rd != 5'd0 && memwb_rd == idex_rs1;
    wire fwd_b_wb  = memwb_rw && memwb_rd != 5'd0 && memwb_rd == idex_rs2;
    wire [31:0] ex_a = fwd_a_mem ? exmem_res : fwd_a_wb ? memwb_val : idex_a;
    wire [31:0] ex_b = fwd_b_mem ? exmem_res : fwd_b_wb ? memwb_val : idex_b;

    wire [31:0] alu_y;
    alu u_alu (.op(idex_op), .a(idex_a_zero ? 32'd0 : idex_a_pc ? idex_pc : ex_a),
               .b(idex_b_imm ? idex_imm : ex_b), .y(alu_y));

    // ------------------------------------------------------------------ EX: branches
    wire [2:0] ex_f3 = idex_instr[14:12];
    wire       cmp   = ex_f3[2] ? (ex_f3[1] ? ex_a < ex_b : $signed(ex_a) < $signed(ex_b)) : (ex_a == ex_b);
    wire       taken = idex_jal || idex_jalr || (idex_br && (cmp ^ ex_f3[0]));
    wire [31:0] tgt  = idex_jalr ? {alu_y[31:1], 1'b0} : idex_pc + idex_imm;

    // ------------------------------------------------------------------ EX: traps
    wire        is_mem    = idex_load || idex_store;
    wire        misalign  = is_mem && ((ex_f3[1:0] == 2'd1 && alu_y[0]) || (ex_f3[1:0] == 2'd2 && alu_y[1:0] != 2'd0));
    wire        csr_ill;
    reg         ex_trap;
    reg  [3:0]  ex_code;
    reg  [31:0] ex_tval;
    always @* begin
        ex_trap = 1'b1; ex_code = 4'd0; ex_tval = 32'd0;
        if      (idex_irq)                          ex_code = idex_irq_ext ? `IRQ_EXT : `IRQ_TIMER;
        else if (idex_err)                    begin ex_code = `EXC_FETCH_FAULT; ex_tval = idex_pc; end
        else if (idex_ill || (idex_csr && csr_ill)) begin ex_code = `EXC_ILLEGAL; ex_tval = idex_instr; end
        else if (idex_ecall)                        ex_code = `EXC_ECALL_M;
        else if (idex_ebreak)                 begin ex_code = `EXC_BREAK;       ex_tval = idex_pc; end
        else if (taken && tgt[1])             begin ex_code = `EXC_JUMP_ALIGN;  ex_tval = tgt; end
        else if (misalign)                    begin ex_code = idex_load ? `EXC_LOAD_ALIGN : `EXC_STORE_ALIGN; ex_tval = alu_y; end
        else                                        ex_trap = 1'b0;
    end

    // An instruction that traps must not wait, for example a WFI hit by an interrupt
    assign ex_wait = ex_live && !ex_trap &&
                     ((idex_wfi && !irq_wake) || (idex_fencei && exmem_valid && (exmem_load || exmem_store)));
    assign sleeping = ex_live && !ex_trap && idex_wfi && !irq_wake && !exmem_valid;

    // FENCE.I fetches everything behind it again
    assign ex_jump   = ex_trap || idex_mret || idex_fencei || taken;
    assign ex_target = ex_trap ? mtvec : idex_mret ? mepc : idex_fencei ? idex_pc + 32'd4 : tgt;

    wire [31:0] csr_rdata;
    csr_file #(.HARTID(HARTID)) u_csr (
        .clk(clk), .rst_n(rst_n),
        .addr(idex_instr[31:20]), .op(ex_f3[1:0]), .wr_intent(ex_f3[1:0] == 2'd1 || idex_rs1 != 5'd0),
        .operand(ex_f3[2] ? {27'd0, idex_rs1} : ex_a), .commit(ex_done && idex_csr && !ex_trap),
        .rdata(csr_rdata), .illegal(csr_ill),
        .trap(mem_fault || (ex_done && ex_trap)), .trap_irq(!mem_fault && idex_irq),
        .trap_code(mem_fault ? (exmem_load ? `EXC_LOAD_FAULT : `EXC_STORE_FAULT) : ex_code),
        .trap_pc(mem_fault ? exmem_pc : idex_pc), .trap_val(mem_fault ? exmem_res : ex_tval),
        .mret(ex_done && idex_mret && !ex_trap), .trap_vector(mtvec), .mepc_o(mepc),
        .irq_timer(irq_timer), .irq_ext(irq_ext),
        .irq_take(irq_take), .irq_is_ext(irq_is_ext), .irq_wake(irq_wake),
        .mem_valid(exmem_valid), .retire(exmem_valid && go && !mem_fault));

    // ------------------------------------------------------------------ EX: AHB address phase
    assign htrans = (ex_live && is_mem && !ex_trap) ? 2'b10 : 2'b00;     // NONSEQ or IDLE
    assign haddr  = alu_y;
    assign hwrite = idex_store;
    assign hsize  = {1'b0, ex_f3[1:0]};
    assign hprot  = 4'b0011;                                             // data, privileged

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            exmem_valid <= 1'b0; exmem_rw <= 1'b0; exmem_load <= 1'b0; exmem_store <= 1'b0; exmem_pc <= 32'd0;
            exmem_res <= 32'd0; exmem_wdata <= 32'd0; exmem_rd <= 5'd0; exmem_f3 <= 3'd0;
        end else if (go) begin
            exmem_valid <= ex_done && !ex_trap;
            exmem_rw    <= idex_rw; exmem_load <= idex_load; exmem_store <= idex_store;
            exmem_pc    <= idex_pc; exmem_rd   <= idex_instr[11:7]; exmem_f3 <= ex_f3;
            exmem_res   <= idex_csr ? csr_rdata : (idex_jal || idex_jalr) ? idex_pc + 32'd4 : alu_y;
            // the byte or halfword on every lane, so the slave finds it on the right one
            exmem_wdata <= (ex_f3[1:0] == 2'd0) ? {4{ex_b[7:0]}} : (ex_f3[1:0] == 2'd1) ? {2{ex_b[15:0]}} : ex_b;
        end

    // ------------------------------------------------------------------ MEM: AHB data phase
    assign hwdata = exmem_wdata;
    wire [31:0] shifted = hrdata >> {exmem_res[1:0], 3'b000};
    reg  [31:0] loaded;
    always @* case (exmem_f3)
        3'b000:  loaded = {{24{shifted[7]}},  shifted[7:0]};
        3'b001:  loaded = {{16{shifted[15]}}, shifted[15:0]};
        3'b100:  loaded = {24'd0, shifted[7:0]};
        3'b101:  loaded = {16'd0, shifted[15:0]};
        default: loaded = hrdata;
    endcase

    // ------------------------------------------------------------------ WB
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin memwb_rw <= 1'b0; memwb_rd <= 5'd0; memwb_val <= 32'd0; end
        else if (go) begin
            memwb_rw  <= exmem_valid && exmem_rw && !mem_fault;
            memwb_rd  <= exmem_rd;
            memwb_val <= exmem_load ? loaded : exmem_res;
        end
endmodule
