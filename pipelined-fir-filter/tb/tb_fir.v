`timescale 1ns/1ps
// =============================================================================
// Top of the self-checking testbench: 16 filter configurations
//  +wave writes sim/fir.vcd (a short demo), +vec writes samples for Python
//  {n{8'h80}} = every coefficient -1.0, the largest sum the adders can ever see.
//  The other constants are random numbers.
// =============================================================================
module tb_fir;
    reg go = 0;
    wire [15:0] done;
    localparam [32*16-1:0] LOW = {
        16'h002A, 16'h002F, 16'hFFEB, 16'hFF60, 16'hFF0B, 16'hFF99, 16'h011F, 16'h0285,
        16'h0209, 16'hFEDC, 16'hFAAF, 16'hF976, 16'hFEF0, 16'h0B63, 16'h1A49, 16'h246E,
        16'h246E, 16'h1A49, 16'h0B63, 16'hFEF0, 16'hF976, 16'hFAAF, 16'hFEDC, 16'h0209,
        16'h0285, 16'h011F, 16'hFF99, 16'hFF0B, 16'hFF60, 16'hFFEB, 16'h002F, 16'h002A};
    fir_env #(.ARCH(2), .N(32), .DW(16), .CW(16), .COEFS(LOW), .SAMPLES(3000), .TONES(1), .FILE("sim/symmetric.txt")) e0 (go, done[0]);
    fir_env #(.ARCH(1), .N(32), .DW(16), .CW(16), .COEFS(LOW), .SAMPLES(3000), .TONES(1), .FILE("sim/transposed.txt")) e1 (go, done[1]);
    fir_env #(.ARCH(0), .N(32), .DW(16), .CW(16), .COEFS(LOW), .SAMPLES(3000), .TONES(1), .FILE("sim/direct.txt")) e2 (go, done[2]);
    fir_env #(.ARCH(3), .N(32), .DW(16), .CW(16), .COEFS(LOW), .SAMPLES(3000), .TONES(1), .FILE("sim/serial.txt")) e3 (go, done[3]);
    fir_env #(.ARCH(2), .N(7), .DW(8), .CW(8), .COEFS({7{8'h80}}), .SAMPLES(4000)) e4 (go, done[4]);
    fir_env #(.ARCH(2), .N(2), .DW(8), .CW(6), .COEFS({6'h29, 6'h29}), .SAMPLES(4000)) e5 (go, done[5]);
    fir_env #(.ARCH(2), .N(33), .DW(24), .CW(18), .COEFS({18'h32899, 18'h062E3, 18'h09459, 18'h0C0C7, 18'h2ECEE, 18'h076C8, 18'h1B7B3, 18'h04CCA, 18'h0B005, 18'h3781B, 18'h3586A, 18'h08F10, 18'h1ECE0, 18'h0B9C7, 18'h3656A, 18'h0790E, 18'h0FD8B, 18'h0790E, 18'h3656A, 18'h0B9C7, 18'h1ECE0, 18'h08F10, 18'h3586A, 18'h3781B, 18'h0B005, 18'h04CCA, 18'h1B7B3, 18'h076C8, 18'h2ECEE, 18'h0C0C7, 18'h09459, 18'h062E3, 18'h32899}), .SAMPLES(4000)) e6 (go, done[6]);
    fir_env #(.ARCH(2), .N(11), .DW(12), .CW(10), .COEFS({10'h0C7, 10'h080, 10'h07A, 10'h1A5, 10'h3F8, 10'h36B, 10'h3F8, 10'h1A5, 10'h07A, 10'h080, 10'h0C7}), .SAMPLES(4000)) e7 (go, done[7]);
    fir_env #(.ARCH(1), .N(5), .DW(10), .CW(9), .COEFS({9'h133, 9'h053, 9'h0F9, 9'h0B8, 9'h0FE}), .SAMPLES(4000)) e8 (go, done[8]);
    fir_env #(.ARCH(1), .N(16), .DW(8), .CW(8), .COEFS({16{8'h80}}), .SAMPLES(4000)) e9 (go, done[9]);
    fir_env #(.ARCH(0), .N(3), .DW(8), .CW(10), .COEFS({10'h397, 10'h2BF, 10'h3F5}), .SAMPLES(4000)) e10 (go, done[10]);
    fir_env #(.ARCH(0), .N(8), .DW(8), .CW(8), .COEFS({8{8'h80}}), .SAMPLES(4000)) e11 (go, done[11]);
    fir_env #(.ARCH(3), .N(2), .DW(8), .CW(8), .COEFS({8'h25, 8'h93}), .SAMPLES(4000)) e12 (go, done[12]);
    fir_env #(.ARCH(3), .N(13), .DW(12), .CW(10), .COEFS({10'h3F9, 10'h2CD, 10'h2B8, 10'h282, 10'h09E, 10'h050, 10'h35F, 10'h3E9, 10'h137, 10'h2BC, 10'h151, 10'h358, 10'h0F1}), .SAMPLES(4000)) e13 (go, done[13]);
    fir_env #(.ARCH(3), .N(16), .DW(8), .CW(8), .COEFS({16{8'h80}}), .SAMPLES(3000)) e14 (go, done[14]);
    fir_env #(.ARCH(3), .N(3), .DW(24), .CW(24), .COEFS({24'h2FEBD0, 24'h2334E5, 24'hE993BE}), .SAMPLES(4000)) e15 (go, done[15]);

    integer checks, errors;
    initial begin
        if ($test$plusargs("wave")) begin $dumpfile("sim/fir.vcd"); $dumpvars(0, demo); end
        #1 go = 1;
        wait (&done);
        checks = e0.checks + e1.checks + e2.checks + e3.checks + e4.checks + e5.checks + e6.checks + e7.checks + e8.checks + e9.checks + e10.checks + e11.checks + e12.checks + e13.checks + e14.checks + e15.checks;
        errors = e0.errors + e1.errors + e2.errors + e3.errors + e4.errors + e5.errors + e6.errors + e7.errors + e8.errors + e9.errors + e10.errors + e11.errors + e12.errors + e13.errors + e14.errors + e15.errors;
        if (errors == 0) $display("\n*** ALL TESTS PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
    initial begin #100_000_000 $display("\n*** TEST FAILED : timeout ***\n"); $finish; end

    demo demo ();
endmodule

// Small demo for the waveform picture: 4 taps, h = 0.125, 0.375, 0.375, 0.125.
// First a single sample of 80, then a step to 40.
module demo;
    reg clk = 0; initial repeat (60) #5 clk = ~clk;
    reg rst_n = 1, in_valid = 0; reg signed [7:0] in_data = 0;
    wire in_ready, out_valid, out_sat; wire signed [7:0] out_data;
    fir_filter #(.ARCH(2), .N(4), .DW(8), .CW(8), .COEFS({8'd16, 8'd48, 8'd48, 8'd16})) dut (.clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(1'b1), .out_data(out_data), .out_sat(out_sat));
    initial begin
        #2 rst_n = 0; #10 rst_n = 1;
        @(posedge clk) #1 in_valid = 1; in_data = 80;
        @(posedge clk) #1 in_data = 0;
        repeat (5) @(posedge clk); #1 in_data = 40;
    end
endmodule
