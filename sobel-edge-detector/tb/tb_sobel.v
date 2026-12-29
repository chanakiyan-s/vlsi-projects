`timescale 1ns/1ps
// Runs five configurations of the detector. See sobel_env.v for the tests.
module tb_sobel;
    reg go = 0;
    wire [4:0] done;
    sobel_env #(.DW(8),  .MAXW(16),  .ID(0), .FRAMES(150)) e0 (go, done[0]);
    sobel_env #(.DW(8),  .MAXW(100), .ID(1), .FRAMES(150)) e1 (go, done[1]);
    sobel_env #(.DW(12), .MAXW(33),  .ID(2), .FRAMES(150)) e2 (go, done[2]);
    sobel_env #(.DW(10), .MAXW(5),   .ID(3), .FRAMES(150)) e3 (go, done[3]);
    sobel_env #(.DW(2),  .MAXW(2),   .ID(4), .FRAMES(150)) e4 (go, done[4]);
    integer checks, errors;
    initial begin
        if ($test$plusargs("wave")) begin $dumpfile("sim/sobel.vcd"); $dumpvars(0, e0.dut); #3000 $dumpoff; end
    end
    initial begin
        #1 go = 1;
        wait (&done);
        checks = e0.checks + e1.checks + e2.checks + e3.checks + e4.checks;
        errors = e0.errors + e1.errors + e2.errors + e3.errors + e4.errors;
        if (errors == 0) $display("\n*** ALL TESTS PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
endmodule
