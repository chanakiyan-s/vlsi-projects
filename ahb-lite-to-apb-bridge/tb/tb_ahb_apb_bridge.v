`timescale 1ns/1ps
// =============================================================================
// Self-checking testbench. Runs the same tests on 10 configurations.
//  T1  reset values, every size and byte lane on every slave
//  T2  bad transfers: no slave, wrong size, misaligned. Nothing may reach APB
//  T3  PSLVERR: two-cycle ERROR, master cancels or goes on
//  T4  posted writes: order, late errors, first address kept, clear
//  T5  watchdog: slave that never answers, and one that answers just in time
//  T6  reset in the middle of transfers
//  T7  random traffic for PCLK = HCLK/1, /2, /3, /4 and an irregular pclken
//  T8  wait states and throughput, measured
// Options: +only=<config>  +stop (end at the first wrong output)
// =============================================================================
module cfg_run #(parameter ID = 0, NSLV = 4, SLV_AW = 12, LL = 0, POSTED = 1, TIMEOUT = 0, N = 2500) ();
    bridge_env #(.ID(ID), .NSLV(NSLV), .SLV_AW(SLV_AW), .LL(LL), .POSTED(POSTED), .TIMEOUT(TIMEOUT)) e ();
    integer s, k, m, r, bad, miss, a1, a2, b1, b2, c1, c2, n0;
    integer total_err = 0;

    task expect_true(input ok, input [8*60-1:0] what); begin
        e.checks = e.checks + 1;
        if (!ok) begin e.errors = e.errors + 1; $display("  ERROR %0s (config %0d, t = %0t)", what, ID, $time); end
    end endtask
    task knobs(input integer ratio, input integer w, input integer err, input integer hang, input integer clr); begin
        e.drain; e.ratio = ratio; e.max_w = w; e.p_err = err; e.p_hang = hang; e.p_clr = clr;
    end endtask

    task go; begin
        $display("--- config %0d: NSLV=%0d SLV_AW=%0d LOW_LATENCY=%0d POSTED=%0d TIMEOUT=%0d", ID, NSLV, SLV_AW, LL, POSTED, TIMEOUT);
        e.run = 1; e.reset;
        // T1
        for (r = 1; r <= 2; r = r + 1) begin
            knobs(r, 0, 0, 0, 0);
            for (s = 0; s < NSLV; s = s + 1) begin
                for (k = 0; k < 4; k = k + 1) begin e.write(e.sa(s, 16+k), 0, $urandom, k[0]); e.read(e.sa(s, 16), 2); end
                for (k = 0; k < 4; k = k + 2) begin e.write(e.sa(s, 20+k), 1, $urandom, k[1]); e.read(e.sa(s, 20+k), 1); end
                e.write(e.sa(s, 0), 2, $urandom, 1); e.write(e.sa(s, (1<<SLV_AW)-4), 2, $urandom, 0);
                e.read(e.sa(s, 0), 2); e.read(e.sa(s, (1<<SLV_AW)-4), 2);
            end
        end
        // T2: no APB transfer may appear
        e.drain; n0 = e.n_apb;
        for (s = NSLV; s < 16; s = s + 1) begin e.read(e.sa(s, 0), 2); e.write(e.sa(s, 4), 2, 7, 1); end
        for (k = 1; k < 4; k = k + 1) begin e.write(e.sa(0, k), 2, k, 1); e.read(e.sa(0, k), 2); end
        e.write(e.sa(0, 1), 1, 1, 0); e.read(e.sa(0, 3), 1); e.write(e.sa(0, 0), 3, 1, 1); e.read(e.sa(0, 0), 7);
        e.drain; expect_true(e.n_apb == n0, "a bad transfer reached the APB bus");
        // T3
        for (r = 0; r <= 100; r = r + 50) begin
            e.p_cancel = r; knobs(1, 1, 100, 0, 0);
            for (k = 0; k < 20; k = k + 1) begin e.read(e.sa(k % NSLV, 4*k), 2); e.write(e.sa(k % NSLV, 4*k), 2, k, 0); end
        end
        // T4
        knobs(1, 0, 0, 0, 0);
        for (k = 0; k < 20; k = k + 1) begin e.write(e.sa(0, 8), k % 3, $urandom, 1); e.read(e.sa(0, 8), 2); end
        knobs(2, 3, 100, 0, 0); e.reset;
        e.write(e.sa(0, 32), 2, 1, 1); e.write(e.sa(0, 36), 2, 2, 1); e.write(e.sa(NSLV-1, 40), 2, 3, 1); e.drain;
        if (POSTED != 0) expect_true(e.bwerr && e.bwerr_addr == e.sa(0, 32), "bwerr must keep the first address");
        else             expect_true(!e.bwerr, "bwerr without posted writes");
        knobs(1, 0, 0, 0, 100); e.drain; expect_true(!e.bwerr, "bwerr_clr does not clear");
        // T5
        if (TIMEOUT > 0) begin
            knobs(1, 0, 0, 100, 0);
            for (k = 0; k < 6; k = k + 1) begin e.read(e.sa(0, 4*k), 2); e.write(e.sa(0, 4*k), 2, k, k[0]); end
            knobs(2, TIMEOUT + 1, 0, 0, 0);
            for (k = 0; k < 60; k = k + 1) begin e.read(e.sa(0, 4*k), 2); e.write(e.sa(0, 4*k), 2, k, k[0]); end
        end
        // T6
        for (k = 0; k < 60; k = k + 1) begin
            e.drain; e.ratio = 1 + k % 3; e.max_w = 3; e.p_err = 30; e.p_clr = 0;
            fork : f
                e.random_traffic(30, 10, 10, 5, 50);
                begin repeat (5 + $urandom % 40) @(negedge e.hclk); disable f; end
            join
            e.reset;
            expect_true(e.hreadyout && !e.hresp && e.psel == 0 && !e.penable && !e.bwerr, "outputs after reset");
        end
        // T7
        for (r = 0; r <= 4; r = r + 1) begin
            e.p_cancel = 50; e.max_ow = 3;
            knobs(r, 0, 0, 0, 0);    e.random_traffic(N, 0, 0, 0, 50);       // fastest possible
            knobs(r, 3, 10, 2, 5);   e.random_traffic(N, 30, 20, 4, 50);     // a bit of everything
            knobs(r, 6, 40, 5, 30);  e.random_traffic(N, 10, 10, 10, 90);    // many errors
        end
        e.drain;
        // T8
        for (r = 1; r <= 4; r = r * 2) begin
            knobs(r, 0, 0, 0, 0);
            e.measure(0, 0, a1, a2); e.measure(1, 0, b1, b2); e.measure(1, 1, c1, c2);
            $display("  PCLK = HCLK/%0d   wait states: read %0d, write %0d, bufferable write %0d   clocks per transfer in a stream: %0d.%02d, %0d.%02d, %0d.%02d",
                r, a1, b1, c1, a2/100, a2%100, b2/100, b2%100, c2/100, c2%100);
        end
        // final memory
        bad = 0; for (k = 0; k < (1 << (SLV_AW+2)); k = k + 1) if (e.mem[k] !== e.shadow[k]) bad = bad + 1;
        expect_true(bad == 0, "slave memory differs from the reference");
        // coverage
        miss = 0;
        for (k = 0; k < e.NCOV; k = k + 1) if (e.cov[k] == 0) begin
            // goals that this configuration cannot reach (22: proved in formal/, p1_gap)
            if (!((k == 20 && TIMEOUT == 0) || (k == 22 && LL == 0 && POSTED == 0) || (k == 8 && NSLV == 16) || (POSTED == 0 && (k == 7 || k == 13 || k == 14 || k == 15 || k == 21 || k == 25)))) begin
                miss = miss + 1; $display("  ERROR never tested: %0s", e.cname[k]);
            end
        end
        e.errors = e.errors + miss;
        total_err = e.errors + e.u_ahbchk.errors + e.u_apbchk.errors;
        $display("  %0d AHB transfers, %0d APB transfers, %0d checks, %0d errors, %0d broken bus rules", e.n_xfer, e.n_apb, e.checks, e.errors, e.u_ahbchk.errors + e.u_apbchk.errors);
        e.run = 0;
    end endtask
endmodule

module tb_ahb_apb_bridge;
    cfg_run #(.ID(0)) c0 ();
    cfg_run #(.ID(1), .LL(1), .TIMEOUT(8)) c1 ();
    cfg_run #(.ID(2), .POSTED(0), .TIMEOUT(5)) c2 ();
    cfg_run #(.ID(3), .LL(1), .POSTED(0)) c3 ();
    cfg_run #(.ID(4), .NSLV(16), .TIMEOUT(1)) c4 ();
    cfg_run #(.ID(5), .NSLV(16), .SLV_AW(10), .LL(1)) c5 ();
    cfg_run #(.ID(6), .NSLV(2), .SLV_AW(8), .TIMEOUT(16)) c6 ();
    cfg_run #(.ID(7), .NSLV(3), .SLV_AW(16), .LL(1), .TIMEOUT(3)) c7 ();
    cfg_run #(.ID(8), .NSLV(1), .TIMEOUT(7)) c8 ();
    cfg_run #(.ID(9), .NSLV(11), .LL(1), .TIMEOUT(2)) c9 ();

    integer only = -1, errs = 0, nx = 0, na = 0, nc = 0, ncfg = 0;
`define RUN(i, u) if ((only < 0 || only == i) && !(errs != 0 && $test$plusargs("stop"))) begin \
        u.go; errs = errs + u.total_err; nx = nx + u.e.n_xfer; na = na + u.e.n_apb; nc = nc + u.e.checks; ncfg = ncfg + 1; end
    initial begin
        if (!$value$plusargs("only=%d", only)) only = -1;
        `RUN(0, c0) `RUN(1, c1) `RUN(2, c2) `RUN(3, c3) `RUN(4, c4)
        `RUN(5, c5) `RUN(6, c6) `RUN(7, c7) `RUN(8, c8) `RUN(9, c9)
        if (errs == 0) $display("\n*** ALL TESTS PASSED : %0d configurations, %0d AHB transfers, %0d APB transfers, %0d checks, 0 errors ***\n", ncfg, nx, na, nc);
        else           $display("\n*** TEST FAILED : %0d errors ***\n", errs);
        $finish;
    end
    // a hang must end as a failure
    initial begin #400_000_000 $display("  ERROR simulation did not finish\n*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
