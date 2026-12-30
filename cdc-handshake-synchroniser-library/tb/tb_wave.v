`timescale 1ns/1ps
// Three words through each crossing, for docs/waveform.png.
module tb_wave;
    reg s_clk = 0, d_clk = 0, rst_n = 1;
    always #5 s_clk = ~s_clk;
    initial begin #3; forever #6.1 d_clk = ~d_clk; end
    reg [7:0] n4 = 8'hA1, n2 = 8'hA1, nf = 8'hA1;
    wire r4, r2, rf, v4, v2, vf; wire [7:0] q4, q2, qf;
    cdc_hs4   hs4   (.s_clk(s_clk), .s_rst_n(rst_n), .s_valid(n4 < 8'hA4), .s_ready(r4), .s_data(n4), .d_clk(d_clk), .d_rst_n(rst_n), .d_valid(v4), .d_ready(1'b1), .d_data(q4));
    cdc_hs2   hs2   (.s_clk(s_clk), .s_rst_n(rst_n), .s_valid(n2 < 8'hA4), .s_ready(r2), .s_data(n2), .d_clk(d_clk), .d_rst_n(rst_n), .d_valid(v2), .d_ready(1'b1), .d_data(q2));
    cdc_fifo2 fifo2 (.s_clk(s_clk), .s_rst_n(rst_n), .s_valid(nf < 8'hA4), .s_ready(rf), .s_data(nf), .d_clk(d_clk), .d_rst_n(rst_n), .d_valid(vf), .d_ready(1'b1), .d_data(qf));
    always @(posedge s_clk) if (rst_n) begin
        if (r4 && n4 < 8'hA4) n4 <= n4 + 1;
        if (r2 && n2 < 8'hA4) n2 <= n2 + 1;
        if (rf && nf < 8'hA4) nf <= nf + 1;
    end
    initial begin
        cdc_cfg.window = 1.0; cdc_cfg.hold = 0.1; cdc_cfg.dly = 11.0; cdc_cfg.skew = 1.0;
        $dumpfile("sim/wave.vcd"); $dumpvars(0, tb_wave);
        #1 rst_n = 0; #20 rst_n = 1; #420 $finish;
    end
endmodule
