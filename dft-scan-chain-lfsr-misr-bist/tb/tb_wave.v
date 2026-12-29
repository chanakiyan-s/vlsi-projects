// A very short BIST run (two patterns), only to draw docs/waveform.png.
`timescale 1ns/1ps
module tb_wave;
    `include "netlist/golden.vh"
    reg clk = 1, rst_n = 0;
    always #5 clk = ~clk;
    reg cmd_valid = 0, tmr_en = 0; reg [2:0] cmd_op = 0; reg [7:0] cmd_data = 0;
    wire [7:0] acc; wire carry, zero, ovf, parity, irq; wire [13:0] tmr;
    reg test_mode = 0, scan_en = 0; reg [3:0] scan_in = 0; wire [3:0] scan_out;
    reg bist_start = 0; reg [15:0] bist_npat = 2, bist_golden = golden_for(2);
    wire bist_busy, bist_done, bist_pass; wire [15:0] bist_sig;
    lbist_top dut (.*);
    wire scan_shift = dut.shift;
    wire misr_en    = dut.compact;
    wire capture    = bist_busy & (dut.u_ctrl.state == 3'd3);
    wire [3:0] chain_in  = dut.si;
    wire [3:0] chain_out = dut.so;
    wire core_rst_n = dut.core_rst_n;
    initial begin
        $dumpfile("sim/wave.vcd"); $dumpvars(0, tb_wave);
        #11 rst_n = 1;
        @(posedge clk) #1 cmd_valid = 1; cmd_data = 8'h5A;
        @(posedge clk) #1 cmd_valid = 0;
        repeat (2) @(posedge clk);
        #1 bist_start = 1; @(posedge clk); #1 bist_start = 0;
        wait (bist_done); repeat (4) @(posedge clk);
        $finish;
    end
endmodule
