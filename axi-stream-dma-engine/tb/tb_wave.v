// Small example for docs/waveform.png: copy 22 bytes from 0x0FF6 to 0x8001.
// Each memory byte holds the low 8 bits of its own address, so the data is easy to follow.
`timescale 1ns/1ps
module tb_wave;
    reg clk = 0;
    always #5 clk = ~clk;
    dma_env #(32, 4, 4, 4, 2, 16, 32'h0000_0000, 0) e (clk);
    integer k;
    // readable names for the picture
    wire        arvalid = e.arv, rvalid = e.rv, tvalid = e.mv, tlast = e.mv & e.ml;
    wire        awvalid = e.awv, wvalid = e.wv, wlast = e.wv & e.wl, bvalid = e.bv, irq_s2mm = e.irq1;
    wire [15:0] araddr = e.ara, awaddr = e.awa;
    wire [7:0]  arlen = e.arl, awlen = e.awl;
    wire [31:0] rdata = e.rd, tdata = e.md, wdata = e.wd;
    wire [3:0]  tkeep = e.mk, wstrb = e.ws;
    initial begin
        $dumpfile("sim/axi_dma.vcd");
        $dumpvars(1, tb_wave);
        e.on = 1;
        for (k = 0; k < 65536; k = k + 1) begin e.m.mem[k] = k; e.gold[k] = k; end
        e.reset;
        e.loop = 1;
        e.wr32(e.S + e.CTRL, 3);
        e.s2mm(32'h8001, 24);
        e.mm2s(32'h0FF6, 22, 1);
        e.wr32(e.CTRL, 1);
        repeat (40) @(posedge e.ck);
        e.wait_cpl(1, 1); e.wait_cpl(0, 1);
        repeat (5) @(posedge e.ck);
        e.compare_memory;
        $display("%0d errors", e.errors + e.bus.total);
        $finish;
    end
endmodule
