`timescale 1ns/1ps
// =============================================================================
// SPI master: all four CPOL/CPHA modes, programmable clock, burst transfers
// -----------------------------------------------------------------------------
//  * One SCLK half period = clk_div + 1 system clocks.
//  * edge_cnt numbers the SCLK edges of a word. Even = leading, odd = trailing.
//      CPHA=0 : sample on leading edges,  change data on trailing edges
//      CPHA=1 : change data on leading edges, sample on trailing edges
//  * burst=1 keeps chip select low after the word, so the next word follows
//    without a new chip-select pulse.
//  * cpol, cpha and clk_div must be stable while busy or while cs_n is low.
// =============================================================================
module spi_master #(
    parameter DW  = 8,      // bits per word, MSB first
    parameter NSS = 4       // number of chip selects
)(
    input  wire                   clk,
    input  wire                   rst_n,
    input  wire                   cpol,
    input  wire                   cpha,
    input  wire [7:0]             clk_div,
    input  wire [$clog2(NSS)-1:0] ss_sel,
    // host side
    input  wire                   start,     // accepted when ready = 1
    input  wire                   burst,     // keep cs_n low after this word
    input  wire [DW-1:0]          tx_data,
    output wire                   ready,
    output reg  [DW-1:0]          rx_data,
    output reg                    rx_valid,  // 1-cycle pulse
    // SPI pins
    output reg                    sclk,
    output wire                   mosi,
    input  wire                   miso,
    output reg  [NSS-1:0]         cs_n
);
    localparam S_IDLE = 3'd0,   // cs_n high, waiting
               S_LEAD = 3'd1,   // cs_n low, half period before the first edge
               S_XFER = 3'd2,   // 2*DW SCLK edges
               S_HOLD = 3'd3,   // burst: cs_n stays low, waiting for next word
               S_TAIL = 3'd4,   // half period before cs_n rises
               S_GAP  = 3'd5;   // minimum cs_n high time

    localparam EW = $clog2(2*DW);
    localparam integer LAST_EDGE = 2*DW - 1;

    reg [2:0]    state;
    reg [7:0]    cnt;
    reg [EW-1:0] edge_cnt;
    reg [DW-1:0] tx_sh, rx_sh;
    reg          burst_q;

    wire tick      = (cnt == clk_div);
    wire sample_en = (edge_cnt[0] == cpha);

    assign ready = (state == S_IDLE) || (state == S_HOLD);
    assign mosi  = tx_sh[DW-1];

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= S_IDLE; cnt <= 0; edge_cnt <= 0; tx_sh <= 0; rx_sh <= 0;
            burst_q <= 0; rx_data <= 0; rx_valid <= 0; sclk <= 0;
            cs_n <= {NSS{1'b1}};
        end else begin
            rx_valid <= 1'b0;
            cnt      <= tick ? 8'd0 : cnt + 1'b1;

            case (state)
                S_IDLE: begin
                    sclk <= cpol;
                    cnt  <= 0;
                    if (start) begin
                        tx_sh <= tx_data; burst_q <= burst; edge_cnt <= 0;
                        cs_n[ss_sel] <= 1'b0;
                        state <= S_LEAD;
                    end
                end
                S_HOLD: begin
                    cnt <= 0;
                    if (start) begin
                        tx_sh <= tx_data; burst_q <= burst; edge_cnt <= 0;
                        state <= S_LEAD;
                    end
                end
                // The first leading edge happens at the end of S_LEAD
                S_LEAD, S_XFER: if (tick) begin
                    sclk  <= ~sclk;
                    state <= S_XFER;
                    if (sample_en)
                        rx_sh <= {rx_sh[DW-2:0], miso};
                    else if (edge_cnt != 0)          // MSB is already on the pin
                        tx_sh <= {tx_sh[DW-2:0], 1'b0};

                    edge_cnt <= edge_cnt + 1'b1;
                    if (edge_cnt == LAST_EDGE[EW-1:0]) begin
                        edge_cnt <= 0;
                        rx_data  <= sample_en ? {rx_sh[DW-2:0], miso} : rx_sh;
                        rx_valid <= 1'b1;
                        state    <= burst_q ? S_HOLD : S_TAIL;
                    end
                end
                S_TAIL: if (tick) begin cs_n <= {NSS{1'b1}}; state <= S_GAP; end
                S_GAP:  if (tick) state <= S_IDLE;
                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
