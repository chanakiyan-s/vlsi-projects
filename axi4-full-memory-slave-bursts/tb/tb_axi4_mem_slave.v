// Runs all tests in 8 configurations.   vvp ... [+only=N] [+stop] [+scale=N]
`timescale 1ns/1ps
module tb_axi4_mem_slave;
    axi_env #(.CFG(0)) e0 ();                                                                             // default: 64 bit, 16 KB
    axi_env #(.CFG(1), .DATA_W(32),   .MEM_AW(12), .ID_W(4), .EX_N(2), .OUT_REG(1), .Q_AW(1)) e1 ();
    axi_env #(.CFG(2), .DATA_W(8),    .MEM_AW(12), .ID_W(2), .EX_N(1), .OUT_REG(0), .Q_AW(1)) e2 ();
    axi_env #(.CFG(3), .DATA_W(16),   .MEM_AW(13), .ID_W(3), .EX_N(3), .OUT_REG(0), .Q_AW(3), .ADDR_W(20)) e3 ();
    axi_env #(.CFG(4), .DATA_W(128),  .MEM_AW(14), .ID_W(6), .EX_N(4), .OUT_REG(1), .Q_AW(2), .ADDR_W(40)) e4 ();
    axi_env #(.CFG(5), .DATA_W(256),  .MEM_AW(13), .ID_W(4), .EX_N(0), .OUT_REG(0), .Q_AW(2)) e5 ();       // no exclusive access
    axi_env #(.CFG(6), .DATA_W(512),  .MEM_AW(14), .ID_W(4), .EX_N(1), .OUT_REG(1), .Q_AW(4)) e6 ();
    axi_env #(.CFG(7), .DATA_W(1024), .MEM_AW(14), .ID_W(3), .EX_N(2), .OUT_REG(0), .Q_AW(2), .ADDR_W(15)) e7 ();
    integer only = -1, errors, checks;
    initial begin
        if ($value$plusargs("only=%d", only)) ;
        if (only < 0 || only == 0) e0.run;
        if (only < 0 || only == 1) e1.run;
        if (only < 0 || only == 2) e2.run;
        if (only < 0 || only == 3) e3.run;
        if (only < 0 || only == 4) e4.run;
        if (only < 0 || only == 5) e5.run;
        if (only < 0 || only == 6) e6.run;
        if (only < 0 || only == 7) e7.run;
        errors = e0.errors + e1.errors + e2.errors + e3.errors + e4.errors + e5.errors + e6.errors + e7.errors;
        checks = e0.checks + e1.checks + e2.checks + e3.checks + e4.checks + e5.checks + e6.checks + e7.checks;
        $display("%0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        $finish(0);
    end
endmodule
