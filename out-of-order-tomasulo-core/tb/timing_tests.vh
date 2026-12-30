    // Exact clock counts, worked out by hand from the block diagram, not copied from a run.
    // A scheduler that waits too long still gives correct results. Only these tests see it.
    task tcheck(input string what, input integer got, input integer want);
        begin
            checks = checks + 1;
            $display("  %-66s %4d  %s", what, got, (got == want) ? "ok" : "WRONG");
            if (got != want) begin errors = errors + 1; $display("  ERROR  expected %0d", want); end
        end
    endtask
    integer j, bad_gap;
    task timing_tests;
        begin
            begin_seq(1);
            for (j = 0; j < 30; j = j + 1) put(ADDI(10 + j % 8, 1, j));
            run_seq(60); bad_gap = 0;
            for (j = 0; j < 29; j = j + 1) if (tC[tb0+j+1] - tC[tb0+j] != 1) bad_gap = bad_gap + 1;
            tcheck("independent ADDI: dispatch to issue", tS[tb0] - tD[tb0], 1);
            tcheck("independent ADDI: dispatch to commit", tC[tb0] - tD[tb0], 2);
            tcheck("30 independent ADDI: gaps in the commit stream", bad_gap, 0);

            begin_seq(1);
            for (j = 0; j < 30; j = j + 1) put(ADDI(10, 10, 1));
            run_seq(60); bad_gap = 0;
            for (j = 0; j < 29; j = j + 1) if (tS[tb0+j+1] - tS[tb0+j] != 1) bad_gap = bad_gap + 1;
            tcheck("30 dependent ADDI: gaps in the issue stream", bad_gap, 0);

            begin_seq(1);
            put(DIV(10, 1, 2)); put(ADD(11, 10, 1)); put(ADDI(10, 0, 3)); put(ADD(12, 10, 10)); put(DIV(13, 2, 1));
            for (j = 0; j < 20; j = j + 1) put(NOP);
            run_seq(120);
            tcheck("DIV: issue to result", tW[tb0] - tS[tb0], 33);
            tcheck("consumer of DIV: issue after its result", tS[tb0+1] - tW[tb0], 1);
            tcheck("write after write: x10 = 3 does not wait for DIV", tS[tb0+2] - tD[tb0+2], 1);
            tcheck("consumer of the new x10 does not wait either", tS[tb0+3] - tS[tb0+2], 1);
            tcheck("second DIV waits until the divider is free", tS[tb0+4] - tW[tb0], 1);
            tcheck("DIV commits one clock after its result", tC[tb0] - tW[tb0], 1);
            tcheck("finished instructions behind it commit one per clock", tC[tb0+3] - tC[tb0+1], 2);
            tcheck("16 entries: number 17 enters one clock after DIV has left", tD[tb0+16] - tC[tb0], 1);

            begin_seq(1);
            put(DIV(10, 1, 2)); for (j = 0; j < 4; j = j + 1) put(ADDI(11 + j, 10, j));
            run_seq(80); bad_gap = 0;
            for (j = 1; j < 5; j = j + 1) if (tS[tb0+j] - tW[tb0] != j) bad_gap = bad_gap + 1;
            tcheck("4 wait for one DIV: issued out of age order", bad_gap, 0);

            begin_seq(1);
            for (j = 0; j < 4; j = j + 1) put(MUL(10 + j, 1, 2));
            put(MUL(14, 13, 13)); put(ADD(15, 14, 0));
            run_seq(60);
            tcheck("MUL: issue to result", tW[tb0] - tS[tb0], 3);
            tcheck("4 independent MUL: last result after the first", tW[tb0+3] - tW[tb0], 3);
            tcheck("dependent MUL: issue after the result it needs", tS[tb0+4] - tW[tb0+3], 1);

            begin_seq(1);
            put(LD(2, 10, 4, 0)); put(ADD(11, 10, 10));
            run_seq(60);
            tcheck("load, memory latency 1: dispatch to result", tW[tb0] - tD[tb0], 4);
            tcheck("consumer of the load: issue after its result", tS[tb0+1] - tW[tb0], 1);
            begin_seq(10);
            for (j = 0; j < 5; j = j + 1) put(LD(2, 10 + j, 4, 4 * j));
            run_seq(60);
            tcheck("load, memory latency 10: dispatch to result", tW[tb0] - tD[tb0], 13);
            tcheck("4 loads overlap: fourth result after the first", tW[tb0+3] - tW[tb0], 3);
            tcheck("fifth load waits for a free request buffer", tW[tb0+4] - tW[tb0], 11);

            begin_seq(10);
            put(ST(2, 1, 4, 0)); put(LD(2, 10, 4, 0));
            run_seq(60);
            tcheck("load takes the data of a store: dispatch to result", tW[tb0+1] - tD[tb0+1], 3);

            begin_seq(1);
            put(DIV(10, 1, 2)); put(ST(2, 10, 4, 0)); put(LD(2, 11, 4, 4)); put(LD(2, 12, 4, 0));
            run_seq(80);
            tcheck("load passes a store whose data is late", tW[tb0+2] - tD[tb0+2], 4);
            tcheck("load of the same address: after the data of the store", tW[tb0+3] - tW[tb0], 2);

            begin_seq(1);
            put(DIV(10, 1, 2)); put(ST(2, 1, 10, 2)); put(LD(2, 11, 4, 4));
            run_seq(80);
            // bus at t, store address at t+1, load request at t+2, answer t+3, result t+4
            tcheck("load waits for the unknown address of a store", tW[tb0+2] - tW[tb0], 4);

            begin_seq(1);
            put(ST(0, 1, 4, 1)); put(LD(2, 11, 4, 0));
            run_seq(60);
            // the store commits at t, request at t+1, answer t+2, result t+3
            tcheck("load needs a store byte and memory bytes: after the commit", tW[tb0+1] - tC[tb0], 3);

            begin_seq(1);
            put(DIV(10, 1, 2)); put(BR(0, 0, 0, 12)); put(ADDI(11, 0, 1)); put(ADDI(12, 0, 2)); put(ADDI(13, 0, 3));
            run_seq(80);
            // The wrong instruction stands in dispatch when the branch issues, and is stopped there
            tcheck("mispredicted branch: issue to dispatch of the right path", tD[tb0+2] - tS[tb0+1], 2);
            tcheck("the dispatched instruction is the branch target", tP[tb0+2] - tP[tb0+1], 12);
            tcheck("recovery did not wait for the older DIV", (tD[tb0+2] < tW[tb0]) ? 1 : 0, 1);

            begin_seq(1);
            put(MUL(10, 1, 2)); put(BR(1, 10, 0, 40)); for (j = 0; j < 20; j = j + 1) put(ADDI(11, 11, 1));
            run_seq(80);
            // MUL dispatched at t, result t+4, branch issues t+5; dispatched in t+2, t+3, t+4: 3
            tcheck("branch waits for a MUL: wrong instructions squashed", tX[tb0+2] + tX[tb0+3] + tX[tb0+4] + tX[tb0+5], 3);
            tcheck("right path starts 2 clocks after the branch issues", tD[tb0+5] - tS[tb0+1], 2);
            tcheck("squashed instructions left no trace in x11: 20 - 9 skipped", dut.u_rf.x[11], 11);

            begin_seq(1);
            put(BR(1, 0, 0, 12)); put(NOP); put(JAL(10, 8)); put(NOP); put(NOP); put(AUIPC(10, 0)); put(JALR(0, 10, 12)); put(NOP); put(NOP);
            run_seq(60);
            tcheck("branch, right guess: next dispatch", tD[tb0+1] - tD[tb0], 1);
            tcheck("JAL: next dispatch", tD[tb0+3] - tD[tb0+2], 1);
            tcheck("JALR: next dispatch", tD[tb0+6] - tD[tb0+5], 3);

            begin_seq(1);
            put(ADDI(10, 0, 20)); put(NOP); put(NOP); put(ADDI(10, 10, -1)); put(BR(1, 10, 0, -12));
            run_seq(150); bad_gap = 0;
            for (j = 0; j < 96; j = j + 1) if (tD[tb0+j+1] - tD[tb0+j] != 1) bad_gap = bad_gap + 1;
            // wrong only at the first pass (counter starts at "not taken") and at the exit
            tcheck("loop with 20 passes: mispredictions", bad_gap, 2);

            begin_seq(1);
            put(DIV(10, 1, 2)); put(CSR(1, 0, 12'h340, 1)); put(NOP); put(ECALL); put(NOP);
            prog[4] = NOP;
            run_seq(80);
            tcheck("CSR instruction waits until the core is empty", tD[tb0+1] - tC[tb0], 1);
            tcheck("trap at commit: first handler instruction dispatched", tD[tb0+5] - tC[tb0+3], 2);
        end
    endtask
