`timescale 1ns/1ps
// =============================================================================
// Top of the self-checking testbench
//  +wave writes sim/fp.vcd (a short demo), +vec writes results for check_fpu.c,
//  +stop ends at the first error, +quick leaves out the slow exhaustive runs
// =============================================================================
module tb_fp;
    reg go = 0, slow = 0;
    wire kd;
    wire [13:0] d;
    fp_known known (go, kd);
    //      exponent  fraction architecture
    fp_env #(.EW( 8), .FW(23), .DUAL(0), .OPS(60000), .SEED(11), .FILE("sim/f32_single.txt")) e0  (go, d[0]);
    fp_env #(.EW( 8), .FW(23), .DUAL(1), .OPS(60000), .SEED(12), .FILE("sim/f32_dual.txt"))   e1  (go, d[1]);
    fp_env #(.EW(11), .FW(52), .DUAL(0), .OPS(15000), .SEED(13), .FILE("sim/f64_single.txt")) e2  (go, d[2]);
    fp_env #(.EW(11), .FW(52), .DUAL(1), .OPS(15000), .SEED(14), .FILE("sim/f64_dual.txt"))   e3  (go, d[3]);
    fp_env #(.EW( 5), .FW(10), .DUAL(0), .OPS(60000), .SEED(15)) e4  (go, d[4]);     // float16
    fp_env #(.EW( 5), .FW(10), .DUAL(1), .OPS(60000), .SEED(16)) e5  (go, d[5]);
    fp_env #(.EW( 8), .FW( 7), .DUAL(0), .OPS(60000), .SEED(17)) e6  (go, d[6]);     // bfloat16
    fp_env #(.EW( 8), .FW( 7), .DUAL(1), .OPS(60000), .SEED(18)) e7  (go, d[7]);
    fp_env #(.EW( 3), .FW( 2), .DUAL(0), .ALL(1), .SEED(19)) e8  (go, d[8]);         // 6 bits
    fp_env #(.EW( 3), .FW( 2), .DUAL(1), .ALL(1), .SEED(20)) e9  (go, d[9]);
    fp_env #(.EW( 2), .FW( 3), .DUAL(0), .ALL(1), .SEED(21)) e10 (go, d[10]);
    fp_env #(.EW( 2), .FW( 3), .DUAL(1), .ALL(1), .SEED(22)) e11 (go, d[11]);
    fp_env #(.EW( 5), .FW( 2), .DUAL(0), .ALL(1), .SEED(23)) e12 (slow, d[12]);      // FP8 E5M2
    fp_env #(.EW( 5), .FW( 2), .DUAL(1), .ALL(1), .SEED(24)) e13 (slow, d[13]);

    integer checks, errors;
    initial begin
        if ($test$plusargs("wave")) begin $dumpfile("sim/fp.vcd"); $dumpvars(0, demo); end
        #1 go = 1; slow = !$test$plusargs("quick");
        wait (kd && &(d | {{2{!slow}}, 12'b0}));
        checks = known.checks + e0.checks + e1.checks + e2.checks + e3.checks + e4.checks + e5.checks + e6.checks
               + e7.checks + e8.checks + e9.checks + e10.checks + e11.checks + e12.checks + e13.checks;
        errors = known.errors + e0.errors + e1.errors + e2.errors + e3.errors + e4.errors + e5.errors + e6.errors
               + e7.errors + e8.errors + e9.errors + e10.errors + e11.errors + e12.errors + e13.errors;
        if (errors == 0) $display("\n*** ALL TESTS PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
    initial begin #20_000_000 $display("\n*** TEST FAILED : timeout ***\n"); $finish; end

    demo demo ();
endmodule

// Small demo for the waveform picture, dual-path float32
module demo;
    reg clk = 0; initial repeat (60) #5 clk = ~clk;
    reg rst_n = 1, in_valid = 0, sub = 0; reg [31:0] a = 0, b = 0; reg [2:0] rm = 0;
    wire in_ready, out_valid; wire [31:0] result; wire [4:0] flags;
    fp_adder dut (.clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(in_ready), .a(a), .b(b),
        .sub(sub), .rm(rm), .out_valid(out_valid), .out_ready(1'b1), .result(result), .flags(flags));
    initial begin
        #2 rst_n = 0; #10 rst_n = 1;
        @(posedge clk) #1 in_valid = 1; a = 32'h3FC00000; b = 32'h40100000;      // 1.5 + 2.25
        @(posedge clk) #1 a = 32'h3F800001; b = 32'h3F800000; sub = 1;           // cancellation
        @(posedge clk) #1 a = 32'h3F800000; b = 32'h33800000; sub = 0;           // a tie
        @(posedge clk) #1 rm = 3;                                                // the same, rounding up
        @(posedge clk) #1 a = 32'h7F800000; b = 32'h7F800000; sub = 1; rm = 0;   // inf - inf
        @(posedge clk) #1 in_valid = 0;
    end
endmodule
