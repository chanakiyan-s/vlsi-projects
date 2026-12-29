// AXI4 memory slave: FIXED, INCR and WRAP bursts, narrow and unaligned transfers,
// IDs, exclusive access. One read beat and one write beat per clock, at the same time.
`timescale 1ns/1ps
module axi4_mem_slave #(
    parameter DATA_W  = 64,          // 8 to 1024, a power of two
    parameter ADDR_W  = 32,
    parameter ID_W    = 4,
    parameter MEM_AW  = 14,          // 2^MEM_AW bytes, at least 4 KB (12), less than ADDR_W
    parameter Q_AW    = 2,           // 2^Q_AW waiting bursts for each direction
    parameter OUT_REG = 0,           // 1: extra register after the memory
    parameter EX_N    = 2            // exclusive reservations, 0 = not supported
)(
    input  wire                aclk,
    input  wire                aresetn,
    // write address
    input  wire [ID_W-1:0]     s_axi_awid,
    input  wire [ADDR_W-1:0]   s_axi_awaddr,
    input  wire [7:0]          s_axi_awlen,
    input  wire [2:0]          s_axi_awsize,
    input  wire [1:0]          s_axi_awburst,
    input  wire                s_axi_awlock,
    input  wire                s_axi_awvalid,
    output wire                s_axi_awready,
    // write data
    input  wire [DATA_W-1:0]   s_axi_wdata,
    input  wire [DATA_W/8-1:0] s_axi_wstrb,
    input  wire                s_axi_wlast,
    input  wire                s_axi_wvalid,
    output wire                s_axi_wready,
    // write response
    output wire [ID_W-1:0]     s_axi_bid,
    output wire [1:0]          s_axi_bresp,
    output wire                s_axi_bvalid,
    input  wire                s_axi_bready,
    // read address
    input  wire [ID_W-1:0]     s_axi_arid,
    input  wire [ADDR_W-1:0]   s_axi_araddr,
    input  wire [7:0]          s_axi_arlen,
    input  wire [2:0]          s_axi_arsize,
    input  wire [1:0]          s_axi_arburst,
    input  wire                s_axi_arlock,
    input  wire                s_axi_arvalid,
    output wire                s_axi_arready,
    // read data
    output wire [ID_W-1:0]     s_axi_rid,
    output wire [DATA_W-1:0]   s_axi_rdata,
    output wire [1:0]          s_axi_rresp,
    output wire                s_axi_rlast,
    output wire                s_axi_rvalid,
    input  wire                s_axi_rready
);
    localparam SIZE_M = $clog2(DATA_W/8);
    localparam EXCL   = (EX_N != 0);

    generate if (DATA_W < 8 || DATA_W > 1024 || DATA_W != (8 << SIZE_M) || MEM_AW < 12 || MEM_AW >= ADDR_W ||
                 Q_AW < 1 || EX_N < 0) begin : g_check
        PARAMETER_OUT_OF_RANGE stop();      // does not exist, so the build ends here
    end endgenerate

    wire [DATA_W/8-1:0]      ram_we;
    wire [MEM_AW-SIZE_M-1:0] ram_wa, ram_ra;
    wire [DATA_W-1:0]        ram_d, ram_q;
    wire                     ram_re;
    wire                     arm, mon_wr, consume, chk_hit;
    wire [ID_W-1:0]          arm_id, chk_id;
    wire [MEM_AW-1:0]        arm_addr, mon_addr;
    wire [6:0]               arm_mask, chk_mask;
    wire [2:0]               arm_size, chk_size;

    axi_wr_ch #(.DATA_W(DATA_W), .ADDR_W(ADDR_W), .ID_W(ID_W), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M), .Q_AW(Q_AW), .EXCL(EXCL)) u_wr (
        .clk(aclk), .rst_n(aresetn),
        .awid(s_axi_awid), .awaddr(s_axi_awaddr), .awlen(s_axi_awlen), .awsize(s_axi_awsize), .awburst(s_axi_awburst),
        .awlock(s_axi_awlock), .awvalid(s_axi_awvalid), .awready(s_axi_awready),
        .wdata(s_axi_wdata), .wstrb(s_axi_wstrb), .wlast(s_axi_wlast), .wvalid(s_axi_wvalid), .wready(s_axi_wready),
        .bid(s_axi_bid), .bresp(s_axi_bresp), .bvalid(s_axi_bvalid), .bready(s_axi_bready),
        .ram_we(ram_we), .ram_addr(ram_wa), .ram_d(ram_d),
        .mon_wr(mon_wr), .mon_addr(mon_addr), .chk_id(chk_id), .chk_mask(chk_mask), .chk_size(chk_size),
        .consume(consume), .chk_hit(chk_hit));

    axi_rd_ch #(.DATA_W(DATA_W), .ADDR_W(ADDR_W), .ID_W(ID_W), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M), .Q_AW(Q_AW),
                .OUT_REG(OUT_REG), .EXCL(EXCL)) u_rd (
        .clk(aclk), .rst_n(aresetn),
        .arid(s_axi_arid), .araddr(s_axi_araddr), .arlen(s_axi_arlen), .arsize(s_axi_arsize), .arburst(s_axi_arburst),
        .arlock(s_axi_arlock), .arvalid(s_axi_arvalid), .arready(s_axi_arready),
        .rid(s_axi_rid), .rdata(s_axi_rdata), .rresp(s_axi_rresp), .rlast(s_axi_rlast), .rvalid(s_axi_rvalid), .rready(s_axi_rready),
        .ram_re(ram_re), .ram_addr(ram_ra), .ram_q(ram_q),
        .arm(arm), .arm_id(arm_id), .arm_addr(arm_addr), .arm_mask(arm_mask), .arm_size(arm_size));

    sdp_ram #(.DATA_W(DATA_W), .WORD_AW(MEM_AW-SIZE_M), .OUT_REG(OUT_REG)) u_ram (.clk(aclk),
        .we(ram_we), .waddr(ram_wa), .wdata(ram_d), .re(ram_re), .raddr(ram_ra), .rdata(ram_q));

    generate if (EXCL) begin : g_mon
        axi_excl_monitor #(.ID_W(ID_W), .MEM_AW(MEM_AW), .SIZE_M(SIZE_M), .EX_N(EX_N)) u_mon (.clk(aclk), .rst_n(aresetn),
            .arm(arm), .arm_id(arm_id), .arm_addr(arm_addr), .arm_mask(arm_mask), .arm_size(arm_size),
            .wr_en(mon_wr), .wr_addr(mon_addr), .chk_id(chk_id), .chk_addr(mon_addr), .chk_mask(chk_mask),
            .chk_size(chk_size), .consume(consume), .chk_hit(chk_hit));
    end else begin : g_nomon
        assign chk_hit = 1'b0;
    end endgenerate
endmodule
