`timescale 1ns/1ps
// Master and slave side by side. The pins are separate, so the two can be wired
// to each other on a board or used with external devices.
module spi_top #(parameter DW = 8, parameter NSS = 4) (
    input  wire                   clk,
    input  wire                   rst_n,
    input  wire                   cpol,
    input  wire                   cpha,
    // master
    input  wire [7:0]             clk_div,
    input  wire [$clog2(NSS)-1:0] ss_sel,
    input  wire                   m_start,
    input  wire                   m_burst,
    input  wire [DW-1:0]          m_tx_data,
    output wire                   m_ready,
    output wire [DW-1:0]          m_rx_data,
    output wire                   m_rx_valid,
    output wire                   m_sclk,
    output wire                   m_mosi,
    input  wire                   m_miso,
    output wire [NSS-1:0]         m_cs_n,
    // slave
    input  wire [DW-1:0]          s_tx_data,
    output wire [DW-1:0]          s_rx_data,
    output wire                   s_rx_valid,
    input  wire                   s_sclk,
    input  wire                   s_cs_n,
    input  wire                   s_mosi,
    output wire                   s_miso,
    output wire                   s_miso_oe
);
    spi_master #(.DW(DW), .NSS(NSS)) u_master (
        .clk(clk), .rst_n(rst_n), .cpol(cpol), .cpha(cpha), .clk_div(clk_div),
        .ss_sel(ss_sel), .start(m_start), .burst(m_burst), .tx_data(m_tx_data),
        .ready(m_ready), .rx_data(m_rx_data), .rx_valid(m_rx_valid),
        .sclk(m_sclk), .mosi(m_mosi), .miso(m_miso), .cs_n(m_cs_n));

    spi_slave #(.DW(DW)) u_slave (
        .clk(clk), .rst_n(rst_n), .cpol(cpol), .cpha(cpha),
        .tx_data(s_tx_data), .rx_data(s_rx_data), .rx_valid(s_rx_valid),
        .sclk(s_sclk), .cs_n(s_cs_n), .mosi(s_mosi), .miso(s_miso), .miso_oe(s_miso_oe));
endmodule
