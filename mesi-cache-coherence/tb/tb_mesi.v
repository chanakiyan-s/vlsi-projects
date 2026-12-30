`timescale 1ns/1ps
// Runs mesi_env in 9 configurations, one after the other.
// +only=k runs one of them, +n=k sets the length of the random test, +stop ends at the first error.
module tb_mesi;
    localparam C = 9;
    reg  [C-1:0] go = 0;
    wire [C-1:0] fin;
    mesi_env #(.NAME("c0"))                                                        e0 (go[0], fin[0]);
    mesi_env #(.NAME("c1"), .PROTO(0))                                             e1 (go[1], fin[1]);
    mesi_env #(.NAME("c2"), .PROTO(2))                                             e2 (go[2], fin[2]);
    mesi_env #(.NAME("c3"), .N(2), .SETS(4), .LINE_WORDS(2))                       e3 (go[3], fin[3]);
    mesi_env #(.NAME("c4"), .N(2), .SETS(1), .LINE_WORDS(1), .DW(8), .AW(6))       e4 (go[4], fin[4]);
    mesi_env #(.NAME("c5"), .N(3), .SETS(2), .LINE_WORDS(8), .DW(64), .PROTO(2))   e5 (go[5], fin[5]);
    mesi_env #(.NAME("c6"), .N(8), .SETS(8), .LINE_WORDS(8))                       e6 (go[6], fin[6]);
    mesi_env #(.NAME("c7"), .N(5), .SETS(16), .LINE_WORDS(4), .DW(16), .PROTO(0))  e7 (go[7], fin[7]);
    mesi_env #(.NAME("c8"), .N(8), .SETS(1), .LINE_WORDS(4), .PROTO(2))            e8 (go[8], fin[8]);

    integer i, only;
    integer total_err; longint total_chk, total_ops;
    initial begin
        if (!$value$plusargs("only=%d", only)) only = -1;
        for (i = 0; i < C; i = i + 1) if (only < 0 || only == i) begin go[i] = 1; wait (fin[i]); end
        total_err = e0.errors+e1.errors+e2.errors+e3.errors+e4.errors+e5.errors+e6.errors+e7.errors+e8.errors;
        total_chk = e0.checks+e1.checks+e2.checks+e3.checks+e4.checks+e5.checks+e6.checks+e7.checks+e8.checks;
        total_ops = e0.ops+e1.ops+e2.ops+e3.ops+e4.ops+e5.ops+e6.ops+e7.ops+e8.ops;
        $display("");
        if (total_err == 0) $display("*** ALL TESTS PASSED: %0d memory operations, %0d checks, 0 errors ***", total_ops, total_chk);
        else                $display("*** TEST FAILED: %0d errors ***", total_err);
        $finish;
    end
endmodule
