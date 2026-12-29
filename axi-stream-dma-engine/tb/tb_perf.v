// Measured speed, 64 bit bus. Every result is still checked byte by byte.
`timescale 1ns/1ps
module tb_perf;
    reg clk = 0;
    always #5 clk = ~clk;
    integer bad = 0, k, l;
    dma_env #(64, 16, 7, 1, 3, 24, 32'h1000_0000, 0) p0 (clk);
    dma_env #(64, 16, 7, 2, 3, 24, 32'h1000_0000, 0) p1 (clk);
    dma_env #(64, 16, 7, 4, 3, 24, 32'h1000_0000, 0) p2 (clk);
    dma_env #(64, 16, 7, 8, 3, 24, 32'h1000_0000, 0) p3 (clk);
    dma_env #(64, 64, 7, 1, 3, 24, 32'h1000_0000, 0) p4 (clk);
    dma_env #(64, 64, 7, 2, 3, 24, 32'h1000_0000, 0) p5 (clk);
    dma_env #(64,  4, 7, 8, 3, 24, 32'h1000_0000, 0) p6 (clk);
    // 4 transfers of 8 KB
    `define ROW(p) begin \
        $write("%5d | %4d ", p.MAX_BURST, p.MAX_OUT); \
        for (k = 0; k < 4; k = k + 1) begin p.bench(k == 0 ? 2 : k == 1 ? 20 : k == 2 ? 50 : 100, 4, 8192, 0); $write("| %3d %3d ", p.pm, p.ps); end \
        $display(""); bad = bad + p.errors; end
    initial begin
        $display("Percent of one word per clock: MM2S S2MM, for memory latencies of 2, 20, 50 and 100 clocks");
        $display("burst | open |    2    |   20    |   50    |  100");
        `ROW(p0)
        `ROW(p1)
        `ROW(p2)
        `ROW(p3)
        `ROW(p4)
        `ROW(p5)
        `ROW(p6)
        $display("");
        $display("8 packets from the queue, burst 16, 4 open, latency 20: MM2S S2MM");
        $display("bytes | address on a word | address 3 bytes further");
        for (l = 0; l < 6; l = l + 1) begin
            k = (l == 0) ? 8 : (l == 1) ? 64 : (l == 2) ? 65 : (l == 3) ? 256 : (l == 4) ? 1500 : 4000;
            p2.bench(20, 8, k, 0); $write("%5d |     %3d %3d       ", k, p2.pm, p2.ps);
            p2.bench(20, 8, k, 3); $display("|     %3d %3d", p2.pm, p2.ps);
        end
        bad = bad + p2.errors;
        if (bad == 0) $display("ALL RESULTS CORRECT"); else $display("TEST FAILED");
        $finish;
    end
endmodule
