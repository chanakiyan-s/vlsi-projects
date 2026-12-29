`timescale 1ns/1ps
// =============================================================================
// Top testbench: known answers, 19 codes, 12 memory configurations
// =============================================================================
module tb_ecc;
    localparam NC = 19, NM = 12;
    integer errors = 0, checks = 0;
    reg  [NC:0] cs = 0; wire [NC-1:0] cd;
    reg  [NM:0] ms = 0; wire [NM-1:0] md;

    // ---------------- known answers: Hamming(7,4), as printed in textbooks
    // Order in books: p1 p2 d1 p3 d2 d3 d4. The extended code adds the overall parity.
    reg  [3:0] kd = 0; wire [3:0] kc;
    ecc_enc #(.K(4), .CW(4), .HSIAO(0)) u_k (.d(kd), .c(kc));
    wire [6:0] book = {kc[0], kc[1], kd[0], kc[2], kd[1], kd[2], kd[3]};
    task known(input [3:0] d1234, input [6:0] w); begin
        kd = {d1234[0], d1234[1], d1234[2], d1234[3]}; #1;
        checks = checks + 2;
        if (book !== w)          begin errors = errors + 1; $display("  [ERR] Hamming(7,4) %b gives %b, not %b", d1234, book, w); end
        if (^{book, kc[3]} !== 0) begin errors = errors + 1; $display("  [ERR] overall parity"); end
    end endtask

    // ---------------- codes
    codec_env #(4,   4, 0, 1) c0  (cs[0],  cd[0]);
    codec_env #(4,   4, 1, 1) c1  (cs[1],  cd[1]);
    codec_env #(8,   5, 0, 1) c2  (cs[2],  cd[2]);
    codec_env #(8,   5, 1, 1) c3  (cs[3],  cd[3]);
    codec_env #(11,  5, 0, 1) c4  (cs[4],  cd[4]);
    codec_env #(11,  5, 1, 1) c5  (cs[5],  cd[5]);
    codec_env #(16,  6, 0, 1) c6  (cs[6],  cd[6]);
    codec_env #(16,  6, 1, 1) c7  (cs[7],  cd[7]);
    codec_env #(26,  6, 1, 1) c8  (cs[8],  cd[8]);
    codec_env #(32,  7, 0, 1) c9  (cs[9],  cd[9]);
    codec_env #(32,  7, 1, 1) c10 (cs[10], cd[10]);
    codec_env #(57,  7, 1, 0) c11 (cs[11], cd[11]);
    codec_env #(64,  8, 0, 1) c12 (cs[12], cd[12]);
    codec_env #(64,  8, 1, 1) c13 (cs[13], cd[13]);
    codec_env #(77,  8, 1, 0) c14 (cs[14], cd[14]);
    codec_env #(120, 8, 1, 0) c15 (cs[15], cd[15]);
    codec_env #(128, 9, 0, 0) c16 (cs[16], cd[16]);
    codec_env #(128, 9, 1, 0) c17 (cs[17], cd[17]);
    codec_env #(247, 9, 1, 0) c18 (cs[18], cd[18]);
    // ---------------- memories:  DW  AW HS AE CNT PAT  OPS   SEED
    mem_env #(32,  5, 1, 1, 16, 16, 8000, 11) m0  (ms[0],  md[0]);
    mem_env #(32,  5, 0, 1, 16, 16, 8000, 12) m1  (ms[1],  md[1]);
    mem_env #(32,  4, 1, 0, 16, 16, 8000, 13) m2  (ms[2],  md[2]);
    mem_env #(32,  4, 0, 0, 4,  5,  8000, 14) m3  (ms[3],  md[3]);
    mem_env #(64,  5, 1, 1, 16, 16, 8000, 15) m4  (ms[4],  md[4]);
    mem_env #(64,  4, 0, 1, 6,  1,  8000, 16) m5  (ms[5],  md[5]);
    mem_env #(8,   3, 1, 1, 5,  7,  8000, 17) m6  (ms[6],  md[6]);
    mem_env #(8,   4, 1, 0, 8,  7,  8000, 18) m7  (ms[7],  md[7]);
    mem_env #(16,  6, 1, 1, 16, 16, 8000, 19) m8  (ms[8],  md[8]);
    mem_env #(24,  4, 0, 1, 16, 3,  8000, 20) m9  (ms[9],  md[9]);
    mem_env #(128, 4, 1, 1, 16, 16, 6000, 21) m10 (ms[10], md[10]);
    mem_env #(64,  8, 1, 1, 16, 16, 4000, 22) m11 (ms[11], md[11]);

    `define SUMC(n) checks = checks + c``n.checks; errors = errors + c``n.errors;
    `define SUMM(n) checks = checks + m``n.checks; errors = errors + m``n.errors;
    integer i;
    initial begin
        if ($test$plusargs("wave")) begin $dumpfile("sim/ecc.vcd"); $dumpvars(0, wave); end
        $display("Known answers, Hamming(7,4)");
        known(4'b0000, 7'b0000000); known(4'b1000, 7'b1110000); known(4'b0100, 7'b1001100);
        known(4'b1100, 7'b0111100); known(4'b0010, 7'b0101010); known(4'b1010, 7'b1011010);
        known(4'b0110, 7'b1100110); known(4'b1110, 7'b0010110); known(4'b0001, 7'b1101001);
        known(4'b1001, 7'b0011001); known(4'b0101, 7'b0100101); known(4'b1101, 7'b1010101);
        known(4'b0011, 7'b1000011); known(4'b1011, 7'b0110011); known(4'b0111, 7'b0001111);
        known(4'b1111, 7'b1111111);
        $display("Codes: every single and double error");
        for (i = 0; i < NC; i = i + 1) begin cs[i] = 1; wait (cd[i]); end
        $display("Memories");
        for (i = 0; i < NM; i = i + 1) begin ms[i] = 1; wait (md[i]); end
        `SUMC(0) `SUMC(1) `SUMC(2) `SUMC(3) `SUMC(4) `SUMC(5) `SUMC(6) `SUMC(7) `SUMC(8) `SUMC(9)
        `SUMC(10) `SUMC(11) `SUMC(12) `SUMC(13) `SUMC(14) `SUMC(15) `SUMC(16) `SUMC(17) `SUMC(18)
        `SUMM(0) `SUMM(1) `SUMM(2) `SUMM(3) `SUMM(4) `SUMM(5) `SUMM(6) `SUMM(7) `SUMM(8) `SUMM(9) `SUMM(10) `SUMM(11)
        $display("TOTAL: %0d checks, %0d errors", checks, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TEST FAILED");
        $finish;
    end
    initial begin #400_000_000 $display("TEST FAILED: timeout"); $finish; end
    wave_demo wave ();
endmodule
