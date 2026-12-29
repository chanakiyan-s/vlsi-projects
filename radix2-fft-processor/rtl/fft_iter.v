`timescale 1ns/1ps
// =============================================================================
// Small radix-2 FFT/IFFT: one butterfly, N words of memory, in place
// -----------------------------------------------------------------------------
//  LOAD    N samples in
//  RUN     LOGN stages, each N/2 butterflies (one per clock) + 5 clocks to
//          empty the pipeline before the next stage reads the results
//  UNLOAD  N results out, in natural order (read at bit-reversed addresses)
//
//  A butterfly reads two words and writes two words in every clock. Two banks
//  with one read and one write port each are enough: the two addresses differ
//  in exactly one bit, so their parity differs. Bank = parity of the address.
//
//  Same ports, same arithmetic and same results, bit for bit, as fft_r2sdf.
// =============================================================================
module fft_iter #(
    parameter LOGN = 8,           // 2 or more
    parameter W    = 16,
    parameter TW   = 16,
    parameter RND  = 2,
    parameter MUL3 = 0
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire                s_valid,
    output wire                s_ready,
    input  wire signed [W-1:0] s_re, s_im,
    input  wire                s_inverse,
    input  wire [LOGN-1:0]     s_sched,
    output reg                 m_valid,
    input  wire                m_ready,
    output wire signed [W-1:0] m_re, m_im,
    output reg  [LOGN-1:0]     m_index,
    output wire                m_last,
    output wire                m_ovf
);
    localparam DW = 2*W + 1;                 // {ovf, im, re}
    localparam [1:0] LOAD = 2'd0, RUN = 2'd1, UNLOAD = 2'd2;
    localparam [2:0] FLUSH = 3'd5;
    localparam SW = $clog2(LOGN + 1);

    function [LOGN-1:0] rev(input [LOGN-1:0] v);
        integer i;
        for (i = 0; i < LOGN; i = i + 1) rev[i] = v[LOGN-1-i];
    endfunction

    // ------------------------------------------------- control
    reg [1:0]      state;
    reg [LOGN-1:0] cnt;                      // sample, or butterfly in a stage
    reg [2:0]      fl;                       // pipeline-empty counter
    reg [SW-1:0]   stage;
    reg            all_sent;
    reg            inv;
    reg [LOGN-1:0] sched;

    assign s_ready  = (state == LOAD) && rst_n;
    wire   take     = s_valid && s_ready;
    wire   cur_inv  = (cnt == 0) ? s_inverse : inv;
    wire   issue    = (state == RUN) && !cnt[LOGN-1];
    wire   out_ce   = !m_valid || m_ready;
    wire   fetch    = (state == UNLOAD) && !all_sent && out_ce;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            state    <= LOAD;
            cnt      <= 0;
            fl       <= 0;
            stage    <= 0;
            all_sent <= 1'b0;
            inv      <= 1'b0;
            sched    <= 0;
            m_valid  <= 1'b0;
            m_index  <= 0;
        end else begin
            if (out_ce) m_valid <= fetch;
            if (fetch)  m_index <= cnt;
            case (state)
                LOAD: if (take) begin
                    if (cnt == 0) begin
                        inv   <= s_inverse;
                        sched <= s_sched;
                    end
                    cnt <= cnt + 1'b1;
                    if (&cnt) begin
                        state <= RUN;
                        stage <= 0;
                    end
                end
                RUN: if (issue) begin
                    cnt <= cnt + 1'b1;
                    fl  <= 0;
                end else begin
                    fl <= fl + 1'b1;
                    if (fl == FLUSH - 1'b1) begin
                        cnt   <= 0;
                        stage <= stage + 1'b1;
                        if (stage == LOGN[SW-1:0] - 1'b1) begin
                            state    <= UNLOAD;
                            all_sent <= 1'b0;
                        end
                    end
                end
                UNLOAD: begin
                    if (fetch) begin
                        cnt      <= cnt + 1'b1;
                        all_sent <= &cnt;
                    end
                    if (m_last && m_ready) state <= LOAD;
                end
                default: state <= LOAD;
            endcase
        end
    assign m_last = m_valid && (&m_index);

    // ------------------------------------------------- butterfly addresses
    // Put a 0 (word a) or a 1 (word b) into the counter at bit p = LOGN-1-stage
    wire [LOGN-1:0] span = {1'b1, {(LOGN-1){1'b0}}} >> stage;    // 2^p
    wire [LOGN-1:0] low  = span - 1'b1;                          // bits below p
    wire [LOGN-1:0] adr_a = ((cnt & ~low) << 1) | (cnt & low);
    wire [LOGN-1:0] adr_b = adr_a | span;
    wire [LOGN-2:0] tw_k  = (cnt[LOGN-2:0] & low[LOGN-2:0]) << stage;   // W_N^k

    // ------------------------------------------------- two memory banks
    reg  [DW-1:0]   bank0 [0:(1<<(LOGN-1))-1];
    reg  [DW-1:0]   bank1 [0:(1<<(LOGN-1))-1];
    reg  [DW-1:0]   rd0, rd1;
    wire [LOGN-1:0] adr_u = rev(cnt);
    wire            par_a = ^adr_a;
    wire [LOGN-2:0] ra0 = (state == UNLOAD) ? adr_u[LOGN-1:1] :
                          par_a ? adr_b[LOGN-1:1] : adr_a[LOGN-1:1];
    wire [LOGN-2:0] ra1 = (state == UNLOAD) ? adr_u[LOGN-1:1] :
                          par_a ? adr_a[LOGN-1:1] : adr_b[LOGN-1:1];
    reg             we0, we1;
    reg  [LOGN-2:0] wa0, wa1;
    reg  [DW-1:0]   wd0, wd1;
    wire            rd_en = issue || fetch;
    always @(posedge clk) begin
        if (rd_en) rd0 <= bank0[ra0];
        if (we0)   bank0[wa0] <= wd0;
    end
    always @(posedge clk) begin
        if (rd_en) rd1 <= bank1[ra1];
        if (we1)   bank1[wa1] <= wd1;
    end

    // ------------------------------------------------- S1: a, b and W arrive
    reg            sel;                      // 1: word a is in bank 1
    reg  [4:0]     vp;                       // valid, stages S1 to S5
    always @(posedge clk) if (rd_en) sel <= (state == UNLOAD) ? ^adr_u : par_a;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) vp <= 5'd0;
        else        vp <= {vp[3:0], issue};

    wire [DW-1:0] a = sel ? rd1 : rd0;
    wire [DW-1:0] b = sel ? rd0 : rd1;
    wire signed [W:0] a_re = {a[W-1], a[W-1:0]}, a_im = {a[2*W-1], a[2*W-1:W]};
    wire signed [W:0] b_re = {b[W-1], b[W-1:0]}, b_im = {b[2*W-1], b[2*W-1:W]};

    // Unloading uses the same read data
    assign m_re  = inv ? a[2*W-1:W] : a[W-1:0];
    assign m_im  = inv ? a[W-1:0]   : a[2*W-1:W];
    assign m_ovf = a[2*W];

    wire signed [TW-1:0] rom_re, rom_im;
    twiddle_rom #(.LD(LOGN-1), .TW(TW)) u_rom (
        .clk(clk), .ce(1'b1), .addr(tw_k), .re(rom_re), .im(rom_im));

    // ------------------------------------------------- S2: sum and difference
    reg signed [W:0]    dif_re, dif_im;
    reg signed [TW-1:0] tw_re, tw_im;
    reg signed [W:0]    sum_re [2:4];
    reg signed [W:0]    sum_im [2:4];
    reg                 ov     [2:4];
    // Write addresses travel along the pipeline
    reg [LOGN-1:0]      pa     [1:5];
    reg [LOGN-1:0]      pb     [1:5];
    integer i;
    always @(posedge clk) begin
        sum_re[2] <= a_re + b_re;
        sum_im[2] <= a_im + b_im;
        dif_re    <= a_re - b_re;
        dif_im    <= a_im - b_im;
        ov[2]     <= a[2*W] | b[2*W];
        tw_re     <= rom_re;
        tw_im     <= rom_im;
        for (i = 3; i <= 4; i = i + 1) begin
            sum_re[i] <= sum_re[i-1];
            sum_im[i] <= sum_im[i-1];
            ov[i]     <= ov[i-1];
        end
        pa[1] <= adr_a;
        pb[1] <= adr_b;
        for (i = 2; i <= 5; i = i + 1) begin
            pa[i] <= pa[i-1];
            pb[i] <= pb[i-1];
        end
    end

    // ------------------------------------------------- S3, S4: multiply
    wire signed [W+1+TW:0] p_re, p_im;
    cmul #(.AW(W+1), .BW(TW), .MUL3(MUL3)) u_mul (
        .clk(clk), .ce(1'b1), .a(dif_re), .b(dif_im), .c(tw_re), .d(tw_im),
        .re(p_re), .im(p_im));

    // ------------------------------------------------- S5: round and clamp
    // stage only changes after the pipeline is empty, so it is safe to use here
    wire                sc = |(sched & ({{(LOGN-1){1'b0}}, 1'b1} << stage));
    wire signed [W-1:0] u_re, u_im, l_re, l_im;
    wire [3:0]          o;
    round_sat #(.IW(W+1), .F(0), .OW(W), .RND(RND)) u_r0 (
        .x(sum_re[4]), .scale(sc), .y(u_re), .ovf(o[0]));
    round_sat #(.IW(W+1), .F(0), .OW(W), .RND(RND)) u_r1 (
        .x(sum_im[4]), .scale(sc), .y(u_im), .ovf(o[1]));
    round_sat #(.IW(W+TW+2), .F(TW-2), .OW(W), .RND(RND)) u_r2 (
        .x(p_re), .scale(sc), .y(l_re), .ovf(o[2]));
    round_sat #(.IW(W+TW+2), .F(TW-2), .OW(W), .RND(RND)) u_r3 (
        .x(p_im), .scale(sc), .y(l_im), .ovf(o[3]));
    reg [DW-1:0] res_a, res_b;
    always @(posedge clk) begin
        res_a <= {ov[4] | o[0] | o[1], u_im, u_re};
        res_b <= {ov[4] | o[2] | o[3], l_im, l_re};
    end

    // ------------------------------------------------- write back, or load
    wire [DW-1:0] load_d = cur_inv ? {1'b0, s_re, s_im} : {1'b0, s_im, s_re};
    wire          wpar   = ^pa[5];
    wire [LOGN-2:0] row_a = pa[5][LOGN-1:1], row_b = pb[5][LOGN-1:1];
    always @(*) begin
        if (state == LOAD) begin
            we0 = take && !(^cnt);
            we1 = take &&  (^cnt);
            wa0 = cnt[LOGN-1:1];
            wa1 = cnt[LOGN-1:1];
            wd0 = load_d;
            wd1 = load_d;
        end else begin
            we0 = vp[4];
            we1 = vp[4];
            wa0 = wpar ? row_b : row_a;
            wa1 = wpar ? row_a : row_b;
            wd0 = wpar ? res_b : res_a;
            wd1 = wpar ? res_a : res_b;
        end
    end
endmodule
