`timescale 1ps/1ps
// =============================================================================
// Clock generator, all blocks together. The same testbench runs on the RTL and,
// with -DGL, on the synthesised gates with random delays.
//  * Width monitors on clk_src, clk_div and clk_o: no pulse and no gap may ever be
//    shorter than the shortest clock phase in use.
//  * After every change, 2^FW output periods must last exactly
//    2^FW * INT + FRAC source periods.
//  * With the gate closed there are no output pulses; every clk_o pulse is a
//    complete clk_div pulse.
// =============================================================================
`ifdef GL
  `define TOL 700
`else
  `define TOL 0
`endif
module width_mon (input wire on, input wire clk);
    time last = 0; integer edges = 0, shortest = 1_000_000_000;
    always @(clk) if (on) begin
        if (last != 0 && $time - last < shortest) shortest = $time - last;
        last = $time; edges = edges + 1;
    end
    always @(negedge on) last = 0;
endmodule

module tb_clkgen;
    localparam N = 4, SW = 2, W = 8, FW = 4, PMIN = 3500;
    integer errors = 0, checks = 0;
    task err(input [8*50-1:0] m); begin
        errors = errors + 1; if (errors < 12) $display("  ERROR t=%0t: %0s", $time, m);
    end endtask
    reg cclk = 0; always #5000 cclk = ~cclk;
    wire [N-1:0] ck; genvar g;
    generate for (g = 0; g < N; g = g + 1) begin : c clk_src s (ck[g]); end endgenerate
    integer per [0:N-1];
    reg arst_n = 1, div_valid = 0, gate_en = 0, on = 0;
    reg [SW-1:0] sel = 0; reg [W-1:0] div_int = 0; reg [FW-1:0] div_frac = 0;
    wire [SW-1:0] active; wire ready, forced_off, no_clock, div_ready, clk_src, clk_div, clk_o;
    clkgen_top dut (.cclk(cclk), .arst_n(arst_n), .clk_i(ck), .sel(sel), .active(active), .ready(ready),
        .forced_off(forced_off), .no_clock(no_clock), .div_valid(div_valid), .div_ready(div_ready), .div_int(div_int),
        .div_frac(div_frac), .gate_en(gate_en), .clk_src(clk_src), .clk_div(clk_div), .clk_o(clk_o));
    width_mon w0 (on, clk_src); width_mon w1 (on, clk_div); width_mon w2 (on, clk_o);

    // Each gated pulse must be a whole pulse of clk_div
    time r1, f1, r2;
    always @(posedge clk_div) r1 = $time;
    always @(negedge clk_div) f1 = $time;
    always @(posedge clk_o) if (on) begin r2 = $time; checks = checks + 1; if (r2 - r1 > `TOL) err("gated pulse starts late"); end
    always @(negedge clk_o) if (on) begin #(`TOL); checks = checks + 1; if ($time - f1 > 2 * `TOL || $time < f1) err("gated pulse ends early"); end

    // After reset the same ratio loaded from cclk; returns when it is in use
    task setdiv(input integer i, input integer f); begin
        while (!div_ready) @(negedge cclk);
        @(negedge cclk) div_valid = 1; div_int = i; div_frac = f;
        @(negedge cclk) div_valid = 0; div_int = $urandom; div_frac = $urandom;
        while (!div_ready) @(negedge cclk);
    end endtask
    function integer absd(input time x, input time y); absd = (x > y) ? x - y : y - x; endfunction

    integer r, i, f, n0, n1, meas = 0; time t0, want;
    initial begin
        c[0].s.hi = 5000;  c[0].s.lo = 5000;  per[0] = 10000;
        c[1].s.hi = 3500;  c[1].s.lo = 4000;  per[1] = 7500;
        c[2].s.hi = 13000; c[2].s.lo = 9000;  per[2] = 22000;
        c[3].s.hi = 30517; c[3].s.lo = 30518; per[3] = 61035;
        #100 arst_n = 0; #100000 arst_n = 1; on = 1;
        repeat (60) @(negedge cclk);
        if (!ready) err("mux not ready");
        for (r = 0; r < 600; r = r + 1) begin
            // change the source, the ratio and the gate in any order, at the same time
            i = ($urandom_range(4) == 0) ? $urandom_range(40, 1) : $urandom_range(6, 1); f = $urandom_range(1) ? 0 : $urandom_range(15);
            gate_en = 1;
            fork
                begin repeat ($urandom_range(40)) @(negedge cclk); sel = $urandom; end
                begin repeat ($urandom_range(40)) @(negedge cclk); setdiv(i, f); end
            join
            repeat (80) @(negedge cclk);
            if (!ready || active != sel) err("source not selected");
            repeat (4) @(posedge clk_o);
            t0 = $time; repeat (1 << FW) @(posedge clk_o);
            want = ((i << FW) + f) * per[sel];
            checks = checks + 1; meas = meas + 1;
            if (absd($time - t0, want) > `TOL) begin
                err("wrong frequency"); $display("        int %0d frac %0d sel %0d: %0d, expected %0d", i, f, sel, $time - t0, want); end
            if (r % 4 == 0) begin                       // close the gate at a random moment
                #($urandom_range(200000)) @(negedge cclk) gate_en = 0;
                repeat (4) @(negedge clk_div); #(`TOL + 1); n0 = w2.edges; n1 = w1.edges;
                repeat (20) @(posedge clk_div);
                checks = checks + 2;
                if (w2.edges != n0 || clk_o !== 0) err("output runs with the gate closed");
                if (w1.edges < n1 + 38) err("clk_div does not run");
            end
            if (r % 50 == 49) begin                     // ratio 0 stops, the next one starts again
                gate_en = 1; setdiv(0, 7); #100000; n1 = w1.edges; #2000000; checks = checks + 1;
                if (w1.edges != n1 || clk_div !== 0) err("ratio 0 does not stop the clock");
            end
        end
        checks = checks + 3;
        $display("    %0d frequencies measured, shortest pulse or gap: clk_src %0d, clk_div %0d, clk_o %0d ps (limit %0d)",
                 meas, w0.shortest, w1.shortest, w2.shortest, PMIN - `TOL);
        if (w0.shortest < PMIN - `TOL || w1.shortest < PMIN - `TOL || w2.shortest < PMIN - `TOL) err("glitch");
`ifdef GL
        #1 naive;
`endif
        if (errors == 0) $display("*** CLOCK GENERATOR TESTS PASSED: %0d checks, 0 errors", checks);
        else             $display("*** TEST FAILED: %0d errors", errors);
        $finish;
    end
    initial begin #5_000_000_000; $display("  ERROR timeout"); $display("*** TEST FAILED"); $finish; end

`ifdef GL
    // ---- the same width check on a divider whose output comes from a comparator
    reg nr = 1, non = 0; reg [3:0] nn = 10; wire nclk, bclk; integer k, bad_n = 0;
    naive_div u_naive (.clk(ck[0]), .rst_n(nr), .n(nn), .clk_o(nclk));
    width_mon w3 (non, nclk);
    task naive; begin
        for (k = 2; k < 16; k = k + 1) begin
            nr = 0; nn = k; #50000 nr = 1; #1000000;
            w3.shortest = 1_000_000_000; non = 1; #2000000 non = 0; #1;
            if (w3.shortest < 4000) bad_n = bad_n + 1;
        end
        $display("    comparator as a clock source: glitches for %0d of 14 ratios in these gates", bad_n);
    end endtask
`endif
endmodule
