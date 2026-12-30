`timescale 1ns/1ps
// =============================================================================
// Self-checking testbench for the whole CDC library
//  T1  directed: storage when stalled, latency, event burst, busy pulse ignored
//  T2  8 clock ratios x 3 traffic patterns, with random synchroniser results,
//      slow data wires and skewed Gray buses
//  T3  resets from either side at random moments
//  T4  random clock periods, wire delays and traffic
//  T5  one clock stops in the middle of traffic, then runs again
// The design is compiled with tb/cdc_sync_model.v and tb/cdc_net_model.v in place
// of the two RTL files with the same module names.
// =============================================================================
module tb_cdc;
    parameter STAGES = 2, DW = 8, CW = 8, EW = 4, ROUNDS = 60, SEED = 1;
    reg s_clk = 0, d_clk = 0, s_arst_n = 1, d_arst_n = 1;
    real sh = 5.0, dh = 6.9;                    // half periods, ns
    reg  s_on = 1, d_on = 1;
    always #(sh) if (s_on) s_clk = ~s_clk;
    always #(dh) if (d_on) d_clk = ~d_clk;
    real td; always @(dh) td = 2.0 * dh;
    initial td = 2.0 * dh;

    wire s_rst_n, d_rst_n, d_level, p_out, f_busy, f_out, e_ready, e_out;
    reg  s_level = 0, p_pulse = 0, f_pulse = 0, e_event = 0;
    wire [2:0] s_valid, s_ready, d_valid, d_ready;
    wire [3*DW-1:0] s_data, d_data;
    reg  [CW-1:0] s_bin = 0; wire [CW-1:0] d_bin;
    cdc_lib_top
`ifndef NETLIST
        #(.DW(DW), .CW(CW), .EW(EW), .STAGES(STAGES))
