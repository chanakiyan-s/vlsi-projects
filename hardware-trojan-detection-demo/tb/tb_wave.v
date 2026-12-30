`timescale 1ns/1ps
// Only for docs/waveform.png: the guard with trojan 1 behind it. The first block is
// ordinary, the second one contains the trigger. See tb_present.v for the real tests.
module tb_wave;
    `include "present_ref.vh"
    reg clk = 0, rst_n = 0, u_in_valid = 0; always #5 clk = ~clk;
    reg [79:0] key = 80'h0123_4567_89AB_CDEF_1234; reg [63:0] pt = 0;
    wire u_in_ready, u_out_valid, civ, cir, cv, cr; wire [63:0] u_out_ct, cp, cc; wire [79:0] ck; wire [2:0] alarm;
    present80_guard u_g (.clk(clk), .rst_n(rst_n), .u_in_valid(u_in_valid), .u_in_ready(u_in_ready), .u_in_key(key), .u_in_pt(pt),
        .u_out_valid(u_out_valid), .u_out_ready(1'b1), .u_out_ct(u_out_ct), .c_in_valid(civ), .c_in_ready(cir), .c_in_key(ck), .c_in_pt(cp),
        .c_out_valid(cv), .c_out_ready(cr), .c_out_ct(cc), .alarm(alarm));
    present80_infected #(.TROJAN(1)) u_c (.clk(clk), .rst_n(rst_n), .in_valid(civ), .in_ready(cir), .in_key(ck), .in_pt(cp),
        .out_valid(cv), .out_ready(cr), .out_ct(cc));
    task send(input [63:0] p); begin @(negedge clk) u_in_valid = 1; pt = p; @(negedge clk) u_in_valid = 0; repeat (64) @(negedge clk); end endtask
    initial begin
        $dumpfile("sim/tb_wave.vcd"); $dumpvars(0, tb_wave);
        repeat (2) @(negedge clk); rst_n = 1;
        send(64'h1122_3344_5566_7788);
        send(ref_pt_for(64'hCAFE_F00D_5EED_C0DE, 16, key));
        $display("alarm %b", alarm); $finish;
    end
endmodule
