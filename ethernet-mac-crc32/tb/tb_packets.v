`timescale 1ns/1ps
// Sends the packets of sim/packets.hex (made by tools/real_packets.py) through
// the MAC with its GMII output wired to its input. Writes every frame on the wire
// (with FCS) and every delivered frame to a file; Wireshark and Python judge them.
module tb_packets;
    reg clk = 0, g = 0, arst_n = 0; always #3.5 clk = !clk; always #4 g = !g;
    reg [8:0] mem [0:(1<<20)-1];              // {last, byte}
    reg [7:0] sd = 0; reg sv = 0, sl = 0, mr = 0; wire sr, mv, ml; wire [7:0] md, td; wire te, tx;
    wire rsv, rov; wire [5:0] rsf;
    eth_mac #(.XOFF_LEVEL(3000), .XON_LEVEL(1000), .PAUSE_QUANTA(16'd200)) dut (
        .clk(clk), .gtx_clk(g), .rx_clk(g), .arst_n(arst_n), .cfg_mac(48'h02AABBCCDDEE), .cfg_promisc(1'b1),
        .cfg_multicast(1'b1), .cfg_pause_rx(1'b1), .cfg_pause_tx(1'b1), .s_tdata(sd), .s_tvalid(sv), .s_tlast(sl),
        .s_tuser(1'b0), .s_tready(sr), .m_tdata(md), .m_tvalid(mv), .m_tlast(ml), .m_tready(mr),
        .gmii_txd(td), .gmii_tx_en(te), .gmii_tx_er(tx), .gmii_rxd(td), .gmii_rx_dv(te), .gmii_rx_er(tx),
        .tx_too_long(), .tx_stat_valid(), .tx_stat_pause(), .tx_stat_underrun(),
        .rx_stat_valid(rsv), .rx_stat_flags(rsf), .rx_overflow(rov));
    gmii_monitor #(.LOG(1)) mon (.clk(g), .rst_n(arst_n), .d(td), .en(te), .er(tx));
    integer fo, i, n, frames = 0, out = 0, t = 0;
    always @(posedge clk) begin
        if (mv & mr) begin $fwrite(fo, "%02x", md); if (ml) begin $fwrite(fo, "\n"); out = out + 1; end end
        #1 mr = ($random & 3) == 0;           // slow reader, so that pause frames appear too
    end
    function integer n_bytes(input dummy); integer f, v, c; begin   // lines in the file
        f = $fopen("sim/packets.hex", "r"); n_bytes = 0;
        while ($fscanf(f, "%h", v) == 1) n_bytes = n_bytes + 1;
        $fclose(f); end
    endfunction
    initial begin
        $readmemh("sim/packets.hex", mem, 0, n_bytes(0)-1);
        mon.fd = $fopen("sim/wire.txt", "w"); fo = $fopen("sim/delivered.txt", "w");
        #100 arst_n = 1; repeat (20) @(posedge clk); #1;
        i = 0;
        while (mem[i] !== 9'hxxx) begin
            sv = 1; {sl, sd} = mem[i]; #1; while (!sr) begin @(posedge clk); #2; end
            @(posedge clk); #1 if (sl) frames = frames + 1; i = i + 1;
        end
        sv = 0;
        while (out < frames && t < 200000) begin @(posedge clk); t = t + 1; end
        repeat (3000) @(posedge clk);
        $fclose(mon.fd); $fclose(fo);
        $display("packets in %0d, out %0d, frames on the wire %0d, violations %0d", frames, out, mon.frames, mon.violations);
        $finish;
    end
endmodule
