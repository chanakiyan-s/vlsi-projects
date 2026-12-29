`timescale 1ns/1ps
// Runs one instruction stream on a gate-level netlist (used by power.py).
module tb_power;
    reg clk = 0, rst_n = 0; always #500 clk = ~clk;     // long enough for every ripple to settle
    reg [71:0] stim [0:4095]; reg [35:0] exp [0:4095];
    reg [71:0] s = 0; reg [255*8-1:0] dir;
    wire in_ready, out_valid, pwr_en; wire [31:0] result; wire [3:0] flags;
    reg [3:0] ack = 0;                                  // supply good 4 cycles after the request
    net dut (.clk(clk), .rst_n(rst_n), .scan_en(1'b0), .in_valid(s[68]), .in_ready(in_ready),
             .op(s[67:64]), .a(s[63:32]), .b(s[31:0]), .out_valid(out_valid), .out_ready(1'b1),
             .result(result), .flags(flags), .sleep_en(1'b1), .mul_pwr_en(pwr_en), .mul_pwr_ack(ack[3]));
    integer p = 0, o = 0, cyc = 0, bad = 0, nexp, r1, r2;
    initial begin
        r1 = $value$plusargs("dir=%s", dir); r2 = $value$plusargs("nexp=%d", nexp);
        $readmemh({dir, "/stim.hex"}, stim, 0, 2059); $readmemh({dir, "/exp.hex"}, exp, 0, nexp - 1);
        #2200 rst_n = 1;
    end
    always @(posedge clk) begin
        ack <= rst_n ? {ack[2:0], pwr_en} : 4'd0;       // pwr_en is X until the first reset clock
        if (out_valid === 1'b1) begin if ({flags, result} !== exp[o]) bad = bad + 1; o = o + 1; end
        if (rst_n) begin
            if (!s[68] || in_ready) begin
                if (p == 60) begin dut.clear; cyc = 0; end      // warm-up is over
                if (p < 2060) s <= #1 stim[p]; else s[68] <= #1 1'b0;
                p = p + 1;
            end
            cyc = cyc + 1;
            if (p == 2061) begin
                $display("C %0d", cyc); dut.dump;
                p = 2062;
            end
            if (p == 2070) begin
                if (bad == 0 && o == nexp) $display("GLS OK"); else $display("GLS FAIL bad=%0d o=%0d of %0d", bad, o, nexp);
                $finish;
            end
        end
    end
    initial begin #10_000_000 $display("GLS FAIL timeout"); $finish; end
endmodule
