`timescale 1ns/1ps
// =============================================================================
// Runs the same tests on seven cache configurations, one after another
// =============================================================================
module tb_cache_controller;
    reg clk = 0;
    always #5 clk = ~clk;                          // 100 MHz

    localparam N = 7;
    reg  [N-1:0] go = 0;
    wire [N-1:0] done;
    integer c, checks = 0, errors = 0, reqs = 0;

    // cfg 0..4 all hold 1 KB with 16-byte lines, so their hit rates compare fairly
    cache_env #(.ID(0), .WAYS(4), .SETS(16), .LINE_WORDS(4), .REPL(0)) e0 (clk, go[0], done[0]);
    cache_env #(.ID(1), .WAYS(4), .SETS(16), .LINE_WORDS(4), .REPL(1)) e1 (clk, go[1], done[1]);
    cache_env #(.ID(2), .WAYS(1), .SETS(64), .LINE_WORDS(4), .REPL(0)) e2 (clk, go[2], done[2]);
    cache_env #(.ID(3), .WAYS(2), .SETS(32), .LINE_WORDS(4), .REPL(0)) e3 (clk, go[3], done[3]);
    cache_env #(.ID(4), .WAYS(8), .SETS(8),  .LINE_WORDS(4), .REPL(1)) e4 (clk, go[4], done[4]);
    cache_env #(.ID(5), .WAYS(2), .SETS(8),  .LINE_WORDS(8), .REPL(1)) e5 (clk, go[5], done[5]);
    cache_env #(.ID(6), .WAYS(8), .SETS(4),  .LINE_WORDS(2), .REPL(0)) e6 (clk, go[6], done[6]);

`define REPORT(E, NAME) begin \
    checks = checks + E.checks; errors = errors + E.errors; reqs = reqs + E.n_resp; \
    $display("  %s %7d %7d %4d | %3d %3d %3d %4d | %3d.%0d%% %3d.%0d%% %3d.%0d%% | %5d %5d", NAME, \
        E.n_resp, E.checks, E.errors, E.lat_hit, E.lat_clean, E.lat_dirty, E.flush_clk, \
        E.hr_loop/10, E.hr_loop%10, E.hr_copy/10, E.hr_copy%10, E.hr_local/10, E.hr_local%10, \
        E.cov_fwd, E.mem.cov_wstall); end

    initial begin
        if (!$test$plusargs("nodump")) begin
            $dumpfile("sim/cache.vcd");
            $dumpvars(1, tb_cache_controller.e0.dut);
            $dumpon;
        end
        for (c = 0; c < N; c = c + 1) begin
            go[c] = 1;
            wait (done[c]);
        end
        $display("  configuration        answers  checks errs | clocks to answer: | hit rate:                | coverage:");
        $display("  ways x sets x words                       | hit cln dty flsh |   loop    a+b=c  local | fwd   wstall");
        `REPORT(e0, "4 x 16 x 4  LRU   ")
        `REPORT(e1, "4 x 16 x 4  PLRU  ")
        `REPORT(e2, "1 x 64 x 4  direct")
        `REPORT(e3, "2 x 32 x 4  LRU   ")
        `REPORT(e4, "8 x  8 x 4  PLRU  ")
        `REPORT(e5, "2 x  8 x 8  PLRU  ")
        `REPORT(e6, "8 x  4 x 2  LRU   ")
        $display("Total: %0d requests answered, %0d checks, %0d errors", reqs, checks, errors);
        if (errors == 0) $display("*** ALL TESTS PASSED ***");
        else             $display("*** TEST FAILED ***");
        $finish;
    end
    // keep the waveform file small: the first 15 us show every kind of access
    initial begin #15000 $dumpoff; end
    initial begin
        #200_000_000 $display("*** TEST FAILED: watchdog, the design hangs ***");
        $finish;
    end
endmodule
