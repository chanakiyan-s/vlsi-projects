`timescale 1ns/1ps
// Transmit MAC, GMII, 1 Gbit/s full duplex (one byte per 125 MHz clock).
// Adds preamble, SFD, padding, FCS and the inter-frame gap. Sends pause frames
// and obeys received ones.
module eth_mac_tx (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [47:0] cfg_mac,           // [47:40] is the first byte on the wire
    // frame data without preamble, padding or FCS
    input  wire [7:0]  s_tdata,
    input  wire        s_tvalid,
    input  wire        s_tlast,
    output wire        s_tready,
    // send a pause frame
    input  wire        send_pause,
    input  wire [15:0] send_quanta,
    // the other side asked us to pause
    input  wire        got_pause,
    input  wire [15:0] got_quanta,
    // GMII
    output reg  [7:0]  gmii_txd,
    output reg         gmii_tx_en,
    output reg         gmii_tx_er,
    // statistics: one pulse per frame
    output reg         stat_valid,
    output reg         stat_pause,        // it was a pause frame
    output reg         stat_underrun      // it was cut short, data came too late
);
    localparam IDLE = 3'd0, PRE = 3'd1, DATA = 3'd2, PAD = 3'd3, FCS = 3'd4, GAP = 3'd5;
    localparam [5:0] MIN_BODY = 6'd60;    // 64-byte minimum minus 4 bytes of FCS

    reg  [2:0]  state;
    reg  [5:0]  cnt;                      // bytes in this phase, stops at 60
    reg  [31:0] crc;
    wire [31:0] crc_next;
    reg         is_pause, bad, drain, pause_pend;
    reg  [15:0] pend_quanta, frame_quanta;
    reg  [21:0] hold;                     // pause timer: 1 quantum = 512 bits = 64 clocks

    reg [7:0] hdr;                        // first 18 bytes of a pause frame
    always @*
        case (cnt)
            6'd0:  hdr = 8'h01;           // destination 01-80-C2-00-00-01
            6'd1:  hdr = 8'h80;
            6'd2:  hdr = 8'hC2;
            6'd5:  hdr = 8'h01;
            6'd6:  hdr = cfg_mac[47:40];  // source: this station
            6'd7:  hdr = cfg_mac[39:32];
            6'd8:  hdr = cfg_mac[31:24];
            6'd9:  hdr = cfg_mac[23:16];
            6'd10: hdr = cfg_mac[15:8];
            6'd11: hdr = cfg_mac[7:0];
            6'd12: hdr = 8'h88;           // type 8808, MAC control
            6'd13: hdr = 8'h08;
            6'd15: hdr = 8'h01;           // opcode 0001, pause
            6'd16: hdr = frame_quanta[15:8];
            6'd17: hdr = frame_quanta[7:0];
            default: hdr = 8'h00;
        endcase

    wire       in_data = (state == DATA);
    wire       have    = is_pause | s_tvalid;
    wire       last    = is_pause ? (cnt == 6'd17) : s_tlast;
    wire [7:0] body    = (state == PAD) ? 8'h00 : is_pause ? hdr : s_tvalid ? s_tdata : 8'h00;
    assign s_tready = (in_data & !is_pause) | drain;

    crc32_d8 u_crc (.crc_in(crc), .data(body), .crc_out(crc_next));

    // A cut-short frame gets its FCS inverted. Its error byte (00) is part of the CRC,
    // so the FCS is wrong with certainty and not just with high probability.
    wire [31:0] fcs = bad ? crc : ~crc;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= IDLE; cnt <= 0; crc <= 32'hFFFFFFFF;
            is_pause <= 1'b0; bad <= 1'b0; drain <= 1'b0; pause_pend <= 1'b0;
            pend_quanta <= 0; frame_quanta <= 0; hold <= 0;
            gmii_txd <= 0; gmii_tx_en <= 1'b0; gmii_tx_er <= 1'b0;
            stat_valid <= 1'b0; stat_pause <= 1'b0; stat_underrun <= 1'b0;
        end else begin
            gmii_txd   <= 8'h00;
            gmii_tx_en <= 1'b0;
            gmii_tx_er <= 1'b0;
            stat_valid <= 1'b0;

            if (got_pause)      hold <= {got_quanta, 6'd0};   // 0 means "go on"
            else if (hold != 0) hold <= hold - 1'b1;

            if (drain & s_tvalid & s_tlast) drain <= 1'b0;

            case (state)
                IDLE: begin
                    cnt <= 0;
                    crc <= 32'hFFFFFFFF;
                    bad <= 1'b0;
                    if (pause_pend) begin                     // pause frames go first and
                        is_pause     <= 1'b1;                 // are not held back by a pause
                        frame_quanta <= pend_quanta;
                        pause_pend   <= 1'b0;
                        state        <= PRE;
                    end else if (s_tvalid & (hold == 0) & !drain) begin
                        is_pause <= 1'b0;
                        state    <= PRE;
                    end
                end
                PRE: begin                                    // 7 x 55, then D5
                    gmii_tx_en <= 1'b1;
                    gmii_txd   <= (cnt == 6'd7) ? 8'hD5 : 8'h55;
                    cnt        <= (cnt == 6'd7) ? 6'd0 : cnt + 1'b1;
                    if (cnt == 6'd7) state <= DATA;
                end
                DATA: begin
                    gmii_tx_en <= 1'b1;
                    gmii_txd   <= body;
                    crc        <= crc_next;
                    if (have) begin
                        if (cnt != MIN_BODY) cnt <= cnt + 1'b1;
                        if (last) begin
                            if (cnt >= MIN_BODY - 6'd1) begin state <= FCS; cnt <= 0; end
                            else state <= PAD;
                        end
                    end else begin                            // underrun
                        gmii_tx_er <= 1'b1;
                        bad   <= 1'b1;
                        drain <= 1'b1;
                        cnt   <= 0;
                        state <= FCS;
                    end
                end
                PAD: begin
                    gmii_tx_en <= 1'b1;
                    gmii_txd   <= body;
                    crc        <= crc_next;
                    cnt        <= cnt + 1'b1;
                    if (cnt == MIN_BODY - 6'd1) begin state <= FCS; cnt <= 0; end
                end
                FCS: begin
                    gmii_tx_en <= 1'b1;
                    gmii_txd   <= fcs[8*cnt[1:0] +: 8];
                    cnt        <= cnt + 1'b1;
                    if (cnt == 6'd3) begin
                        state         <= GAP;
                        cnt           <= 0;
                        stat_valid    <= 1'b1;
                        stat_pause    <= is_pause;
                        stat_underrun <= bad;
                    end
                end
                default: begin                                // GAP: 11 here + 1 in IDLE = 12
                    cnt <= cnt + 1'b1;
                    if (cnt == 6'd10) state <= IDLE;
                end
            endcase

            if (send_pause) begin                             // the newest request wins
                pause_pend  <= 1'b1;
                pend_quanta <= send_quanta;
            end
        end
endmodule
