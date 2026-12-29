// Drops the punctured bits and sends the rest one per clock, A before B.
// "rate" is sampled at the first pair of a frame.
module puncturer (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [1:0] rate,
    input  wire       s_valid,
    output wire       s_ready,
    input  wire       s_a,
    input  wire       s_b,
    input  wire       s_last,
    output wire       m_valid,
    input  wire       m_ready,
    output wire       m_bit,
    output wire       m_last
);
    reg        first, a_sent;
    reg  [1:0] rate_q;
    reg  [2:0] phase;
    wire [1:0] rate_c = first ? rate : rate_q;
    wire       keep_a, keep_b;
    wire [2:0] next_phase;

    punct_pattern u_pat (.rate(rate_c), .phase(phase), .keep_a(keep_a),
                         .keep_b(keep_b), .next_phase(next_phase));

    wire send_b = a_sent || !keep_a;
    wire final_ = send_b || !keep_b;     // last bit sent for this pair
    assign m_valid = s_valid;
    assign m_bit   = send_b ? s_b : s_a;
    assign m_last  = s_last && final_;
    assign s_ready = m_ready && final_;

    always @(posedge clk) begin
        if (!rst_n) begin
            first  <= 1'b1;
            a_sent <= 1'b0;
            rate_q <= 2'd0;
            phase  <= 3'd0;
        end else if (m_valid && m_ready) begin
            first  <= m_last;
            rate_q <= rate_c;
            a_sent <= !final_;
            if (final_) phase <= s_last ? 3'd0 : next_phase;
        end
    end
endmodule
