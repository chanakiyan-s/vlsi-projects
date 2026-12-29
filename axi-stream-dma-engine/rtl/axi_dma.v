// AXI DMA engine: memory to stream (MM2S) and stream to memory (S2MM).
// One clock, synchronous active-low reset, all transfers INCR with full words.
module axi_dma #(
    parameter ADDR_W    = 32,               // up to 32
    parameter DATA_W    = 64,               // 32, 64, 128 ... 1024
    parameter LEN_W     = 24,               // 12..24
    parameter MAX_BURST = 16,               // power of two, 1..256, at most 4096 bytes
    parameter FIFO_AW   = 6,                // 2**FIFO_AW words per channel, >= MAX_BURST
    parameter MAX_OUT   = 4,                // bursts in flight per channel
    parameter Q_AW      = 2                 // 2**Q_AW commands per channel, 1..4
)(
    input  wire                aclk,
    input  wire                aresetn,
    output wire                irq_mm2s,
    output wire                irq_s2mm,
    // control: AXI4-Lite slave
    input  wire                s_axil_awvalid,
    output wire                s_axil_awready,
    input  wire [6:0]          s_axil_awaddr,
    input  wire                s_axil_wvalid,
    output wire                s_axil_wready,
    input  wire [31:0]         s_axil_wdata,
    input  wire [3:0]          s_axil_wstrb,
    output wire                s_axil_bvalid,
    input  wire                s_axil_bready,
    output wire [1:0]          s_axil_bresp,
    input  wire                s_axil_arvalid,
    output wire                s_axil_arready,
    input  wire [6:0]          s_axil_araddr,
    output wire                s_axil_rvalid,
    input  wire                s_axil_rready,
    output wire [31:0]         s_axil_rdata,
    output wire [1:0]          s_axil_rresp,
    // memory: AXI4 master
    output wire                m_axi_arvalid,
    input  wire                m_axi_arready,
    output wire [ADDR_W-1:0]   m_axi_araddr,
    output wire [7:0]          m_axi_arlen,
    output wire [2:0]          m_axi_arsize,
    output wire [1:0]          m_axi_arburst,
    output wire [3:0]          m_axi_arcache,
    output wire [2:0]          m_axi_arprot,
    input  wire                m_axi_rvalid,
    output wire                m_axi_rready,
    input  wire [DATA_W-1:0]   m_axi_rdata,
    input  wire [1:0]          m_axi_rresp,
    input  wire                m_axi_rlast,
    output wire                m_axi_awvalid,
    input  wire                m_axi_awready,
    output wire [ADDR_W-1:0]   m_axi_awaddr,
    output wire [7:0]          m_axi_awlen,
    output wire [2:0]          m_axi_awsize,
    output wire [1:0]          m_axi_awburst,
    output wire [3:0]          m_axi_awcache,
    output wire [2:0]          m_axi_awprot,
    output wire                m_axi_wvalid,
    input  wire                m_axi_wready,
    output wire [DATA_W-1:0]   m_axi_wdata,
    output wire [DATA_W/8-1:0] m_axi_wstrb,
    output wire                m_axi_wlast,
    input  wire                m_axi_bvalid,
    output wire                m_axi_bready,
    input  wire [1:0]          m_axi_bresp,
    // stream out
    output wire                m_axis_tvalid,
    input  wire                m_axis_tready,
    output wire [DATA_W-1:0]   m_axis_tdata,
    output wire [DATA_W/8-1:0] m_axis_tkeep,
    output wire                m_axis_tlast,
    output wire                m_axis_tuser,
    // stream in
    input  wire                s_axis_tvalid,
    output wire                s_axis_tready,
    input  wire [DATA_W-1:0]   s_axis_tdata,
    input  wire [DATA_W/8-1:0] s_axis_tkeep,
    input  wire                s_axis_tlast,
    input  wire                s_axis_tuser
);
    // Elaboration stops here if the parameters don't fit together
    generate
        if (MAX_BURST > (1 << FIFO_AW) || MAX_BURST * (DATA_W / 8) > 4096 || MAX_BURST > 256
            || (MAX_BURST & (MAX_BURST - 1)) != 0 || Q_AW < 1 || Q_AW > 4 || LEN_W > 24 || ADDR_W > 32) begin : g_bad
            axi_dma_parameters_are_not_legal stop ();
        end
    endgenerate

    wire [1:0]          run, quiet, cmd_valid, cmd_ready, cmd_eop, cpl_valid;
    wire [2*ADDR_W-1:0] cmd_addr;
    wire [2*LEN_W-1:0]  cmd_len, cpl_len;
    wire [7:0]          cpl_flags;

    localparam [2:0] SIZE = 3'($clog2(DATA_W / 8));
    assign {m_axi_arsize,  m_axi_awsize}  = {SIZE, SIZE};
    assign {m_axi_arburst, m_axi_awburst} = {2'b01, 2'b01};         // INCR
    assign {m_axi_arcache, m_axi_awcache} = {4'b0011, 4'b0011};     // normal, bufferable
    assign {m_axi_arprot,  m_axi_awprot}  = 6'd0;

    dma_regs #(.ADDR_W(ADDR_W), .DATA_W(DATA_W), .LEN_W(LEN_W), .MAX_BURST(MAX_BURST), .Q_AW(Q_AW)) u_regs (
        .clk(aclk), .rst_n(aresetn),
        .s_awvalid(s_axil_awvalid), .s_awready(s_axil_awready), .s_awaddr(s_axil_awaddr),
        .s_wvalid(s_axil_wvalid), .s_wready(s_axil_wready), .s_wdata(s_axil_wdata), .s_wstrb(s_axil_wstrb),
        .s_bvalid(s_axil_bvalid), .s_bready(s_axil_bready), .s_bresp(s_axil_bresp),
        .s_arvalid(s_axil_arvalid), .s_arready(s_axil_arready), .s_araddr(s_axil_araddr),
        .s_rvalid(s_axil_rvalid), .s_rready(s_axil_rready), .s_rdata(s_axil_rdata), .s_rresp(s_axil_rresp),
        .run(run), .quiet(quiet), .cmd_valid(cmd_valid), .cmd_ready(cmd_ready), .cmd_addr(cmd_addr),
        .cmd_len(cmd_len), .cmd_eop(cmd_eop), .cpl_valid(cpl_valid), .cpl_len(cpl_len),
        .cpl_flags(cpl_flags), .irq({irq_s2mm, irq_mm2s}));

    assign cpl_flags[3:2] = 2'b00;
    dma_mm2s #(.ADDR_W(ADDR_W), .DATA_W(DATA_W), .LEN_W(LEN_W), .MAX_BURST(MAX_BURST),
               .FIFO_AW(FIFO_AW), .MAX_OUT(MAX_OUT), .Q_AW(Q_AW)) u_mm2s (
        .clk(aclk), .rst_n(aresetn), .run(run[0]), .quiet(quiet[0]),
        .cmd_valid(cmd_valid[0]), .cmd_ready(cmd_ready[0]), .cmd_addr(cmd_addr[0 +: ADDR_W]),
        .cmd_len(cmd_len[0 +: LEN_W]), .cmd_eop(cmd_eop[0]),
        .cpl_valid(cpl_valid[0]), .cpl_len(cpl_len[0 +: LEN_W]), .cpl_eop(cpl_flags[0]), .cpl_err(cpl_flags[1]),
        .m_arvalid(m_axi_arvalid), .m_arready(m_axi_arready), .m_araddr(m_axi_araddr), .m_arlen(m_axi_arlen),
        .m_rvalid(m_axi_rvalid), .m_rready(m_axi_rready), .m_rdata(m_axi_rdata), .m_rresp(m_axi_rresp),
        .m_rlast(m_axi_rlast),
        .m_tvalid(m_axis_tvalid), .m_tready(m_axis_tready), .m_tdata(m_axis_tdata), .m_tkeep(m_axis_tkeep),
        .m_tlast(m_axis_tlast), .m_tuser(m_axis_tuser));

    dma_s2mm #(.ADDR_W(ADDR_W), .DATA_W(DATA_W), .LEN_W(LEN_W), .MAX_BURST(MAX_BURST),
               .FIFO_AW(FIFO_AW), .MAX_OUT(MAX_OUT), .Q_AW(Q_AW)) u_s2mm (
        .clk(aclk), .rst_n(aresetn), .run(run[1]), .quiet(quiet[1]),
        .cmd_valid(cmd_valid[1]), .cmd_ready(cmd_ready[1]), .cmd_addr(cmd_addr[ADDR_W +: ADDR_W]),
        .cmd_len(cmd_len[LEN_W +: LEN_W]),
        .cpl_valid(cpl_valid[1]), .cpl_len(cpl_len[LEN_W +: LEN_W]), .cpl_eop(cpl_flags[4]),
        .cpl_err(cpl_flags[5]), .cpl_kerr(cpl_flags[6]), .cpl_user(cpl_flags[7]),
        .m_awvalid(m_axi_awvalid), .m_awready(m_axi_awready), .m_awaddr(m_axi_awaddr), .m_awlen(m_axi_awlen),
        .m_wvalid(m_axi_wvalid), .m_wready(m_axi_wready), .m_wdata(m_axi_wdata), .m_wstrb(m_axi_wstrb),
        .m_wlast(m_axi_wlast), .m_bvalid(m_axi_bvalid), .m_bready(m_axi_bready), .m_bresp(m_axi_bresp),
        .s_tvalid(s_axis_tvalid), .s_tready(s_axis_tready), .s_tdata(s_axis_tdata), .s_tkeep(s_axis_tkeep),
        .s_tlast(s_axis_tlast), .s_tuser(s_axis_tuser));
endmodule
