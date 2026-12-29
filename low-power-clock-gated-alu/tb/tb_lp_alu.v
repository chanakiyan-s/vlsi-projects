`timescale 1ns/1ps
// =============================================================================
// Self-checking testbench for the low-power ALU
//  T1  every op with every pair of corner operands
//  T2  random ops, full speed
//  T3  random ops, random gaps and random back-pressure
//  T4  no multiplies / rare multiplies / only multiplies (sleep and wake-up)
//  T5  sleep_en low: the multiplier must stay on
//  T6  scan_en: all gated clocks run
//  T7  reset in the middle of traffic, awake and asleep. Very short resets with
//      an immediate wake-up request, while the supply is still going down
//  T8  W=4 and W=8: every op with every operand pair
// The checks that never stop (results, exact handshake timing, one gated clock
// pulse per load, isolation, power sequence) are in alu_env.v.
// =============================================================================
module tb_lp_alu;
    parameter QUICK = 0;            // 1: shorter, used by the bug injection script
    localparam NC = 11;
    localparam NR = QUICK ? 600 : 6000;
    integer c_err [0:NC-1], c_chk [0:NC-1], c_ops [0:NC-1]; reg [NC-1:0] fin = 0;
    integer s_sleep = 0, s_wake = 0, s_turn = 0, s_stale = 0, s_perr = 0;

    `define CFG(IDX, W_, G_, I_, P_, IDL_) \
    alu_env #(.W(W_), .GATE(G_), .ISO(I_), .PG(P_), .IDLE(IDL_)) e``IDX (); \
    initial begin : r``IDX \
        integer k; \
        e``IDX.reset; \
        e``IDX.run(1296, 8, 8, 4); \
        e``IDX.run(NR, 8, 8, 0); \
        e``IDX.run(NR, 4, 5, 0); e``IDX.run(NR/2, 8, 2, 0); e``IDX.run(NR/2, 1, 8, 0); \
        e``IDX.run(NR, 8, 8, 1); e``IDX.run(NR, 7, 7, 2); e``IDX.run(NR/2, 3, 8, 2); e``IDX.run(NR/2, 1, 6, 3); \
        for (k = 1; k < 60; k = k + 1) begin e``IDX.run(1, 8, 8, 3); repeat (k) @(posedge e``IDX.clk); end \
        #1 e``IDX.sleep_en = 0; repeat (60) @(posedge e``IDX.clk); #2 \
        if (!e``IDX.pwr_en) e``IDX.perr("asleep although sleep_en is 0"); \
        k = e``IDX.sleeps; e``IDX.run(300, 1, 8, 1); e``IDX.run(300, 6, 6, 0); \
        if (k != e``IDX.sleeps) e``IDX.perr("went to sleep although sleep_en is 0"); \
        @(negedge e``IDX.clk) e``IDX.scan_en = 1; repeat (50) @(posedge e``IDX.clk); \
        @(negedge e``IDX.clk) e``IDX.scan_en = 0; e``IDX.reset; \
        for (k = 0; k < 20; k = k + 1) begin \
            repeat (60) @(posedge e``IDX.clk); #3 e``IDX.rst_n = 0; #10 e``IDX.rst_n = 1; \
        end \
        repeat (60) @(posedge e``IDX.clk); #2 e``IDX.run(50, 8, 8, 3); \
        e``IDX.sleep_en = 1; e``IDX.reset; \
        for (k = 0; k < 25; k = k + 1) begin \
            e``IDX.p_in = 7; e``IDX.p_out = 5; e``IDX.omode = k % 4; e``IDX.feed = 1000; \
            repeat (5 + 7*k) @(posedge e``IDX.clk); e``IDX.reset; e``IDX.run(20, 8, 8, 0); \
        end \
        if (W_ == 4) e``IDX.run(16*256, 8, 8, 5); \
        if (W_ == 8 && !QUICK) e``IDX.run(16*65536, 8, 8, 5); \
        for (k = 0; k < 16; k = k + 1) if (e``IDX.opcnt[k] < 50) e``IDX.err("coverage: op hardly used"); \
        if (e``IDX.n_stall < 50) e``IDX.err("coverage: no stalls"); \
        if (e``IDX.PGE && (e``IDX.sleeps < 20 || e``IDX.wakes < 20 || e``IDX.turnbacks < 1 || e``IDX.stale < 1)) \
            e``IDX.perr("coverage: power states"); \
        if (!e``IDX.PGE && !e``IDX.pwr_en) e``IDX.perr("power switched off without PG"); \
        c_err[IDX] = e``IDX.errors; c_chk[IDX] = e``IDX.checks; c_ops[IDX] = e``IDX.n_out; \
        s_perr = s_perr + e``IDX.perrors; s_sleep = s_sleep + e``IDX.sleeps; s_wake = s_wake + e``IDX.wakes; \
        s_turn = s_turn + e``IDX.turnbacks; s_stale = s_stale + e``IDX.stale; \
        $display("[W=%2d GATE=%0d ISO=%0d PG=%0d IDLE=%2d] %8d ops, %8d checks, %5d sleeps, %0d errors", \
            W_, G_, I_, P_, IDL_, e``IDX.n_out, e``IDX.checks, e``IDX.sleeps, e``IDX.errors); \
        fin[IDX] = 1; e``IDX.halt = 1; \
    end

    `CFG(0, 32, 0, 0, 0, 16)
    `CFG(1, 32, 1, 0, 0, 16)
    `CFG(2, 32, 1, 1, 0, 16)
    `CFG(3, 32, 1, 2, 0, 16)
    `CFG(4, 32, 1, 2, 1, 16)
    `CFG(5, 32, 0, 1, 0, 16)
    `CFG(6, 32, 0, 2, 0, 16)
    `CFG(7,  4, 1, 2, 1,  1)
    `CFG(8,  8, 1, 2, 1,  5)
    `CFG(9, 16, 1, 1, 0,  3)
    `CFG(10,64, 1, 2, 1, 33)

    integer i, te = 0, tc = 0, tops = 0;
    initial begin
// waveform: single multiplies with growing gaps, until the multiplier sleeps in between
        wait (e4.omode == 3 && e4.p_in == 8);
        if ($test$plusargs("vcd")) begin $dumpfile("sim/lp_alu.vcd"); $dumpvars(0, e4); #15000 $dumpoff; end
    end
    initial begin
        wait (&fin);
        for (i = 0; i < NC; i = i + 1) begin te = te + c_err[i]; tc = tc + c_chk[i]; tops = tops + c_ops[i]; end
        $display("[COV] %0d sleeps, %0d wake-ups, %0d turned back while isolating, %0d requests before the old supply was gone",
                 s_sleep, s_wake, s_turn, s_stale);
        if (te != 0) $display("[SUM] %0d function errors, %0d power errors", te - s_perr, s_perr);
        if (te == 0) $display("\n*** ALL TESTS PASSED : %0d operations, %0d checks, %0d configurations, 0 errors ***\n", tops, tc, NC);
        else         $display("\n*** TEST FAILED : %0d errors ***\n", te);
        $finish;
    end
    initial begin #40_000_000 $display("*** TEST FAILED : TIMEOUT, finished %b ***", fin); $finish; end
endmodule
