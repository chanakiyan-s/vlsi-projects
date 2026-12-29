`timescale 1ns/1ps
// =============================================================================
// Top of the self-checking testbench: 7 core configurations and 2 oscillators
//  +wave writes sim/cordic.vcd (a short demo), +vec writes results for Python
// =============================================================================
module tb_cordic;
    reg go = 0;
    wire [8:0] done;
    tb_env #(.PIPELINED(1), .FILE("sim/pipe.txt")) e0 (go, done[0]);
    tb_env #(.PIPELINED(0), .FILE("sim/iter.txt")) e1 (go, done[1]);
    tb_env #(.PIPELINED(1), .W(8),  .PW(12), .N(8),  .G(3)) e2 (go, done[2]);
    tb_env #(.PIPELINED(0), .W(12), .PW(10), .N(11), .G(5)) e3 (go, done[3]);
    tb_env #(.PIPELINED(1), .W(10), .PW(13), .N(3),  .G(4)) e4 (go, done[4]);
    tb_env #(.PIPELINED(1), .W(24), .PW(32), .N(24), .G(7), .FULL(0), .SAMPLE(60000)) e5 (go, done[5]);
    tb_env #(.PIPELINED(0), .W(24), .PW(32), .N(24), .G(7), .FULL(0), .SAMPLE(8000)) e6 (go, done[6]);
    nco_env #(.PIPELINED(1), .SAMPLES(30000), .FILE("sim/nco.txt")) n0 (go, done[7]);
    nco_env #(.PIPELINED(0), .SAMPLES(60000)) n1 (go, done[8]);

    integer checks, errors;
    initial begin
        if ($test$plusargs("wave")) begin $dumpfile("sim/cordic.vcd"); $dumpvars(0, demo); end
        #1 go = 1;
        wait (&done);
        checks = e0.checks + e1.checks + e2.checks + e3.checks + e4.checks + e5.checks + e6.checks + n0.checks + n1.checks;
        errors = e0.errors + e1.errors + e2.errors + e3.errors + e4.errors + e5.errors + e6.errors + n0.errors + n1.errors;
        if (errors == 0) $display("\n*** ALL TESTS PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
    initial begin #200_000_000 $display("\n*** TEST FAILED : timeout ***\n"); $finish; end

    demo demo ();
endmodule

// Small demo for the waveform picture: 30 degrees, then 150 degrees, iterative core
module demo;
    reg clk = 0; initial repeat (120) #5 clk = ~clk;
    reg rst_n = 1, in_valid = 0; reg [15:0] phase = 0;
    wire in_ready, out_valid; wire signed [15:0] sin, cos;
    cordic_sincos #(.PIPELINED(0)) dut (.clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(in_ready),
        .phase(phase), .out_valid(out_valid), .out_ready(1'b1), .sin(sin), .cos(cos));
    initial begin
        #2 rst_n = 0; #10 rst_n = 1; #10 in_valid = 1; phase = 16'h1555;           // 30 degrees
        @(posedge clk) #1 phase = 16'h6AAB;                          // 150 degrees, waits its turn
        @(posedge clk); while (!in_ready) @(posedge clk);
        #1 in_valid = 0;
    end
endmodule
