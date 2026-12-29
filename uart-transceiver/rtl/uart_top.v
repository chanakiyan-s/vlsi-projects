`timescale 1ns/1ps
// =============================================================================
// UART transceiver with TX/RX FIFOs
//   host -> TX FIFO -> uart_tx -> txd        rxd -> uart_rx -> RX FIFO -> host
// =============================================================================
module uart_top #(
    parameter CLK_FREQ   = 50_000_000,
    parameter BAUD       = 115_200,
    parameter FIFO_DEPTH = 16
)(
    input  wire       clk,
    input  wire       rst_n,
    // configuration
    input  wire       parity_en,
    input  wire       parity_odd,
    input  wire       two_stop,
    // host TX side
    input  wire [7:0] tx_data,
    input  wire       tx_wr,
    output wire       tx_full,
    // host RX side
    output wire [7:0] rx_data,
    input  wire       rx_rd,
    output wire       rx_empty,
    // status (sticky until reset)
    output reg        parity_err,
    output reg        frame_err,
    output reg        rx_overrun,
    // serial pins
    output wire       txd,
    input  wire       rxd
);
    wire tick16;
    /* verilator lint_off UNUSEDSIGNAL */
    wire [$clog2(FIFO_DEPTH):0] txf_count, rxf_count;   // available for status registers
    /* verilator lint_on UNUSEDSIGNAL */
    uart_baud_gen #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD)) u_baud (.clk(clk), .rst_n(rst_n), .tick16(tick16));

    // ---------------- TX path ----------------
    wire [7:0] txf_data;
    wire       txf_empty, tx_ready;
    wire       tx_start = !txf_empty && tx_ready;

    sync_fifo #(.DW(8), .DEPTH(FIFO_DEPTH)) u_txf (
        .clk(clk), .rst_n(rst_n), .wr_en(tx_wr), .wr_data(tx_data),
        .rd_en(tx_start), .rd_data(txf_data), .full(tx_full), .empty(txf_empty), .count(txf_count));

    uart_tx u_tx (
        .clk(clk), .rst_n(rst_n), .tick16(tick16),
        .parity_en(parity_en), .parity_odd(parity_odd), .two_stop(two_stop),
        .data(txf_data), .valid(tx_start), .ready(tx_ready), .txd(txd));

    // ---------------- RX path ----------------
    wire [7:0] rxb;
    wire       rxb_valid, pe, fe, rxf_full;

    uart_rx u_rx (
        .clk(clk), .rst_n(rst_n), .tick16(tick16),
        .parity_en(parity_en), .parity_odd(parity_odd), .rxd(rxd),
        .data(rxb), .valid(rxb_valid), .parity_err(pe), .frame_err(fe));

    sync_fifo #(.DW(8), .DEPTH(FIFO_DEPTH)) u_rxf (
        .clk(clk), .rst_n(rst_n), .wr_en(rxb_valid), .wr_data(rxb),
        .rd_en(rx_rd), .rd_data(rx_data), .full(rxf_full), .empty(rx_empty), .count(rxf_count));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin parity_err <= 0; frame_err <= 0; rx_overrun <= 0; end
        else if (rxb_valid) begin
            parity_err <= parity_err | pe;
            frame_err  <= frame_err  | fe;
            rx_overrun <= rx_overrun | rxf_full;
        end
    end
endmodule
