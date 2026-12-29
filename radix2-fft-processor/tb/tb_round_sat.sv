`timescale 1ns/1ps
// =============================================================================
// Exhaustive test of round_sat: every input, both scale settings, all three
// rounding modes. Exact ties are very rare in random FFT data (about one in
// 2^(TW-1)), so the rounder needs its own test.
// The expected value comes from real arithmetic, which is exact at this size.
// =============================================================================
module tb_round_sat;
    localparam IW = 12, OW = 5;
    reg  signed [IW-1:0] x;
    reg                  scale;
    integer checks = 0, errors = 0, ties = 0, clamps = 0;

    genvar m, f;
    generate
        for (m = 0; m < 3; m = m + 1) begin : g_m
            for (f = 0; f < 5; f = f + 2) begin : g_f        // F = 0, 2, 4
                wire signed [OW-1:0] y;
                wire                 ovf;
                round_sat #(.IW(IW), .F(f), .OW(OW), .RND(m)) dut (.x(x), .scale(scale), .y(y), .ovf(ovf));
                real    v, fr;
                integer q, c;
                always @(negedge scale or posedge scale or x) begin
                    #1;
                    v  = $itor(x) / (2.0 ** (f + scale));
                    q  = $rtoi($floor(v));
                    fr = v - $floor(v);
                    if (fr == 0.5) ties = ties + 1;
                    if (m == 1 && fr >= 0.5) q = q + 1;
                    if (m == 2 && (fr > 0.5 || (fr == 0.5 && (q & 1)))) q = q + 1;
                    c = (q > 15) ? 15 : (q < -16) ? -16 : q;
                    if (c != q) clamps = clamps + 1;
                    checks = checks + 1;
                    if (y !== c || ovf !== (c != q)) begin
                        errors = errors + 1;
                        if (errors < 5) $display("  ERROR mode %0d F %0d scale %0d x %0d: got %0d %b, expected %0d", m, f, scale, x, y, ovf, c);
                    end
                end
            end
        end
    endgenerate

    integer i, s;
    initial begin
        for (s = 0; s < 2; s = s + 1)
            for (i = -(1 << (IW-1)); i < (1 << (IW-1)); i = i + 1) begin
                x = i; scale = s;
                #2;
            end
        if (ties == 0 || clamps == 0 || checks != 2*9*(1 << IW)) errors = errors + 1;
        $display("RESULT round_sat, all inputs, %0d exact ties, %0d clamped: %0d checks, %0d errors",
                 ties, clamps, checks, errors);
        $finish;
    end
endmodule
