`timescale 1ns/1ps
// Runs mesh_env in nine configurations, one after the other. FIRST = 8 runs only
// the last, small one (for Icarus Verilog, which is slow on large meshes).
module tb_mesh #(parameter PK = 300, parameter FIRST = 0);
    reg [8:0] go = 0; wire [8:0] fin;
    mesh_env #(.PK(PK), .NX(4), .NY(4), .V(2), .D(4), .ID(0))             e0 (.go(go[0]), .finished(fin[0]));
    mesh_env #(.PK(PK),   .NX(4), .NY(4), .V(1), .D(5), .ID(1))             e1 (.go(go[1]), .finished(fin[1]));
    mesh_env #(.PK(PK), .NX(4), .NY(4), .V(2), .D(4), .O1TURN(1), .ID(2)) e2 (.go(go[2]), .finished(fin[2]));
    mesh_env #(.PK(PK), .NX(3), .NY(5), .V(1), .D(2), .YX(1), .ID(3))     e3 (.go(go[3]), .finished(fin[3]));
    mesh_env #(.PK(PK), .NX(5), .NY(3), .V(4), .D(3), .O1TURN(1), .ID(4)) e4 (.go(go[4]), .finished(fin[4]));
    mesh_env #(.PK(PK), .NX(2), .NY(2), .V(3), .D(1), .ID(5))             e5 (.go(go[5]), .finished(fin[5]));
    mesh_env #(.PK(PK), .NX(6), .NY(1), .V(1), .D(3), .ID(6))             e6 (.go(go[6]), .finished(fin[6]));
    mesh_env #(.PK(PK), .NX(1), .NY(1), .V(2), .D(4), .ID(7))             e7 (.go(go[7]), .finished(fin[7]));
    mesh_env #(.PK(PK), .NX(3), .NY(2), .V(2), .D(5), .O1TURN(1), .ID(8)) e8 (.go(go[8]), .finished(fin[8]));
    integer i, checks, errors;
    initial begin
        for (i = FIRST; i < 9; i = i + 1) begin go[i] = 1; wait (fin[i] === 1); end
        checks = e0.checks + e1.checks + e2.checks + e3.checks + e4.checks + e5.checks + e6.checks + e7.checks + e8.checks;
        errors = e0.errors + e1.errors + e2.errors + e3.errors + e4.errors + e5.errors + e6.errors + e7.errors + e8.errors;
        if (errors == 0) $display("*** MESH TESTS PASSED : %0d checks, 0 errors ***", checks);
        else             $display("*** MESH TESTS FAILED : %0d errors in %0d checks ***", errors, checks);
        $finish;
    end
    initial begin #2_000_000_000 $display("*** MESH TESTS FAILED : TIMEOUT ***"); $finish; end
endmodule
