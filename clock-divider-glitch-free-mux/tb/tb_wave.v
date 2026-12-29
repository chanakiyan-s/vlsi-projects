`timescale 1ns/1ps
// Short scene for the two pictures in docs/
module tb_wave;
    reg cclk = 0; always #5 cclk = ~cclk;
    reg clk_a = 0; always #4 clk_a = ~clk_a;
    reg clk_b = 0; always #7.3 clk_b = ~clk_b;
    reg rst_n = 1, sel = 0, load = 0; reg [3:0] div_int = 1;
    wire clk_src, ready, clk_div, tick, busy, active;
    clkmux_safe #(.N(2), .SW(1), .TIMEOUT(63)) mux (.cclk(cclk), .rst_n(rst_n), .sel(sel), .clk_i({clk_b, clk_a}), .clk_o(clk_src),
        .active(active), .ready(ready), .forced_off(), .no_clock());
    reg drst = 1;
    clkdiv #(.W(4), .FW(2)) dv (.clk(clk_src), .rst_n(drst), .div_load(load), .div_int(div_int), .div_frac(2'd0),
        .div_busy(busy), .tick(tick), .clk_o(clk_div));
    wire [1:0] en = mux.en; wire pos = dv.pos, neg = dv.neg, byp = dv.byp;

    // classic mux with sel turned back too early: fast a2, slow b2
    reg a2 = 0; always #2.5 a2 = ~a2;
    reg b2 = 0; always #11 b2 = ~b2;
    reg sel2 = 0; wire classic_out;
    clkmux2 cl (.clk0(a2), .clk1(b2), .rst_n(rst_n), .sel(sel2), .clk_o(classic_out));
    wire en0 = cl.en0, en1 = cl.en1;

    task ld(input integer n); begin @(negedge clk_src) load = 1; div_int = n; @(negedge clk_src) load = 0; end endtask
    initial begin
        $dumpfile("sim/wave.vcd"); $dumpvars(0, tb_wave);
        #1 rst_n = 0; drst = 0; #20 rst_n = 1; #90; @(negedge clk_src) drst = 1;
        #25 ld(3); #60 ld(4);
        #70 @(negedge cclk) sel = 1;
        #130 ld(1);
        #300 @(negedge a2) sel2 = 1; wait (en0 == 0); @(posedge b2) #2 sel2 = 0;
        #300 $finish;
    end
endmodule
