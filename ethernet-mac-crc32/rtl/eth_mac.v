`timescale 1ns/1ps
// Gigabit Ethernet MAC: AXI4-Stream on the user side, GMII on the PHY side.
// Three unrelated clocks: user (clk), transmit (gtx_clk), receive (rx_clk, which
// comes from the cable's other end). The cfg_* inputs must be set before traffic
// starts and then stay constant.
module eth_mac #(
    parameter TX_AW = 12,                   // transmit FIFO: 4 KB
    parameter RX_AW = 13,                   // receive FIFO: 8 KB
    parameter MAX_FRAME = 1522,             // bytes with FCS
    parameter XOFF_LEVEL = 4096,
    parameter XON_LEVEL  = 2048,
    parameter [15:0] PAUSE_QUANTA = 16'hFFFF
)(
    input  wire        clk,
    input  wire        gtx_clk,
    input  wire        rx_clk,
    input  wire        arst_n,
    input  wire [47:0] cfg_mac,
    input  wire        cfg_promisc,
    input  wire        cfg_multicast,
    input  wire        cfg_pause_rx,        // obey pause frames
    input  wire        cfg_pause_tx,        // send pause frames
    // frames to send (clk). tuser with tlast = forget this frame
    input  wire [7:0]  s_tdata,
    input  wire        s_tvalid,
    input  wire        s_tlast,
    input  wire        s_tuser,
    output wire        s_tready,
    // received frames (clk), only good ones
    output wire [7:0]  m_tdata,
    output wire        m_tvalid,
    output wire        m_tlast,
    input  wire        m_tready,
    // GMII
    output wire [7:0]  gmii_txd,            // gtx_clk
    output wire        gmii_tx_en,
    output wire        gmii_tx_er,
    input  wire [7:0]  gmii_rxd,            // rx_clk
    input  wire        gmii_rx_dv,
    input  wire        gmii_rx_er,
    // statistics pulses
    output wire        tx_too_long,         // clk
    output wire        tx_stat_valid,       // gtx_clk
    output wire        tx_stat_pause,
    output wire        tx_stat_underrun,
    output wire        rx_stat_valid,       // rx_clk
    output wire [5:0]  rx_stat_flags,
    output wire        rx_overflow
);
    wire rst_n, tx_rst_n, rx_rst_n;
    reset_sync u_rs_u (.clk(clk),     .arst_n(arst_n), .rst_n(rst_n));
    reset_sync u_rs_t (.clk(gtx_clk), .arst_n(arst_n), .rst_n(tx_rst_n));
    reset_sync u_rs_r (.clk(rx_clk),  .arst_n(arst_n), .rst_n(rx_rst_n));

    // ---------------- transmit ----------------
    wire [7:0]     t_data;
    wire           t_valid, t_last, t_ready;
    wire [TX_AW:0] unused_level;
    async_frame_fifo #(.AW(TX_AW), .MAX_LEN(MAX_FRAME-4), .DROP_WHEN_FULL(0)) u_txf (
        .wclk(clk), .wrst_n(rst_n),
        .s_tdata(s_tdata), .s_tvalid(s_tvalid), .s_tlast(s_tlast), .s_tdrop(s_tuser),
        .s_tready(s_tready), .w_overflow(tx_too_long), .w_level(unused_level),
        .rclk(gtx_clk), .rrst_n(tx_rst_n),
        .m_tdata(t_data), .m_tvalid(t_valid), .m_tlast(t_last), .m_tready(t_ready));

    wire        sp_v, sp_v_t, gp_v, gp_v_t;
    wire [15:0] sp_q, sp_q_t, gp_q, gp_q_t;
    eth_mac_tx u_tx (
        .clk(gtx_clk), .rst_n(tx_rst_n), .cfg_mac(cfg_mac),
        .s_tdata(t_data), .s_tvalid(t_valid), .s_tlast(t_last), .s_tready(t_ready),
        .send_pause(sp_v_t), .send_quanta(sp_q_t), .got_pause(gp_v_t), .got_quanta(gp_q_t),
        .gmii_txd(gmii_txd), .gmii_tx_en(gmii_tx_en), .gmii_tx_er(gmii_tx_er),
        .stat_valid(tx_stat_valid), .stat_pause(tx_stat_pause), .stat_underrun(tx_stat_underrun));

    // ---------------- receive ----------------
    wire [7:0]     r_data;
    wire           r_valid, r_last, r_drop, unused_ready;
    wire [RX_AW:0] level;
    eth_mac_rx #(.MAX_FRAME(MAX_FRAME)) u_rx (
        .clk(rx_clk), .rst_n(rx_rst_n), .cfg_mac(cfg_mac), .cfg_promisc(cfg_promisc),
        .cfg_multicast(cfg_multicast), .cfg_pause_en(cfg_pause_rx),
        .gmii_rxd(gmii_rxd), .gmii_rx_dv(gmii_rx_dv), .gmii_rx_er(gmii_rx_er),
        .m_tdata(r_data), .m_tvalid(r_valid), .m_tlast(r_last), .m_tdrop(r_drop),
        .got_pause(gp_v), .got_quanta(gp_q),
        .stat_valid(rx_stat_valid), .stat_flags(rx_stat_flags));

    async_frame_fifo #(.AW(RX_AW), .MAX_LEN(1<<RX_AW), .DROP_WHEN_FULL(1)) u_rxf (
        .wclk(rx_clk), .wrst_n(rx_rst_n),
        .s_tdata(r_data), .s_tvalid(r_valid), .s_tlast(r_last), .s_tdrop(r_drop),
        .s_tready(unused_ready), .w_overflow(rx_overflow), .w_level(level),
        .rclk(clk), .rrst_n(rst_n),
        .m_tdata(m_tdata), .m_tvalid(m_tvalid), .m_tlast(m_tlast), .m_tready(m_tready));

    // ---------------- flow control: receive clock to transmit clock ----------------
    pause_ctrl #(.LW(RX_AW+1), .XOFF_LEVEL(XOFF_LEVEL), .XON_LEVEL(XON_LEVEL), .QUANTA(PAUSE_QUANTA)) u_pc (
        .clk(rx_clk), .rst_n(rx_rst_n), .enable(cfg_pause_tx), .level(level),
        .send(sp_v), .quanta(sp_q));
    cdc_latest #(.W(16)) u_sp (
        .src_clk(rx_clk), .src_rst_n(rx_rst_n), .src_valid(sp_v), .src_data(sp_q),
        .dst_clk(gtx_clk), .dst_rst_n(tx_rst_n), .dst_valid(sp_v_t), .dst_data(sp_q_t));
    cdc_latest #(.W(16)) u_gp (
        .src_clk(rx_clk), .src_rst_n(rx_rst_n), .src_valid(gp_v), .src_data(gp_q),
        .dst_clk(gtx_clk), .dst_rst_n(tx_rst_n), .dst_valid(gp_v_t), .dst_data(gp_q_t));
endmodule
