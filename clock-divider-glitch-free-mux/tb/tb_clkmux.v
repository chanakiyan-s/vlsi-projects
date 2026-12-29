`timescale 1ps/1ps
// =============================================================================
// Clock muxes. clkmux_checker judges the output without looking inside a mux.
//  M1 three muxes, same clocks, sel changed at random times (demonstration):
//     a plain "sel ? a : b" mux, the classic mux and the classic mux with sel
//     turned back too early
//  M2 clkmux_safe: every pair of inputs, then random switching with new clock
//     periods, burst changes of sel and sel >= N
//  M3 stopped clocks, frozen low or high: leaving one, choosing one, recovery
//  M4 reset during operation
// =============================================================================
module tb_clkmux;
    integer errors = 0, checks = 0;
    task err(input [8*50-1:0] m); begin
        errors = errors + 1; if (errors < 12) $display("  ERROR t=%0t: %0s", $time, m);
    end endtask

    // ================================================== M1: two-input muxes
    wire a, b; reg on1 = 0, r1 = 1, s_ok = 0, s_early = 0;
    clk_src ca (a); clk_src cb (b);
    wire o_ok, o_early, o_naive;
    assign o_naive = s_ok ? b : a;
    clkmux2 u_ok    (.clk0(a), .clk1(b), .rst_n(r1), .sel(s_ok),    .clk_o(o_ok));
    clkmux2 u_early (.clk0(a), .clk1(b), .rst_n(r1), .sel(s_early), .clk_o(o_early));
    clkmux_checker #(2) k_naive (on1, {b, a}, o_naive, 1'b0);
    clkmux_checker #(2) k_ok    (on1, {b, a}, o_ok,    1'b0);
    clkmux_checker #(2) k_early (on1, {b, a}, o_early, 1'b0);
    integer sw1 = 0;

    // ==================================================== clkmux_safe, N = 5
    localparam N = 5, SW = 3, TIMEOUT = 100;
    reg cclk = 0; always #4000 cclk = ~cclk;
    reg rst_n = 1, on = 0; reg [SW-1:0] sel = 0;
    wire [N-1:0] ck; wire clk_o, ready, forced_off, no_clock; wire [SW-1:0] active;
    genvar g;
    generate for (g = 0; g < N; g = g + 1) begin : c clk_src s (ck[g]); end endgenerate
    clkmux_safe #(.N(N), .SW(SW), .TIMEOUT(TIMEOUT)) dut (.cclk(cclk), .rst_n(rst_n), .sel(sel), .clk_i(ck), .clk_o(clk_o),
        .active(active), .ready(ready), .forced_off(forced_off), .no_clock(no_clock));
    reg excuse = 0;
    clkmux_checker #(N) k_safe (on, ck, clk_o, excuse);

    // While ready is high, the output must follow the chosen clock
    generate for (g = 0; g < N; g = g + 1) begin : f
        always @(ck[g]) if (on && ready && active == g) begin
            #1; if (on && ready && active == g) begin
                checks = checks + 1; if (clk_o !== ck[g]) err("output does not follow the chosen clock");
            end
        end
    end endgenerate

    task set(input integer i, input integer hi, input integer lo, input integer jit);
        case (i)
            0: begin c[0].s.hi = hi; c[0].s.lo = lo; c[0].s.jit = jit; end
            1: begin c[1].s.hi = hi; c[1].s.lo = lo; c[1].s.jit = jit; end
            2: begin c[2].s.hi = hi; c[2].s.lo = lo; c[2].s.jit = jit; end
            3: begin c[3].s.hi = hi; c[3].s.lo = lo; c[3].s.jit = jit; end
            4: begin c[4].s.hi = hi; c[4].s.lo = lo; c[4].s.jit = jit; end
        endcase
    endtask
    task freeze(input integer i, input reg v);
        case (i) 0: c[0].s.stop = v; 1: c[1].s.stop = v; 2: c[2].s.stop = v; 3: c[3].s.stop = v; 4: c[4].s.stop = v; endcase
    endtask
    function integer per(input integer i);
        case (i) 0: per = c[0].s.hi + c[0].s.lo + 2*c[0].s.jit; 1: per = c[1].s.hi + c[1].s.lo + 2*c[1].s.jit;
                 2: per = c[2].s.hi + c[2].s.lo + 2*c[2].s.jit; 3: per = c[3].s.hi + c[3].s.lo + 2*c[3].s.jit;
                 default: per = c[4].s.hi + c[4].s.lo + 2*c[4].s.jit; endcase
    endfunction

    // Changes sel and checks how long the switch takes, against a bound worked out
    // on paper: 4 periods per channel (2 flops, 1 random delay, falling edge) and
    // 16 control clocks (2 x 3 for the answers, 4 flush, the states between)
    time t0; integer worst = 0, sw2 = 0, src_from;
    task go(input integer s); begin
        @(negedge cclk) src_from = active; sel = s; t0 = $time;
        repeat (2) @(negedge cclk);
        while (!(ready && active == s) && $time - t0 < 10_000_000) @(negedge cclk);
        checks = checks + 1; sw2 = sw2 + 1;
        if (!ready || active != s) err("switch did not finish");
        else if ($time - t0 > 4 * (per(src_from) + per(s)) + 16 * 8000) err("switch took too long");
        if ($time - t0 > worst) worst = $time - t0;
        if (forced_off || no_clock) err("healthy clock reported as stopped");
    end endtask

    integer i, j, r, n0, bursts = 0, offs = 0, fz = 0;
    initial begin
        // ---- M1
        #1 r1 = 0; #50000 r1 = 1; #100000 on1 = 1;
        for (r = 0; r < 3000; r = r + 1) begin
            ca.hi = $urandom_range(9000, 1000); ca.lo = $urandom_range(9000, 1000);
            cb.hi = $urandom_range(9000, 1000); cb.lo = $urandom_range(9000, 1000);
            s_ok = ~s_ok; s_early = ~s_early; sw1 = sw1 + 1;
            #($urandom_range(60000)) s_early = ~s_early;        // turned back, maybe too early
            #200000 s_early = s_ok; #200000;
        end
        on1 = 0; #1;
        $display("[M1] plain mux,   %0d switches: %0d bad edges, shortest pulse %0d ps", sw1, k_naive.bad, k_naive.shortest);
        $display("[M1] classic mux, %0d switches, sel held    : %0d bad edges, shortest pulse %0d ps", sw1, k_ok.bad, k_ok.shortest);
        $display("[M1] classic mux, sel turned back too early: %0d bad edges, shortest pulse %0d ps", k_early.bad, k_early.shortest);
        if (k_ok.bad != 0) err("classic mux glitched with sel held");
        if (k_ok.pulses < 10000) err("classic mux gives no clock");
        if (k_naive.bad == 0 || k_early.bad == 0) err("the checker found nothing in a mux that must fail");
        checks = checks + k_ok.pulses;

        // ---- M2
        set(0, 5000, 5000, 0); set(1, 1500, 1500, 0); set(2, 30000, 30000, 0); set(3, 4000, 11000, 0); set(4, 3570, 3570, 0);
        #1 rst_n = 0; #20000; @(negedge cclk) rst_n = 1; on = 1;
        repeat (60) @(negedge cclk);
        if (!ready || active != 0) err("input 0 not running after reset");
        for (i = 0; i < N; i = i + 1) for (j = 0; j < N; j = j + 1) if (i != j) begin go(i); #($urandom_range(100000)); go(j); #($urandom_range(100000)); end
        $display("[M2] all %0d ordered pairs of inputs, slowest switch %0d ns", N * (N - 1), worst / 1000);
        for (r = 0; r < 4000; r = r + 1) begin
            // only clocks that are not in use get a new period
            i = $urandom_range(N - 1);
            if (i != active) set(i, $urandom_range(20000, 800), $urandom_range(20000, 800), $urandom_range(1) ? 0 : 300);
            case ($urandom_range(3))
                0: go($urandom_range(N - 1));
                1: begin    // sel changes while a switch is running, then settles
                    repeat ($urandom_range(30, 2)) begin @(negedge cclk) sel = $urandom; if ($urandom_range(1)) repeat ($urandom_range(12)) @(negedge cclk); end
                    bursts = bursts + 1;
                    @(negedge cclk) sel = $urandom_range(N - 1); repeat (60) @(negedge cclk);
                    checks = checks + 1; if (!ready || active != sel) err("wrong input after a burst");
                end
                2: begin    // output off
                    @(negedge cclk) sel = $urandom_range(7, N); repeat (60) @(negedge cclk);
                    offs = offs + 1; n0 = k_safe.pulses; #200000;
                    checks = checks + 1; if (ready || clk_o !== 0 || k_safe.pulses != n0) err("output not off for sel >= N");
                    go($urandom_range(N - 1));
                end
                3: begin go(active == N - 1 ? 0 : active + 1); #($urandom_range(50000)); end
            endcase
        end
        checks = checks + k_safe.pulses;
        $display("[M2] %0d timed switches, %0d bursts, %0d times off: %0d output pulses, %0d bad edges", sw2, bursts, offs, k_safe.pulses, k_safe.bad);

        // ---- M3
        for (i = 0; i < N; i = i + 1) set(i, 3000 + 700 * i, 4000 + 900 * i, 0);
        #200000 go(0);
        for (r = 0; r < 400; r = r + 1) begin
            i = active; j = (i + $urandom_range(N - 1, 1)) % N; fz = fz + 1;
            if (r % 2) begin                            // the clock in use stops
                #($urandom_range(20000)) freeze(i, 1); #100000;
                excuse = 1;
                if (r % 3 == 0) begin                   // first to "off", which must be silent
                    @(negedge cclk) sel = $urandom_range(7, N); repeat (TIMEOUT + 60) @(negedge cclk);
                    excuse = 0; n0 = k_safe.pulses; checks = checks + 2;
                    if (ready || clk_o !== 0 || !forced_off) err("stopped clock not switched off");
                    begin freeze(i, 0); #200000; freeze(i, 1); #100000; end      // it runs for a while
                    if (clk_o !== 0 || k_safe.pulses != n0) err("a clock that was left came back");
                end
                @(negedge cclk) sel = j; repeat (TIMEOUT + 60) @(negedge cclk);
                excuse = 0; checks = checks + 2;
                if (!ready || active != j) err("stuck on a stopped clock");
                if (!forced_off) err("forced_off not set");
                if ($urandom_range(1)) begin @(negedge cclk) sel = (j + 1) % N == i ? (j + 2) % N : (j + 1) % N; end
                #($urandom_range(100000)) freeze(i, 0);                 // must not disturb the new one
                #300000;
            end else begin                              // the wanted clock does not run
                freeze(j, 1); #100000;
                @(negedge cclk) sel = j; repeat (TIMEOUT + 60) @(negedge cclk);
                n0 = k_safe.pulses; checks = checks + 2;
                if (!no_clock || ready) err("no_clock not set");
                #100000 if (clk_o !== 0 || k_safe.pulses != n0) err("output not quiet without a clock");
                if ($urandom_range(1)) begin freeze(j, 0); #($urandom_range(100000)); end
                @(negedge cclk) sel = i; repeat (60) @(negedge cclk);
                if (!ready || active != i || no_clock) err("no recovery from no_clock");
                #($urandom_range(100000)) freeze(j, 0); #300000;
            end
        end
        #1;
        $display("[M3] %0d stopped clocks: %0d pulses cut off on purpose, %0d bad edges", fz, k_safe.excused, k_safe.bad);
        if (k_safe.excused == 0) err("coverage hole: no clock stopped high");

        // ---- M4
        for (r = 0; r < 200; r = r + 1) begin
            on = 0; #($urandom_range(30000)) rst_n = 0; #1 if (clk_o !== 0 || ready) err("output on in reset");
            #30000 sel = $urandom_range(N - 1); @(negedge cclk) rst_n = 1; on = 1;
            repeat (60) @(negedge cclk); checks = checks + 2;
            if (!ready || active != sel) err("no start after reset");
        end
        $display("[M4] 200 resets during operation");
        if (k_safe.bad != 0) err("clkmux_safe glitched");
        if (errors == 0) $display("*** MUX TESTS PASSED: %0d checks, 0 errors", checks);
        else             $display("*** TEST FAILED: %0d errors", errors);
        $finish;
    end
    initial begin #60_000_000_000; $display("  ERROR timeout"); $display("*** TEST FAILED"); $finish; end
endmodule
