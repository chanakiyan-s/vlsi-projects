// Line buffers, border handling and the two 3x3 filters.
//
// The Sobel kernels are separable, so each column is reduced to two numbers:
//     s = top + 2*mid + bot        (smoothing)
//     d = bot - top                (difference)
// Then  Gx = s(right) - s(left)   and   Gy = d(left) + 2*d(centre) + d(right).
// Only s and d are kept for older columns, not the pixels.
module sobel_window #(parameter DW = 8, MAXW = 640, XW = 10, CW = 15) (
    input  wire                 clk, rst_n, go,
    input  wire                 col_en, col_we, col_cval, col_first, col_last, col_top, col_bot,
    /* verilator lint_off UNUSEDSIGNAL */          // top bit spare when MAXW is 2^n
    input  wire [XW-1:0]        col_x,
    /* verilator lint_on UNUSEDSIGNAL */
    input  wire [CW-1:0]        col_misc,
    input  wire [DW-1:0]        pixel,
    output reg                  g_valid,
    output reg  signed [DW+2:0] gx, gy,
    output reg                  g_user, g_last,
    output reg  [CW-1:0]        g_misc
);
    localparam AW = $clog2(MAXW);
    localparam SB = CW + 4;                         // {settings, first, last, top, bot}

    // stage 1: line 1 returns row y-1.  stage 2: line 2 returns row y-2.
    // Line 2 is accessed one clock later, so its write data (the line 1 output)
    // is ready in the same access. No hazard, even for one-pixel-wide images.
    reg            v1, we1, c1, v2, c2;
    reg  [AW-1:0]  x1;
    reg  [DW-1:0]  p1, p2, mid2;
    reg  [SB-1:0]  f1, f2;
    wire [DW-1:0]  q1, q2;
    line_buffer #(.DW(DW), .DEPTH(MAXW), .AW(AW)) u_line1 (.clk(clk), .en(go && col_en),
        .we(col_we), .addr(col_x[AW-1:0]), .din(pixel), .dout(q1));
    line_buffer #(.DW(DW), .DEPTH(MAXW), .AW(AW)) u_line2 (.clk(clk), .en(go && v1),
        .we(we1), .addr(x1), .din(q1), .dout(q2));

    // stage 3: replicate the top and bottom border, reduce the column to s and d
    wire          top2 = f2[1], bot2 = f2[0];
    wire [DW-1:0] pt = top2 ? mid2 : q2;
    wire [DW-1:0] pb = bot2 ? mid2 : p2;
    reg                 vn, vc;
    reg  [SB-1:1]       fn, fc;                     // without the bot flag
    reg  [DW+1:0]       sn, sc, sl;
    reg  signed [DW:0]  dn, dc, dl;

    // stage 4: window of three columns: l (left), c (centre), n (newest, right).
    // A centre pixel leaves when its right neighbour arrives. The last pixel of
    // a line has no right neighbour, so it leaves at once.
    wire n_first = fn[3], c_first = fc[3], c_last = fc[2];
    wire emit = vc && (c_last || (vn && !n_first));
    wire        [DW+1:0] s_l = c_first ? sc : sl;
    wire        [DW+1:0] s_r = c_last  ? sc : sn;
    wire signed [DW:0]   d_l = c_first ? dc : dl;
    wire signed [DW:0]   d_r = c_last  ? dc : dn;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin v1 <= 1'b0; v2 <= 1'b0; vn <= 1'b0; vc <= 1'b0; g_valid <= 1'b0; end
        else if (go) begin
            v1 <= col_en; v2 <= v1; vn <= v2 && c2;
            if (vn)        vc <= 1'b1;
            else if (emit) vc <= 1'b0;
            g_valid <= emit;
        end

    always @(posedge clk) if (go) begin
        c1 <= col_cval; we1 <= col_we; x1 <= col_x[AW-1:0]; p1 <= pixel;
        f1 <= {col_misc, col_first, col_last, col_top, col_bot};
        c2 <= c1; p2 <= p1; mid2 <= q1; f2 <= f1;
        sn <= {2'b0, pt} + {1'b0, mid2, 1'b0} + {2'b0, pb};
        dn <= $signed({1'b0, pb}) - $signed({1'b0, pt});
        fn <= f2[SB-1:1];
        if (vn) begin
            sc <= sn; dc <= dn; fc <= fn;
            sl <= sc; dl <= dc;
        end
        gx <= $signed({1'b0, s_r}) - $signed({1'b0, s_l});
        gy <= $signed({{2{d_l[DW]}}, d_l}) + $signed({dc[DW], dc, 1'b0}) + $signed({{2{d_r[DW]}}, d_r});
        g_user <= c_first && fc[1];
        g_last <= c_last;
        g_misc <= fc[SB-1:4];
    end
endmodule
