// Soft-decision Viterbi decoder for zero-terminated frames.
// One trellis step (one soft pair) per clock, frames of any length with no gap
// between them. Tail bits are removed. Frames shorter than K steps carry no
// data and give no output.
module viterbi_decoder #(
    parameter         K     = 7,
    parameter [K-1:0] GA    = 7'o133,
    parameter [K-1:0] GB    = 7'o171,
    parameter         SW    = 3,     // soft bits (1 = hard decision)
    parameter         D     = 64,    // survivor depth, at least K + 1
    parameter         TRACE = 1,     // 1: traceback RAM, 0: register exchange
    parameter         BEST  = 1      // 1: start from the best state, 0: state 0
) (
    input  wire          clk,
    input  wire          rst_n,
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [SW-1:0] s_a,
    input  wire [SW-1:0] s_b,
    input  wire [1:0]    s_erase,    // {B, A}
    input  wire          s_last,
    output wire          m_valid,
    input  wire          m_ready,
    output wire          m_bit,
    output wire          m_last
);
    localparam NS    = 2**(K-1);
    localparam BMAX  = 2 * (2**SW - 1);          // largest branch metric
    localparam START = K * BMAX;                 // handicap of states other than 0
    // Two compared metrics differ by at most START + (K-1)*BMAX
    localparam MW    = $clog2(START + (K-1)*BMAX + 1) + 1;
    localparam LAT   = (TRACE != 0) ? 4*D + 1 : D;
    localparam TAGN  = LAT - (K-1);
    localparam PW    = $clog2(TAGN + 1);

    // Everything stops together when the output is not taken
    wire ce = !m_valid || m_ready;
    assign s_ready = ce;

    // ---- Step control -------------------------------------------------------
    // After a frame the decoder adds padding steps until the last bit is out.
    // A new frame may start at any time and replaces the padding.
    reg           in_frame;
    reg  [PW-1:0] pad_left;
    wire          do_real = ce && s_valid;
    wire          do_pad  = ce && !s_valid && !in_frame && (pad_left != 0);

    always @(posedge clk)
        if (!rst_n) begin
            in_frame <= 1'b0;
            pad_left <= {PW{1'b0}};
        end else if (do_real) begin
            in_frame <= !s_last;
            if (s_last) pad_left <= PW'(TAGN);
        end else if (do_pad)
            pad_left <= pad_left - 1'b1;

    // ---- Stage 1: branch metrics --------------------------------------------
    wire [4*(SW+1)-1:0] bm;
    reg  [4*(SW+1)-1:0] bm1;
    reg                 v1, real1, last1;
    branch_metric #(.SW(SW)) u_bm (.a(s_a), .b(s_b), .erase(s_erase), .bm(bm));

    always @(posedge clk)
        if (!rst_n) begin
            v1    <= 1'b0;
            real1 <= 1'b0;
            last1 <= 1'b0;
            bm1   <= {4*(SW+1){1'b0}};
        end else if (ce) begin
            v1    <= do_real || do_pad;
            real1 <= do_real;
            last1 <= do_real && s_last;
            bm1   <= bm;
        end

    // ---- Stage 2: add-compare-select ----------------------------------------
    // After the last step of a frame, and during padding, the metrics go back
    // to "state 0 is certain". That ends one frame in state 0 and starts the
    // next one there.
    localparam [NS*MW-1:0] PM_INIT = {{(NS-1){MW'(START)}}, {MW{1'b0}}};
    reg  [NS*MW-1:0] pm;
    wire [NS*MW-1:0] pm_next;
    wire [NS-1:0]    dec;
    reg  [NS-1:0]    dec2;
    reg              v2, real2, last2;
    acs_array #(.K(K), .GA(GA), .GB(GB), .SW(SW), .MW(MW)) u_acs (
        .bm(bm1), .pm(pm), .pm_next(pm_next), .dec(dec));

    always @(posedge clk)
        if (!rst_n) begin
            pm    <= PM_INIT;
            dec2  <= {NS{1'b0}};
            v2    <= 1'b0;
            real2 <= 1'b0;
            last2 <= 1'b0;
        end else if (ce) begin
            v2 <= v1;
            if (v1) begin
                pm    <= (last1 || !real1) ? PM_INIT : pm_next;
                dec2  <= dec;
                real2 <= real1;
                last2 <= last1;
            end
        end

    // ---- Stage 3: survivor memory -------------------------------------------
    wire         en = ce && v2;
    wire [K-2:0] best;
    generate
        if (BEST != 0) begin : g_best
            best_state #(.K(K), .MW(MW)) u_best (.pm(pm), .best(best));
        end else begin : g_zero
            assign best = {(K-1){1'b0}};
        end
        if (TRACE != 0) begin : g_tb
            smu_traceback #(.K(K), .D(D)) u_smu (
                .clk(clk), .rst_n(rst_n), .en(en), .dec(dec2), .best(best), .out_bit(m_bit));
        end else begin : g_re
            smu_register_exchange #(.K(K), .D(D)) u_smu (
                .clk(clk), .en(en), .dec(dec2), .best(best), .out_bit(m_bit));
        end
    endgenerate

    // ---- Tags: which decoded bits are data, and which one is the last -------
    // A step leaves this window K-1 steps later. If the frame ends while steps
    // are still inside, they were tail bits, and the one leaving is the last.
    reg  [K-2:0] win;
    wire [1:0]   tag;
    always @(posedge clk)
        if (!rst_n)  win <= {(K-1){1'b0}};
        else if (en) win <= last2 ? {(K-1){1'b0}} : {win[K-3:0], real2};

    tag_delay #(.N(TAGN)) u_tag (
        .clk(clk), .rst_n(rst_n), .en(en),
        .d({win[K-2], win[K-2] && last2}), .q(tag));

    reg v3;
    always @(posedge clk)
        if (!rst_n)  v3 <= 1'b0;
        else if (ce) v3 <= v2;

    assign m_valid = v3 && tag[1];
    assign m_last  = tag[0];
endmodule
