// Self-checking testbench for traffic_top. The reference model below is a
// timetable: it holds "what is shown" and "how many seconds are left at least
// and at most", and is written without looking at the states of the RTL.
`timescale 1ns/1ps
module tb_traffic;
    parameter MMIN = 6, MMAX = 15, SMIN = 4, SMAX = 10, YEL = 3, AR = 2, WLK = 5, CLR = 4;
    parameter N_RANDOM = 400000;
    reg clk = 0, rst_n = 0, tick = 0;
    reg cm = 0, cs = 0, pb = 0, em = 0, es = 0, night = 0;
    always #5 clk = ~clk;

    wire [2:0] m0, s0, m1, s1, cause0, cause1;
    wire w0, d0, p0, f0, w1, d1, p1, f1;
    traffic_top #(.ONEHOT(0), .T_MAIN_MIN(MMIN), .T_MAIN_MAX(MMAX), .T_SIDE_MIN(SMIN), .T_SIDE_MAX(SMAX),
                  .T_YELLOW(YEL), .T_ALLRED(AR), .T_WALK(WLK), .T_CLEAR(CLR)) dut
        (clk, rst_n, tick, cm, cs, pb, em, es, night, m0, s0, w0, d0, p0, f0, cause0);
    traffic_top #(.ONEHOT(1), .T_MAIN_MIN(MMIN), .T_MAIN_MAX(MMAX), .T_SIDE_MIN(SMIN), .T_SIDE_MAX(SMAX),
                  .T_YELLOW(YEL), .T_ALLRED(AR), .T_WALK(WLK), .T_CLEAR(CLR)) dut1
        (clk, rst_n, tick, cm, cs, pb, em, es, night, m1, s1, w1, d1, p1, f1, cause1);

    integer errors = 0, checks = 0, seed = 1, i, j;
    task check(input ok, input [56*8-1:0] what);
        begin
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                if (errors < 10) $display("ERROR t=%0t: %0s (main %b side %b walk %b)", $time, what, m0, s0, w0);
            end
        end
    endtask

    // ---- reference timetable -------------------------------------------------
    // show: "M" "m" main green/yellow, "S" "s" side, "W" "c" walk/clear, "r" all red, "F" night
    reg [7:0] show, turn;
    integer   left, spent;          // left: fixed seconds to go; spent: seconds of green so far
    reg       want_s, want_p, odd;
    reg       is_go;
    task ref_reset; begin show = "r"; turn = "S"; left = AR; spent = 0; want_s = 0; want_p = 0; odd = 0; end endtask
    task go(input [7:0] w, input integer t); begin show = w; left = t; spent = 0; end endtask
    task choose;
        if      (em)                    begin go("M", 0);   turn = "M"; end
        else if (es)                    begin go("S", 0);   turn = "S"; end
        else if (night)                 begin go("F", 0);   turn = "S"; end
        else case (turn)
            "M": if (want_p)            begin go("W", WLK); turn = "W"; end
                 else if (want_s)       begin go("S", 0);   turn = "S"; end
                 else                         go("M", 0);
            "W": if (want_s)            begin go("S", 0);   turn = "S"; end
                 else                   begin go("M", 0);   turn = "M"; end
            default:                    begin go("M", 0);   turn = "M"; end
        endcase
    endtask
    reg [7:0] was;
    reg       others;
    task ref_clock;     // called with the inputs that the next clock edge will see
        begin
            was = show;
            others = want_s || want_p;
            if (tick) begin
                odd = !odd; spent = spent + 1; left = left - 1;
                case (show)
                    "r": if (left <= 0) choose;
                    "m", "s": if (left <= 0) go("r", AR);
                    "c": if (left <= 0) go("r", AR);
                    "W": if (left <= 0 || em || es) go("c", CLR);
                    "F": if (em || es || !night) go("r", AR);
                    "M": if (spent >= MMIN && !em) begin
                            if (es || night) go("m", YEL);
                            else if (others && (!cm || spent >= MMAX)) go("m", YEL);
                         end
                    "S": if (spent >= SMIN) begin
                            if (em) go("s", YEL);
                            else if (!es && (night || !cs || spent >= SMAX)) go("s", YEL);
                         end
                endcase
            end
            if (was != "S" && cs) want_s = 1;
            if (was != "W" && pb) want_p = 1;
            if (tick && show == "S") want_s = 0;
            if (tick && show == "W") want_p = 0;
        end
    endtask

    // lamps = function of the timetable, one clock later
    reg [2:0] xm, xs; reg xw, xd;
    task lamps;
        begin
            xm = 3'b100; xs = 3'b100; xw = 0; xd = 1;
            case (show)
                "M": xm = 3'b001;  "m": xm = 3'b010;
                "S": xs = 3'b001;  "s": xs = 3'b010;
                "W": begin xw = 1; xd = 0; end
                "c": xd = odd;
                "F": begin xm = odd ? 3'b010 : 0; xs = odd ? 3'b100 : 0; xd = 0; end
                default: ;
            endcase
        end
    endtask

    // ---- measurements that use lamps only ---------------------------------------
    integer seen [0:255];           // clocks spent in each part of the timetable
    integer wait_s = 0, wait_p = 0, max_s = 0, max_p = 0, yel_t = 0;
    localparam BOUND_S = YEL + AR + MMAX + YEL + AR + WLK + CLR + AR;
    localparam BOUND_P = CLR + AR + SMAX + YEL + AR + MMAX + YEL + AR;
    reg [2:0] pm = 3'b100;
    reg       quiet = 0;            // no emergency or night mode since the request

    task step(input t);             // one clock
        begin
            tick = t;
            lamps;                  // expected after the edge: from the state before it
            ref_clock;
            @(posedge clk); #1;
            check(m0 === xm && s0 === xs && w0 === xw && d0 === xd, "lamps differ from the timetable");
            check({m1, s1, w1, d1, p1, f1} === {m0, s0, w0, d0, p0, f0}, "one-hot and binary version differ");
            check(p0 === want_p, "button lamp");
            check(!f0, "monitor reports a fault in a healthy system");
            check(!((m0[0] || m0[1]) && (s0[0] || s0[1])) || night, "both roads open");
            check(!(w0 && (m0 != 3'b100 || s0 != 3'b100)), "people and cars together");
            if (pm == 3'b001) check(m0 == 3'b001 || m0 == 3'b010, "main green without yellow");
            pm = m0;
            if(f0 && errors<3) $display("cause %0d dark %0d %0d wg %b %b yel %0d",cause0,dut.u_mon.dark_m,dut.u_mon.dark_s,dut.u_mon.was_go_m,dut.u_mon.was_go_s,dut.u_mon.yel_m); seen[show] = seen[show] + 1;
            // longest waiting time in ticks, only without emergencies
            quiet = !(em || es || night) && (quiet || (!want_s && !want_p));
            if (!quiet || !want_s) wait_s = 0; else if (t) wait_s = wait_s + 1;
            if (!quiet || !want_p) wait_p = 0; else if (t) wait_p = wait_p + 1;
            if (wait_s > max_s) max_s = wait_s;
            if (wait_p > max_p) max_p = wait_p;
            check(wait_s <= BOUND_S && wait_p <= BOUND_P, "somebody waits too long");
        end
    endtask
    task sec(input integer n); integer q; begin
        for (q = 0; q < n; q = q + 1) begin step(1); step(0); step(0); end
    end endtask
    task reset; begin
        {cm, cs, pb, em, es, night, tick} = 0; pm = 3'b100; quiet = 0;
        rst_n = 1; #1; rst_n = 0; ref_reset; #2;
        check(m0 === 3'b100 && s0 === 3'b100 && w0 === 0 && d0 === 1, "reset is not all red");
        @(posedge clk); #1; rst_n = 1;
    end endtask

    // Expected lamp for each second, written by hand. x means "either"
    task expect_for(input integer n, input [2:0] m, input [2:0] s, input w, input [56*8-1:0] what);
        integer q;
        for (q = 0; q < n; q = q + 1) begin
            check(m0 === m && s0 === s && w0 === w, what); sec(1);
        end
    endtask
    task settle; begin step(0); end endtask

    integer fault_runs = 0;
    task inject(input integer kind);    // broken lamp drivers: the monitor must react
        integer q; reg hit;
        begin
            reset; pb = 1; cs = 1; sec(3); pb = 0;
            // wait until main is green, then break something
            while (m0 != 3'b001) step(1);
            case (kind)
                0: force dut.u_ctl.side_o = 3'b001;       // second green
                1: force dut.u_ctl.main_o = 3'b101;       // two lamps
                2: force dut.u_ctl.main_o = 3'b000;       // dead signal
                3: force dut.u_ctl.main_o = 3'b100;       // green to red
                4: force dut.u_ctl.walk_o = 1'b1;
                5: begin while (m0 != 3'b010) step(1); step(1); force dut.u_ctl.main_o = 3'b100; end // short yellow
            endcase
            hit = 0;
            for (q = 0; q < 30 && !hit; q = q + 1) begin tick = 1; @(posedge clk); #1; hit = f0; end
            check(hit && q <= 6, "monitor missed a fault");
            $display("kind %0d hit %b q %0d cause %0d",kind,hit,q,cause0); check(cause0 == (kind == 0 || kind == 4 ? 1 : kind == 1 ? 2 : 4), "cause code");
            release dut.u_ctl.side_o; release dut.u_ctl.main_o; release dut.u_ctl.walk_o;
            for (q = 0; q < 40; q = q + 1) begin
                @(posedge clk); #1;
                check(f0 && m0[1:0] == 0 && s0[1:0] == 0 && m0 == s0 && !w0 && d0, "fault must hold flashing red");
            end
            fault_runs = fault_runs + 1;
        end
    endtask

    integer d_cm, d_cs, d_pb, d_em, d_n, d_t;
    initial begin
        for (i = 0; i < 256; i = i + 1) seen[i] = 0;
        if ($test$plusargs("vcd")) begin $dumpfile("sim/traffic.vcd"); $dumpvars(0, tb_traffic); end
        // 1. The full cycle with everybody waiting, second by second
        reset; cm = 1; cs = 1; pb = 1;
        settle;
        expect_for(AR,   3'b100, 3'b100, 0, "start: all red");       pb = 0;
        expect_for(MMAX, 3'b001, 3'b100, 0, "main green, maximum");
        expect_for(YEL,  3'b010, 3'b100, 0, "main yellow");
        expect_for(AR,   3'b100, 3'b100, 0, "all red");
        expect_for(WLK,  3'b100, 3'b100, 1, "walk");
        expect_for(CLR + AR, 3'b100, 3'b100, 0, "clear and all red");
        expect_for(SMAX, 3'b100, 3'b001, 0, "side green, maximum");
        expect_for(YEL,  3'b100, 3'b010, 0, "side yellow");
        expect_for(AR,   3'b100, 3'b100, 0, "all red");
        // 2. Nobody else: main stays green for ever; one side car gets the minimum
        reset; settle; sec(AR + 60);
        check(m0 === 3'b001, "main must stay green when nobody waits");
        cs = 1; step(0); cs = 0; sec(1);
        check(m0 === 3'b010, "a side car is served at once after a long green");
        sec(YEL + AR); expect_for(SMIN, 3'b100, 3'b001, 0, "side green, minimum");
        check(s0 === 3'b010, "side yellow after the minimum");
        // 3. Emergency and night mode, asked for at every second of the full cycle
        for (j = 0; j < 3; j = j + 1)
            for (i = 0; i < 60; i = i + 1) begin
                reset; cm = 1; cs = 1; pb = 1; sec(i); pb = 0;
                em = j == 0; es = j == 1; night = j == 2; sec(30);
                check(j == 0 ? m0 === 3'b001 : j == 1 ? s0 === 3'b001 : d0 === 0 && !w0 && m0 != 3'b001,
                      "emergency or night mode not reached");
                em = 0; es = 0; night = 0; sec(20);
            end
        // both emergencies: main road first, then the side road
        reset; em = 1; es = 1; sec(30); check(m0 === 3'b001, "main road emergency first");
        em = 0; sec(30); check(s0 === 3'b001, "then the side road");
        // 4. Lamp faults
        for (i = 0; i < 6; i = i + 1) inject(i);
        // 5. Random traffic with changing densities
        reset;
        for (i = 0; i < N_RANDOM; i = i + 1) begin
            if (i % 2000 == 0) begin
                d_cm = $random(seed) & 127; d_cs = $random(seed) & 127; d_pb = $random(seed) & 63;
                d_em = ($random(seed) & 3) ? 0 : 4; d_n = ($random(seed) & 3) ? 0 : 6; d_t = 1 + ($random(seed) & 3);
                if (($random(seed) & 7) == 0) begin d_cm = 127; d_cs = 127; end
            end
            if (($random(seed) & 7) == 0) cm = ($random(seed) & 127) <= d_cm;
            if (($random(seed) & 7) == 0) cs = ($random(seed) & 127) <= d_cs;
            pb = ($random(seed) & 255) < d_pb;
            em = d_em != 0 && (em ? ($random(seed) & 63) != 0 : ($random(seed) & 255) < d_em);
            es = d_em != 0 && (es ? ($random(seed) & 63) != 0 : ($random(seed) & 255) < d_em);
            night = d_n != 0 && (night ? ($random(seed) & 63) != 0 : ($random(seed) & 255) < d_n);
            if (($random(seed) & 16383) == 0) reset;
            step(($random(seed) & 3) < d_t);
        end
        $display("  shown (clocks): main green %0d yellow %0d, side green %0d yellow %0d, walk %0d clear %0d, all red %0d, night %0d",
                 seen["M"], seen["m"], seen["S"], seen["s"], seen["W"], seen["c"], seen["r"], seen["F"]);
        $display("  longest wait: side car %0d ticks (limit %0d), pedestrian %0d ticks (limit %0d); %0d lamp faults caught",
                 max_s, BOUND_S, max_p, BOUND_P, fault_runs);
        check(max_s > BOUND_S - 4 && max_p > BOUND_P - 4, "random traffic never came near the worst case");
        if (errors == 0) $display("PASSED traffic: %0d checks, 0 errors", checks);
        else             $display("FAILED traffic: %0d errors in %0d checks", errors, checks);
        $finish;
    end
endmodule
