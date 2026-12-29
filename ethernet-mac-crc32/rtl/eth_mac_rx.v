`timescale 1ns/1ps
// Receive MAC, GMII, 1 Gbit/s full duplex.
// Finds the SFD, removes the FCS, checks CRC, length and address, and decodes
// pause frames. The verdict is known only at the end of the frame, so it comes
// out as m_tdrop together with m_tlast. There is no "ready": the wire can't wait.
module eth_mac_rx #(parameter MAX_FRAME = 1522) (   // with FCS; 1518 + 4 for a VLAN tag
    input  wire        clk,
    input  wire        rst_n,
    input  wire [47:0] cfg_mac,
    input  wire        cfg_promisc,       // accept every destination
    input  wire        cfg_multicast,     // accept all multicast frames
    input  wire        cfg_pause_en,      // act on pause frames (and consume them)
    input  wire [7:0]  gmii_rxd,
    input  wire        gmii_rx_dv,
    input  wire        gmii_rx_er,
    output reg  [7:0]  m_tdata,
    output reg         m_tvalid,
    output reg         m_tlast,
    output reg         m_tdrop,
    output reg         got_pause,
    output reg  [15:0] got_quanta,
    // statistics: one pulse per frame. All flags low = good frame, delivered
    output reg         stat_valid,
    output reg  [5:0]  stat_flags         // {pause, not_for_us, too_long, runt, rx_er, bad_fcs}
);
    localparam WAITLOW = 2'd0, HUNT = 2'd1, DATA = 2'd2;
    localparam [47:0] PAUSE_DA = 48'h0180C2000001;
    localparam [13:0] MAXF = MAX_FRAME[13:0];

    // Input registers. dv resets to 1 ("busy"): with 0, the first clock after reset
    // would look like an idle line and the hunt could start inside a frame.
    reg [7:0] d;
    reg       dv, er;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin d <= 0; dv <= 1'b1; er <= 1'b0; end
        else        begin d <= gmii_rxd; dv <= gmii_rx_dv; er <= gmii_rx_er; end

    reg  [1:0]  state;
    reg  [13:0] cnt;                      // bytes after the SFD, stops at the top
    reg  [31:0] crc;
    wire [31:0] crc_next;
    // Five bytes wait here. When the frame ends, the newest four are the FCS and
    // the oldest one is the last data byte.
    reg  [39:0] pipe;
    reg         err, da_me, da_bc, da_mc, da_pause, is_ctrl;
    reg  [15:0] quanta;

    crc32_d8 u_crc (.crc_in(crc), .data(d), .crc_out(crc_next));

    wire       in6   = (cnt < 14'd6);
    wire [5:0] shamt = {3'd5 - cnt[2:0], 3'b000};      // byte position inside an address
    wire [7:0] me_b  = cfg_mac[shamt +: 8];
    wire [7:0] pa_b  = PAUSE_DA[shamt +: 8];

    wire bad_fcs  = (crc != 32'hDEBB20E3);
    wire runt     = (cnt < 14'd64);
    wire too_long = (cnt > MAXF);
    wire pause    = is_ctrl & !runt & (da_pause | da_me) & cfg_pause_en;
    wire ours     = cfg_promisc | da_me | da_bc | (da_mc & cfg_multicast);
    wire broken   = bad_fcs | err | runt | too_long;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state <= WAITLOW; cnt <= 0; crc <= 32'hFFFFFFFF; pipe <= 0;
            err <= 1'b0; da_me <= 1'b0; da_bc <= 1'b0; da_mc <= 1'b0; da_pause <= 1'b0;
            is_ctrl <= 1'b0; quanta <= 0;
            m_tdata <= 0; m_tvalid <= 1'b0; m_tlast <= 1'b0; m_tdrop <= 1'b0;
            got_pause <= 1'b0; got_quanta <= 0; stat_valid <= 1'b0; stat_flags <= 0;
        end else begin
            m_tvalid   <= 1'b0;
            m_tlast    <= 1'b0;
            m_tdrop    <= 1'b0;
            got_pause  <= 1'b0;
            stat_valid <= 1'b0;

            case (state)
                HUNT: begin
                    cnt <= 0; crc <= 32'hFFFFFFFF; err <= 1'b0;
                    da_me <= 1'b1; da_bc <= 1'b1; da_pause <= 1'b1; da_mc <= 1'b0; is_ctrl <= 1'b1;
                    if (dv) begin
                        if (er | (d != 8'h55 & d != 8'hD5)) state <= WAITLOW;  // damaged preamble
                        else if (d == 8'hD5)                state <= DATA;
                    end
                end
                DATA:
                    if (dv) begin
                        crc  <= crc_next;
                        pipe <= {pipe[31:0], d};
                        if (er) err <= 1'b1;
                        if (cnt != 14'h3FFF) cnt <= cnt + 1'b1;
                        if (in6) begin
                            da_me    <= da_me    & (d == me_b);
                            da_bc    <= da_bc    & (d == 8'hFF);
                            da_pause <= da_pause & (d == pa_b);
                        end
                        if (cnt == 14'd0) da_mc <= d[0];   // group bit: first bit on the wire
                        case (cnt)
                            14'd12: if (d != 8'h88) is_ctrl <= 1'b0;
                            14'd13: if (d != 8'h08) is_ctrl <= 1'b0;
                            14'd14: if (d != 8'h00) is_ctrl <= 1'b0;
                            14'd15: if (d != 8'h01) is_ctrl <= 1'b0;
                            14'd16: quanta[15:8] <= d;
                            14'd17: quanta[7:0]  <= d;
                            default: ;
                        endcase
                        m_tvalid <= (cnt >= 14'd5);
                        m_tdata  <= pipe[39:32];
                    end else begin
                        state      <= HUNT;
                        m_tvalid   <= (cnt >= 14'd5);
                        m_tdata    <= pipe[39:32];
                        m_tlast    <= 1'b1;
                        m_tdrop    <= broken | pause | !ours;
                        stat_valid <= 1'b1;
                        stat_flags <= {pause & !broken, !ours & !pause, too_long, runt, err, bad_fcs};
                        got_pause  <= pause & !broken;
                        got_quanta <= quanta;
                    end
                default: if (!dv) state <= HUNT;           // WAITLOW: also after reset, so
            endcase                                        // we never start inside a frame
        end
endmodule
