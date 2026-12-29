`timescale 1ns/1ps
// =============================================================================
// VGA / DVI display controller with test patterns, a text line and a stream input
//   One pixel per clock with pix_ce = 1. All outputs are registers and leave
//   four pixel clocks after the timing generator reached the pixel.
// =============================================================================
module vga_controller #(
    parameter CW   = 8,                // bits per colour at the output, 1 to 8
    parameter BOX  = 64,
    parameter STEP = 4
)(
    input  wire          clk,          // pixel clock, or faster together with pix_ce
    input  wire          rst_n,
    input  wire          pix_ce,       // tie to 1 when clk is the pixel clock
    // settings
    input  wire          cfg_load,
    input  wire [2:0]    cfg_mode,
    input  wire [97:0]   cfg_custom,
    input  wire [3:0]    cfg_pattern,
    input  wire [23:0]   cfg_color,
    input  wire          cfg_osd,
    output wire          cfg_busy,
    output wire          cfg_err,
    // video stream input, used by pattern 9
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [23:0]   s_data,
    input  wire          s_user,
    input  wire          s_last,
    output wire          err_underflow,
    output wire          err_sync,
    // monitor
    output reg           vga_hs,
    output reg           vga_vs,
    output reg           vga_de,       // needed by DVI/HDMI encoders, not by VGA
    output reg  [CW-1:0] vga_r,
    output reg  [CW-1:0] vga_g,
    output reg  [CW-1:0] vga_b,
    output reg           frame_start   // with the first pixel of a frame
);
    wire [97:0] timing;
    wire [2:0]  mode;
    wire [3:0]  pattern;
    wire [23:0] color;
    wire        osd, frame_end;
    wire [15:0] frame_bcd;
    wire [6:0]  frame_bin;
    vga_config u_config (.clk(clk), .rst_n(rst_n), .pix_ce(pix_ce), .frame_end(frame_end),
        .cfg_load(cfg_load), .cfg_mode(cfg_mode), .cfg_custom(cfg_custom), .cfg_pattern(cfg_pattern),
        .cfg_color(cfg_color), .cfg_osd(cfg_osd), .cfg_busy(cfg_busy), .cfg_err(cfg_err),
        .timing(timing), .mode(mode), .pattern(pattern), .color(color), .osd(osd),
        .frame_bcd(frame_bcd), .frame_bin(frame_bin));

    wire [11:0] hact = timing[97:86], vact = timing[49:38];
    wire [11:0] x0, y0;
    wire        hde0, vde0, hs0, vs0;
    /* verilator lint_off PINCONNECTEMPTY */
    vga_timing u_timing (.clk(clk), .rst_n(rst_n), .pix_ce(pix_ce),
        .hact(hact), .hss(timing[85:74]), .hse(timing[73:62]), .htot(timing[61:50]),
        .vact(vact), .vss(timing[37:26]), .vse(timing[25:14]), .vtot(timing[13:2]),
        .h(), .v(), .x(x0), .y(y0), .hde(hde0), .vde(vde0), .hsync(hs0), .vsync(vs0),
        .line_end(), .frame_end(frame_end));
    /* verilator lint_on PINCONNECTEMPTY */

    wire        de2, sof2, eol2, eof2;
    wire [23:0] stream_rgb, rgb3;
    vga_pattern #(.BOX(BOX), .STEP(STEP)) u_pattern (.clk(clk), .rst_n(rst_n), .pix_ce(pix_ce),
        .frame_end(frame_end), .restart(cfg_busy), .hact(hact), .vact(vact), .pattern(pattern),
        .color(color), .frame_bin(frame_bin), .hde0(hde0), .vde0(vde0), .x0(x0), .y0(y0),
        .de2(de2), .sof2(sof2), .eol2(eol2), .eof2(eof2), .stream_rgb(stream_rgb), .rgb(rgb3));

    vga_stream_in u_stream (.clk(clk), .rst_n(rst_n), .pix_ce(pix_ce), .en(pattern == 4'd9),
        .de(de2), .sof(sof2), .eol(eol2), .eof(eof2), .rgb(stream_rgb),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data), .s_user(s_user), .s_last(s_last),
        .err_underflow(err_underflow), .err_sync(err_sync));

    wire text_on3, text_ink3;
    vga_text u_text (.clk(clk), .rst_n(rst_n), .pix_ce(pix_ce), .en(osd), .mode(mode),
        .pattern(pattern), .frame_bcd(frame_bcd), .x0(x0), .y0(y0), .on3(text_on3), .ink3(text_ink3));

    // sync and enable wait until the pixel is ready
    reg [2:0] hs_d, vs_d;
    reg       de3, sof3;
    wire [23:0] pix = !de3 ? 24'd0 : text_on3 ? {24{text_ink3}} : rgb3;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            hs_d <= 3'b111; vs_d <= 3'b111; de3 <= 1'b0; sof3 <= 1'b0;       // mode 0: idle high
            vga_hs <= 1'b1; vga_vs <= 1'b1; vga_de <= 1'b0; frame_start <= 1'b0;
            vga_r <= {CW{1'b0}}; vga_g <= {CW{1'b0}}; vga_b <= {CW{1'b0}};
        end else if (pix_ce) begin
            hs_d <= {hs_d[1:0], hs0 ~^ timing[1]};
            vs_d <= {vs_d[1:0], vs0 ~^ timing[0]};
            de3  <= de2; sof3 <= sof2;
            vga_hs <= hs_d[2]; vga_vs <= vs_d[2]; vga_de <= de3; frame_start <= sof3;
            // a monitor measures its black level in blanking, so colour must be 0 there
            vga_r <= pix[23 -: CW]; vga_g <= pix[15 -: CW]; vga_b <= pix[7 -: CW];
        end
    end
endmodule
