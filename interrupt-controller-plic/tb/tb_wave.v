`timescale 1ns/1ps
// Short scene for docs/waveform.png: source 2 (level, priority 1) and source 5 (edge,
// priority 3) interrupt in the same clock.
module tb_wave;
    plic_env #(.NSRC(7), .NCTX(1), .PIPE(1), .EDGE_SRC(1024'h20)) e ();
    wire irq2 = e.irq[2], irq5 = e.irq[5];
    wire [7:0] pend_bits = e.dut.pending;
    initial begin
        $dumpfile("sim/plic.vcd"); $dumpvars(0, tb_wave);
        e.run = 1; e.reset;
        e.wr(e.A_PRIO(2), 1); e.wr(e.A_PRIO(5), 3); e.wr(e.A_EN(0, 0), 32'h24);
        e.irq[2] <= 1; e.irq[5] <= 1; e.idle(1); e.irq[5] <= 0;
        while (!e.eip[0]) e.idle(1);
        e.rd(e.A_CC(0)); e.rd(e.A_CC(0)); e.idle(1);
        e.wr(e.A_CC(0), 5); e.irq[2] <= 0; e.idle(3); e.wr(e.A_CC(0), 2); e.idle(4);
        if (e.errors == 0) $display("wave done"); $finish;
    end
endmodule
