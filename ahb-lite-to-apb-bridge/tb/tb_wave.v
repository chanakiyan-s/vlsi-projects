`timescale 1ns/1ps
// A short, fixed scene for docs/waveform.png (default configuration, PCLK = HCLK)
module tb_wave;
    bridge_env e ();
    initial begin
        $dumpfile("sim/bridge.vcd"); $dumpvars(0, tb_wave);
        e.run = 1; e.quiet = 1; e.max_ow = 0; e.reset; e.p_cancel = 0;
        e.shadow[4] = 32'hCAFE0001; e.mem[4] = 32'hCAFE0001;
        repeat (3) @(negedge e.hclk);
        e.write(32'h0000_1004, 2, 32'h11223344, 1);      // posted write to slave 1
        e.write(32'h0000_1009, 0, 32'h0000AB00, 0);      // byte write, not posted
        e.read (32'h0000_0010, 2);                       // read from slave 0
        repeat (11) @(negedge e.hclk); e.drain;
        e.p_err = 100; e.read(32'h0000_2000, 2); e.drain; // the slave answers with an error
        repeat (4) @(negedge e.hclk);
        if (e.errors + e.u_ahbchk.errors + e.u_apbchk.errors != 0) $display("ERROR in the waveform scene");
        $finish;
    end
endmodule
