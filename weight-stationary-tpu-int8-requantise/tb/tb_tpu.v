`timescale 1ns/1ps
// Six configurations, one after the other. NR = random layers per configuration.
`ifndef NR
`define NR 6
`endif
module tb_tpu;
    tpu_env #(.N(8),  .FAST(1)) e0 ();
    tpu_env #(.N(8),  .FAST(0)) e1 ();
    tpu_env #(.N(4),  .FAST(1), .UAW(7), .WAW(7), .QAW(3), .MAW(5), .BW(4)) e2 ();
    tpu_env #(.N(4),  .FAST(0), .UAW(8), .WAW(6), .QAW(2), .MAW(4), .BW(5)) e3 ();
    tpu_env #(.N(16), .FAST(1), .UAW(7), .WAW(8), .QAW(3), .MAW(6), .BW(5)) e4 ();
    tpu_env #(.N(16), .FAST(0), .UAW(7), .WAW(8), .QAW(3), .MAW(6), .BW(5)) e5 ();
    integer c, e;
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("sim/tpu.vcd");
            $dumpvars(0, e2.dut);
            e2.demo;
            $dumpoff;
        end
        if ($test$plusargs("stop")) begin e2.run(20); e3.run(20); $finish; end    // small arrays only
        e0.run(`NR); e1.run(`NR); e2.run(2*`NR); e3.run(2*`NR); e4.run(`NR/2); e5.run(`NR/2);
        c = e0.checks + e1.checks + e2.checks + e3.checks + e4.checks + e5.checks;
        e = e0.errors + e1.errors + e2.errors + e3.errors + e4.errors + e5.errors;
        $display("TOTAL: %0d checks, %0d errors", c, e);
        if (e == 0) $display("ALL TESTS PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