`endif
        dut (.s_clk(s_clk), .s_arst_n(s_arst_n), .s_rst_n(s_rst_n),
        .d_clk(d_clk), .d_arst_n(d_arst_n), .d_rst_n(d_rst_n), .s_level(s_level), .d_level(d_level),
        .p_pulse(p_pulse), .p_out(p_out), .f_pulse(f_pulse), .f_busy(f_busy), .f_out(f_out),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data), .d_valid(d_valid), .d_ready(d_ready), .d_data(d_data),
        .s_bin(s_bin), .d_bin(d_bin), .e_event(e_event), .e_ready(e_ready), .e_out(e_out));

    integer errors = 0, checks = 0;
    task err(input [8*48-1:0] m); begin errors = errors + 1; if (errors < 12) $display("  [ERR] %0s, t=%0t", m, $time); end endtask
    task check(input ok, input [8*48-1:0] m); begin checks = checks + 1; if (ok !== 1'b1) err(m); end endtask

    // ------------------------------------------------------------ word crossings
    reg en = 0; reg [3:0] ps = 8, pd = 8;
    genvar g;
    generate for (g = 0; g < 3; g = g + 1) begin : env
        stream_env #(.DW(DW), .STAGES(STAGES), .GRAY(g == 2)) e (.s_clk(s_clk), .s_rst_n(s_rst_n),
            .s_valid(s_valid[g]), .s_ready(s_ready[g]), .s_data(s_data[g*DW +: DW]), .d_clk(d_clk), .d_rst_n(d_rst_n),
            .d_valid(d_valid[g]), .d_ready(d_ready[g]), .d_data(d_data[g*DW +: DW]), .en(en), .ps(ps), .pd(pd), .td(td));
    end endgenerate

    // ------------------------------------------------------------- pulses, level
    // p_pulse has no feedback, so the driver keeps the distance that the module asks
    // for: the level must stay still for one destination period plus the window. It also
    // waits until the destination is out of reset, since nothing would tell it.
    integer p_sent = 0, p_got = 0, f_sent = 0, f_got = 0, f_ign = 0, e_sent = 0, e_got = 0, e_full = 0;
    integer l_sent = 0, l_got = 0, p_all = 0, f_all = 0, e_all = 0, l_all = 0;
    integer wait_p = 0, wait_l = 0, gap;
    reg l_q = 0;
    reg burst = 0;
    reg quiet = 0;      // the open-loop source must stop before the destination clock does
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) begin p_pulse <= 0; f_pulse <= 0; e_event <= 0; s_level <= 0; wait_p = 0; wait_l = 0; end
        else begin
            gap = $rtoi((td + cdc_cfg.window + cdc_cfg.hold) / (2.0*sh)) + 1;
            if (p_pulse) p_sent = p_sent + 1;
            if (f_pulse && !f_busy) f_sent = f_sent + 1;
            if (f_pulse &&  f_busy) f_ign  = f_ign + 1;
            if (e_event &&  e_ready) e_sent = e_sent + 1;
            if (e_event && !e_ready) e_full = e_full + 1;
            wait_p = wait_p + 1; wait_l = wait_l + 1;
            if (quiet) begin wait_p = 0; wait_l = 0; end
            if (en && d_rst_n && wait_p >= gap && $urandom % 8 < ps) begin p_pulse <= 1; wait_p = 0; end else p_pulse <= 0;
            if (en && d_rst_n && wait_l >= gap && $urandom % 8 < ps) begin s_level <= ~s_level; wait_l = 0; l_sent = l_sent + 1; end
            f_pulse <= en && ($urandom % 8 < ps);
            e_event <= (en && ($urandom % 8 < ps)) || burst;
        end
    always @(posedge d_clk) if (d_rst_n) begin
        checks = checks + 4;
        if (p_out) begin p_got = p_got + 1; if (p_got > p_sent) err("open-loop pulse out of nothing"); end
        if (f_out) begin f_got = f_got + 1; if (f_got > f_sent) err("closed-loop pulse out of nothing"); end
        if (e_out) begin e_got = e_got + 1; if (e_got > e_sent) err("event out of nothing"); end
        if (d_level !== l_q) begin l_got = l_got + 1; if (l_got > l_sent) err("level change out of nothing"); end
        l_q = d_level;
        // one more than the counter limit, because d_event is a registered output
        if (e_sent - e_got > (1 << EW)) err("too many events on the way");
    end

    // ------------------------------------------------------------ watched counter
    // hist holds each value of the counter and the time at which it was loaded into
    // the Gray register. A value seen at the output must have been in that register
    // STAGES+1 destination edges ago, give or take the skew and the window.
    reg [CW-1:0] hv [0:1023]; real ht [0:1023]; integer hn = 0;
    integer dir = 0, k; reg ok; real t0, t1;
    integer g_seen = 0; reg [CW-1:0] g_q = 0;
    task h_clear; begin hn = 1; hv[0] = 0; ht[0] = -1.0; end endtask
    initial h_clear;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) begin s_bin <= 0; h_clear; end
        else begin
            hv[hn % 1024] = s_bin; ht[hn % 1024] = $realtime; hn = hn + 1;
            if ($urandom % 64 == 0) dir = $urandom % 4;
            case (dir)
                0: s_bin <= s_bin + 1;
                1: s_bin <= s_bin - 1;
                2: s_bin <= s_bin + ($urandom & 1);
                default: s_bin <= s_bin + ($urandom % 3) - 1;
            endcase
        end
    always @(posedge d_clk) if (d_rst_n) begin
        t1 = $realtime - (STAGES + 1) * td + 0.002 + cdc_cfg.hold; t0 = t1 - 0.004 - cdc_cfg.hold - cdc_cfg.window - cdc_cfg.skew;
        ok = 0;
        // entry k was in the register from ht[k] until ht[k+1]
        for (k = hn - 1; k >= 0 && k > hn - 1000 && !ok; k = k - 1) begin
            if (ht[k % 1024] <= t1 && hv[k % 1024] === d_bin) ok = 1;
            if (ht[k % 1024] < t0) k = -1;      // older entries were gone by then
        end
        since = since + 1;
        if (since <= STAGES + 1) ok = (d_bin === 0);    // nothing has crossed since the reset
        checks = checks + 1; if (!ok && !stopped) err("counter value that never existed at that time");
        if (d_bin !== g_q) g_seen = g_seen + 1; g_q = d_bin;
    end
    integer since = 0;
    always @(negedge d_rst_n) since = 0;
    reg stopped = 0;             // clocks not running at td, timing checks off

    // --------------------------------------------------------------------- tasks
    always @(negedge s_rst_n or negedge d_rst_n) begin
        p_all = p_all + p_got; f_all = f_all + f_got; e_all = e_all + e_got; l_all = l_all + l_got;
        p_sent = 0; p_got = 0; f_sent = 0; f_got = 0; e_sent = 0; e_got = 0; l_sent = 0; l_got = 0; l_q = 0;
    end
    integer resets = 0;
    task do_reset(input integer side);          // 0 source, 1 destination, 2 both
        begin
            #(0.3 + ($urandom % 100) / 37.0);
            if (side != 1) s_arst_n = 0;
            if (side != 0) d_arst_n = 0;
            #0.1 check(!s_rst_n && !d_rst_n, "both sides must reset at once");
            check(d_valid == 0 && !e_out && !f_out && !p_out && d_bin == 0, "outputs not cleared by reset");
            #(1.0 + ($urandom % 1000) / 1000.0 * 4.0 * (sh + dh));
            s_arst_n = 1; d_arst_n = 1; resets = resets + 1;
        end
    endtask
    function real minr(input real a, input real b); minr = a < b ? a : b; endfunction
    // Legal worst case: data wires use 95% of the STAGES periods that the handshake
    // gives them. Window, hold and Gray skew together stay below one source period.
    // +plain leaves everything ideal, for runs with the real RTL or the netlist.
    reg plain = 0;
    task stress(input real a);
        real m;
        if (!plain) begin
            m = minr(2.0*sh, 2.0*dh);
            cdc_cfg.window = 0.45 * m * a;
            cdc_cfg.hold   = 0.04 * m * a;
            cdc_cfg.skew   = 0.50 * m * a;
            cdc_cfg.dly    = 0.95 * STAGES * minr(sh, dh) * 2.0 * a;
            if (a == 1.0) cdc_cfg.dly = 0.95 * STAGES * 2.0 * dh;
        end
    endtask
    task clocks(input real a, input real b); begin stopped = 1; sh = a; dh = b; #1 td = 2.0*dh; do_reset(2); stopped = 0; end endtask
    task settle; begin repeat (4*STAGES + 8) begin @(posedge s_clk); @(posedge d_clk); end end endtask
    task drain;
        integer n;
        begin
            en = 0; pd = 8; settle; settle;
            for (n = 0; n < (1 << EW) + 8; n = n + 1) @(posedge d_clk);
            settle;
            check(env[0].e.wp == env[0].e.rp, "hs4 lost a word");
            check(env[1].e.wp == env[1].e.rp, "hs2 lost a word");
            check(env[2].e.wp == env[2].e.rp, "fifo2 lost a word");
            check(p_sent == p_got, "open-loop pulse lost");
            check(f_sent == f_got, "closed-loop pulse lost");
            check(e_sent == e_got, "event lost");
            check(l_sent == l_got && d_level === s_level, "level change lost");
            check(!f_busy, "busy stuck");
        end
    endtask
    task run(input real t); begin en = 1; #(t); drain; end endtask

    integer c, p, n0, n1, n2, i; real w; real per; real ta;
    initial begin
        repeat (SEED * 7) c = $urandom;             // Icarus cannot seed $urandom, so skip ahead
        if ($test$plusargs("wave")) begin $dumpfile("sim/cdc.vcd"); $dumpvars(0, tb_cdc); end
        plain = $test$plusargs("plain");
        $display("STAGES=%0d DW=%0d CW=%0d EW=%0d", STAGES, DW, CW, EW);
        // ---------------------------------------------------------------- T1
        #1 s_arst_n = 0; d_arst_n = 0; #40 s_arst_n = 1; d_arst_n = 1; settle;
        pd = 0; ps = 8; @(posedge d_clk); en = 1; settle; settle;
        check(env[0].e.wp == 2 && env[0].e.rp == 0, "hs4 must hold two words when stalled");
        check(env[1].e.wp == 2 && env[1].e.rp == 0, "hs2 must hold two words when stalled");
        check(env[2].e.wp == 3 && env[2].e.rp == 0, "fifo2 must hold three words when stalled");
        drain;
        n0 = e_sent; @(negedge s_clk); burst = 1; repeat ((1 << EW) - 1) @(negedge s_clk); burst = 0; repeat (2) @(posedge s_clk);
        #1 check(e_sent - n0 == (1 << EW) - 1, "event burst not accepted in back-to-back cycles");
        drain;
        for (i = 0; i < 40; i = i + 1) begin ps = 1; run(200.0); end
        ps = 8; run(3000.0);
        $display("[T1] directed: 2, 2 and 3 words held when stalled, burst of %0d events accepted", (1 << EW) - 1);
        // ---------------------------------------------------------------- T2
        for (c = 0; c < 8; c = c + 1) begin
            case (c)
                0: clocks(5.0, 5.0);
                1: clocks(5.0, 5.013);
                2: clocks(5.0, 7.3);
                3: clocks(7.3, 5.0);
                4: clocks(1.0, 13.7);
                5: clocks(13.7, 1.0);
                6: clocks(5.0, 10.0);
                default: clocks(10.0, 5.0);
            endcase
            for (i = 0; i < 2; i = i + 1) begin
                stress(i);
                for (p = 0; p < 3; p = p + 1) begin
                    case (p) 0: begin ps = 8; pd = 8; end 1: begin ps = 8; pd = 2; end default: begin ps = 1; pd = 8; end endcase
                    n0 = env[0].e.total; n1 = env[1].e.total; n2 = env[2].e.total; ta = $realtime;
                    en = 1; w = 600.0 * (sh + dh); #(w);
                    if (p == 0) begin
                        n0 = env[0].e.total - n0; n1 = env[1].e.total - n1; n2 = env[2].e.total - n2;
                        $display("[T2] source %6.1f MHz, destination %6.1f MHz, %0s : ns per word  hs4 %6.1f  hs2 %6.1f  fifo2 %6.1f",
                                 500.0/sh, 500.0/dh, i ? "worst case" : "ideal     ", w/n0, w/n1, w/n2);
                        // one trip = up to STAGES+2 edges on each side
                        per = (STAGES + 2) * 2.0 * (sh + dh);
                        check(w/(n1+1) <= per     && w/(n1-1) >= per * STAGES / (STAGES + 2), "hs2 speed outside limits");
                        check(w/(n0+1) <= 2 * per && w/(n0-1) >= 2 * per * STAGES / (STAGES + 2), "hs4 speed outside limits");
                        check(n2 > 1.3 * n1 || n2 >= w / (2.0 * (sh > dh ? sh : dh)) * 0.9, "fifo2 must beat hs2");
                    end
                    drain;
                end
            end
        end
        // ---------------------------------------------------------------- T3
        clocks(5.0, 7.3); stress(1); n0 = resets;
        for (c = 0; c < 6 * ROUNDS; c = c + 1) begin
            if (c == 2 * ROUNDS) begin drain; clocks(2.0, 9.1); end
            if (c == 4 * ROUNDS) begin drain; clocks(9.1, 2.0); end
            stress(1);
            ps = 8; pd = (c & 1) ? 8 : 3; en = 1; #($urandom % 900);
            do_reset($urandom % 3); en = 1;
            if (c % 4 == 0) run(300.0);
        end
        drain;
        $display("[T3] %0d resets from either side in the middle of traffic, no lost, extra or repeated word", resets - n0);
        // ---------------------------------------------------------------- T4
        for (c = 0; c < ROUNDS; c = c + 1) begin
            en = 0; clocks(1.0 + ($urandom % 9000) / 1000.0, 1.0 + ($urandom % 9000) / 1000.0);
            stress((1 + $urandom % 99) / 100.0);
            ps = 1 + $urandom % 8; pd = 1 + $urandom % 8;
            run(4000.0);
        end
        $display("[T4] %0d random mixes of clock periods, wire delays and traffic", ROUNDS);
        // ---------------------------------------------------------------- T5
        clocks(5.0, 6.1); stress(1);
        for (c = 0; c < 20; c = c + 1) begin
            ps = 8; pd = 8; en = 1; #(300 + $urandom % 300);
            quiet = 1; repeat (4) begin @(posedge s_clk); @(posedge d_clk); end
            stopped = 1; if (c & 1) s_on = 0; else d_on = 0;
            #1000;
            if (c == 10) begin           // reset must work without a clock
                d_arst_n = 0; #0.1 check(d_valid == 0 && !e_out && d_bin == 0, "reset needs a clock"); #20 d_arst_n = 1; resets = resets + 1;
            end
            s_on = 1; d_on = 1; settle; stopped = 0; quiet = 0;
            drain;
        end
        $display("[T5] each clock stopped 10 times in the middle of traffic, nothing lost");

        // ---------------------------------------------------------- final report
        p_all = p_all + p_got; f_all = f_all + f_got; e_all = e_all + e_got; l_all = l_all + l_got;
        errors = errors + env[0].e.errors + env[1].e.errors + env[2].e.errors;
        checks = checks + env[0].e.checks + env[1].e.checks + env[2].e.checks;
        $display("[LAT] destination edges from accept to visible word, min/max: hs4 %0d/%0d  hs2 %0d/%0d  fifo2 %0d/%0d (%0d measured)",
            env[0].e.lat_min, env[0].e.lat_max, env[1].e.lat_min, env[1].e.lat_max, env[2].e.lat_min, env[2].e.lat_max,
            env[0].e.lat_n + env[1].e.lat_n + env[2].e.lat_n);
        $display("[COV] words %0d %0d %0d, pulses %0d open-loop, %0d closed-loop (%0d ignored while busy), %0d events (%0d refused), %0d level changes, %0d counter values",
            env[0].e.total, env[1].e.total, env[2].e.total, p_all, f_all, f_ign, e_all, e_full, l_all, g_seen);
        $display("[COV] synchroniser kept the old value %0d times, caught a new one early %0d times, %0d data bits crossed as X, %0d resets",
            cdc_cfg.late, cdc_cfg.early, cdc_cfg.xs, resets);
        if (f_ign == 0 || e_full == 0 || cdc_cfg.late == 0 || cdc_cfg.early == 0 || cdc_cfg.xs == 0)
            if (!plain || f_ign == 0 || e_full == 0) err("coverage hole");
        if (errors == 0) $display("*** ALL TESTS PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
    initial begin #40_000_000 $display("*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
