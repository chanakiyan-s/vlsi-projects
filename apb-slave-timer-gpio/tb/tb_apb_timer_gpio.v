`timescale 1ns/1ps
// Runs the same test environment on three configurations, one after another.
module tb_apb_timer_gpio;
    reg go = 0;
    wire f0, f1, f2;
    tb_env #(.N(16), .WAIT_STATES(0)) e0 (.go(go), .finished(f0));
    tb_env #(.N(32), .WAIT_STATES(3)) e1 (.go(f0), .finished(f1));
    tb_env #(.N(5),  .WAIT_STATES(1)) e2 (.go(f1), .finished(f2));

    integer errors, checks, xfers;
    initial begin
        $dumpfile("sim/apb_timer_gpio.vcd"); $dumpvars(0, e0);
        #20000 $dumpoff;                         // the first 20 us are enough to look at
    end
    initial begin
        #1 go = 1;
        $display("--- 16 pins, 0 wait states"); wait (f0);
        $display("--- 32 pins, 3 wait states"); wait (f1);
        $display("--- 5 pins, 1 wait state");   wait (f2);
        errors = e0.errors + e0.chk.errors + e0.model.errors + e1.errors + e1.chk.errors + e1.model.errors
               + e2.errors + e2.chk.errors + e2.model.errors;
        checks = e0.checks + e0.chk.checks + e0.model.checks + e1.checks + e1.chk.checks + e1.model.checks
               + e2.checks + e2.chk.checks + e2.model.checks;
        xfers  = e0.xfers + e1.xfers + e2.xfers;
        if (errors == 0) $display("\n*** TEST PASSED : %0d transfers, %0d checks, 0 errors ***\n", xfers, checks);
        else             $display("\n*** TEST FAILED : %0d errors ***\n", errors);
        $finish;
    end
    initial begin #100_000_000 $display("*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
