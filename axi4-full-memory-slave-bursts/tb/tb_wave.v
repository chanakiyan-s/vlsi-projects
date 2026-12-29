// Short scene for docs/waveform.png (32-bit bus): a WRAP read, then a race for an
// exclusive location between ID 1 and ID 2.
`timescale 1ns/1ps
module tb_wave;
    axi_env #(.CFG(1), .DATA_W(32), .MEM_AW(12)) e ();
    // copies with short names
    wire clk = e.clk, awvalid = e.awvalid, awlock = e.awlock, wvalid = e.wvalid, wlast = e.wlast, bvalid = e.bvalid;
    wire arvalid = e.arvalid, arlock = e.arlock, rvalid = e.rvalid, rlast = e.rlast;
    wire [11:0] araddr = e.araddr, awaddr = e.awaddr;  wire [3:0] arid = e.arid, awid = e.awid, rid = e.rid, bid = e.bid;
    wire [1:0]  arburst = e.arburst, rresp = e.rresp, bresp = e.bresp;
    wire [15:0] rdata = e.rdata[15:0], wdata = e.wdata[15:0];
    wire [1:0]  reserved = e.dut.g_mon.u_mon.valid;
    integer k;
    initial begin
        e.c_glitch = 2000; e.on = 1; e.reset; e.fill;      // no shaking of the inputs here
        for (k = 0; k < 8; k = k + 1) begin e.post_w(0, 12'h100 + 4 * k, 0, 2, 1, 0, 1, 0); e.bd[(e.bt_n - 1) % e.NB] = 32'hA0 + 4 * k; end
        e.idle;
        $dumpfile("sim/axi4_mem_slave.vcd"); $dumpvars(0, tb_wave);
        $display("scene starts at %0t", $time);
        e.post_r(0, 12'h108, 3, 2, 2, 0);                            // WRAP, 4 beats: 108 10C 100 104
        repeat (3) e.tick;
        e.post_r(1, 12'h110, 0, 2, 1, 1); e.post_r(2, 12'h110, 0, 2, 1, 1);
        repeat (10) e.tick;
        e.post_w(2, 12'h110, 0, 2, 1, 1, 1, 0); e.bd[(e.bt_n - 1) % e.NB] = 32'hB2;
        e.post_w(1, 12'h110, 0, 2, 1, 1, 1, 0); e.bd[(e.bt_n - 1) % e.NB] = 32'hB1;
        repeat (6) e.tick;
        e.post_r(0, 12'h110, 0, 2, 1, 0);
        e.idle;
        $display("scene ends at %0t", $time);
        $finish(0);
    end
endmodule
