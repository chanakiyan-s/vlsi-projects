// IPv4 packet filter: AXI4-Stream in, AXI4-Stream out, AXI4-Lite control.
//
// edge 0 : beat accepted on s_axis, header fields captured by the parser
// edge 1 : checks and rule comparisons registered
// edge 2 : one verdict per packet registered, in step with the last beat
// edge 3 : beat written into the packet FIFO; the last beat commits or rewinds
// edge 4 : counters and interrupt status updated
//
// Nothing in this pipeline can stall. tready is low only while the filter is
// disabled, and then only between packets.
module pkt_filter_top #(
    parameter NRULES = 4,                     // 1 to 8
    parameter AW     = 9,                     // FIFO depth = 2**AW beats, 4 to 14
    parameter CNT_W  = 32                     // counter width, 2 to 32
) (
    input  wire        clk,
    input  wire        rst_n,
    // packets in
    input  wire [31:0] s_axis_tdata,
    input  wire [3:0]  s_axis_tkeep,
    input  wire        s_axis_tlast,
    input  wire        s_axis_tuser,          // MAC error, valid with tlast
    input  wire        s_axis_tvalid,
    output wire        s_axis_tready,
    // packets out
    output wire [31:0] m_axis_tdata,
    output wire [3:0]  m_axis_tkeep,
    output wire        m_axis_tlast,
    output wire        m_axis_tvalid,
    input  wire        m_axis_tready,
    // registers
    input  wire [7:0]  s_axil_awaddr,
    input  wire        s_axil_awvalid,
    output wire        s_axil_awready,
    input  wire [31:0] s_axil_wdata,
    input  wire [3:0]  s_axil_wstrb,
    input  wire        s_axil_wvalid,
    output wire        s_axil_wready,
    output wire [1:0]  s_axil_bresp,
    output wire        s_axil_bvalid,
    input  wire        s_axil_bready,
    input  wire [7:0]  s_axil_araddr,
    input  wire        s_axil_arvalid,
    output wire        s_axil_arready,
    output wire [31:0] s_axil_rdata,
    output wire [1:0]  s_axil_rresp,
    output wire        s_axil_rvalid,
    input  wire        s_axil_rready,
    output wire        irq
);
    wire                 cfg_enable, cfg_check_csum, cfg_default_drop;
    wire [NRULES*32-1:0] rule_ip, rule_mask, rule_cfg;

    // ---- edge 0: parser ----
    wire        in_pkt, p_done, p_err, p_malformed, p_csum_bad, p_has_port;
    wire [31:0] p_dst;
    wire [7:0]  p_proto;
    wire [15:0] p_port;
    wire [16:0] p_bytes;

    assign s_axis_tready = cfg_enable || in_pkt;   // never stop inside a packet
    wire beat = s_axis_tvalid && s_axis_tready;

    ipv4_parser u_parser (
        .clk(clk), .rst_n(rst_n),
        .valid(beat), .data(s_axis_tdata), .keep(s_axis_tkeep),
        .last(s_axis_tlast), .err(s_axis_tuser),
        .in_pkt(in_pkt), .done(p_done), .mac_err(p_err),
        .malformed(p_malformed), .csum_bad(p_csum_bad),
        .dst_ip(p_dst), .proto(p_proto), .dst_port(p_port),
        .has_port(p_has_port), .n_bytes(p_bytes)
    );

    // ---- edge 1: every check on its own ----
    wire [NRULES-1:0] hit, act;
    genvar g;
    generate
        for (g = 0; g < NRULES; g = g + 1) begin : g_match
            rule_match u_rule (
                .rule_ip(rule_ip[32*g +: 32]), .rule_mask(rule_mask[32*g +: 32]),
                .rule_cfg(rule_cfg[32*g +: 32]),
                .dst_ip(p_dst), .proto(p_proto), .dst_port(p_port),
                .has_port(p_has_port), .hit(hit[g])
            );
            assign act[g] = rule_cfg[32*g + 30];
        end
    endgenerate

    reg              c_err, c_malformed, c_csum;
    reg [NRULES-1:0] c_hit;
    reg [16:0]       c_bytes;
    always @(posedge clk) begin
        c_err       <= p_err;
        c_malformed <= p_malformed;
        c_csum      <= p_csum_bad && cfg_check_csum;
        c_hit       <= hit;
        c_bytes     <= p_bytes;
    end

    // ---- edge 2: first matching rule wins, then one reason per packet ----
    wire [NRULES-1:0] first_hit = c_hit & (~c_hit + {{(NRULES-1){1'b0}}, 1'b1});
    wire rule_drop = (|c_hit) ? |(first_hit & act) : cfg_default_drop;
    wire pre_drop  = c_err || c_malformed || c_csum;

    reg [3:0]        v_reason;                // one-hot: rule, checksum, malformed, MAC error
    reg [NRULES-1:0] v_hit;
    reg [16:0]       v_bytes;
    always @(posedge clk) begin
        v_reason <= {rule_drop && !pre_drop,
                     c_csum && !c_malformed && !c_err,
                     c_malformed && !c_err,
                     c_err};
        v_hit    <= pre_drop ? {NRULES{1'b0}} : first_hit;
        v_bytes  <= c_bytes;
    end

    // ---- the data waits three registers for its verdict ----
    reg [36:0] d1, d2, d3;
    reg        d1_v, d2_v, d3_v;
    always @(posedge clk) begin
        d1 <= {s_axis_tlast, s_axis_tkeep, s_axis_tdata};
        d2 <= d1;
        d3 <= d2;
        if (!rst_n) {d1_v, d2_v, d3_v} <= 3'b000;
        else        {d1_v, d2_v, d3_v} <= {beat, d1_v, d2_v};
    end

    // ---- edge 3: packet FIFO ----
    wire        e_commit, e_drop, e_ovf;
    wire [AW:0] level;
    axis_pkt_fifo #(.DW(32), .AW(AW)) u_fifo (
        .clk(clk), .rst_n(rst_n),
        .wr_valid(d3_v), .wr_data(d3[31:0]), .wr_keep(d3[35:32]), .wr_last(d3[36]),
        .wr_drop(|v_reason),
        .evt_commit(e_commit), .evt_drop(e_drop), .evt_ovf(e_ovf), .level(level),
        .m_valid(m_axis_tvalid), .m_ready(m_axis_tready),
        .m_data(m_axis_tdata), .m_keep(m_axis_tkeep), .m_last(m_axis_tlast)
    );

    // ---- edge 4: registers ----
    reg [3:0]        e_reason;
    reg [NRULES-1:0] e_hit;
    reg [16:0]       e_bytes;
    always @(posedge clk) begin
        e_reason <= v_reason;
        e_hit    <= v_hit;
        e_bytes  <= v_bytes;
    end
    wire [5:0] evt = {e_ovf, e_reason & {4{e_drop}}, e_commit};

    pkt_filter_csr #(.NRULES(NRULES), .AW(AW), .CNT_W(CNT_W)) u_csr (
        .clk(clk), .rst_n(rst_n),
        .s_axil_awaddr(s_axil_awaddr), .s_axil_awvalid(s_axil_awvalid), .s_axil_awready(s_axil_awready),
        .s_axil_wdata(s_axil_wdata), .s_axil_wstrb(s_axil_wstrb),
        .s_axil_wvalid(s_axil_wvalid), .s_axil_wready(s_axil_wready),
        .s_axil_bresp(s_axil_bresp), .s_axil_bvalid(s_axil_bvalid), .s_axil_bready(s_axil_bready),
        .s_axil_araddr(s_axil_araddr), .s_axil_arvalid(s_axil_arvalid), .s_axil_arready(s_axil_arready),
        .s_axil_rdata(s_axil_rdata), .s_axil_rresp(s_axil_rresp),
        .s_axil_rvalid(s_axil_rvalid), .s_axil_rready(s_axil_rready),
        .cfg_enable(cfg_enable), .cfg_check_csum(cfg_check_csum), .cfg_default_drop(cfg_default_drop),
        .rule_ip(rule_ip), .rule_mask(rule_mask), .rule_cfg(rule_cfg),
        .rx_busy(in_pkt || p_done || d1_v || d2_v || d3_v || e_commit || e_drop || e_ovf),
        .level(level), .evt(evt), .evt_bytes(e_bytes),
        .evt_hit(e_hit & {NRULES{e_commit || e_drop}}),
        .irq(irq)
    );
endmodule
