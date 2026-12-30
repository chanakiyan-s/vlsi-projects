    // Remembers when each instruction was dispatched, issued, produced its result and committed
    localparam TN = 4096;
    integer tn = 0;
    integer tD [0:TN-1], tS [0:TN-1], tW [0:TN-1], tC [0:TN-1];
    reg     tX [0:TN-1];                 // squashed
    reg [31:0] tI [0:TN-1], tP [0:TN-1];
    integer seq_of [0:255];
    integer tz;
    task tracer;
        begin
            if (dut.int_valid) tS[seq_of[dut.int_tag]] = cyc;
            if (dut.md_valid)  tS[seq_of[dut.md_tag]]  = cyc;
            if (dut.u_lsq.ag_v) tS[seq_of[dut.u_lsq.tag[dut.u_lsq.ag_i]]] = cyc;     // address
            if (dut.cdb_valid) tW[seq_of[dut.cdb_tag]] = cyc;
            if (dut.res_valid) tW[seq_of[dut.int_tag]] = cyc;
            if (dut.st_v)      tW[seq_of[dut.st_t]] = cyc;
            if (commit_valid | trap_valid) tC[seq_of[dut.head_tag]] = cyc;
            if (dut.kill)
                for (tz = seq_of[dut.kill_tag] + 1; tz < tn; tz = tz + 1) tX[tz] = 1;
            if (dut.flush)
                for (tz = seq_of[dut.head_tag] + 1; tz < tn; tz = tz + 1) tX[tz] = 1;
            if (dut.disp & tn < TN) begin
                seq_of[dut.new_tag] = tn;
                tD[tn] = cyc; tS[tn] = 0; tW[tn] = 0; tC[tn] = 0; tX[tn] = 0;
                tI[tn] = dut.ib_instr; tP[tn] = dut.ib_pc;
                tn = tn + 1;
            end
        end
    endtask

    integer tb0, te;
    task begin_seq(input integer latency);     // a short program at address 0x40, no stalls
        begin
            unified = 0; code_mask = 32'hFFC; lat = latency; istall = 0; dstall = 0;
            for (tz = 0; tz < 1024; tz = tz + 1) prog[tz] = NOP;
            for (tz = 0; tz < 16384; tz = tz + 1) dm[tz] = 100 + tz;
            prog[0] = JAL(0, 64);
            prog[4] = JAL(0, 0);
            pp = 16;
            put(ADDI(1, 0, 100)); put(ADDI(2, 0, 7)); put(ADDI(3, 0, 5));
            put(ADDI(4, 0, 64)); put(ADDI(5, 0, 0)); put(CSR(2, 0, 12'h340, 0));    // CSR: empty the core
        end
    endtask
    task run_seq(input integer clocks);
        begin
            start;
            repeat (clocks) @(posedge clk);
            @(negedge clk) running = 0; inv_on = 0;
            tb0 = 7;                           // number of the first instruction after the setup
        end
    endtask
    task num(input integer v);
        if (v == 0) $write("       - |"); else $write("%8d |", v - tD[tb0] + 1);
    endtask
    task show(input string text);              // instructions in the order of their dispatch
        begin
            $write("  %-20s |", text);
            num(tD[tb0+te]); num(tS[tb0+te]); num(tW[tb0+te]); num(tC[tb0+te]);
            if (tX[tb0+te]) $write(" squashed");
            $write("\n");
            te = te + 1;
        end
    endtask
    task trace_demo;
        begin
            begin_seq(3);
            put(LD(2, 6, 4, 0)); put(DIV(7, 1, 2)); put(ADD(8, 6, 6)); put(ADDI(6, 0, 1));
            put(ADD(10, 6, 2)); put(MUL(11, 10, 3)); put(ST(2, 7, 4, 4)); put(LD(2, 12, 4, 8));
            put(BR(1, 11, 0, 20)); put(ADDI(13, 0, 1)); put(ADDI(14, 0, 2)); put(NOP); put(NOP); put(ADDI(15, 11, 1));
            run_seq(80);
            te = 0;
            $display("  %-20s |%8s |%8s |%8s |%8s |", "Instruction", "Dispatch", "Issue", "Result", "Commit");
            show("lw   x6, 0(x4)"); show("div  x7, x1, x2"); show("add  x8, x6, x6"); show("addi x6, x0, 1");
            show("add  x10, x6, x2"); show("mul  x11, x10, x3"); show("sw   x7, 4(x4)"); show("lw   x12, 8(x4)");
            show("bne  x11, x0, L"); show("addi x13, x0, 1");
            while (tX[tb0+te]) show("  (wrong path)");
            show("L: addi x15, x11, 1");
        end
    endtask
