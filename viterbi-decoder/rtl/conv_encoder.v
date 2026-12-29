// Convolutional encoder, rate 1/2, any constraint length K.
// One data bit in, one coded pair (A,B) out. After the bit marked s_last it
// adds K-1 zero "tail" bits, so every frame ends in state 0.
// Generators are written the usual way: MSB = current bit, LSB = oldest bit.
module conv_encoder #(
    parameter         K  = 7,
    parameter [K-1:0] GA = 7'o133,
    parameter [K-1:0] GB = 7'o171
) (
    input  wire clk,
    input  wire rst_n,
    input  wire s_valid,
    output wire s_ready,
    input  wire s_bit,
    input  wire s_last,
    output reg  m_valid,
    input  wire m_ready,
    output reg  m_a,
    output reg  m_b,
    output reg  m_last
);
    localparam CW = $clog2(K);
    reg  [K-2:0] hist;               // MSB = previous bit, LSB = oldest bit
    reg  [CW-1:0] tail;              // tail bits still to send
    wire         in_tail = (tail != 0);
    wire         free    = !m_valid || m_ready;
    wire         go      = free && (in_tail || s_valid);
    wire         b       = in_tail ? 1'b0 : s_bit;
    wire [K-1:0] win     = {b, hist};

    assign s_ready = free && !in_tail;

    always @(posedge clk) begin
        if (!rst_n) begin
            hist    <= 0;
            tail    <= 0;
            m_valid <= 1'b0;
            m_a     <= 1'b0;
            m_b     <= 1'b0;
            m_last  <= 1'b0;
        end else if (free) begin
            m_valid <= go;
            if (go) begin
                hist   <= win[K-1:1];
                m_a    <= ^(win & GA);
                m_b    <= ^(win & GB);
                m_last <= (tail == 1);
                if (in_tail)     tail <= tail - 1'b1;
                else if (s_last) tail <= CW'(K - 1);
            end
        end
    end
endmodule
