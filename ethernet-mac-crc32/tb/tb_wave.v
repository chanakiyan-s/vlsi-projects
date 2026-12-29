`timescale 1ns/1ps
// Two short frames through the transmit and receive MAC, for the picture.
module tb_wave;
    reg clk = 0, rst_n = 0; always #4 clk = !clk;
    reg [7:0] s_tdata = 0; reg s_tvalid = 0, s_tlast = 0; wire s_tready;
    wire [7:0] gmii_txd, m_tdata; wire gmii_tx_en, er, m_tvalid, m_tlast, m_tdrop, stat_valid; wire [5:0] stat_flags;
    localparam [47:0] MAC = 48'h02AABBCCDDEE;
    eth_mac_tx tx (.clk(clk), .rst_n(rst_n), .cfg_mac(48'h020000000001), .s_tdata(s_tdata), .s_tvalid(s_tvalid), .s_tlast(s_tlast),
        .s_tready(s_tready), .send_pause(1'b0), .send_quanta(16'd0), .got_pause(1'b0), .got_quanta(16'd0),
        .gmii_txd(gmii_txd), .gmii_tx_en(gmii_tx_en), .gmii_tx_er(er), .stat_valid(), .stat_pause(), .stat_underrun());
    eth_mac_rx rx (.clk(clk), .rst_n(rst_n), .cfg_mac(MAC), .cfg_promisc(1'b0), .cfg_multicast(1'b0), .cfg_pause_en(1'b1),
        .gmii_rxd(gmii_txd), .gmii_rx_dv(gmii_tx_en), .gmii_rx_er(er), .m_tdata(m_tdata), .m_tvalid(m_tvalid), .m_tlast(m_tlast),
        .m_tdrop(m_tdrop), .got_pause(), .got_quanta(), .stat_valid(stat_valid), .stat_flags(stat_flags));
    integer i, k;
    initial begin
        $dumpfile("sim/wave.vcd"); $dumpvars(0, tb_wave);
        #20 rst_n = 1; #20; @(posedge clk); #1;
        for (k = 0; k < 2; k = k + 1) for (i = 0; i < 20; i = i + 1) begin
            s_tvalid = 1; s_tdata = i < 6 ? MAC[47-8*i -: 8] : 8'h10 + i[7:0]; s_tlast = i == 19;
            #1; while (!s_tready) begin @(posedge clk); #1; end @(posedge clk); #1;
        end
        s_tvalid = 0; s_tlast = 0; #900 $finish;
    end
endmodule
