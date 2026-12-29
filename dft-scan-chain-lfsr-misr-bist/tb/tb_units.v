// LFSR and MISR on their own.
`timescale 1ns/1ps

// Full-period test of both LFSR forms at one width.
module lfsr_period #(parameter W = 4) (input clk, input rst_n, output reg done, output integer errs);
    wire [W-1:0] f, g;
    lfsr #(.W(W), .GALOIS(0)) u_f (.clk(clk), .rst_n(rst_n), .load(1'b0), .seed({W{1'b0}}), .en(1'b1), .q(f));
    lfsr #(.W(W), .GALOIS(1)) u_g (.clk(clk), .rst_n(rst_n), .load(1'b0), .seed({W{1'b0}}), .en(1'b1), .q(g));
    reg [(1<<W)-1:0] sf, sg;
    integer k;
    initial begin
        done = 0; errs = 0; sf = 0; sg = 0;
        @(posedge rst_n);
        // every non-zero state exactly once ...
        for (k = 0; k < (1 << W) - 1; k = k + 1) begin
            @(negedge clk);
            if (f == 0 || sf[f]) errs = errs + 1;
            if (g == 0 || sg[g]) errs = errs + 1;
            sf[f] = 1; sg[g] = 1;
        end
        // ... and then the first state again
        @(negedge clk);
        if (!(&sf[(1<<W)-1:1]) || !(&sg[(1<<W)-1:1])) errs = errs + 1;
        if (k != (1 << W) - 1) errs = errs + 1;
        done = 1;
    end
endmodule

// MISR against long division of polynomials, and its linearity.
module misr_check #(parameter W = 16, parameter N = 4, parameter [32:0] POLY = 0)
                   (input clk, input rst_n, output reg done, output integer errs, output integer checks);
    reg clr, en; reg [N-1:0] a, b;
    wire [W-1:0] qa, qb, qx;
    misr #(.W(W), .N(N)) u_a (.clk(clk), .rst_n(rst_n), .clr(clr), .en(en), .d(a), .sig(qa));
    misr #(.W(W), .N(N)) u_b (.clk(clk), .rst_n(rst_n), .clr(clr), .en(en), .d(b), .sig(qb));
    misr #(.W(W), .N(N)) u_x (.clk(clk), .rst_n(rst_n), .clr(clr), .en(en), .d(a ^ b), .sig(qx));
    localparam LEN = 200;
    reg [LEN+W+N:0] num;          // message polynomial, divided afterwards
    integer t, k, j, n;
    initial begin
        done = 0; errs = 0; checks = 0; clr = 0; en = 0; a = 0; b = 0;
        @(posedge rst_n);
        for (t = 0; t < 100; t = t + 1) begin
            @(negedge clk); clr = 1; en = 1; a = $random; b = $random;     // clr wins over en
            @(negedge clk); clr = 0; num = 0; n = 1 + ($urandom % LEN);
            if (qa !== 0) errs = errs + 1;
            for (k = 0; k < n; k = k + 1) begin
                a = $random; b = $random; en = 1;
                num = (num << 1) ^ a;
                @(negedge clk);
                if ($urandom % 4 == 0) begin                               // en = 0 holds
                    en = 0; a = $random; b = $random;
                    @(negedge clk);
                end
            end
            en = 0;
            for (j = LEN + W + N; j >= W; j = j - 1)
                if (num[j]) num = num ^ ({{(LEN+N){1'b0}}, POLY[W:0]} << (j - W));
            if (qa !== num[W-1:0]) errs = errs + 1;
            if (qx !== (qa ^ qb))  errs = errs + 1;
            checks = checks + 3;
        end
        done = 1;
    end
endmodule

module tb_units;
    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    initial begin #12 rst_n = 1; end

    wire [16:2] pdone; wire [31:0] perr [16:2];
    genvar w;
    generate for (w = 2; w <= 16; w = w + 1) begin : g_w
        lfsr_period #(.W(w)) u (.clk(clk), .rst_n(rst_n), .done(pdone[w]), .errs(perr[w]));
    end endgenerate

    // Polynomials typed in here again, so that a wrong table entry is noticed.
    wire [3:0] mdone; wire [31:0] merr [0:3], mchk [0:3];
    misr_check #(.W(4),  .N(4), .POLY(33'h13))        m0 (clk, rst_n, mdone[0], merr[0], mchk[0]);
    misr_check #(.W(8),  .N(3), .POLY(33'h187))       m1 (clk, rst_n, mdone[1], merr[1], mchk[1]);
    misr_check #(.W(16), .N(4), .POLY(33'h1100b))     m2 (clk, rst_n, mdone[2], merr[2], mchk[2]);
    misr_check #(.W(32), .N(8), .POLY(33'h100400007)) m3 (clk, rst_n, mdone[3], merr[3], mchk[3]);

    // load, hold and zero seed on the 24-bit LFSR that the BIST uses
    reg load = 0, en = 0; reg [23:0] seed = 0; wire [23:0] q;
    lfsr #(.W(24)) u_l (.clk(clk), .rst_n(rst_n), .load(load), .seed(seed), .en(en), .q(q));

    integer i, errs = 0, checks = 0;
    reg [23:0] r;
    initial begin
        @(posedge rst_n);
        @(negedge clk); load = 1; seed = 0; en = 1;
        @(negedge clk); if (q !== 24'd1) begin errs = errs + 1; $display("zero seed not replaced"); end
        for (i = 0; i < 2000; i = i + 1) begin
            seed = $random; load = (i % 50 == 0); en = $random;
            // recurrence a(n+24) = a(n+7) + a(n+2) + a(n+1) + a(n), newest bit in q[0]
            r = load ? (seed == 0 ? 24'd1 : seed) : en ? {q[22:0], q[16] ^ q[21] ^ q[22] ^ q[23]} : q;
            @(negedge clk);
            checks = checks + 1;
            if (q !== r) begin errs = errs + 1; $display("lfsr24 step %0d: %h, expected %h", i, q, r); end
        end
        wait (&pdone & &mdone);
        for (i = 2; i <= 16; i = i + 1) begin errs = errs + perr[i]; checks = checks + 2 * ((1 << i) - 1); end
        for (i = 0; i < 4; i = i + 1)   begin errs = errs + merr[i]; checks = checks + mchk[i]; end
        $display("units: LFSR widths 2 to 16, both forms, full period; 24-bit load, hold and step;");
        $display("       MISR at 4, 8, 16, 32 bits against polynomial division: %0d checks, %0d errors", checks, errs);
        if (errs == 0) $display("UNIT TESTS PASSED"); else $display("UNIT TESTS FAILED");
        $finish;
    end
endmodule
