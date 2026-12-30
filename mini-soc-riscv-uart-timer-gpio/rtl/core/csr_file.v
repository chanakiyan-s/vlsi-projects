`timescale 1ns/1ps
`include "rv_defs.vh"
// =============================================================================
// Machine-mode control and status registers, trap entry and return.
//
// CSR instructions execute completely in EX. An instruction in EX is only executed when
// everything older has passed, or is just passing, MEM without a fault, so no CSR write
// ever has to be undone.
// =============================================================================
module csr_file #(parameter [31:0] HARTID = 0) (
    input  wire        clk, rst_n,
    // CSR instruction in EX
    input  wire [11:0] addr,
    input  wire [1:0]  op,             // funct3[1:0]: 1 = write, 2 = set, 3 = clear
    input  wire        wr_intent,      // the instruction writes (CSRRS with x0 does not)
    input  wire [31:0] operand,        // rs1 or the 5-bit immediate
    input  wire        commit,         // the CSR instruction completes in this clock
    output reg  [31:0] rdata,
    output wire        illegal,        // no such CSR, or write to a read-only one
    // traps
    input  wire        trap,
    input  wire        trap_irq,
    input  wire [3:0]  trap_code,
    input  wire [31:0] trap_pc, trap_val,
    input  wire        mret,
    output wire [31:0] trap_vector,
    output wire [31:0] mepc_o,
    // interrupts
    input  wire        irq_timer, irq_ext,
    output wire        irq_take,       // enabled interrupt pending and MIE = 1
    output wire        irq_is_ext,     // the one with the higher priority
    output wire        irq_wake,       // for WFI: the same without MIE
    // counting: an instruction is in MEM, and it leaves MEM without a fault
    input  wire        mem_valid, retire
);
    reg         mie_bit, mpie_bit;     // mstatus.MIE and MPIE. MPP is always 3 (machine mode only)
    reg         mtie, meie;            // mie
    reg  [31:2] mtvec_base;
    reg         mtvec_vec;             // 1 = vectored
    reg  [31:0] mscratch, mtval;
    reg  [31:2] mepc;
    reg         mcause_irq;
    reg  [3:0]  mcause_code;
    reg  [63:0] mcycle, minstret;

    reg         skip;                  // the instruction in MEM has been counted already

    // The instruction in MEM is older than the one in EX, so it has to be included
    wire [63:0] instret_ex = minstret + {63'd0, mem_valid && !skip};

    reg exists;
    always @* begin
        exists = 1'b1;
        rdata  = 32'd0;
        case (addr)
            12'h300: rdata = {19'd0, 2'b11, 3'd0, mpie_bit, 3'd0, mie_bit, 3'd0};
            12'h301: rdata = 32'h4000_0100;                       // misa: RV32I
            12'h304: rdata = {20'd0, meie, 3'd0, mtie, 7'd0};
            12'h305: rdata = {mtvec_base, 1'b0, mtvec_vec};
            12'h310: rdata = 32'd0;                               // mstatush
            12'h340: rdata = mscratch;
            12'h341: rdata = {mepc, 2'b00};
            12'h342: rdata = {mcause_irq, 27'd0, mcause_code};
            12'h343: rdata = mtval;
            12'h344: rdata = {20'd0, irq_ext, 3'd0, irq_timer, 7'd0};
            12'hB00, 12'hC00: rdata = mcycle[31:0];
            12'hB80, 12'hC80: rdata = mcycle[63:32];
            12'hB02, 12'hC02: rdata = instret_ex[31:0];
            12'hB82, 12'hC82: rdata = instret_ex[63:32];
            12'hF11, 12'hF12, 12'hF13, 12'hF15: rdata = 32'd0;    // vendor, arch, imp, configptr
            12'hF14: rdata = HARTID;
            // hardware performance monitors 3 to 31 are not built: they read as 0
            default: exists = (addr[11:5] == 7'h19 || addr[11:5] == 7'h58 || addr[11:5] == 7'h5C) && addr[4:0] >= 5'd3;
        endcase
    end
    assign illegal = !exists || (wr_intent && addr[11:10] == 2'b11);

    wire [31:0] wdata = (op == 2'd1) ? operand : (op == 2'd2) ? (rdata | operand) : (rdata & ~operand);
    wire        wr    = commit && wr_intent && !illegal;

    assign mepc_o      = {mepc, 2'b00};
    assign trap_vector = {mtvec_base + ((mtvec_vec && trap_irq) ? {26'd0, trap_code} : 30'd0), 2'b00};

    wire ext_on   = irq_ext   && meie;
    wire tim_on   = irq_timer && mtie;
    assign irq_wake   = ext_on || tim_on;
    assign irq_take   = irq_wake && mie_bit;
    assign irq_is_ext = ext_on;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            mie_bit <= 1'b0; mpie_bit <= 1'b0; mtie <= 1'b0; meie <= 1'b0;
            mtvec_base <= 30'd0; mtvec_vec <= 1'b0; mscratch <= 32'd0; mtval <= 32'd0;
            mepc <= 30'd0; mcause_irq <= 1'b0; mcause_code <= 4'd0;
        end else if (trap) begin
            mpie_bit <= mie_bit; mie_bit <= 1'b0;
            mepc <= trap_pc[31:2]; mtval <= trap_val;
            mcause_irq <= trap_irq; mcause_code <= trap_code;
        end else if (mret) begin
            mie_bit <= mpie_bit; mpie_bit <= 1'b1;
        end else if (wr) case (addr)
            12'h300: begin mie_bit <= wdata[3]; mpie_bit <= wdata[7]; end
            12'h304: begin mtie <= wdata[7]; meie <= wdata[11]; end
            12'h305: begin mtvec_base <= wdata[31:2]; mtvec_vec <= wdata[0]; end
            12'h340: mscratch <= wdata;
            12'h341: mepc <= wdata[31:2];
            12'h342: begin mcause_irq <= wdata[31]; mcause_code <= wdata[3:0]; end
            12'h343: mtval <= wdata;
            default: ;
        endcase

    // A counter counts the writing instruction first, then takes the written value. So the
    // next instruction reads exactly what was written.
    wire [63:0] cyc_inc = mcycle + 64'd1;
    wire        wr_ir   = wr && (addr == 12'hB02 || addr == 12'hB82);
    wire [63:0] ir_inc  = instret_ex + 64'd1;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin mcycle <= 64'd0; minstret <= 64'd0; skip <= 1'b0; end
        else begin
            mcycle <= cyc_inc;
            if (wr && addr == 12'hB00) mcycle[31:0]  <= wdata;
            if (wr && addr == 12'hB80) mcycle[63:32] <= wdata;
            if (wr_ir)                 minstret <= addr[7] ? {wdata, ir_inc[31:0]} : {ir_inc[63:32], wdata};
            else if (retire && !skip)  minstret <= minstret + 64'd1;
            if (wr_ir)                 skip <= 1'b1;
            else if (retire)           skip <= 1'b0;
        end
endmodule
