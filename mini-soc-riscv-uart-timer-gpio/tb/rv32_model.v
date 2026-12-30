`timescale 1ns/1ps
// =============================================================================
// Reference model: a RISC-V machine without a pipeline. It executes one instruction per
// call, straight from the text of the specification, with its own registers, CSRs and
// memory. core_monitor calls it once for every instruction or trap of the real core.
//
// Two things a model cannot know are taken from the design and checked for plausibility:
// WHEN an interrupt is taken, and what a peripheral answers.
// =============================================================================
module rv32_model #(parameter ROM_BYTES = 1024, parameter RAM_BYTES = 16384);
    reg [31:0] rom [0:ROM_BYTES/4-1];
    reg [31:0] ram [0:RAM_BYTES/4-1];
    reg [31:0] x [0:31];
    reg [31:0] pc;
    // CSRs
    reg        mie, mpie, en_t, en_e;
    reg [31:0] mtvec, mscratch, mepc, mcause, mtval;
    reg [63:0] instret;
    reg [63:0] cyc_off;                  // mcycle = clocks since reset + cyc_off
    integer    errors = 0, checks = 0, k;

    task fail(input [8*52-1:0] what, input [31:0] got, input [31:0] want); begin
        errors = errors + 1;
        if (errors <= 5) $display("  ERROR %0s: got %h, expected %h (pc %h, instr %h, t = %0t)", what, got, want, pc, ir, $time);
    end endtask
    task check(input [8*52-1:0] what, input [31:0] got, input [31:0] want); begin
        checks = checks + 1;
        if (got !== want) fail(what, got, want);
    end endtask

    task reset; begin
        x[0] = 0;                                     // the others: the testbench writes them
        pc = 0; mie = 0; mpie = 0; en_t = 0; en_e = 0;
        mtvec = 0; mscratch = 0; mepc = 0; mcause = 0; mtval = 0; instret = 0; cyc_off = 0;
    end endtask

    // ---------------------------------------------------------------- memory map
    function in_rom(input [31:0] a); in_rom = a < ROM_BYTES; endfunction
    function in_ram(input [31:0] a); in_ram = a >= 32'h2000_0000 && a < 32'h2000_0000 + RAM_BYTES; endfunction
    function in_dev(input [31:0] a); in_dev = (a >= 32'h0C00_0000 && a <= 32'h0FFF_FFFF) || (a >= 32'h4000_0000 && a <= 32'h4000_1FFF); endfunction
    function [31:0] word(input [31:0] a); word = in_rom(a) ? rom[a >> 2] : ram[(a - 32'h2000_0000) >> 2]; endfunction

    // ---------------------------------------------------------------- result of one instruction
    reg [31:0] ir, npc, val, ea, w, a, b, imm, tv;
    reg        trap, we, is_ld, is_st;
    reg [3:0]  tc;
    reg [4:0]  rd;
    reg [31:0] st_word; reg [3:0] st_mask;
    reg        ok, wr;
    reg [63:0] c64;
    integer    n;

    task raise(input [3:0] c, input [31:0] v); begin trap = 1; tc = c; tv = v; end endtask

    task csr_access(input [11:0] n, input dowr, input [1:0] op, input [31:0] src, input [63:0] cnt, input [1:0] lines);
        reg [31:0] old, nw; begin
        ok = 1; old = 0;
        if      (n == 12'h300) old = 32'h1800 | (mpie << 7) | (mie << 3);
        else if (n == 12'h301) old = 32'h4000_0100;
        else if (n == 12'h304) old = (en_e << 11) | (en_t << 7);
        else if (n == 12'h305) old = mtvec;
        else if (n == 12'h340) old = mscratch;
        else if (n == 12'h341) old = mepc;
        else if (n == 12'h342) old = mcause;
        else if (n == 12'h343) old = mtval;
        else if (n == 12'h344) old = (lines[1] << 11) | (lines[0] << 7);
        else if (n == 12'hB00 || n == 12'hC00) begin c64 = cnt + cyc_off; old = c64[31:0];  end
        else if (n == 12'hB80 || n == 12'hC80) begin c64 = cnt + cyc_off; old = c64[63:32]; end
        else if (n == 12'hB02 || n == 12'hC02) old = instret[31:0];
        else if (n == 12'hB82 || n == 12'hC82) old = instret[63:32];
        else if (n == 12'h310 || (n >= 12'hF11 && n <= 12'hF15)) old = 0;
        else if ((n >= 12'h323 && n <= 12'h33F) || (n >= 12'hB03 && n <= 12'hB1F) || (n >= 12'hB83 && n <= 12'hB9F)) old = 0;
        else ok = 0;
        if (dowr && n >= 12'hC00) ok = 0;
        val = old;
        if (ok && dowr) begin
            nw = op == 1 ? src : op == 2 ? old | src : old & ~src;
            case (n)
                12'h300: begin mie = nw[3]; mpie = nw[7]; end
                12'h304: begin en_t = nw[7]; en_e = nw[11]; end
                12'h305: mtvec = nw & 32'hFFFF_FFFD;
                12'h340: mscratch = nw;
                12'h341: mepc = nw & ~32'd3;
                12'h342: mcause = nw & 32'h8000_000F;
                12'h343: mtval = nw;
                12'hB00: begin c64 = cnt + cyc_off + 1; c64[31:0]  = nw; cyc_off = c64 - (cnt + 1); end
                12'hB80: begin c64 = cnt + cyc_off + 1; c64[63:32] = nw; cyc_off = c64 - (cnt + 1); end
                // instret is increased at the end of the instruction, hence the - 1
                12'hB02: begin c64 = instret + 1; c64[31:0]  = nw; instret = c64 - 1; end
                12'hB82: begin c64 = instret + 1; c64[63:32] = nw; instret = c64 - 1; end
                default: ;
            endcase
        end
    end endtask

    // raw = the word on the read data bus, only used for peripherals
    task execute(input [31:0] raw, input [63:0] cnt, input [1:0] lines); begin
        trap = 0; we = 0; is_ld = 0; is_st = 0; npc = pc + 4; val = 0; ir = 0; rd = 0;
        if (!in_rom(pc) && !in_ram(pc)) raise(1, pc);
        else begin
            ir = word(pc); rd = ir[11:7]; a = x[ir[19:15]]; b = x[ir[24:20]];
            imm = {{20{ir[31]}}, ir[31:20]};
            case (ir[6:0])
            7'h37: begin we = 1; val = ir & 32'hFFFF_F000; end
            7'h17: begin we = 1; val = pc + (ir & 32'hFFFF_F000); end
            7'h6F: begin we = 1; val = pc + 4;
                         npc = pc + {{12{ir[31]}}, ir[19:12], ir[20], ir[30:21], 1'b0};
                         if (npc[1]) raise(0, npc); end
            7'h67: if (ir[14:12] != 0) raise(2, ir);
                   else begin we = 1; val = pc + 4; npc = (a + imm) & ~32'd1; if (npc[1]) raise(0, npc); end
            7'h63: begin
                ok = 0;
                case (ir[14:12])
                    0: ok = a == b;  1: ok = a != b;
                    4: ok = $signed(a) < $signed(b);  5: ok = !($signed(a) < $signed(b));
                    6: ok = a < b;   7: ok = !(a < b);
                    default: raise(2, ir);
                endcase
                if (ok) begin npc = pc + {{20{ir[31]}}, ir[7], ir[30:25], ir[11:8], 1'b0}; if (npc[1]) raise(0, npc); end
            end
            7'h03: begin
                ea = a + imm; n = 1 << ir[13:12];
                if (ir[14:12] == 3 || ir[14:12] > 5) raise(2, ir);
                else if (ea % n != 0) raise(4, ea);
                else begin
                    is_ld = 1; we = 1;
                    if (!in_rom(ea) && !in_ram(ea) && !in_dev(ea)) raise(5, ea);
                    else begin
                        w = in_dev(ea) ? raw : word(ea);
                        for (k = 0; k < n; k = k + 1) val[8*k +: 8] = w[8*(ea[1:0]+k) +: 8];
                        if (!ir[14]) for (k = 8*n; k < 32; k = k + 1) val[k] = val[8*n-1];
                    end
                end
            end
            7'h23: begin
                ea = a + {{20{ir[31]}}, ir[31:25], ir[11:7]}; n = 1 << ir[13:12];
                if (ir[14:12] > 2) raise(2, ir);
                else if (ea % n != 0) raise(6, ea);
                else begin
                    is_st = 1; st_mask = 0; st_word = 0;
                    for (k = 0; k < n; k = k + 1) begin st_mask[ea[1:0]+k] = 1; st_word[8*(ea[1:0]+k) +: 8] = b[8*k +: 8]; end
                    if (!in_ram(ea) && !in_dev(ea)) raise(7, ea);
                    else if (in_ram(ea))
                        for (k = 0; k < 4; k = k + 1) if (st_mask[k]) ram[(ea - 32'h2000_0000) >> 2][8*k +: 8] = st_word[8*k +: 8];
                end
            end
            7'h13: begin
                we = 1;
                case (ir[14:12])
                    0: val = a + imm;
                    1: if (ir[31:25] != 0) raise(2, ir); else val = a << ir[24:20];
                    2: val = $signed(a) < $signed(imm);
                    3: val = a < imm;
                    4: val = a ^ imm;
                    5: if (ir[31:25] == 0) val = a >> ir[24:20];
                       else if (ir[31:25] == 7'h20) val = $signed(a) >>> ir[24:20];
                       else raise(2, ir);
                    6: val = a | imm;
                    7: val = a & imm;
                endcase
            end
            7'h33: begin
                we = 1;
                case ({ir[31:25], ir[14:12]})
                    10'h000: val = a + b;    10'h100: val = a - b;
                    10'h001: val = a << (b & 31);
                    10'h002: val = $signed(a) < $signed(b);   10'h003: val = a < b;
                    10'h004: val = a ^ b;
                    10'h005: val = a >> (b & 31);   10'h105: val = $signed(a) >>> (b & 31);
                    10'h006: val = a | b;    10'h007: val = a & b;
                    default: raise(2, ir);
                endcase
            end
            7'h0F: if (ir[14:12] > 1) raise(2, ir);
            7'h73:
                if      (ir == 32'h0000_0073) raise(11, 0);
                else if (ir == 32'h0010_0073) raise(3, pc);
                else if (ir == 32'h3020_0073) begin npc = mepc; mie = mpie; mpie = 1; end
                else if (ir == 32'h1050_0073) begin
                    checks = checks + 1;
                    if (!((lines[0] && en_t) || (lines[1] && en_e))) fail("WFI ended without an interrupt", lines, 0);
                end
                else if (ir[13:12] == 0) raise(2, ir);
                else begin
                    csr_access(ir[31:20], ir[13:12] == 1 || ir[19:15] != 0, ir[13:12], ir[14] ? {27'd0, ir[19:15]} : a, cnt, lines);
                    if (ok) we = 1; else raise(2, ir);
                end
            default: raise(2, ir);
            endcase
        end
    end endtask

    task enter_trap(input irq, input [3:0] c, input [31:0] v); begin
        mepc = pc; mcause = {irq, 27'd0, c}; mtval = v; mpie = mie; mie = 0;
        pc = (mtvec & ~32'd3) + ((irq && mtvec[0]) ? 4 * c : 0);
    end endtask

    // ---------------------------------------------------------------- called by the monitor
    // The core decides about interrupts when an instruction moves to EX. If an enabled interrupt
    // was pending at that time (dec), the instruction must not execute.
    task no_irq_due(input [1:0] dec); begin
        checks = checks + 1;
        if (mie && ((dec[0] && en_t) || (dec[1] && en_e))) fail("instruction executed, but an interrupt was due", dec, 0);
    end endtask

    // An instruction has left MEM without a fault
    task retired(input [31:0] d_pc, input [31:0] d_ir, input [31:0] raw, input [63:0] cnt, input [1:0] lines, input [1:0] dec); begin
        no_irq_due(dec);
        check("pc", d_pc, pc);
        execute(raw, cnt, lines);
        check("instruction word", d_ir, ir);
        if (trap) fail("instruction executed that must trap, cause", 32'hFFFF_FFFF, tc);
        if (rd == 0) we = 0;
        if (we) x[rd] = val;
        pc = npc; instret = instret + 1;
    end endtask

    // The core has entered the trap handler
    task trapped(input irq, input [3:0] code, input [31:0] epc, input [31:0] tval, input [1:0] lines); begin
        check("mepc", epc, pc);
        if (irq) begin
            checks = checks + 1;
            ir = 0;
            if (!mie) fail("interrupt taken while disabled", code, 0);
            check("interrupt number", code, (lines[1] && en_e) ? 11 : (lines[0] && en_t) ? 7 : 0);
            check("mtval", tval, 0);
            enter_trap(1, code, 0);
        end else begin
            no_irq_due(lines);
            execute(0, 0, 0);
            // a peripheral may refuse an access; the model cannot know that
            if (!trap && (is_ld || is_st) && in_dev(ea)) raise(is_ld ? 5 : 7, ea);
            if (!trap) fail("trap without a reason, cause", code, 32'hFFFF_FFFF);
            check("cause", code, tc);
            check("mtval", tval, tv);
            enter_trap(0, tc, tv);
        end
    end endtask
endmodule
