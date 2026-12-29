`timescale 1ns/1ps
// =============================================================================
// APB4 peripheral: timer/PWM at 0x000, GPIO at 0x100
// -----------------------------------------------------------------------------
//  0x000 CTRL      RW   [0] EN  [1] PERIODIC  [2] IRQ enable
//  0x004 PRESCALE  RW   [15:0]
//  0x008 LOAD      RW
//  0x00C COMPARE   RW
//  0x010 COUNT     RO
//  0x014 STATUS    W1C  [0] expired
//  0x100 DIR       RW   1 = output
//  0x104 OUT       RW
//  0x108 IN        RO   synchronised pin values
//  0x10C SET       WO   write 1 to set OUT bits, reads as 0
//  0x110 CLR       WO   write 1 to clear OUT bits, reads as 0
//  0x114 IRQ_EN    RW
//  0x118 IRQ_TYPE  RW   1 = edge, 0 = level
//  0x11C IRQ_POL   RW   1 = rising/high, 0 = falling/low
//  0x120 IRQ_STAT  W1C
//  PSLVERR: unmapped address, address not a multiple of 4, write to an RO register
// =============================================================================
module apb_timer_gpio #(
    parameter integer N           = 16,      // GPIO pins, 1 to 32
    parameter integer WAIT_STATES = 0
)(
    input  wire         pclk,
    input  wire         presetn,
    input  wire         psel,
    input  wire         penable,
    input  wire         pwrite,
    input  wire [11:0]  paddr,
    input  wire [31:0]  pwdata,
    input  wire [3:0]   pstrb,
    output wire [31:0]  prdata,
    output wire         pready,
    output wire         pslverr,
    input  wire [N-1:0] gpio_in,
    output wire [N-1:0] gpio_out,
    output wire [N-1:0] gpio_oe,
    output wire         timer_pwm,
    output wire         timer_irq,
    output wire         gpio_irq
);
    wire        wr_en;
    wire [31:0] wr_data, wr_mask;
    reg  [31:0] rd_data;

    // ------------------------------------------------------- address decode
    wire [3:0] idx       = paddr[5:2];
    wire       aligned   = (paddr[1:0] == 2'b00);
    wire       timer_hit = aligned && (paddr[11:6] == 6'h00) && (idx <= 4'd5);
    wire       gpio_hit  = aligned && (paddr[11:6] == 6'h04) && (idx <= 4'd8);
    wire       read_only = (timer_hit && idx == 4'd4) || (gpio_hit && idx == 4'd2);
    wire       addr_err  = !(timer_hit || gpio_hit) || (pwrite && read_only);

    wire [5:0] t_wr = (wr_en && timer_hit) ? (6'd1 << idx) : 6'd0;
    wire [8:0] g_wr = (wr_en && gpio_hit)  ? (9'd1 << idx) : 9'd0;

    apb_slave_if #(.WAIT_STATES(WAIT_STATES)) u_if (
        .pclk(pclk), .presetn(presetn), .psel(psel), .penable(penable),
        .pwrite(pwrite), .pwdata(pwdata), .pstrb(pstrb),
        .prdata(prdata), .pready(pready), .pslverr(pslverr),
        .addr_err(addr_err), .rd_data(rd_data),
        .wr_en(wr_en), .wr_data(wr_data), .wr_mask(wr_mask));

    // ---------------------------------------------------------- peripherals
    wire [31:0] t_ctrl, t_presc, t_load, t_cmp, t_count, t_stat;
    apb_timer u_timer (
        .clk(pclk), .rst_n(presetn), .wr_sel(t_wr), .wr_data(wr_data), .wr_mask(wr_mask),
        .ctrl(t_ctrl), .prescale(t_presc), .load(t_load), .compare(t_cmp),
        .count(t_count), .status(t_stat), .irq(timer_irq), .pwm(timer_pwm));

    wire [N-1:0] g_in, g_ien, g_type, g_pol, g_stat;
    apb_gpio #(.N(N)) u_gpio (
        .clk(pclk), .rst_n(presetn), .wr_sel(g_wr),
        .wr_data(wr_data[N-1:0]), .wr_mask(wr_mask[N-1:0]),
        .pin_in(gpio_in), .out(gpio_out), .dir(gpio_oe), .in_sync(g_in),
        .irq_en(g_ien), .irq_type(g_type), .irq_pol(g_pol), .irq_stat(g_stat),
        .irq(gpio_irq));

    // ------------------------------------------------------------- read mux
    reg [N-1:0] g_rd;
    always @(*) begin
        case (idx)
            4'd0:    g_rd = gpio_oe;
            4'd1:    g_rd = gpio_out;
            4'd2:    g_rd = g_in;
            4'd5:    g_rd = g_ien;
            4'd6:    g_rd = g_type;
            4'd7:    g_rd = g_pol;
            4'd8:    g_rd = g_stat;
            default: g_rd = {N{1'b0}};       // SET and CLR read as 0
        endcase
        rd_data = 32'd0;
        if (gpio_hit) rd_data[N-1:0] = g_rd;
        else case (idx)
            4'd0:    rd_data = t_ctrl;
            4'd1:    rd_data = t_presc;
            4'd2:    rd_data = t_load;
            4'd3:    rd_data = t_cmp;
            4'd4:    rd_data = t_count;
            4'd5:    rd_data = t_stat;
            default: rd_data = 32'd0;
        endcase
    end
endmodule
