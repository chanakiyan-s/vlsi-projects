`timescale 1ns/1ps
// =============================================================================
// Testbench: runs sw/program.hex on the pipelined core, watches the TOHOST
// address (0x400) for the PASS/FAIL code, prints CPI and a pipeline trace.
// =============================================================================
module tb_riscv_soc;
    reg clk = 0, rst_n = 0;
    wire [31:0] cycles, instret, dbg_addr, dbg_wdata;
    wire dbg_we;

    riscv_soc #(.INIT("sw/program.hex")) dut (
        .clk(clk), .rst_n(rst_n), .cycle_cnt(cycles), .instret_cnt(instret),
        .dbg_we(dbg_we), .dbg_addr(dbg_addr), .dbg_wdata(dbg_wdata));

    always #5 clk = ~clk;

    integer stalls = 0, flushes = 0, trace = 0;
    initial if ($test$plusargs("trace")) trace = 1;

    always @(posedge clk) if (rst_n) begin
        if (dut.u_core.stall)    stalls  = stalls + 1;
        if (dut.u_core.redirect) flushes = flushes + 1;
        if (trace)
            $display("%6t  IF pc=%h | ID %h | EX pc=%h v=%b | stall=%b redir=%b",
                     $time, dut.u_core.pc, dut.u_core.ifid_instr,
                     dut.u_core.idex_pc, dut.u_core.idex_valid,
                     dut.u_core.stall, dut.u_core.redirect);
    end

    always @(posedge clk) if (rst_n && dbg_we && dbg_addr == 32'h400) begin
        $display("------------------------------------------------------------");
        if (dbg_wdata == 32'd1)
            $display("*** TEST PASSED : all 13 test groups passed ***");
        else
            $display("*** TEST FAILED : test group %0d ***", dbg_wdata >> 1);
        $display("cycles=%0d  instructions retired=%0d  CPI=%0.3f",
                 cycles, instret, cycles * 1.0 / instret);
        $display("load-use stalls=%0d  branch/jump flushes=%0d", stalls, flushes);
        $display("------------------------------------------------------------");
        #20 $finish;
    end

    initial begin
        $dumpfile("sim/riscv_soc.vcd");
        $dumpvars(0, tb_riscv_soc);
        #22 rst_n = 1;
        #200000;
        $display("*** TEST FAILED : TIMEOUT ***");
        $finish;
    end
endmodule
