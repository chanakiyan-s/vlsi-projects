// Self-checking testbench. Every instruction that leaves the reorder buffer is compared with
// the reference model: address, register, value, store, trap cause and trap value.
//   +seeds=N +first=S    random programs (default)
//   +timing=1            exact clock counts of short sequences
//   +hex=file +lat=L     run a compiled program with fixed memory latency, report clocks
//   +trace=1             print dispatch, issue, result and commit time of every instruction
`timescale 1ns/1ps
module tb_ooo_core;
    parameter ROB_AW = 4, ALU_RS = 4, MD_RS = 2, LSQ_AW = 3, LBUF = 4, CKPTS = 4, BHT_AW = 6, INORDER = 0;
    reg clk = 0, rst = 1;
    always #5 clk = ~clk;

    wire [31:0] imem_addr, dmem_addr, dmem_wdata, commit_pc, commit_data;
    reg  [31:0] imem_data, dmem_rdata;
    reg  imem_valid = 1, dmem_ready = 1, dmem_rvalid = 0;
    reg  [2:0] dmem_rid;
    wire dmem_valid, dmem_we, commit_valid, commit_we, trap_valid;
    wire [3:0] dmem_wstrb, trap_cause;
    wire [2:0] dmem_id;
    wire [4:0] commit_rd;
    ooo_core #(.ROB_AW(ROB_AW), .ALU_RS(ALU_RS), .MD_RS(MD_RS), .LSQ_AW(LSQ_AW), .LBUF(LBUF),
               .CKPTS(CKPTS), .BHT_AW(BHT_AW), .INORDER(INORDER)) dut (
        .clk(clk), .rst(rst), .imem_addr(imem_addr), .imem_data(imem_data), .imem_valid(imem_valid),
        .dmem_valid(dmem_valid), .dmem_ready(dmem_ready), .dmem_we(dmem_we), .dmem_addr(dmem_addr),
        .dmem_wdata(dmem_wdata), .dmem_wstrb(dmem_wstrb), .dmem_id(dmem_id),
        .dmem_rvalid(dmem_rvalid), .dmem_rid(dmem_rid), .dmem_rdata(dmem_rdata),
        .commit_valid(commit_valid), .commit_pc(commit_pc), .commit_we(commit_we), .commit_rd(commit_rd),
        .commit_data(commit_data), .trap_valid(trap_valid), .trap_cause(trap_cause));
    iss ref_m ();
    reg inv_on = 0;
    integer inv_errors, inv_checks;
    invariants #(.ROB_AW(ROB_AW), .ALU_RS(ALU_RS), .MD_RS(MD_RS), .LSQ_AW(LSQ_AW), .CKPTS(CKPTS), .LBUF(LBUF))
        u_inv (.clk(clk), .on(inv_on), .errors(inv_errors), .checks(inv_checks));

    integer errors = 0, checks = 0;
    task err(input string what, input [31:0] got, input [31:0] want);
        begin
            errors = errors + 1;
            if (errors <= 10) $display("  ERROR  %0s: got %h, expected %h (pc %h, instr %h, %0t)",
                                       what, got, want, ref_m.o_pc, ref_m.o_instr, $time);
        end
    endtask

    // ================================================================ memories
    reg [31:0] dm   [0:16383];
    reg [31:0] prog [0:16383];
    reg unified = 0;
    reg [31:0] code_mask = 32'hFFFC;
    reg [31:0] dev;
    always @(*) begin
        imem_data = unified ? dm[imem_addr[15:2]] : prog[(imem_addr & code_mask) >> 2];
        if (!imem_valid) imem_data = 32'hDEAD_BEEF;
    end
    // addresses above the 64 KB: a short list of written bytes, everything else reads a pattern
    reg [31:0] far_a [0:1023];
    reg [7:0]  far_d [0:1023];
    integer    far_n;
    function [7:0] pat(input [31:0] a);
        integer j;
        begin
            pat = a[9:2] ^ a[17:10] ^ {a[1:0], 6'h15};
            for (j = 0; j < far_n; j = j + 1) if (far_a[j] == a) pat = far_d[j];
        end
    endfunction

    integer lat = 1;             // 0: random latency, answers in random order
    integer cyc = 0;
    reg [7:0]  pend = 0;
    reg [31:0] pdata [0:7];
    integer    due [0:7];
    integer i, k, sel;
    // own random numbers (xorshift), so that every simulator runs the same programs
    reg [31:0] rseed = 1;
    function [31:0] rnd(input integer dummy);
        begin
            rseed = rseed ^ (rseed << 13); rseed = rseed ^ (rseed >> 17); rseed = rseed ^ (rseed << 5);
            rnd = rseed;
        end
    endfunction
    always @(posedge clk) if (rst) begin
        pend = 0; dmem_rvalid <= 0; dev = 0; far_n = 0;
    end else begin
        if (dmem_valid & dmem_ready) begin
            if (dmem_addr[1:0] != 0) err("unaligned memory address", dmem_addr, 0);
            if (dmem_we) begin
                for (i = 0; i < 4; i = i + 1) if (dmem_wstrb[i]) begin
                    if (dmem_addr < 32'h10000) dm[dmem_addr[15:2]][8*i +: 8] = dmem_wdata[8*i +: 8];
                    else if (!dmem_addr[31]) begin
                        far_a[far_n] = dmem_addr + i; far_d[far_n] = dmem_wdata[8*i +: 8]; far_n = far_n + 1;
                    end
                end
                if (dmem_addr[31])
                    dev = dev + (dmem_wdata & {{8{dmem_wstrb[3]}}, {8{dmem_wstrb[2]}}, {8{dmem_wstrb[1]}}, {8{dmem_wstrb[0]}}});
            end else begin
                if (pend[dmem_id]) err("request number used twice", dmem_id, 0);
                pend[dmem_id] = 1;
                due[dmem_id] = cyc + ((lat != 0) ? lat - 1 : (rnd(0) % 4 == 0) ? rnd(0) % 24 : rnd(0) % 3);
                if (dmem_addr[31]) begin pdata[dmem_id] = dev; dev = dev + 1; end    // reading has an effect
                else pdata[dmem_id] = (dmem_addr < 32'h10000) ? dm[dmem_addr[15:2]] :
                    {pat(dmem_addr + 3), pat(dmem_addr + 2), pat(dmem_addr + 1), pat(dmem_addr)};
            end
        end
        sel = -1;
        for (i = 0; i < 8; i = i + 1)
            if (pend[i] && due[i] <= cyc && (sel < 0 || due[i] < due[sel])) sel = i;
        dmem_rvalid <= (sel >= 0);
        dmem_rid    <= sel; dmem_rdata <= 32'hDEAD_BEEF;
        if (sel >= 0) begin dmem_rdata <= pdata[sel]; pend[sel] = 0; end
    end

    // ================================================================ lockstep comparison
    integer steps = 0, retired = 0, idle = 0, traps = 0, cur_lat;
    reg running = 0, ended = 0;
    reg [31:0] result;
    // coverage: situations that must have happened
    integer c_kill = 0, c_late = 0, c_fwd = 0, c_wait = 0, c_pass = 0, c_ooo = 0, c_dead = 0, c_robfull = 0,
            c_ckfull = 0, c_killcom = 0, c_buswait = 0, c_dev = 0, c_trapkill = 0, c_mulkill = 0, c_divkill = 0,
            c_retag = 0, c_lsqfull = 0, c_csr = 0, c_br = 0, c_unk = 0;
    integer c_cause [0:15];
    initial for (k = 0; k < 16; k = k + 1) c_cause[k] = 0;
    integer dcount [0:7];
    always @(posedge clk) begin
        cyc = cyc + 1;
        if (running) begin
            tracer;
            if (commit_valid & trap_valid) err("commit and trap together", 1, 0);
            if (commit_valid | trap_valid) begin
                ref_m.step(dut.com_value);
                steps = steps + 1; idle = 0; checks = checks + 1;
                if (dut.com_pc !== ref_m.o_pc) err("pc", dut.com_pc, ref_m.o_pc);
                if (trap_valid !== ref_m.o_trap) err("trap", trap_valid, ref_m.o_trap);
                else if (trap_valid) begin
                    traps = traps + 1; c_cause[trap_cause] = c_cause[trap_cause] + 1;
                    if (trap_cause !== ref_m.o_cause) err("trap cause", trap_cause, ref_m.o_cause);
                    if (dut.com_value !== ref_m.o_tval) err("trap value", dut.com_value, ref_m.o_tval);
                end else begin
                    retired = retired + 1;
                    if (commit_we !== ref_m.o_we) err("register write", commit_we, ref_m.o_we);
                    if (commit_we && commit_rd !== ref_m.o_rd) err("register number", commit_rd, ref_m.o_rd);
                    if (commit_we && commit_data !== ref_m.o_val) err("register value", commit_data, ref_m.o_val);
                    if (ref_m.o_isbr) begin
                        c_br = c_br + 1;
                        if (dut.com_taken !== ref_m.o_taken) err("branch direction for training", dut.com_taken, ref_m.o_taken);
                    end
                    if (ref_m.o_instr[6:0] == 7'h73) c_csr = c_csr + 1;
                    if (ref_m.o_load & ref_m.o_addr[31]) c_dev = c_dev + 1;
                    if (ref_m.o_store && ref_m.o_addr == 32'h8000_1000) begin ended = 1; result = ref_m.o_sdata; end
                end
            end else begin
                idle = idle + 1;
                if (idle == 3000) begin err("no commit for 3000 clocks", dut.com_pc, ref_m.pc); running = 0; end
            end
            // a store may reach memory only in the clock of its commit
            if ((dmem_valid & dmem_we & dmem_ready) !== (commit_valid & ref_m.o_store))
                err("store at the wrong time", dmem_valid & dmem_we, ref_m.o_store);
            else if (dmem_valid & dmem_we & dmem_ready) begin
                if (dmem_addr !== {ref_m.o_addr[31:2], 2'b00}) err("store address", dmem_addr, ref_m.o_addr);
                if (dmem_wstrb !== ref_m.o_strb) err("store byte enables", dmem_wstrb, ref_m.o_strb);
                for (k = 0; k < 4; k = k + 1) if (ref_m.o_strb[k] && dmem_wdata[8*k +: 8] !== ref_m.o_sdata[8*k +: 8])
                    err("store data", dmem_wdata, ref_m.o_sdata);
            end
            // coverage
            if (dut.kill) begin
                c_kill = c_kill + 1;
                if (dut.com_we) c_killcom = c_killcom + 1;
                if (dut.u_mul.x1 & dut.u_mul.v1 | dut.u_mul.x2 & dut.u_mul.v2) c_mulkill = c_mulkill + 1;
                if (dut.u_div.busy & dut.u_div.kill_run) c_divkill = c_divkill + 1;
            end
            if (dut.com_late) c_late = c_late + 1;
            if (trap_valid & |dut.u_lsq.lb_busy) c_trapkill = c_trapkill + 1;
            if (dut.u_lsq.sel_v & dut.u_lsq.sel_fwd) c_fwd = c_fwd + 1;
            if (dut.u_lsq.hit & ~(dut.u_lsq.whole & dut.u_lsq.hrdy)) c_wait = c_wait + 1;
            if (dut.u_lsq.ld_sent & dut.u_lsq.is_st[dut.u_lsq.hd]) c_pass = c_pass + 1;
            if (dut.u_lsq.unknown) c_unk = c_unk + 1;
            if (dut.cdb_valid & dut.cdb_tag != dut.head_tag) c_ooo = c_ooo + 1;
            if (dmem_rvalid & dut.u_lsq.lb_dead[dmem_rid]) c_dead = c_dead + 1;
            if (dut.rob_full) c_robfull = c_robfull + 1;
            if (dut.ib_valid & dut.is_br & dut.ck_full & CKPTS != 0) c_ckfull = c_ckfull + 1;
            if (dut.ib_valid & dut.is_mem & dut.lsq_full) c_lsqfull = c_lsqfull + 1;
            if (dut.ld_v & (dut.mul_v | dut.div_v) | dut.mul_v & dut.div_v) c_buswait = c_buswait + 1;
        end
    end

    // random stalls of both memories
    integer istall = 0, dstall = 0;
    always @(posedge clk) begin
        imem_valid <= !(istall != 0 && rnd(0) % 100 < istall);
        dmem_ready <= !(dstall != 0 && rnd(0) % 100 < dstall);
    end

    task start;
        begin
            rst = 1; running = 0; inv_on = 0; idle = 0; steps = 0; retired = 0; ended = 0; tn = 0;
            repeat (2) @(negedge clk);
            ref_m.reset; ref_m.unified = unified; ref_m.code_mask = code_mask;
            for (k = 0; k < 16384; k = k + 1) begin
                {ref_m.m[4*k+3], ref_m.m[4*k+2], ref_m.m[4*k+1], ref_m.m[4*k]} = dm[k];
                ref_m.code[k] = prog[k];
            end
            @(negedge clk) rst = 0; running = 1; inv_on = 1;
        end
    endtask
    task finish_program;             // final state: registers and memory
        integer j;
        begin
            running = 0; inv_on = 0;
            for (j = 0; j < 32; j = j + 1) begin
                checks = checks + 1;
                if (dut.u_rf.x[j] !== ref_m.x[j]) err("final register", dut.u_rf.x[j], ref_m.x[j]);
            end
            for (j = 0; j < 16384; j = j + 1)
                if (dm[j] !== {ref_m.m[4*j+3], ref_m.m[4*j+2], ref_m.m[4*j+1], ref_m.m[4*j]})
                    err("final memory", dm[j], {ref_m.m[4*j+3], ref_m.m[4*j+2], ref_m.m[4*j+1], ref_m.m[4*j]});
        end
    endtask

    `include "encode.vh"
    `include "random_program.vh"
    `include "trace.vh"
    `include "timing_tests.vh"

    integer seeds, first, s, t_on, trace_on, n0, max_steps;
    reg [8*200-1:0] hex;
    initial begin
        if (!$value$plusargs("seeds=%d", seeds)) seeds = 20;
        if (!$value$plusargs("first=%d", first)) first = 1;
        if (!$value$plusargs("timing=%d", t_on)) t_on = 0;
        if (!$value$plusargs("steps=%d", max_steps)) max_steps = 1500;
        if (!$value$plusargs("trace=%d", trace_on)) trace_on = 0;
        if ($test$plusargs("vcd")) begin $dumpfile("sim/ooo.vcd"); $dumpvars(0, tb_ooo_core); end
        if (t_on != 0) timing_tests;
        else if (trace_on != 0) trace_demo;
        else if ($value$plusargs("hex=%s", hex)) begin
            if (!$value$plusargs("lat=%d", lat)) lat = 1;
            for (k = 0; k < 16384; k = k + 1) dm[k] = 0;
            $readmemh(hex, dm);
            unified = 1; start; n0 = cyc;
            while (!ended && running && errors == 0) @(posedge clk);
            $display("RESULT %h instructions %0d clocks %0d IPC %0d.%03d mispredicts %0d branches %0d", result, retired, cyc - n0,
                     retired / (cyc - n0), (retired * 1000 / (cyc - n0)) % 1000, c_kill + c_late, c_br);
            @(negedge clk); finish_program;
        end else begin
            for (s = first; s < first + seeds && errors + inv_errors < 10; s = s + 1) begin
                rseed = s * 7919 + 13;
                gen_program(s);
                start;
                while (running && steps < max_steps) @(posedge clk);
                @(negedge clk);
                finish_program;
            end
            if (seeds >= 100) coverage_report;
        end
        errors = errors + inv_errors;
        $display("%0d checks against the reference model, %0d invariant checks, %0d errors", checks, inv_checks, errors);
        if (errors == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end

    task need(input string name, input integer n, input integer must);
        begin
            $display("    %-44s %0d%s", name, n, (must != 0 && n == 0) ? "   <-- never happened" : "");
            if (must != 0 && n == 0) errors = errors + 1;
        end
    endtask
    task coverage_report;
        begin
            $display("  coverage:");
            need("branches committed", c_br, 1);
            need("mispredictions, recovered at once", c_kill, CKPTS != 0);
            need("mispredictions, recovered at commit", c_late, CKPTS == 0);
            need("recovery and register commit in one clock", c_killcom, CKPTS != 0);
            need("squashed inside the multiplier", c_mulkill, CKPTS != 0 && INORDER == 0 && ROB_AW > 2);
            need("squashed inside the divider", c_divkill, CKPTS != 0 && INORDER == 0 && ROB_AW > 2);
            need("result while an older one is unfinished", c_ooo, 1);
            need("load took its data from a store", c_fwd, 1);
            need("load waited for a store", c_wait, 1);
            need("load passed an older store", c_pass, 1);
            need("load held back by an unknown address", c_unk, INORDER == 0);
            need("answer for a squashed load dropped", c_dead, 1);
            need("trap while loads are on their way", c_trapkill, 1);
            need("device reads", c_dev, 1);
            need("reorder buffer full", c_robfull, 1);
            need("load/store queue full", c_lsqfull, ROB_AW > LSQ_AW);
            // unresolved branches wait in the integer stations: with fewer stations than
            // checkpoints, the checkpoints can never run out
            need("no checkpoint free", c_ckfull, CKPTS != 0 && CKPTS < ALU_RS && ROB_AW > 2);
            need("two units want the bus", c_buswait, 1);
            need("CSR, MRET", c_csr, 1);
            need("trap: misaligned jump", c_cause[0], 1);
            need("trap: illegal instruction", c_cause[2], 1);
            need("trap: EBREAK", c_cause[3], 1);
            need("trap: misaligned load", c_cause[4], 1);
            need("trap: misaligned store", c_cause[6], 1);
            need("trap: ECALL", c_cause[11], 1);
        end
    endtask
endmodule
