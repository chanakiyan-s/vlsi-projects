`timescale 1ps/1ps
// =============================================================================
// Dividers. The reference has no counters like the ones in the RTL: it works from
// the start time of a setting. Period k starts at k*INT + floor(k*FRAC/2^FW)
// clocks, is len clocks long, and the output is high for its first len half clocks.
// The output is compared in every half clock. Pulses are counted separately, so
// that a glitch of zero width is seen as well.
//  D1 directed ratios   D2 every ratio   D3 random changes at random times
//  D4 stop and restart  D5 reset         D6 average frequency   D7 half-integer
// =============================================================================
module div_env #(parameter W = 8, FW = 4, RST_DIV = 1) (input wire go, output reg done);
    localparam HP = 1000;
    integer checks = 0, errors = 0, periods = 0, changes = 0, ones = 0, odds = 0, evens = 0, stops = 0;
    reg clk = 0; always #HP clk = ~clk;
    reg rst_n = 1, div_load = 0;
    reg [W-1:0] div_int = 0; reg [FW-1:0] div_frac = 0;
    wire div_busy, tick, clk_o;
    clkdiv #(.W(W), .FW(FW), .RST_DIV(RST_DIV)) dut (.*);

    task err(input [8*40-1:0] m); begin
        errors = errors + 1;
        if (errors < 6) $display("  ERROR W=%0d FW=%0d t=%0t: %0s", W, FW, $time, m);
    end endtask

    // ------------------------------------------------------- reference model
    longint cyc, base, k, start, next;          // all in input clocks
    integer m_int, m_frac, p_int, p_frac, len, half, seen; reg live = 0;
    reg     p_v, m_run, exp_o, first;
    // DUT inputs as they were just before the clock edge
    reg s_load; integer s_int, s_frac;
    always @(negedge clk) #(HP-1) begin s_load = div_load; s_int = div_int; s_frac = div_frac; end

    always @(posedge clk_o) seen = seen + 1;
    always @(negedge rst_n) begin
        live = 1;
        m_run = 0; p_v = 0; m_int = RST_DIV; m_frac = 0; cyc = 0; k = 0; base = 0; next = 0; len = 0; half = 0;
        #1 seen = 0;
        if (clk_o !== 0) err("output high in reset");
    end
    always @(posedge clk) if (rst_n && live) begin
        #1;
        first = 0;
        if (!m_run) begin m_run = 1; next = cyc + 1; len = 0; half = 0; base = next; end
        else begin
            half = half + 1;
            if (cyc == next) begin
                if (p_v) begin m_int = p_int; m_frac = p_frac; base = cyc; k = 0; p_v = 0; changes = changes + 1; end
                // the pulse that starts right now is counted too
                if (seen != (len != 0) + (clk_o === 1'b1)) err("wrong number of pulses in a period");
                seen = clk_o === 1'b1;
                half = 0;
                if (m_int == 0) begin len = 0; next = cyc + 1; base = next; k = 0; stops = stops + 1; end
                else begin
                    k = k + 1;
                    next = base + k * m_int + ((k * m_frac) >> FW);
                    len = next - cyc; first = 1; periods = periods + 1;
                    if (len == 1) ones = ones + 1; else if (len % 2) odds = odds + 1; else evens = evens + 1;
                end
            end
        end
        if (s_load) begin p_v = 1; p_int = s_int; p_frac = s_frac; end
        cyc = cyc + 1;
        exp_o = half < len;
        if (clk_o !== exp_o)   err("output wrong after posedge");
        if (tick !== first)    err("tick wrong");
        if (div_busy !== p_v)  err("div_busy wrong");
        if (!done) checks = checks + 3;
    end
    always @(negedge clk) if (rst_n && live && m_run) begin
        #1; half = half + 1; exp_o = half < len;
        if (clk_o !== exp_o) err("output wrong after negedge");
        if (!done) checks = checks + 1;
    end

    // -------------------------------------------------------------- stimulus
    task load(input integer i, input integer f); begin
        @(negedge clk) div_load = 1; div_int = i; div_frac = f;
        @(negedge clk) div_load = 0; div_int = $urandom; div_frac = $urandom;
    end endtask
    task settle; begin while (div_busy) @(negedge clk); end endtask
    task reset; begin
        @(negedge clk) #3 rst_n = 0; div_load = 0; repeat (3) @(negedge clk); rst_n = 1;
    end endtask

    integer i, f, r; longint p0, c0; real got, want;
    initial begin
        done = 0; wait (go); reset;
        repeat (20) @(negedge clk);
        // D1
        for (i = 1; i < 8 && i < (1 << W); i = i + 1) begin load(i, 0); settle; repeat (5 * i) @(negedge clk); end
        load((1 << W) - 1, (1 << FW) - 1); settle; repeat (4 << W) @(negedge clk);     // the largest setting
        // D2
        for (i = 0; i < (1 << W); i = i + 1)
            for (f = 0; f < (1 << FW); f = f + ((W > 4 && i > 9) ? 5 : 1)) begin
                load(i, f); settle; repeat (i * ((W > 4) ? 2 : 2 << FW) + 3) @(negedge clk);
            end
        // D3: small ratios often, sometimes two loads before the first one is used
        for (r = 0; r < 8000; r = r + 1) begin
            load(($urandom_range(3) != 0) ? $urandom_range(4) : $urandom_range((1 << W) - 1) >> $urandom_range(W - 1),
                 $urandom_range(1) ? 0 : $urandom);
            repeat ($urandom_range(12)) @(negedge clk);
            if ($urandom_range(2) == 0) settle;
        end
        // D4
        load(0, 1); settle; repeat (50) @(negedge clk);
        load(1, 0); settle; repeat (9)  @(negedge clk);
        load(0, 0); settle; repeat (9)  @(negedge clk);
        load(3, 1); settle; repeat (99) @(negedge clk);
        // D5
        for (r = 0; r < 200; r = r + 1) begin
            load($urandom_range(5), $urandom); repeat ($urandom_range(9)) @(negedge clk); reset;
            repeat ($urandom_range(9)) @(negedge clk);
        end
        // D6
        i = 2; f = 5 % (1 << FW);
        load(i, f); settle; @(posedge clk_o); p0 = periods; c0 = cyc;
        repeat (40 << FW) @(posedge clk_o);
        got = 1.0 * (cyc - c0) / (periods - p0); want = i + 1.0 * f / (1 << FW);
        if (got != want) err("average ratio wrong");
        if (!ones || !odds || !evens || !stops) err("coverage hole");
        $display("[DIV]  W=%0d FW=%0d RST_DIV=%0d: %0d checks, %0d periods (len 1: %0d, odd: %0d, even: %0d), %0d ratio changes, average for %0d+%0d/%0d is %.5f",
                 W, FW, RST_DIV, checks, periods, ones, odds, evens, changes, i, f, 1 << FW, got);
        done = 1;
    end
endmodule

module half_env #(parameter M = 5) (input wire go, output reg done);
    integer checks = 0, errors = 0, h = 0, n = 0, pulses = 0;
    localparam H = (M == 3 || M == 5) ? 1 : (M == 7 || M == 9) ? 2 : 3;   // clocks high, from the README table
    reg clk = 0, rst_n = 0; always #1000 clk = ~clk;
    wire clk_o;
    clkdiv_half #(.M(M)) dut (.*);
    always @(posedge clk_o) pulses = pulses + 1;
    always @(clk) if (rst_n) begin
        #1; checks = checks + 1;
        if (clk_o !== ((h % M) < 2 * H)) begin errors = errors + 1; if (errors < 4) $display("  ERROR half M=%0d t=%0t", M, $time); end
        h = h + 1;
    end
    initial begin
        done = 0; wait (go); repeat (3) @(negedge clk); #2 rst_n = 1;
        repeat (400 * M) @(negedge clk); #2;
        if (pulses != 800) begin errors = errors + 1; $display("  ERROR half M=%0d: %0d pulses", M, pulses); end
        $display("[HALF] divide by %0d.5: %0d checks, %0d pulses in %0d clocks, duty %0d%%", M / 2, checks, pulses, 400 * M, 200 * H / M);
        rst_n = 0; #1 if (clk_o !== 0) errors = errors + 1;
        done = 1;
    end
endmodule

module tb_clkdiv;
    wire [3:0] d; wire [4:0] e;
    div_env #(8, 4, 1) a (1'b1, d[0]);
    div_env #(3, 2, 6) b (1'b1, d[1]);
    div_env #(2, 1, 0) c (1'b1, d[2]);
    div_env #(5, 7, 3) f (1'b1, d[3]);
    half_env #(3)  h3  (1'b1, e[0]);
    half_env #(5)  h5  (1'b1, e[1]);
    half_env #(7)  h7  (1'b1, e[2]);
    half_env #(9)  h9  (1'b1, e[3]);
    half_env #(11) h11 (1'b1, e[4]);
    integer errs, chks;
    initial begin
        fork : w
            begin wait (&d && &e); disable w; end
            begin #20_000_000_000; $display("  ERROR timeout"); $display("*** TEST FAILED"); $finish; end
        join
        errs = a.errors + b.errors + c.errors + f.errors + h3.errors + h5.errors + h7.errors + h9.errors + h11.errors;
        chks = a.checks + b.checks + c.checks + f.checks + h3.checks + h5.checks + h7.checks + h9.checks + h11.checks;
        if (errs == 0) $display("*** DIVIDER TESTS PASSED: %0d checks, 0 errors", chks);
        else           $display("*** TEST FAILED: %0d errors", errs);
        $finish;
    end
endmodule
