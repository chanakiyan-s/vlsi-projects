`timescale 1ns/1ps
// Runs router_env in seven configurations, one after the other.
module tb_router #(parameter PK = 400);
    reg [7:0] go = 1; wire [6:0] fin;
    router_env #(.PK(PK), .V(2), .D(4),             .ID(0), .DUMP(1)) e0 (.go(go[0]), .finished(fin[0]));
    router_env #(.PK(PK), .V(1), .D(4),             .ID(1)) e1 (.go(go[1]), .finished(fin[1]));
    router_env #(.PK(PK), .V(1), .D(5), .DW(64),    .ID(2)) e2 (.go(go[2]), .finished(fin[2]));
    router_env #(.PK(PK), .V(2), .D(2), .O1TURN(1), .ID(3)) e3 (.go(go[3]), .finished(fin[3]));
    router_env #(.PK(PK), .V(4), .D(4), .O1TURN(1), .ID(4)) e4 (.go(go[4]), .finished(fin[4]));
    router_env #(.PK(PK), .V(3), .D(3), .DW(24),    .ID(5)) e5 (.go(go[5]), .finished(fin[5]));
    router_env #(.PK(PK), .V(2), .D(1),             .ID(6)) e6 (.go(go[6]), .finished(fin[6]));
    integer i, checks, errors;
    initial begin
        for (i = 0; i < 7; i = i + 1) begin go[i] = 1; wait (fin[i]); end
        $display("");
        checks = e0.checks + e1.checks + e2.checks + e3.checks + e4.checks + e5.checks + e6.checks;
        errors = e0.errors + e1.errors + e2.errors + e3.errors + e4.errors + e5.errors + e6.errors;
        if (errors == 0) $display("*** ROUTER TESTS PASSED : %0d checks, 0 errors ***", checks);
        else             $display("*** ROUTER TESTS FAILED : %0d errors in %0d checks ***", errors, checks);
        $finish;
    end
    initial begin #2_000_000_000 $display("*** ROUTER TESTS FAILED : TIMEOUT ***"); $finish; end
endmodule
