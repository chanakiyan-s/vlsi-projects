// Takes soft values one per clock and rebuilds the (A,B) pairs. A bit that was
// never sent is marked "erased", so the decoder gives it no weight.
module depuncturer #(
    parameter SW = 3
) (
    input  wire          clk,
    input  wire          rst_n,
    input  wire [1:0]    rate,           // sampled at the first value of a frame
    input  wire          s_valid,
    output wire          s_ready,
    input  wire [SW-1:0] s_soft,
    input  wire          s_last,
    output reg           m_valid,
    input  wire          m_ready,
    output reg  [SW-1:0] m_a,
    output reg  [SW-1:0] m_b,
    output reg  [1:0]    m_erase,        // {B erased, A erased}
    output reg           m_last
);
    reg          first, have_a;
    reg  [1:0]   rate_q;
    reg  [2:0]   phase;
    reg  [SW-1:0] a_q;
    wire [1:0]   rate_c = first ? rate : rate_q;
    wire         keep_a, keep_b;
    wire [2:0]   next_phase;

    punct_pattern u_pat (.rate(rate_c), .phase(phase), .keep_a(keep_a),
                         .keep_b(keep_b), .next_phase(next_phase));

    wire take = s_valid && s_ready;
    wire is_a = keep_a && !have_a;
    wire emit = !is_a || !keep_b || s_last;
    assign s_ready = !m_valid || m_ready;

    always @(posedge clk) begin
        if (!rst_n) begin
            first   <= 1'b1;
            have_a  <= 1'b0;
            rate_q  <= 2'd0;
            phase   <= 3'd0;
            a_q     <= {SW{1'b0}};
            m_valid <= 1'b0;
            m_a     <= {SW{1'b0}};
            m_b     <= {SW{1'b0}};
            m_erase <= 2'b00;
            m_last  <= 1'b0;
        end else if (s_ready) begin
            m_valid <= take && emit;
            if (take) begin
                first  <= s_last;
                rate_q <= rate_c;
                have_a <= !emit;
                a_q    <= s_soft;
                if (emit) begin
                    phase   <= s_last ? 3'd0 : next_phase;
                    m_a     <= is_a ? s_soft : a_q;
                    m_b     <= s_soft;
                    m_erase <= {is_a, !keep_a};
                    m_last  <= s_last;
                end
            end
        end
    end
endmodule
