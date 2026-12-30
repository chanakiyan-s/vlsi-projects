// =============================================================================
// Proof harness. The solver chooses, in every step of time:
//  * the level of both clocks, so every frequency, ratio, phase and even a stopped
//    clock is included,
//  * a reset request on either side, at any moment, any number of times,
//  * when the source sends and when the destination accepts.
// KIND 0 cdc_hs4, 1 cdc_hs2, 2 cdc_fifo2 : the source sends 0 1 2 3 0 1 ... and the
//   sink must see exactly this sequence.
// KIND 3 cdc_pulse_fb, 4 cdc_event : pulses accepted minus pulses delivered.
// PAIR 0 replaces cdc_reset_pair by one separate reset synchroniser per side.
// TIGHT 1 makes the limits of bad_early and bad_late stricter by one edge, which must
//   fail. It shows that the documented limits are exact.
// =============================================================================
module formal_cdc #(parameter KIND = 0, parameter STAGES = 2, parameter PAIR = 1, parameter WHAT = 0, parameter TIGHT = 0) (
    input wire s_clk, d_clk, s_ok, d_ok, s_go, d_go,
    output wire bad             // one of those below, chosen by WHAT
);
    wire bad_seq;               // wrong, lost, repeated or invented word or pulse
    wire bad_hold;              // output moved while it waited for d_ready
    wire bad_early;             // data captured before it had STAGES full periods to settle
    wire bad_late;              // a word or pulse not visible after STAGES+2 destination edges
    wire bad_stuck;             // an empty crossing did not become ready again
    wire reach;                 // not an error: proves that five deliveries can happen
    wire [5:0] all = {reach, bad_stuck, bad_late, bad_early, bad_hold, bad_seq};
    assign bad = all[WHAT];
    (* gclk *) wire gclk;
    reg started = 1'b0; always @(posedge gclk) started <= 1'b1;
    wire sa = s_ok & started, da = d_ok & started;      // reset active in the first step
    wire s_rst_n, d_rst_n;
    generate if (PAIR) begin : g_pair
        cdc_reset_pair u (.s_clk(s_clk), .s_arst_n(sa), .s_rst_n(s_rst_n), .d_clk(d_clk), .d_arst_n(da), .d_rst_n(d_rst_n));
    end else begin : g_sep
        cdc_reset_sync us (.clk(s_clk), .arst_n(sa), .rst_n(s_rst_n));
        cdc_reset_sync ud (.clk(d_clk), .arst_n(da), .rst_n(d_rst_n));
    end endgenerate

    // ---------------------------------------------------- environment and design
    reg s_valid = 0, d_ready = 0; reg [1:0] s_num = 0, d_num = 0;
    wire s_ready, d_valid; wire [1:0] d_data;
    localparam WORD = (KIND < 3);
    generate
        if (KIND == 0) begin : g0
            cdc_hs4 #(.DW(2), .STAGES(STAGES)) u (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_valid(s_valid), .s_ready(s_ready), .s_data(s_num),
                .d_clk(d_clk), .d_rst_n(d_rst_n), .d_valid(d_valid), .d_ready(d_ready), .d_data(d_data));
        end
        if (KIND == 1) begin : g1
            cdc_hs2 #(.DW(2), .STAGES(STAGES)) u (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_valid(s_valid), .s_ready(s_ready), .s_data(s_num),
                .d_clk(d_clk), .d_rst_n(d_rst_n), .d_valid(d_valid), .d_ready(d_ready), .d_data(d_data));
        end
        if (KIND == 2) begin : g2
            cdc_fifo2 #(.DW(2), .STAGES(STAGES)) u (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_valid(s_valid), .s_ready(s_ready), .s_data(s_num),
                .d_clk(d_clk), .d_rst_n(d_rst_n), .d_valid(d_valid), .d_ready(d_ready), .d_data(d_data));
        end
        if (KIND == 3) begin : g3
            wire busy; assign s_ready = !busy; assign d_data = 0;
            cdc_pulse_fb #(.STAGES(STAGES)) u (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_pulse(s_valid), .s_busy(busy),
                .d_clk(d_clk), .d_rst_n(d_rst_n), .d_pulse(d_valid));
        end
        if (KIND == 4) begin : g4
            assign d_data = 0;
            cdc_event #(.W(2), .STAGES(STAGES)) u (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_event(s_valid), .s_ready(s_ready),
                .d_clk(d_clk), .d_rst_n(d_rst_n), .d_event(d_valid));
        end
    endgenerate
    wire put = s_valid && s_ready;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) begin s_valid <= 0; s_num <= 0; end
        else begin
            if (!WORD || !s_valid || s_ready) s_valid <= s_go;
            if (put) s_num <= s_num + 1;
        end
    // words may wait for d_ready, pulses are taken at once
    wire rdy = WORD ? d_ready : 1'b1;
    reg  err_seq = 0, err_hold = 0, p_wait = 0; reg [1:0] p_data = 0;
    reg  [2:0] got = 0;             // three bits are enough, at most 4 are on the way
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) begin d_ready <= 0; d_num <= 0; p_wait <= 0; p_data <= 0; got <= 0; end
        else begin
            d_ready <= d_go;
            if (d_valid && rdy) begin d_num <= d_num + 1; got <= got + 1; end
            p_wait <= d_valid && !rdy; p_data <= d_data;
        end
    always @(posedge d_clk) if (d_rst_n) begin
        if (d_valid && d_data != d_num && WORD) err_seq <= 1;
        if (p_wait && (!d_valid || d_data != p_data)) err_hold <= 1;
        if (d_valid && put_n == got) err_seq <= 1;              // delivered more than accepted
    end
    reg [2:0] put_n = 0;
    always @(posedge s_clk or negedge s_rst_n) if (!s_rst_n) put_n <= 0; else if (put) put_n <= put_n + 1;
    assign reach = (got == 5);
    assign bad_seq = err_seq, bad_hold = err_hold;
    wire [2:0] inside = put_n - got;

    // --------------------------------------------- speed, counted in clock edges
    reg [3:0] wait_d = 0; reg s_seen = 0, d_seen = 0; reg [4:0] rounds = 0;
    reg s_q = 0, d_q = 0;
    always @(posedge gclk) begin s_q <= s_clk; d_q <= d_clk; end
    wire s_e = s_clk && !s_q, d_e = d_clk && !d_q;
    wire live = s_rst_n && d_rst_n;
    always @(posedge gclk) begin
        if (!live || inside == 0 || d_valid) wait_d <= 0;
        else if (d_e && !(&wait_d)) wait_d <= wait_d + 1;
        // a round is at least one edge of each clock
        if (!live || inside != 0 || s_ready) begin rounds <= 0; s_seen <= 0; d_seen <= 0; end
        else if ((s_seen | s_e) && (d_seen | d_e)) begin s_seen <= 0; d_seen <= 0; if (!(&rounds)) rounds <= rounds + 1; end
        else begin s_seen <= s_seen | s_e; d_seen <= d_seen | d_e; end
    end
    // d_pulse of cdc_pulse_fb has no output register, so it is one edge faster
    assign bad_late  = wait_d >= STAGES + 2 - (KIND == 3) - TIGHT;
    assign bad_stuck = rounds > 3 * STAGES + 6;

    // ------------------------------------- how long the captured data was still
    // The script connects these probes to wires inside the design.
    (* keep *) wire probe_take, probe_sel; (* keep *) wire [1:0] probe_c0, probe_c1;
    reg [1:0] c0_q = 0, c1_q = 0; reg [2:0] still0 = 0, still1 = 0; reg err_early = 0;
    always @(posedge gclk) begin
        c0_q <= probe_c0; c1_q <= probe_c1;
        if (probe_c0 != c0_q) still0 <= d_e; else if (d_e && still0 < 7) still0 <= still0 + 1;
        if (probe_c1 != c1_q) still1 <= d_e; else if (d_e && still1 < 7) still1 <= still1 + 1;
    end
    // sampled by d_clk, so the edge that captures is not counted
    always @(posedge d_clk) if (d_rst_n && probe_take && (probe_sel ? still1 : still0) < STAGES + TIGHT) err_early <= 1;
    assign bad_early = err_early;
endmodule
