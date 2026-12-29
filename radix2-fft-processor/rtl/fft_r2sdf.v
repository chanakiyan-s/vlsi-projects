`timescale 1ns/1ps
// =============================================================================
// Streaming radix-2 FFT/IFFT, N = 2^LOGN, one complex sample per clock
// -----------------------------------------------------------------------------
//  * Frames follow each other without a gap. Gaps are allowed anywhere, and
//    the last frame comes out without pushing dummy samples in.
//  * s_inverse and s_sched are read with the first sample of a frame, so each
//    frame can have its own setting.
//      s_sched[s] = 1  halve the results of stage s (stage 0 is the first)
//      output = DFT / 2^(number of ones). All ones give DFT/N.
//  * NATURAL = 1: output in order 0, 1, 2 ... (adds an N-word buffer)
//    NATURAL = 0: output in bit-reversed order. m_index gives the bin number.
//  * m_ovf marks a bin that a clamped value has contributed to.
//  * Back-pressure freezes the whole pipeline: s_ready depends on m_ready in
//    the same clock.
// =============================================================================
module fft_r2sdf #(
    parameter LOGN    = 8,        // 2 or more
    parameter W       = 16,       // data width, real and imaginary each
    parameter TW      = 16,       // twiddle width, Q2.(TW-2)
    parameter RND     = 2,        // 0 truncate, 1 half up, 2 half to even
    parameter MUL3    = 0,        // 1: three multipliers per complex product
    parameter NATURAL = 1
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire                s_valid,
    output wire                s_ready,
    input  wire signed [W-1:0] s_re, s_im,
    input  wire                s_inverse,
    input  wire [LOGN-1:0]     s_sched,
    output wire                m_valid,
    input  wire                m_ready,
    output wire signed [W-1:0] m_re, m_im,
    output wire [LOGN-1:0]     m_index,
    output wire                m_last,
    output wire                m_ovf
);
    localparam TAGW = LOGN + 1;              // {inverse, sched}
    wire ce = !m_valid || m_ready;
    assign s_ready = ce && rst_n;

    // ------------------------------------------------- frame settings
    reg  [LOGN-1:0] icnt;
    reg  [TAGW-1:0] cfg_q;
    wire [TAGW-1:0] cfg = (icnt == 0) ? {s_inverse, s_sched} : cfg_q;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            icnt  <= 0;
            cfg_q <= 0;
        end else if (s_valid && s_ready) begin
            icnt  <= icnt + 1'b1;
            cfg_q <= cfg;
        end

    // ------------------------------------------------- the stages
    // Inverse FFT: swap re and im on the way in and on the way out
    wire                v  [0:LOGN];
    wire signed [W-1:0] re [0:LOGN];
    wire signed [W-1:0] im [0:LOGN];
    wire                ov [0:LOGN];
    wire [TAGW-1:0]     tg [0:LOGN];
    assign v[0]  = s_valid && rst_n;
    assign re[0] = cfg[LOGN] ? s_im : s_re;
    assign im[0] = cfg[LOGN] ? s_re : s_im;
    assign ov[0] = 1'b0;
    assign tg[0] = cfg;

    genvar g;
    generate
        for (g = 0; g < LOGN; g = g + 1) begin : g_st
            sdf_stage #(.LG(LOGN-1-g), .W(W), .TW(TW), .RND(RND), .MUL3(MUL3),
                        .TAGW(TAGW), .SB(g)) u_stage (
                .clk(clk), .rst_n(rst_n), .ce(ce),
                .in_valid(v[g]), .in_re(re[g]), .in_im(im[g]),
                .in_ovf(ov[g]), .in_tag(tg[g]),
                .out_valid(v[g+1]), .out_re(re[g+1]), .out_im(im[g+1]),
                .out_ovf(ov[g+1]), .out_tag(tg[g+1]));
        end
    endgenerate

    wire                inv  = tg[LOGN][LOGN];
    wire signed [W-1:0] y_re = inv ? im[LOGN] : re[LOGN];
    wire signed [W-1:0] y_im = inv ? re[LOGN] : im[LOGN];

    // ------------------------------------------------- output order
    reg [LOGN-1:0] ocnt;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)                  ocnt <= 0;
        else if (m_valid && m_ready) ocnt <= ocnt + 1'b1;
    assign m_last = m_valid && (&ocnt);

    generate
        if (NATURAL != 0) begin : g_nat
            bitrev_buffer #(.LOGN(LOGN), .DW(2*W+1)) u_buf (
                .clk(clk), .rst_n(rst_n), .ce(ce),
                .in_valid(v[LOGN]), .in_data({ov[LOGN], y_im, y_re}),
                .out_valid(m_valid), .out_data({m_ovf, m_im, m_re}));
            assign m_index = ocnt;
        end else begin : g_rev
            assign m_valid = v[LOGN];
            assign m_re    = y_re;
            assign m_im    = y_im;
            assign m_ovf   = ov[LOGN];
            for (g = 0; g < LOGN; g = g + 1) begin : g_ix
                assign m_index[g] = ocnt[LOGN-1-g];
            end
        end
    endgenerate
endmodule
