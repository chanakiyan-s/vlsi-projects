`timescale 1ns/1ps
// =============================================================================
// UART with an APB4 port. Transmitter, receiver and FIFO come from the project
// uart-transceiver; the registers, the interrupt and the programmable baud rate are new.
//
//  0x00 DATA    write: send a byte. read: [7:0] received byte, [31] = 1 if there was none
//  0x04 STATUS  [0] receive data available  [1] transmit FIFO full  [2] transmitter idle
//               [3] overrun  [4] framing error  [5] parity error     (3 to 5: write 1 to clear)
//  0x08 CTRL    [0] interrupt while receive data available  [1] interrupt while transmitter idle
//               [2] parity on  [3] odd parity  [4] two stop bits
//  0x0C BAUD    [15:0] = 65536 * 16 * baud rate / clock frequency
// =============================================================================
module apb_uart #(
    parameter [15:0] BAUD_RESET = 16'd2416,       // 115200 baud at 50 MHz
    parameter        DEPTH      = 16
) (
    input  wire        pclk, presetn,
    input  wire        psel, penable, pwrite,
    input  wire [11:0] paddr,
    input  wire [31:0] pwdata,
    input  wire [3:0]  pstrb,
    output wire [31:0] prdata,
    output wire        pready, pslverr,
    input  wire        rxd,
    output wire        txd,
    output wire        irq
);
    wire        wr_en;
    wire [31:0] wd, wm;
    reg  [31:0] rd;
    wire [1:0]  idx = paddr[3:2];
    wire        bad = (paddr[11:4] != 8'd0) || (paddr[1:0] != 2'd0);
    apb_slave_if #(.WAIT_STATES(0)) u_if (
        .pclk(pclk), .presetn(presetn), .psel(psel), .penable(penable), .pwrite(pwrite), .pwdata(pwdata),
        .pstrb(pstrb), .prdata(prdata), .pready(pready), .pslverr(pslverr),
        .addr_err(bad), .rd_data(rd), .wr_en(wr_en), .wr_data(wd), .wr_mask(wm));
    wire rd_en = psel && penable && pready && !pwrite && !bad;

    // ---------------------------------------------------------------- registers
    reg  [4:0]  ctrl;
    reg  [15:0] baud;
    reg         ovr, ferr, perr;
    wire [7:0]  rx_q, rx_byte, tx_q;
    wire        rx_empty, rx_full, tx_empty, tx_full, tx_ready, rx_valid, pe, fe;
    wire        idle = tx_empty && tx_ready;
    wire [31:0] w1   = wd & wm;
    wire        clr  = wr_en && idx == 2'd1;

    always @(posedge pclk or negedge presetn)
        if (!presetn) begin
            ctrl <= 5'd0; baud <= BAUD_RESET; ovr <= 1'b0; ferr <= 1'b0; perr <= 1'b0;
        end else begin
            if (wr_en && idx == 2'd2) ctrl <= (ctrl & ~wm[4:0])  | w1[4:0];
            if (wr_en && idx == 2'd3) baud <= (baud & ~wm[15:0]) | w1[15:0];
            // a new error wins over a clear in the same clock
            ovr  <= (ovr  && !(clr && w1[3])) || (rx_valid && rx_full);
            ferr <= (ferr && !(clr && w1[4])) || (rx_valid && fe);
            perr <= (perr && !(clr && w1[5])) || (rx_valid && pe);
        end
    always @* case (idx)
        2'd0:    rd = {rx_empty, 23'd0, rx_empty ? 8'd0 : rx_q};
        2'd1:    rd = {26'd0, perr, ferr, ovr, idle, tx_full, !rx_empty};
        2'd2:    rd = {27'd0, ctrl};
        default: rd = {16'd0, baud};
    endcase
    assign irq = (ctrl[0] && !rx_empty) || (ctrl[1] && idle);

    // ---------------------------------------------------------------- 16x baud tick
    // The carry of a 16-bit accumulator: any ratio, the error averages out over a few ticks
    reg [16:0] acc;
    always @(posedge pclk or negedge presetn)
        if (!presetn) acc <= 17'd0; else acc <= {1'b0, acc[15:0]} + {1'b0, baud};
    wire tick = acc[16];

    // ---------------------------------------------------------------- transmit and receive
    // The pin comes from another clock domain; uart_rx has the synchroniser
    wire push = wr_en && idx == 2'd0 && wm[0];
    /* verilator lint_off PINCONNECTEMPTY */
    sync_fifo #(.DW(8), .DEPTH(DEPTH)) u_txf (
        .clk(pclk), .rst_n(presetn), .wr_en(push), .wr_data(wd[7:0]),
        .rd_en(tx_ready), .rd_data(tx_q), .full(tx_full), .empty(tx_empty), .count());
    sync_fifo #(.DW(8), .DEPTH(DEPTH)) u_rxf (
        .clk(pclk), .rst_n(presetn), .wr_en(rx_valid), .wr_data(rx_byte),
        .rd_en(rd_en && idx == 2'd0), .rd_data(rx_q), .full(rx_full), .empty(rx_empty), .count());
    /* verilator lint_on PINCONNECTEMPTY */
    uart_tx u_tx (.clk(pclk), .rst_n(presetn), .tick16(tick), .parity_en(ctrl[2]), .parity_odd(ctrl[3]),
        .two_stop(ctrl[4]), .data(tx_q), .valid(!tx_empty), .ready(tx_ready), .txd(txd));
    uart_rx u_rx (.clk(pclk), .rst_n(presetn), .tick16(tick), .parity_en(ctrl[2]), .parity_odd(ctrl[3]),
        .rxd(rxd), .data(rx_byte), .valid(rx_valid), .parity_err(pe), .frame_err(fe));
endmodule
