// Runs the complete test in different configurations, one after the other.
`timescale 1ns/1ps
module tb_axi_dma;
    reg clk = 0;
    always #5 clk = ~clk;
    integer checks, errors, only;
    //        bits burst fifo open queue len base
    dma_env #( 64,  16,  6,  4,  2, 24, 32'h1000_0000, 400) c0 (clk);
    dma_env #( 32,  16,  5,  2,  1, 16, 32'hFFFF_0000, 250) c1 (clk);   // top of the address space
    dma_env #(128,  32,  6,  4,  3, 24, 32'h8000_0000, 250) c2 (clk);
    dma_env #( 32, 256,  9,  3,  2, 20, 32'h2000_0000, 250) c3 (clk);   // longest burst
    dma_env #( 64,   1,  2,  1,  2, 24, 32'h3000_0000, 200) c4 (clk);   // single words, one at a time
    dma_env #( 64,   8,  3,  8,  4, 16, 32'h4000_0000, 250) c5 (clk);   // smallest legal buffer
    dma_env #(256,  16,  5,  4,  2, 20, 32'h5000_0000, 200) c6 (clk);
    dma_env #( 64,   2,  4,  5,  1, 14, 32'h6000_0000, 200) c7 (clk);
    // +stop ends the run at the first error (used by the bug injection)
    wire integer now = c0.errors + c0.bus.total + c1.errors + c1.bus.total + c2.errors + c2.bus.total
        + c3.errors + c3.bus.total + c4.errors + c4.bus.total + c5.errors + c5.bus.total
        + c6.errors + c6.bus.total + c7.errors + c7.bus.total;
    always @(now) if (now > 0 && $test$plusargs("stop")) begin
        $display("TEST FAILED"); $finish;
    end
    initial begin
        only = -1;
        if ($value$plusargs("only=%d", only)) ;
        if ($test$plusargs("wave")) begin
            $dumpfile("sim/axi_dma.vcd");
            $dumpvars(1, c0); $dumpvars(0, c0.dut);
            $dumpoff;
        end
        checks = 0; errors = 0;
        if (only == -1 || only == 0) begin c0.run_all; checks = checks + c0.checks; errors = errors + c0.errors; end
        if (only == -1 || only == 1) begin c1.run_all; checks = checks + c1.checks; errors = errors + c1.errors; end
        if (only == -1 || only == 2) begin c2.run_all; checks = checks + c2.checks; errors = errors + c2.errors; end
        if (only == -1 || only == 3) begin c3.run_all; checks = checks + c3.checks; errors = errors + c3.errors; end
        if (only == -1 || only == 4) begin c4.run_all; checks = checks + c4.checks; errors = errors + c4.errors; end
        if (only == -1 || only == 5) begin c5.run_all; checks = checks + c5.checks; errors = errors + c5.errors; end
        if (only == -1 || only == 6) begin c6.run_all; checks = checks + c6.checks; errors = errors + c6.errors; end
        if (only == -1 || only == 7) begin c7.run_all; checks = checks + c7.checks; errors = errors + c7.errors; end
        $display("Total: %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
