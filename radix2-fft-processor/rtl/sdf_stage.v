`timescale 1ns/1ps
// =============================================================================
// One radix-2 decimation-in-frequency stage, single-path delay feedback (SDF)
// -----------------------------------------------------------------------------
//  Works on blocks of 2L samples, L = 2^LG, with one memory of L words:
//    first half   store x[n]
//    second half  a = stored x[n], b = x[n+L]
//                 send a + b now, store a - b in the place of a
//    drain        send (a - b) * W^n from the memory. This needs no new input,
//                 and it overlaps with the first half of the next block.
//
//  tag travels with every sample. tag[SB] = 1 halves this stage's results.
//  ovf travels too: it marks every value that depends on a clamped one.
//  Latency from the first b to the first output: 5 clocks, or 3 when L <= 2
//  (then W is only 1 or -j, and no multiplier is built).
// =============================================================================
module sdf_stage #(
    parameter LG   = 3,
    parameter W    = 16,
    parameter TW   = 16,
    parameter RND  = 2,
    parameter MUL3 = 0,
    parameter TAGW = 5,
    parameter SB   = 0
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire                ce,           // 0 freezes the whole stage
    input  wire                in_valid,
    input  wire signed [W-1:0] in_re, in_im,
    input  wire                in_ovf,
    input  wire [TAGW-1:0]     in_tag,
    output reg                 out_valid,
    output reg  signed [W-1:0] out_re, out_im,
    output reg                 out_ovf,
    output reg  [TAGW-1:0]     out_tag
);
    localparam L  = 1 << LG;
    localparam AW = (LG == 0) ? 1 : LG;

    // ------------------------------------------------- S0: counters, addresses
    reg  [LG:0]     cnt;                     // position in the block
    reg             drn;                     // draining
    reg  [AW-1:0]   dcnt;
    reg  [TAGW-1:0] dtag;                    // tag of the block being drained
    wire            upper = cnt[LG];
    wire [AW-1:0]   addr;
    wire            dlast;
    generate
        if (LG == 0) begin : g_a0
            assign addr  = 1'b0;
            assign dlast = 1'b1;
        end else begin : g_a
            assign addr  = cnt[LG-1:0];
            assign dlast = &dcnt;
        end
    endgenerate
    wire [AW-1:0] raddr = drn ? dcnt : addr;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            cnt  <= 0;
            drn  <= 1'b0;
            dcnt <= 0;
            dtag <= 0;
        end else if (ce) begin
            if (in_valid) cnt <= cnt + 1'b1;
            if (in_valid && (&cnt)) begin
                drn  <= 1'b1;
                dcnt <= 0;
                dtag <= in_tag;
            end else if (drn) begin
                drn  <= !dlast;
                dcnt <= dcnt + 1'b1;
            end
        end

    // ------------------------------------------------- S1: memory output, butterfly
    reg                 v1, up1, drn1;
    reg  [AW-1:0]       wa1;
    reg  signed [W-1:0] x1_re, x1_im;
    reg                 x1_ovf;
    reg  [TAGW-1:0]     tag1;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            v1   <= 1'b0;
            drn1 <= 1'b0;
        end else if (ce) begin
            v1   <= in_valid;
            drn1 <= drn;
        end
    always @(posedge clk) if (ce) begin
        up1    <= upper;
        wa1    <= addr;
        x1_re  <= in_re;
        x1_im  <= in_im;
        x1_ovf <= in_ovf;
        tag1   <= drn ? dtag : in_tag;
    end

    reg  [2*W+2:0]    mem [0:L-1];           // {ovf, im, re}, one guard bit each
    reg  [2*W+2:0]    rd;
    wire signed [W:0] rd_re  = rd[W:0];
    wire signed [W:0] rd_im  = rd[2*W+1:W+1];
    wire              rd_ovf = rd[2*W+2];

    wire signed [W:0] b_re = {x1_re[W-1], x1_re};
    wire signed [W:0] b_im = {x1_im[W-1], x1_im};
    // A stored input has a redundant sign bit, so these cannot overflow
    wire signed [W:0] sum_re = rd_re + b_re, sum_im = rd_im + b_im;
    wire signed [W:0] dif_re = rd_re - b_re, dif_im = rd_im - b_im;
    wire              bf_ovf = rd_ovf | x1_ovf;

    wire [2*W+2:0] wd = up1 ? {bf_ovf, dif_im, dif_re} : {x1_ovf, b_im, b_re};
    always @(posedge clk) if (ce) begin
        if (v1) mem[wa1] <= wd;
        // With L = 1 the word is needed in the clock that writes it
        rd <= (LG == 0 && v1) ? wd : mem[raddr];
    end

    // ------------------------------------------------- S2: operand register
    wire              s1_out = drn1 | (v1 & up1);
    reg               v2;
    reg  signed [W:0] op_re, op_im;
    reg               ovf2;
    reg  [TAGW-1:0]   tag2;
    always @(posedge clk or negedge rst_n)
        if (!rst_n)  v2 <= 1'b0;
        else if (ce) v2 <= s1_out;

    generate
    if (LG >= 2) begin : g_mult
        localparam signed [TW-1:0] ONE = {2'b01, {(TW-2){1'b0}}};
        wire signed [TW-1:0] rom_re, rom_im;
        reg  signed [TW-1:0] tw_re, tw_im;
        twiddle_rom #(.LD(LG), .TW(TW)) u_rom (
            .clk(clk), .ce(ce), .addr(dcnt), .re(rom_re), .im(rom_im));

        always @(posedge clk) if (ce) begin
            op_re <= drn1 ? rd_re : sum_re;
            op_im <= drn1 ? rd_im : sum_im;
            ovf2  <= drn1 ? rd_ovf : bf_ovf;
            tag2  <= tag1;
            tw_re <= drn1 ? rom_re : ONE;    // the sum goes through times 1.0
            tw_im <= drn1 ? rom_im : {TW{1'b0}};
        end

        // --------------------------------------------- S3, S4: complex multiply
        wire signed [W+1+TW:0] p_re, p_im;
        cmul #(.AW(W+1), .BW(TW), .MUL3(MUL3)) u_mul (
            .clk(clk), .ce(ce), .a(op_re), .b(op_im), .c(tw_re), .d(tw_im),
            .re(p_re), .im(p_im));
        reg            v3, v4, ovf3, ovf4;
        reg [TAGW-1:0] tag3, tag4;
        always @(posedge clk or negedge rst_n)
            if (!rst_n)  {v4, v3} <= 2'b00;
            else if (ce) {v4, v3} <= {v3, v2};
        always @(posedge clk) if (ce) begin
            {ovf4, ovf3} <= {ovf3, ovf2};
            {tag4, tag3} <= {tag3, tag2};
        end

        // --------------------------------------------- S5: round and clamp
        wire signed [W-1:0] q_re, q_im;
        wire                o_re, o_im;
        round_sat #(.IW(W+TW+2), .F(TW-2), .OW(W), .RND(RND)) u_rr (
            .x(p_re), .scale(tag4[SB]), .y(q_re), .ovf(o_re));
        round_sat #(.IW(W+TW+2), .F(TW-2), .OW(W), .RND(RND)) u_ri (
            .x(p_im), .scale(tag4[SB]), .y(q_im), .ovf(o_im));
        always @(posedge clk or negedge rst_n)
            if (!rst_n)  out_valid <= 1'b0;
            else if (ce) out_valid <= v4;
        always @(posedge clk) if (ce) begin
            out_re  <= q_re;
            out_im  <= q_im;
            out_ovf <= ovf4 | o_re | o_im;
            out_tag <= tag4;
        end
    end else begin : g_triv
        // W is 1, or -j for the second drained word when L = 2:
        // (x + jy) * -j = y - jx
        reg  rot1, rot2;
        always @(posedge clk) if (ce) begin
            rot1  <= (LG == 1) && drn && dcnt[0];
            rot2  <= rot1;
            op_re <= drn1 ? rd_re : sum_re;
            op_im <= drn1 ? rd_im : sum_im;
            ovf2  <= drn1 ? rd_ovf : bf_ovf;
            tag2  <= tag1;
        end
        wire signed [W+1:0] e_re = {op_re[W], op_re}, e_im = {op_im[W], op_im};
        wire signed [W-1:0] q_re, q_im;
        wire                o_re, o_im;
        round_sat #(.IW(W+2), .F(0), .OW(W), .RND(RND)) u_rr (
            .x(rot2 ? e_im : e_re),  .scale(tag2[SB]), .y(q_re), .ovf(o_re));
        round_sat #(.IW(W+2), .F(0), .OW(W), .RND(RND)) u_ri (
            .x(rot2 ? -e_re : e_im), .scale(tag2[SB]), .y(q_im), .ovf(o_im));
        always @(posedge clk or negedge rst_n)
            if (!rst_n)  out_valid <= 1'b0;
            else if (ce) out_valid <= v2;
        always @(posedge clk) if (ce) begin
            out_re  <= q_re;
            out_im  <= q_im;
            out_ovf <= ovf2 | o_re | o_im;
            out_tag <= tag2;
        end
    end
    endgenerate

`ifdef FORMAL
    // The memory is shared by two blocks. These say that it is always safe.
    always @(*) if (rst_n) begin
        assert (!(drn && upper));                  // one user of the read port
        if (LG != 0 && drn) assert (addr <= dcnt); // a word is read before it is replaced
    end
`endif
endmodule
