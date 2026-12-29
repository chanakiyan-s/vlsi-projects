`timescale 1ns/1ps
// =============================================================================
// Self-checking testbench. Runs the same tests on 10 configurations.
//  T1  registers: reset values, read back, unused bits, reserved and illegal addresses
//  T2  every source reaches every context with the right ID
//  T3  order of claims: highest priority first, equal priorities by ID, priority 0 never
//  T4  the threshold masks eip but not the claim
//  T5  level lines: no storm while in service, new request if still high, fall while pending
//  T6  edge lines: long pulses, counted edges, full counter
//  T7  completion: wrong ID, disabled source, other context
//  T8  two harts race for one interrupt
//  T9  nested interrupt handlers that use the threshold
//  T10 random software and random lines, with resets in between
//  T11 latency, measured
// The expected values of T1 to T9 are written by hand from the specification. In addition, the
// model in plic_env.v checks every output on every clock of all tests.
// Options: +only=<config>  +stop (end at the first wrong output)  +n=<random steps>
// =============================================================================
module cfg_run #(parameter ID = 0, NSRC = 31, NCTX = 2, PRIO_W = 3, PIPE = 1, SYNC = 2, CNT_W = 2,
                 parameter [1023:0] EDGE_SRC = 0, parameter N = 15000) ();
    plic_env #(.ID(ID), .NSRC(NSRC), .NCTX(NCTX), .PRIO_W(PRIO_W), .PIPE(PIPE), .SYNC(SYNC), .CNT_W(CNT_W), .EDGE_SRC(EDGE_SRC)) e ();
    localparam TOP = (1 << PRIO_W) - 1, MAXW = (1 << CNT_W) - 1, SET = SYNC + PIPE + 5;
    integer total_err = 0, s, c, k, r, id, id2, miss, step, lvl, edg, n, lat_on, lat_off, lat_thr, steps, a, b;
    reg [31:0] x, mask;

    task expect_eq(input integer got, input integer want, input [8*48-1:0] what); begin
        e.checks = e.checks + 1;
        if (got !== want) begin
            e.errors = e.errors + 1; $display("  ERROR %0s: got %0d, expected %0d (config %0d, t = %0t)", what, got, want, ID, $time);
            if ($test$plusargs("stop")) begin $display("*** TEST FAILED ***"); $finish; end
        end
    end endtask
    task get(input [25:0] adr, input [31:0] want, input [8*48-1:0] what); begin e.rd(adr); expect_eq(e.rdata, want, what); end endtask
    task raise(input integer src); e.irq[src] <= 1; endtask
    task drop (input integer src); e.irq[src] <= 0; endtask
    task pulse(input integer src, input integer len); begin raise(src); e.idle(len); drop(src); e.idle(1); end endtask
    // all sources enabled everywhere, priority p, threshold 0
    task setup(input integer p); begin
        e.reset;
        for (s = 1; s <= NSRC; s = s + 1) e.wr(e.A_PRIO(s), p);
        for (c = 0; c < NCTX; c = c + 1) for (s = 0; s <= NSRC; s = s + 32) begin e.sw_en[c][s +: 32] = ~0; e.wr(e.A_EN(c, s), ~0); end
    end endtask
    // claim, expect this ID, end the request of the device, complete
    task serve(input integer cx, input integer want, input [8*48-1:0] what); begin
        e.claim(cx, id); expect_eq(id, want, what);
        if (id != 0) begin drop(id); e.idle(SET); e.complete(cx, id); end
    end endtask

    // ---- interrupt handler of T9: raises the threshold, so only higher priorities interrupt it
    integer hlog [0:31]; integer nlog, depth, maxdepth;
    task automatic handler(input integer cx, input integer work); integer h_id, h_thr, w; begin
        e.claim(cx, h_id);
        if (h_id != 0) begin
            e.rd(e.A_THR(cx));      h_thr = e.rdata;
            e.rd(e.A_PRIO(h_id));   e.wr(e.A_THR(cx), e.rdata);
            hlog[nlog] = h_id; nlog = nlog + 1; depth = depth + 1; if (depth > maxdepth) maxdepth = depth;
            e.idle(PIPE + 2);                                   // let eip follow the threshold
            for (w = 0; w < work; w = w + 1) begin
                if (h_id == 1 && w == 5) begin raise(2); raise(3); end   // both arrive while 1 runs
                e.idle(1);
                if (e.eip[cx]) handler(cx, work);               // nested interrupt
            end
            drop(h_id); e.idle(SET);
            e.complete(cx, h_id); hlog[nlog] = -h_id; nlog = nlog + 1; depth = depth - 1;
            e.wr(e.A_THR(cx), h_thr); e.idle(PIPE + 2);
        end
    end endtask

    // ---- one random software step
    task sw_step; begin
        c = $urandom % NCTX; s = 1 + $urandom % NSRC; r = $urandom % 100;
        if (r < 40) begin if (e.eip[c] || $urandom % 4 == 0) e.claim(c, id); end
        else if (r < 80) begin                                  // complete something that is in service
            for (k = 0; k < NSRC && e.n_clm[s] == e.n_cmp[s]; k = k + 1) s = s % NSRC + 1;
            if ($urandom % 8 != 0) c = e.clm_ctx[s];
            if ($urandom % 30 == 0) s = $urandom % 2 ? 0 : NSRC + 1 + $urandom % 4;
            if ($urandom % 60 == 0) s = s + 1024;               // upper bits of the ID must matter
            e.complete(c, s);
        end
        else if (r < 85) e.wr(e.A_PRIO(s), $urandom);
        else if (r < 89) e.enable(c, s, $urandom % 4 != 0);
        else if (r < 92) e.wr(e.A_THR(c), $urandom % 3 == 0 ? $urandom : 0);
        else if (r < 95) e.rd(e.A_PEND(s));
        else if (r < 96) e.rd(e.A_EN(c, s));
        else if (r < 97) e.rd(e.A_PRIO(s));
        else if (r < 98) e.rd(e.A_THR(c));
        else if (r < 99) e.apb($urandom, (($urandom % 3) << 21) | ($urandom % 26'h4400), $urandom, $urandom % 2 ? 15 : $urandom);
        else case ($urandom % 3)                                // illegal access to a claim register
            0: e.apb(0, e.A_CC(c) + 1 + $urandom % 3, 0, 15);
            1: e.apb(1, e.A_CC(c), s, $urandom % 15);
            2: e.apb(1, e.A_CC(c) + 2, s, 15);
        endcase
        if ($urandom % 3 == 0) e.idle($urandom % 6);
    end endtask

    // ---- random lines: rate = toggles per 100 clocks
    integer rate, t1; reg lines_on = 0;
    always @(posedge e.clk) if (lines_on && $urandom % 100 < rate) begin
        t1 = 1 + $urandom % NSRC;
        // a level line normally stays high until its device was served
        if (EDGE_SRC[t1] || !e.irq[t1] || e.n_clm[t1] != e.n_cmp[t1] || $urandom % 8 == 0) e.irq[t1] <= !e.irq[t1];
    end

    task go; begin
        $display("--- config %0d: NSRC=%0d NCTX=%0d PRIO_W=%0d PIPE=%0d SYNC=%0d CNT_W=%0d", ID, NSRC, NCTX, PRIO_W, PIPE, SYNC, CNT_W);
        lvl = 0; edg = 0; for (s = NSRC; s >= 1; s = s - 1) if (EDGE_SRC[s]) edg = s; else lvl = s;
        step = NSRC > 200 ? 37 : 1;
        e.run = 1; e.reset;

        // ------------------------------------------------------------ T1
        for (s = 0; s <= NSRC; s = s + 1) get(e.A_PRIO(s), 0, "priority after reset");
        for (c = 0; c < NCTX; c = c + 1) begin
            get(e.A_THR(c), 0, "threshold after reset"); get(e.A_CC(c), 0, "claim after reset");
            for (s = 0; s <= NSRC; s = s + 32) get(e.A_EN(c, s), 0, "enable after reset");
        end
        for (k = 0; k < 2; k = k + 1) begin
            for (s = 0; s <= NSRC + 1; s = s + 1) e.wr(e.A_PRIO(s), k ? ~s : s);
            for (s = 0; s <= NSRC + 1; s = s + 1) get(e.A_PRIO(s), (s == 0 || s > NSRC) ? 0 : ((k ? ~s : s) & TOP), "priority read back");
        end
        for (c = 0; c < NCTX; c = c + 1) begin
            e.wr(e.A_THR(c), 32'hFFFFFFF8 + c);
            for (s = 0; s <= NSRC + 32; s = s + 32) e.wr(e.A_EN(c, s), 32'hA5C3_0F69 ^ (c * 32'h11111111) ^ s);
        end
        for (c = 0; c < NCTX; c = c + 1) begin
            get(e.A_THR(c), (32'hFFFFFFF8 + c) & TOP, "threshold read back");
            for (s = 0; s <= NSRC + 32; s = s + 32) begin
                for (k = 0; k < 32; k = k + 1) mask[k] = (s + k >= 1 && s + k <= NSRC);
                get(e.A_EN(c, s), (32'hA5C3_0F69 ^ (c * 32'h11111111) ^ s) & mask, "enable read back");
            end
        end
        e.wr(e.A_THR(NCTX), 1); get(e.A_THR(NCTX), 0, "missing context: threshold");
        e.wr(e.A_EN(NCTX, 0), ~0); get(e.A_EN(NCTX, 0), 0, "missing context: enable");
        e.wr(26'h001000, ~0); get(26'h001000, 0, "pending is read only"); get(26'h200008, 0, "reserved address"); get(26'h001080, 0, "reserved address");
        setup(TOP);
        for (k = 1; k < 4; k = k + 1) begin
            e.apb(1, e.A_THR(0) + k, 1, 15); expect_eq(e.rerr, 1, "PSLVERR for a misaligned write");
            e.apb(0, e.A_PRIO(1) + k, 0, 15); expect_eq(e.rerr, 1, "PSLVERR for a misaligned read"); expect_eq(e.rdata, 0, "data with PSLVERR");
        end
        for (k = 0; k < 15; k = k + 1) begin e.apb(1, e.A_THR(0), 1, k); expect_eq(e.rerr, 1, "PSLVERR for a partial write"); end
        get(e.A_THR(0), 0, "a refused write must not change anything");

        // ------------------------------------------------------------ T2
        for (c = 0; c < NCTX; c = c + 1) begin
            for (s = 1; s <= NSRC; s = s + ((s % step == 0 || s + step > NSRC || step == 1) ? 1 : step)) begin
                e.reset; e.wr(e.A_PRIO(s), 1); e.enable(c, s, 1);
                raise(s); e.idle(SET);
                expect_eq(e.eip, 1 << c, "eip of one context only");
                get(e.A_PEND(s), 32'd1 << (s % 32), "pending bit");
                e.claim(c, id); expect_eq(id, s, "claim of a single source");
                get(e.A_PEND(s), 0, "pending bit after the claim"); drop(s); e.idle(SET);
                e.complete(c, s); e.idle(SET); expect_eq(e.eip, 0, "eip after completion");
            end
        end

        // ------------------------------------------------------------ T3
        setup(1); e.lines(~0); e.idle(SET);                     // all the same: claims in order of the ID
        for (k = 128; k < 4096; k = k * 2) get(26'h001000 + k, 0, "reserved address while all sources are pending");
        n = NSRC > 40 ? 40 : NSRC;
        for (s = 1; s <= n; s = s + 1) begin e.claim(0, id); expect_eq(id, s, "equal priorities: lowest ID first"); end
        setup(1); for (s = 1; s <= NSRC; s = s + 1) e.wr(e.A_PRIO(s), s);   // priority = lower bits of the ID
        e.lines(~0); e.idle(SET); a = TOP; b = 0; k = 0;
        begin : t3
            forever begin                                       // expected order: a = priority, b = last ID
                b = b + 1; while (b <= NSRC && (b & TOP) != a) b = b + 1;
                if (b > NSRC) begin b = 0; a = a - 1; if (a == 0) disable t3; end
                else begin e.claim(0, id); expect_eq(id, b, "order by priority, then ID"); k = k + 1; if (k == 60) disable t3; end
            end
        end
        if (k < 60) begin e.claim(0, id); expect_eq(id, 0, "priority 0 must never be claimed"); e.idle(SET); expect_eq(e.eip, 0, "priority 0 must not interrupt"); end

        // ------------------------------------------------------------ T4
        setup(1); s = NSRC; e.wr(e.A_PRIO(s), TOP); raise(s);
        for (k = TOP; k >= 0 && k > TOP - 9; k = k - 1) begin
            e.wr(e.A_THR(0), k); e.idle(SET); expect_eq(e.eip[0], k < TOP, "eip needs priority > threshold");
            if (NCTX > 1) expect_eq(e.eip[NCTX-1], 1, "threshold belongs to one context");
        end
        e.wr(e.A_THR(0), TOP); e.idle(SET); serve(0, s, "claim ignores the threshold");

        // ------------------------------------------------------------ T5
        if (lvl != 0) begin
            setup(1); raise(lvl); e.idle(SET); e.claim(0, id); expect_eq(id, lvl, "level: first claim");
            e.idle(50); expect_eq(e.eip, 0, "level: quiet while in service"); get(e.A_CC(0), 0, "level: no second claim");
            e.complete(0, lvl); e.idle(SET); expect_eq(e.eip[0], 1, "level: still high, interrupts again");
            drop(lvl); e.idle(SET); expect_eq(e.eip[0], 1, "level: a request stays although the line fell");
            serve(0, lvl, "level: claim after the line fell"); e.idle(SET); expect_eq(e.eip, 0, "level: quiet at the end");
        end
        // ------------------------------------------------------------ T6
        if (edg != 0) begin
            setup(1); raise(edg); e.idle(SET); e.claim(0, id); expect_eq(id, edg, "edge: first claim"); e.complete(0, edg);
            e.idle(50); expect_eq(e.eip, 0, "edge: a long pulse counts once"); drop(edg); e.idle(SET); expect_eq(e.eip, 0, "edge: falling edge");
            for (k = 0; k < MAXW + 4; k = k + 1) pulse(edg, 1 + k % 3);    // the first one becomes the request
            n = 0; e.idle(SET);
            for (k = 0; k < MAXW + 4; k = k + 1) begin e.claim(0, id); if (id == edg) begin n = n + 1; e.complete(0, edg); e.idle(SET); end end
            expect_eq(n, MAXW + 1, "edge: number of interrupts");
        end
        // ------------------------------------------------------------ T7
        setup(1); s = NSRC; pulse(s, 1); e.idle(SET); e.claim(0, id); expect_eq(id, s, "completion test: claim");
        pulse(s, EDGE_SRC[s] ? 1 : 3); if (!EDGE_SRC[s] || CNT_W == 0) raise(s);
        e.complete(0, 0); e.complete(0, s + 1); e.complete(0, s + 32'h10000); e.idle(SET); expect_eq(e.eip, 0, "wrong ID must not complete");
        e.enable(0, s, 0); e.complete(0, s); e.enable(0, s, 1); e.idle(SET); expect_eq(e.eip, 0, "disabled source must not complete");
        if (CNT_W == 0 && EDGE_SRC[s]) begin drop(s); e.idle(SET); end
        e.complete(NCTX-1, s); if (CNT_W == 0 && EDGE_SRC[s]) raise(s);
        e.idle(SET); expect_eq(e.eip[0], 1, "another enabled context may complete");
        // ------------------------------------------------------------ T8
        if (NCTX > 1) begin
            setup(1); raise(1); e.idle(SET); expect_eq(e.eip, (1 << NCTX) - 1, "all harts see the interrupt");
            e.claim(1, id); e.claim(0, id2); expect_eq(id, 1, "race: the first hart wins"); expect_eq(id2, 0, "race: the second hart gets 0");
            e.idle(SET); expect_eq(e.eip, 0, "race: eip falls for all");
        end
        // ------------------------------------------------------------ T9
        if (NSRC >= 3 && PRIO_W >= 2) begin                     // 1: priority 1, 2: priority 1, 3: priority 2
            setup(1); e.wr(e.A_PRIO(3), 2); nlog = 0; depth = 0; maxdepth = 0;
            raise(1); e.idle(SET);
            while (e.eip[0]) begin handler(0, 20); e.idle(SET); end
            x = 1; expect_eq(nlog, 6, "nesting: three handlers"); expect_eq(maxdepth, 2, "nesting: depth");
            expect_eq(hlog[0], 1, "nesting: 1 starts");   expect_eq(hlog[1], 3, "nesting: 3 interrupts 1");
            expect_eq(hlog[2], -3, "nesting: 3 ends");    expect_eq(hlog[3], -1, "nesting: 1 ends before 2 starts");
            expect_eq(hlog[4], 2, "nesting: 2 starts");   expect_eq(hlog[5], -2, "nesting: 2 ends");
        end
        // ------------------------------------------------------------ T10
        if (!$value$plusargs("n=%d", steps)) steps = N;
        for (n = 0; n < 5; n = n + 1) begin
            e.reset; expect_eq(e.eip, 0, "eip after reset"); for (c = 0; c < NCTX; c = c + 1) get(e.A_CC(c), 0, "claim after reset");
            for (s = 1; s <= NSRC; s = s + 1) e.wr(e.A_PRIO(s), $urandom);
            for (c = 0; c < NCTX; c = c + 1) for (s = 0; s <= NSRC; s = s + 32) begin x = $urandom | $urandom; e.sw_en[c][s +: 32] = x; e.wr(e.A_EN(c, s), x); end
            rate = n == 0 ? 3 : n == 1 ? 10 : n == 2 ? 30 : n == 3 ? 60 : 100; lines_on = 1;
            repeat (steps / 5) sw_step;
            lines_on = 0;
        end
        // ------------------------------------------------------------ T11
        setup(1); e.idle(SET);
        raise(NSRC); lat_on = -1; while (!e.eip[0]) begin e.idle(1); lat_on = lat_on + 1; end
        e.claim(0, id); lat_off = -1; while (e.eip[0]) begin e.idle(1); lat_off = lat_off + 1; end
        drop(NSRC); e.idle(SET); e.complete(0, NSRC); raise(NSRC); e.idle(2*SET);
        e.wr(e.A_THR(0), TOP); lat_thr = -1; while (e.eip[0]) begin e.idle(1); lat_thr = lat_thr + 1; end
        expect_eq(lat_on, SYNC + PIPE + 2, "clocks from the line to eip");
        expect_eq(lat_off, PIPE + 1, "clocks from the claim to eip = 0");
        expect_eq(lat_thr, 1, "clocks from the threshold to eip = 0");
        $display("  clocks: line to eip %0d, claim to eip low %0d, threshold to eip %0d", lat_on, lat_off, lat_thr);

        // ---- coverage: goals that this configuration cannot reach are left out
        miss = 0;
        for (k = 0; k < e.NCOV; k = k + 1) if (e.cov[k] == 0) begin
            if (!((k == 3 && PIPE < 2) || ((k == 7 || k == 12) && NCTX == 1) || (k == 0 && NSRC == 1) || (k == 15 && NSRC == 1)
                || ((k == 8 || k == 9) && lvl == 0) || ((k == 10 || k == 11) && edg == 0) || (k == 17 && lvl == 0 && CNT_W == 0))) begin
                miss = miss + 1; $display("  ERROR never tested: %0s", e.cname[k]);
            end
        end
        total_err = e.errors + miss;
        $display("  %0d transfers, %0d claims, %0d completions, %0d clocks, %0d checks, %0d errors", e.n_xfer, e.n_claim, e.n_comp, e.n_clk, e.checks, total_err);
        e.run = 0;
    end endtask
endmodule

module tb_plic;
    localparam [1023:0] MIX = {32{32'hF0F0_AA0C}}, ALL = ~1024'd0;
    cfg_run #(.ID(0), .EDGE_SRC(MIX)) c0 ();
    cfg_run #(.ID(1), .EDGE_SRC(MIX), .PIPE(0)) c1 ();
    cfg_run #(.ID(2), .EDGE_SRC(MIX), .PIPE(2)) c2 ();
    cfg_run #(.ID(3), .NSRC(1), .NCTX(1), .PRIO_W(1), .PIPE(2), .SYNC(0)) c3 ();
    cfg_run #(.ID(4), .NSRC(7), .NCTX(4), .PRIO_W(2), .PIPE(0), .SYNC(0), .CNT_W(0), .EDGE_SRC(ALL)) c4 ();
    cfg_run #(.ID(5), .NSRC(95), .EDGE_SRC(MIX), .CNT_W(1)) c5 ();
    cfg_run #(.ID(6), .NSRC(127), .NCTX(4), .PRIO_W(4), .PIPE(2), .EDGE_SRC(MIX)) c6 ();
    cfg_run #(.ID(7), .NSRC(32), .NCTX(3), .PRIO_W(8), .SYNC(1)) c7 ();
    cfg_run #(.ID(8), .NSRC(1023), .NCTX(1), .PIPE(2), .EDGE_SRC(MIX), .N(4000)) c8 ();
    cfg_run #(.ID(9), .NSRC(10), .NCTX(16), .SYNC(3), .CNT_W(4), .EDGE_SRC(MIX)) c9 ();

    integer only = -1, errs = 0, nx = 0, ni = 0, nc = 0, ncfg = 0;
`define RUN(i, u) if ((only < 0 || only == i) && !(errs != 0 && $test$plusargs("stop"))) begin \
        u.go; errs = errs + u.total_err; nx = nx + u.e.n_xfer; ni = ni + u.e.n_claim; nc = nc + u.e.checks; ncfg = ncfg + 1; end
    initial begin
        if (!$value$plusargs("only=%d", only)) only = -1;
        `RUN(0, c0) `RUN(1, c1) `RUN(2, c2) `RUN(3, c3) `RUN(4, c4)
        `RUN(5, c5) `RUN(6, c6) `RUN(7, c7) `RUN(8, c8) `RUN(9, c9)
        if (errs == 0) $display("\n*** ALL TESTS PASSED : %0d configurations, %0d transfers, %0d interrupts claimed, %0d checks, 0 errors ***\n", ncfg, nx, ni, nc);
        else           $display("\n*** TEST FAILED : %0d errors ***\n", errs);
        $finish;
    end
    // a hang must end as a failure
    initial begin #400_000_000 $display("  ERROR simulation did not finish\n*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
