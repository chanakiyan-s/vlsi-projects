`timescale 1ns/1ps
// =============================================================================
// Mini SoC: RISC-V core, boot ROM, RAM, UART, timer with PWM, GPIO, interrupt controller
//
//   0x0000_0000  boot ROM (starts here after reset)
//   0x0C00_0000  PLIC: source 1 = UART, 2 = GPIO, 3 = pin ext_irq (rising edge)
//   0x2000_0000  RAM for code and data
//   0x4000_0000  UART
//   0x4000_1000  timer (interrupt goes to the core directly), 0x4000_1100 GPIO
// =============================================================================
module mini_soc #(
    parameter        ROM_BYTES  = 1024,
    parameter        RAM_BYTES  = 16384,
    parameter        ROM_INIT   = "",
    parameter        RAM_INIT   = "",
    parameter        NGPIO      = 16,
    parameter [15:0] BAUD_RESET = 16'd2416        // 115200 baud at 50 MHz
) (
    input  wire             clk,
    input  wire             arst_n,               // asynchronous, active low
    input  wire             uart_rxd,
    output wire             uart_txd,
    input  wire [NGPIO-1:0] gpio_in,
    output wire [NGPIO-1:0] gpio_out, gpio_oe,    // the pads with the tri-state are outside
    output wire             pwm,
    input  wire             ext_irq,
    output wire             sleeping
);
    localparam ROM_AW = $clog2(ROM_BYTES), RAM_AW = $clog2(RAM_BYTES);
    wire rst_n;
    reset_sync u_rst (.clk(clk), .arst_n(arst_n), .rst_n(rst_n));

    // ---------------------------------------------------------------- core
    wire [31:0] iaddr, irdata, haddr, hwdata, hrdata;
    wire [1:0]  htrans;
    wire [2:0]  hsize;
    wire [3:0]  hprot;
    wire        ierr, hwrite, hready, hresp, irq_timer, irq_ext;
    rv32_core #(.RESET_PC(32'h0000_0000)) u_core (
        .clk(clk), .rst_n(rst_n), .iaddr(iaddr), .irdata(irdata), .ierr(ierr),
        .haddr(haddr), .htrans(htrans), .hwrite(hwrite), .hsize(hsize), .hprot(hprot), .hwdata(hwdata),
        .hrdata(hrdata), .hready(hready), .hresp(hresp),
        .irq_timer(irq_timer), .irq_ext(irq_ext), .sleeping(sleeping));

    // ---------------------------------------------------------------- data bus
    wire [2:0]  hsel, s_ready, s_resp;
    wire [31:0] rd_rom, rd_ram, rd_apb;
    ahb_fabric #(.ROM_AW(ROM_AW), .RAM_AW(RAM_AW)) u_fab (
        .hclk(clk), .hresetn(rst_n), .haddr(haddr), .htrans(htrans), .hwrite(hwrite), .hsel(hsel),
        .s_ready(s_ready), .s_resp(s_resp), .s_rdata0(rd_rom), .s_rdata1(rd_ram), .s_rdata2(rd_apb),
        .hready(hready), .hresp(hresp), .hrdata(hrdata));

    // ---------------------------------------------------------------- memories
    // Both have a fetch port of their own, so loads and stores never slow down the fetches
    wire [31:0] if_rom, if_ram;
    sram_2p #(.WORDS(ROM_BYTES/4), .INIT(ROM_INIT)) u_rom (
        .clk(clk), .a_addr(iaddr[ROM_AW-1:2]), .a_q(if_rom),
        .b_en(hsel[0] && hready && htrans[1]), .b_we(4'd0), .b_addr(haddr[ROM_AW-1:2]), .b_d(32'd0), .b_q(rd_rom));
    assign s_ready[0] = 1'b1;
    assign s_resp[0]  = 1'b0;

    ahb_ram #(.WORDS(RAM_BYTES/4), .INIT(RAM_INIT)) u_ram (
        .hclk(clk), .hresetn(rst_n), .f_addr(iaddr[RAM_AW-1:2]), .f_rdata(if_ram),
        .hsel(hsel[1]), .hready(hready), .hwrite(hwrite), .htrans(htrans), .hsize(hsize),
        .haddr(haddr[RAM_AW-1:0]), .hwdata(hwdata),
        .hreadyout(s_ready[1]), .hresp(s_resp[1]), .hrdata(rd_ram));

    reg if_is_rom, if_is_ram;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin if_is_rom <= 1'b0; if_is_ram <= 1'b0; end
        else begin
            if_is_rom <= (iaddr[31:ROM_AW] == 0);
            if_is_ram <= (iaddr[31:28] == 4'h2) && (iaddr[27:RAM_AW] == 0);
        end
    assign ierr   = !if_is_rom && !if_is_ram;
    assign irdata = if_is_rom ? if_rom : if_ram;

    // ---------------------------------------------------------------- APB
    // Window 0 (0x0...) is the PLIC, window 4 (0x4...) the other peripherals
    wire [4:0]  psel;
    wire        penable, pwrite, u_ready, t_ready, p_ready, u_err, t_err, p_err;
    wire [31:0] paddr, pwdata, u_rd, t_rd, p_rd;
    wire [3:0]  pstrb;
    wire        at_tg = paddr[12];                // 0x4000_1000
    /* verilator lint_off PINCONNECTEMPTY */
    ahb_apb_bridge #(.NSLV(5), .SLV_AW(28), .LOW_LATENCY(0), .POSTED(0), .TIMEOUT(0)) u_bridge (
        .hclk(clk), .hresetn(rst_n), .pclken(1'b1),
        .hsel(hsel[2]), .haddr(haddr), .htrans(htrans), .hwrite(hwrite), .hsize(hsize), .hprot(hprot),
        .hwdata(hwdata), .hready(hready), .hreadyout(s_ready[2]), .hresp(s_resp[2]), .hrdata(rd_apb),
        .psel(psel), .penable(penable), .paddr(paddr), .pwrite(pwrite), .pwdata(pwdata), .pstrb(pstrb), .pprot(),
        .pready({at_tg ? t_ready : u_ready, 3'b111, p_ready}),
        .prdata({at_tg ? t_rd : u_rd, 96'd0, p_rd}),
        .pslverr({at_tg ? t_err : u_err, 3'b111, p_err}),
        .bwerr(), .bwerr_addr(), .bwerr_clr(1'b0));
    /* verilator lint_on PINCONNECTEMPTY */

    wire irq_uart, irq_gpio;
    apb_uart #(.BAUD_RESET(BAUD_RESET)) u_uart (
        .pclk(clk), .presetn(rst_n), .psel(psel[4] && !at_tg), .penable(penable), .pwrite(pwrite),
        .paddr(paddr[11:0]), .pwdata(pwdata), .pstrb(pstrb), .prdata(u_rd), .pready(u_ready), .pslverr(u_err),
        .rxd(uart_rxd), .txd(uart_txd), .irq(irq_uart));

    apb_timer_gpio #(.N(NGPIO)) u_tg (
        .pclk(clk), .presetn(rst_n), .psel(psel[4] && at_tg), .penable(penable), .pwrite(pwrite),
        .paddr(paddr[11:0]), .pwdata(pwdata), .pstrb(pstrb), .prdata(t_rd), .pready(t_ready), .pslverr(t_err),
        .gpio_in(gpio_in), .gpio_out(gpio_out), .gpio_oe(gpio_oe),
        .timer_pwm(pwm), .timer_irq(irq_timer), .gpio_irq(irq_gpio));

    plic #(.NSRC(3), .NCTX(1), .PRIO_W(3), .PIPE(0), .SYNC(2), .CNT_W(2), .EDGE_SRC(1024'h8)) u_plic (
        .clk(clk), .rst_n(rst_n), .irq({ext_irq, irq_gpio, irq_uart}),
        .psel(psel[0]), .penable(penable), .pwrite(pwrite), .paddr(paddr[25:0]), .pwdata(pwdata), .pstrb(pstrb),
        .prdata(p_rd), .pready(p_ready), .pslverr(p_err), .eip(irq_ext));
endmodule
