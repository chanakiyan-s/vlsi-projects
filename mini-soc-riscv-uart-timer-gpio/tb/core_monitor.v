`timescale 1ns/1ps
// =============================================================================
// Watches a running rv32_core from outside and lets the reference model execute the same
// instructions. Checked for every instruction: PC, instruction word, register write, bus
// access, trap cause, mepc and mtval. Also checked: no bus access and no register write
// that belongs to no instruction.
// Signals come in through ports, connected with hierarchical names in tb/monitor.vh.
// =============================================================================
module core_monitor #(parameter ROM_BYTES = 1024, parameter RAM_BYTES = 16384) (
    input wire        clk, rst_n,
    input wire        go, ex_done, ex_trap, mem_fault, id_move,
    input wire [31:0] ex_instr, mem_pc,
    input wire        mem_valid,
    input wire        rf_we, input wire [4:0] rf_rd, input wire [31:0] rf_val,
    input wire        t_en, t_irq, input wire [3:0] t_code, input wire [31:0] t_pc, t_val,
    input wire [31:0] haddr, input wire [1:0] htrans, input wire hwrite, input wire [2:0] hsize,
    input wire [31:0] hwdata, hrdata, input wire hready, hresp,
    input wire        irq_timer, irq_ext, sleeping,
    // only for the coverage
    input wire        load_use, csr_wait, ex_wait, ex_jump, ex_mem, ex_csr, ex_fencei,
    input wire [3:0]  fwd
);
    rv32_model #(.ROM_BYTES(ROM_BYTES), .RAM_BYTES(RAM_BYTES)) m ();

    integer retired = 0, traps = 0, irqs = 0, clocks = 0, slept = 0;
    integer cov [0:31];
    integer i, tr = 0;
    initial for (i = 0; i < 32; i = i + 1) cov[i] = 0;

    reg [63:0] cnt;                                   // clocks since reset = mcycle
    reg [63:0] cnt_mem; reg [1:0] ln_mem, ln_ex, dc_mem; reg [31:0] ir_mem;
    reg        bus, b_wr; reg [31:0] b_addr; reg [2:0] b_size;
    reg        e_we; reg [4:0] e_rd; reg [31:0] e_val; reg e_ok;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            cnt <= 0; bus <= 0; e_ok <= 0; e_we <= 0; ir_mem <= 0; ln_mem <= 0; dc_mem <= 0; ln_ex <= 0; cnt_mem <= 0;
            m.reset;
        end else begin
            cnt <= cnt + 1; clocks = clocks + 1; if (sleeping) slept = slept + 1;
            if (e_ok) begin                           // register write of the last instruction, now in WB
                m.check("register write enable", rf_we && rf_rd != 0, e_we);
                if (e_we) begin m.check("register number", rf_rd, e_rd); m.check("register value", rf_val, e_val); end
            end
            if (go) begin
                e_we = 0; e_ok <= 1;
                if (mem_valid && !mem_fault) begin
                    m.retired(mem_pc, ir_mem, hrdata, cnt_mem, ln_mem, dc_mem);
                    retired = retired + 1;
                    e_we = m.we; e_rd = m.rd; e_val = m.val;
                    m.check("bus access", bus, m.is_ld || m.is_st);
                    if (bus) begin
                        m.check("bus address", b_addr, m.ea);
                        m.check("bus direction", b_wr, m.is_st);
                        m.check("bus size", 1 << b_size, m.n);
                        if (m.is_st) for (i = 0; i < 4; i = i + 1)
                            if (m.st_mask[i]) m.check("store data", hwdata[8*i +: 8], m.st_word[8*i +: 8]);
                    end
                    if (tr != 0) $fdisplay(tr, "R %h %h %0d %0d %h %h", mem_pc, ir_mem, m.we, m.rd, m.we ? m.val : 0, (m.is_ld || m.is_st) ? m.ea : 0);
                end else if (!mem_fault) m.check("bus access without an instruction", bus, 0);
                if (t_en) begin
                    m.trapped(t_irq, t_code, t_pc, t_val, mem_fault ? dc_mem : ln_ex);
                    traps = traps + 1; if (t_irq) irqs = irqs + 1;
                    if (tr != 0) $fdisplay(tr, "T %h %h", t_pc, m.pc);
                end
                // the instruction in EX moves to MEM
                cnt_mem <= cnt; ln_mem <= {irq_ext, irq_timer}; ir_mem <= ex_instr; dc_mem <= ln_ex;
                bus <= htrans[1]; b_wr <= hwrite; b_addr <= haddr; b_size <= hsize;
            end else if (t_en) m.fail("trap while the bus is busy", t_code, 0);
            if (id_move) ln_ex <= {irq_ext, irq_timer};
        end

    // ---------------------------------------------------------------- coverage goals
    always @(posedge clk) if (rst_n) begin
        if (t_en && !t_irq) case (t_code)
            0: cov[0] = cov[0] + 1;  1: cov[1] = cov[1] + 1;  2: cov[2] = cov[2] + 1;  3: cov[3] = cov[3] + 1;
            4: cov[4] = cov[4] + 1;  5: cov[5] = cov[5] + 1;  6: cov[6] = cov[6] + 1;  7: cov[7] = cov[7] + 1;
            11: cov[8] = cov[8] + 1; default: ;
        endcase
        if (t_en && t_irq && t_code == 7)  cov[9]  = cov[9] + 1;
        if (t_en && t_irq && t_code == 11) cov[10] = cov[10] + 1;
        if (t_en && t_irq && m.mtvec[0])   cov[11] = cov[11] + 1;
        if (t_en && t_irq && mem_valid && bus)  cov[12] = cov[12] + 1;
        if (mem_fault && ex_mem)           cov[13] = cov[13] + 1;
        if (mem_fault && ex_jump)          cov[14] = cov[14] + 1;
        if (mem_fault && ex_csr)           cov[15] = cov[15] + 1;
        if (load_use && go)                cov[16] = cov[16] + 1;
        if (load_use && !go)               cov[17] = cov[17] + 1;
        for (i = 0; i < 4; i = i + 1) if (fwd[i] && ex_done) cov[18+i] = cov[18+i] + 1;
        if (|fwd && !go)                   cov[22] = cov[22] + 1;
        if (ex_wait && ex_fencei)          cov[23] = cov[23] + 1;
        if (sleeping)                      cov[24] = cov[24] + 1;
        if (irq_timer && irq_ext && t_en && t_irq) cov[25] = cov[25] + 1;
        if (ex_jump && !go)                cov[26] = cov[26] + 1;
        if (ex_csr && ex_done && mem_valid && bus) cov[27] = cov[27] + 1;
        if (csr_wait && (irq_timer || irq_ext)) cov[29] = cov[29] + 1;
        if (htrans[1] && !hready && !hresp) cov[28] = cov[28] + 1;
    end
    function [8*56-1:0] cname(input integer n); case (n)
        0: cname = "trap: jump to a misaligned address";   1: cname = "trap: fetch where no memory is";
        2: cname = "trap: illegal instruction";            3: cname = "trap: EBREAK";
        4: cname = "trap: misaligned load";                5: cname = "trap: bus error on a load";
        6: cname = "trap: misaligned store";               7: cname = "trap: bus error on a store";
        8: cname = "trap: ECALL";                          9: cname = "interrupt: timer";
        10: cname = "interrupt: external";                 11: cname = "interrupt with vectored mtvec";
        12: cname = "interrupt while a bus access finishes"; 13: cname = "bus error, cancels a bus access in EX";
        14: cname = "bus error, cancels a jump or trap in EX"; 15: cname = "bus error, cancels a CSR write in EX";
        16: cname = "load-use stall";                      17: cname = "load-use stall during a bus wait";
        18: cname = "forward MEM to operand A";            19: cname = "forward MEM to operand B";
        20: cname = "forward WB to operand A";             21: cname = "forward WB to operand B";
        22: cname = "forwarding held during a bus wait";   23: cname = "FENCE.I waits for a bus access";
        24: cname = "asleep in WFI (clocks)";              25: cname = "both interrupts at the same time";
        26: cname = "jump held during a bus wait";         27: cname = "CSR access next to a bus access";
        28: cname = "address phase held during a bus wait"; 29: cname = "CSR write while an interrupt is pending"; default: cname = "";
    endcase endfunction
    integer missing;
    task coverage; begin
        missing = 0;
        for (i = 0; i < 30; i = i + 1) begin
            $display("  %-54s %0d", cname(i), cov[i]);
            if (cov[i] == 0) missing = missing + 1;
        end
        $display("  coverage goals reached: %0d of 30", 30 - missing);
    end endtask
endmodule
