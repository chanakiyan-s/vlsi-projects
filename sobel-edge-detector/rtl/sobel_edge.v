// Streaming Sobel edge detector. One pixel per clock, output size = input size.
// Streams follow AXI4-Stream video rules: user = first pixel of a frame,
// last = last pixel of a line, a word moves when valid and ready are both 1.
module sobel_edge #(
    parameter DW   = 8,                             // bits per pixel
    parameter MAXW = 640,                           // widest image
    parameter YW   = 12,                            // bits of the height
    parameter XW   = $clog2(MAXW + 1)
) (
    input  wire          clk, rst_n,
    // settings, sampled with the first pixel of each frame
    input  wire [XW-1:0] cfg_w,                     // 1 .. MAXW
    input  wire [YW-1:0] cfg_h,                     // 1 ..
    input  wire [DW+2:0] cfg_thr,                   // edge = strength >= cfg_thr
    input  wire [1:0]    cfg_shift,                 // data = strength >> cfg_shift, saturated
    input  wire          cfg_l1,                    // 1: |Gx|+|Gy|, 0: closer to the true length
    input  wire          cfg_bin,                   // 1: data is all ones or 0 (edge or not)
    // pixels in
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [DW-1:0] s_data,
    input  wire          s_user, s_last,
    // edges out
    output wire          m_valid,
    input  wire          m_ready,
    output wire [DW-1:0] m_data,
    output wire [1:0]    m_dir,
    output wire          m_edge,
    output wire          m_user, m_last,
    output wire [2:0]    err                        // {dropped, line length, early start}
);
    localparam CW = DW + 7;
    wire go = !m_valid || m_ready;                  // the whole pipeline moves or waits

    wire          col_en, col_we, col_cval, col_first, col_last, col_top, col_bot;
    wire [XW-1:0] col_x;
    wire [CW-1:0] col_misc, g_misc;
    wire          g_valid, g_user, g_last;
    wire signed [DW+2:0] gx, gy;

    sobel_ctrl #(.MAXW(MAXW), .XW(XW), .YW(YW), .CW(CW)) u_ctrl (
        .clk(clk), .rst_n(rst_n), .go(go), .cfg_w(cfg_w), .cfg_h(cfg_h),
        .cfg_misc({cfg_bin, cfg_l1, cfg_shift, cfg_thr}),
        .s_valid(s_valid), .s_user(s_user), .s_last(s_last), .s_ready(s_ready),
        .col_en(col_en), .col_we(col_we), .col_x(col_x), .col_cval(col_cval),
        .col_first(col_first), .col_last(col_last), .col_top(col_top), .col_bot(col_bot),
        .col_misc(col_misc), .err(err));

    sobel_window #(.DW(DW), .MAXW(MAXW), .XW(XW), .CW(CW)) u_window (
        .clk(clk), .rst_n(rst_n), .go(go), .col_en(col_en), .col_we(col_we), .col_cval(col_cval),
        .col_first(col_first), .col_last(col_last), .col_top(col_top), .col_bot(col_bot),
        .col_x(col_x), .col_misc(col_misc), .pixel(s_data),
        .g_valid(g_valid), .gx(gx), .gy(gy), .g_user(g_user), .g_last(g_last), .g_misc(g_misc));

    sobel_mag #(.DW(DW), .CW(CW)) u_mag (
        .clk(clk), .rst_n(rst_n), .go(go), .in_valid(g_valid), .in_user(g_user), .in_last(g_last),
        .gx(gx), .gy(gy), .in_misc(g_misc), .out_valid(m_valid), .out_user(m_user),
        .out_last(m_last), .out_data(m_data), .out_dir(m_dir), .out_edge(m_edge));
endmodule
