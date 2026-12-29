// AXI4-Lite control and status registers. The register map is in the README.
module pkt_filter_csr #(
    parameter NRULES = 4,                     // 1 to 8
    parameter AW     = 9,
    parameter CNT_W  = 32
) (
    input  wire                 clk,
    input  wire                 rst_n,
    input  wire [7:0]           s_axil_awaddr,
    input  wire                 s_axil_awvalid,
    output wire                 s_axil_awready,
    input  wire [31:0]          s_axil_wdata,
    input  wire [3:0]           s_axil_wstrb,
    input  wire                 s_axil_wvalid,
    output wire                 s_axil_wready,
    output reg  [1:0]           s_axil_bresp,
    output reg                  s_axil_bvalid,
    input  wire                 s_axil_bready,
    input  wire [7:0]           s_axil_araddr,
    input  wire                 s_axil_arvalid,
    output wire                 s_axil_arready,
    output reg  [31:0]          s_axil_rdata,
    output reg  [1:0]           s_axil_rresp,
    output reg                  s_axil_rvalid,
    input  wire                 s_axil_rready,
    // configuration
    output reg                  cfg_enable,
    output reg                  cfg_check_csum,
    output reg                  cfg_default_drop,
    output wire [NRULES*32-1:0] rule_ip,
    output wire [NRULES*32-1:0] rule_mask,
    output wire [NRULES*32-1:0] rule_cfg,
    // status and events
    input  wire                 rx_busy,
    input  wire [AW:0]          level,
    input  wire [5:0]           evt,          // one bit per outcome, same order as IRQ_STATUS
    input  wire [16:0]          evt_bytes,
    input  wire [NRULES-1:0]    evt_hit,
    output wire                 irq
);
    localparam [31:0] ID    = 32'h50464C54;   // "PFLT"
    localparam [1:0]  OKAY  = 2'b00, SLVERR = 2'b10;
    localparam [31:0] NR32 = NRULES, AW32 = AW, CW32 = CNT_W;

    // ---- write address and write data arrive in any order ----
    reg        aw_full, w_full;
    reg [5:0]  aw_word;
    reg [31:0] w_data;
    reg [3:0]  w_strb;
    assign s_axil_awready = !aw_full;
    assign s_axil_wready  = !w_full;
    wire commit = aw_full && w_full && (!s_axil_bvalid || s_axil_bready);

    wire [31:0] bitmask = {{8{w_strb[3]}}, {8{w_strb[2]}}, {8{w_strb[1]}}, {8{w_strb[0]}}};

    // ---- address decode: word address, rules at 8 + 4*i ----
    function is_rule(input [5:0] w);
        is_rule = (w >= 6'd8) && ({26'd0, w} < 32'd8 + 32'd4 * NR32);
    endfunction
    wire wr_rule   = is_rule(aw_word);
    wire writable  = (aw_word == 6'd2) || (aw_word == 6'd3) || (aw_word == 6'd4) ||
                     (wr_rule && aw_word[1:0] != 2'd3);
    wire we        = commit && writable;
    wire we_ctrl   = we && (aw_word == 6'd2);
    wire we_status = we && (aw_word == 6'd3);
    wire we_ien    = we && (aw_word == 6'd4);
    wire cnt_clr   = we_ctrl && w_strb[1] && w_data[8];   // write-1 pulse, reads as 0

    always @(posedge clk) begin
        if (!rst_n) begin
            aw_full       <= 1'b0;
            w_full        <= 1'b0;
            s_axil_bvalid <= 1'b0;
            s_axil_bresp  <= OKAY;
        end else begin
            if (commit) begin
                aw_full       <= 1'b0;
                w_full        <= 1'b0;
                s_axil_bvalid <= 1'b1;
                s_axil_bresp  <= writable ? OKAY : SLVERR;
            end else if (s_axil_bready)
                s_axil_bvalid <= 1'b0;
            if (s_axil_awvalid && !aw_full) aw_full <= 1'b1;
            if (s_axil_wvalid  && !w_full)  w_full  <= 1'b1;
        end
    end
    always @(posedge clk) begin
        if (!aw_full) aw_word <= s_axil_awaddr[7:2];
        if (!w_full) begin
            w_data <= s_axil_wdata;
            w_strb <= s_axil_wstrb;
        end
    end

    // ---- control, interrupt ----
    reg [5:0] irq_status, irq_enable;
    assign irq = |(irq_status & irq_enable);
    always @(posedge clk) begin
        if (!rst_n) begin
            {cfg_default_drop, cfg_check_csum, cfg_enable} <= 3'b010;
            irq_status <= 6'd0;
            irq_enable <= 6'd0;
        end else begin
            if (we_ctrl && w_strb[0])
                {cfg_default_drop, cfg_check_csum, cfg_enable} <= w_data[2:0];
            if (we_ien && w_strb[0])
                irq_enable <= w_data[5:0];
            // a new event wins over a clear in the same cycle, so none is lost
            irq_status <= (irq_status & ~((we_status && w_strb[0]) ? w_data[5:0] : 6'd0)) | evt;
        end
    end

    // ---- rules and their hit counters ----
    localparam [CNT_W-1:0] C0 = 0;
    wire [NRULES*32-1:0] hits;
    genvar g;
    generate
        for (g = 0; g < NRULES; g = g + 1) begin : g_rule
            localparam [3:0] G = g;
            reg [31:0] ip, mask, cfg;
            reg [CNT_W-1:0] hit_cnt;
            wire sel = we && wr_rule && (aw_word[5:2] == G + 4'd2);
            always @(posedge clk) begin
                if (!rst_n) begin
                    ip      <= 32'd0;
                    mask    <= 32'd0;
                    cfg     <= 32'd0;
                    hit_cnt <= C0;
                end else begin
                    if (sel && aw_word[1:0] == 2'd0) ip   <= (ip   & ~bitmask) | (w_data & bitmask);
                    if (sel && aw_word[1:0] == 2'd1) mask <= (mask & ~bitmask) | (w_data & bitmask);
                    if (sel && aw_word[1:0] == 2'd2) cfg  <= ((cfg & ~bitmask) | (w_data & bitmask)) & 32'hC3FFFFFF;
                    hit_cnt <= (cnt_clr ? C0 : hit_cnt) + {{(CNT_W-1){1'b0}}, evt_hit[g]};
                end
            end
            assign rule_ip  [32*g +: 32] = ip;
            assign rule_mask[32*g +: 32] = mask;
            assign rule_cfg [32*g +: 32] = cfg;
            assign hits     [32*g +: 32] = {{(32-CNT_W){1'b0}}, hit_cnt};
        end
    endgenerate

    // ---- packet counters: 0 received, 1 to 6 by outcome, 7 bytes passed ----
    wire [31:0] cnt_bytes_inc = evt[0] ? {15'd0, evt_bytes} : 32'd0;
    reg [CNT_W-1:0] cnt [0:7];
    integer i;
    always @(posedge clk) begin
        if (!rst_n)
            for (i = 0; i < 8; i = i + 1) cnt[i] <= C0;
        else begin
            cnt[0] <= (cnt_clr ? C0 : cnt[0]) + {{(CNT_W-1){1'b0}}, |evt};
            for (i = 0; i < 6; i = i + 1)
                cnt[i+1] <= (cnt_clr ? C0 : cnt[i+1]) + {{(CNT_W-1){1'b0}}, evt[i]};
            cnt[7] <= (cnt_clr ? C0 : cnt[7]) + cnt_bytes_inc[CNT_W-1:0];
        end
    end

    // ---- read channel ----
    assign s_axil_arready = !s_axil_rvalid;
    wire [5:0] ar_word = s_axil_araddr[7:2];
    wire [2:0] ar_rule = ar_word[4:2] - 3'd2;   // valid only when is_rule() is true
    wire [CNT_W-1:0] ar_cnt = cnt[ar_word[2:0]];
    reg [31:0] rd;
    reg        rd_ok;
    always @* begin
        rd    = 32'd0;
        rd_ok = 1'b1;
        if (is_rule(ar_word))
            case (ar_word[1:0])
                2'd0:    rd = rule_ip  [32*ar_rule +: 32];
                2'd1:    rd = rule_mask[32*ar_rule +: 32];
                2'd2:    rd = rule_cfg [32*ar_rule +: 32];
                default: rd = hits     [32*ar_rule +: 32];
            endcase
        else if (ar_word[5:3] == 3'b110)
            rd = {{(32-CNT_W){1'b0}}, ar_cnt};
        else
            case (ar_word)
                6'd0:    rd = ID;
                6'd1:    rd = {8'd0, CW32[7:0], NR32[7:0], AW32[7:0]};
                6'd2:    rd = {29'd0, cfg_default_drop, cfg_check_csum, cfg_enable};
                6'd3:    rd = {26'd0, irq_status};
                6'd4:    rd = {26'd0, irq_enable};
                6'd5:    rd = {{(15-AW){1'b0}}, level, 14'd0, |level, rx_busy};
                default: rd_ok = 1'b0;
            endcase
    end
    always @(posedge clk) begin
        if (!rst_n) begin
            s_axil_rvalid <= 1'b0;
            s_axil_rresp  <= OKAY;
            s_axil_rdata  <= 32'd0;
        end else if (s_axil_arvalid && s_axil_arready) begin
            s_axil_rvalid <= 1'b1;
            s_axil_rresp  <= rd_ok ? OKAY : SLVERR;
            s_axil_rdata  <= rd;
        end else if (s_axil_rready)
            s_axil_rvalid <= 1'b0;
    end

    wire _unused = &{1'b0, s_axil_awaddr[1:0], s_axil_araddr[1:0], cnt_bytes_inc};
endmodule
