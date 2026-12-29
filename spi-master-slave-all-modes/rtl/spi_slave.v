`timescale 1ns/1ps
// =============================================================================
// SPI slave, oversampled in the system clock domain (no logic on SCLK)
// -----------------------------------------------------------------------------
//  * SCLK, CS_N and MOSI pass through 2-flop synchronisers. Edges are found by
//    comparing the synchronised value with its previous value.
//  * An SCLK edge reaches MISO three system clocks later, so with a master in
//    the same clock domain a half period must be at least 4 system clocks.
//    An asynchronous master needs at least 5 plus its own setup time.
//  * tx_data is loaded when cs_n falls and again at each word boundary. The
//    host should present the next word straight after rx_valid.
// =============================================================================
module spi_slave #(parameter DW = 8) (
    input  wire          clk,
    input  wire          rst_n,
    input  wire          cpol,
    input  wire          cpha,
    // host side
    input  wire [DW-1:0] tx_data,
    output reg  [DW-1:0] rx_data,
    output reg           rx_valid,
    // SPI pins
    input  wire          sclk,
    input  wire          cs_n,
    input  wire          mosi,
    output wire          miso,
    output wire          miso_oe      // tri-state enable for a shared MISO line
);
    reg [2:0] sclk_s, cs_s;           // [1] = synchronised, [2] = previous value
    reg [1:0] mosi_s;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_s <= 3'b000; cs_s <= 3'b111; mosi_s <= 2'b00;
        end else begin
            sclk_s <= {sclk_s[1:0], sclk};
            cs_s   <= {cs_s[1:0], cs_n};
            mosi_s <= {mosi_s[0], mosi};
        end
    end

    wire sel      = ~cs_s[1];
    wire sel_fall = ~cs_s[1] & cs_s[2];
    wire sclk_chg = sclk_s[1] ^ sclk_s[2];
    wire leading  = sclk_chg && (sclk_s[1] != cpol);    // moved away from idle
    wire trailing = sclk_chg && (sclk_s[1] == cpol);    // came back to idle
    wire sample   = sel && !sel_fall && (cpha ? trailing : leading);
    wire shift    = sel && !sel_fall && (cpha ? leading  : trailing);

    localparam CW = $clog2(DW);
    localparam integer LAST_BIT = DW - 1;

    reg [CW-1:0] bit_cnt;
    reg [DW-1:0] tx_sh, rx_sh;
    reg          load_next;           // next shift edge starts a new word

    assign miso    = tx_sh[DW-1];
    assign miso_oe = sel;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt <= 0; tx_sh <= 0; rx_sh <= 0; load_next <= 0;
            rx_data <= 0; rx_valid <= 0;
        end else begin
            rx_valid <= 1'b0;
            if (sel_fall) begin
                bit_cnt   <= 0;       // also drops a partial word after an abort
                tx_sh     <= tx_data;
                load_next <= cpha;    // CPHA=1 drives its MSB on the first edge
            end else begin
                if (sample) begin
                    rx_sh   <= {rx_sh[DW-2:0], mosi_s[1]};
                    bit_cnt <= bit_cnt + 1'b1;
                    if (bit_cnt == LAST_BIT[CW-1:0]) begin
                        bit_cnt   <= 0;
                        rx_data   <= {rx_sh[DW-2:0], mosi_s[1]};
                        rx_valid  <= 1'b1;
                        load_next <= 1'b1;
                    end
                end
                if (shift) begin
                    tx_sh     <= load_next ? tx_data : {tx_sh[DW-2:0], 1'b0};
                    load_next <= 1'b0;
                end
            end
        end
    end
endmodule
