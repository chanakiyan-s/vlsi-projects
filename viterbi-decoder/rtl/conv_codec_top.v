// Transmit side: encoder + puncturer. Receive side: depuncturer + decoder.
// The two sides are independent, as in a modem.
module conv_codec_top #(
    parameter         K     = 7,
    parameter [K-1:0] GA    = 7'o133,
    parameter [K-1:0] GB    = 7'o171,
    parameter         SW    = 3,
    parameter         D     = 64,
    parameter         TRACE = 1,
    parameter         BEST  = 1
) (
    input  wire          clk,
    input  wire          rst_n,
    // transmit: data bits in, coded bits out
    input  wire [1:0]    tx_rate,
    input  wire          tx_valid,
    output wire          tx_ready,
    input  wire          tx_bit,
    input  wire          tx_last,
    output wire          code_valid,
    input  wire          code_ready,
    output wire          code_bit,
    output wire          code_last,
    // receive: soft values in, data bits out
    input  wire [1:0]    rx_rate,
    input  wire          soft_valid,
    output wire          soft_ready,
    input  wire [SW-1:0] soft_data,
    input  wire          soft_last,
    output wire          rx_valid,
    input  wire          rx_ready,
    output wire          rx_bit,
    output wire          rx_last
);
    wire ev, er, ea, eb, el;
    conv_encoder #(.K(K), .GA(GA), .GB(GB)) u_enc (
        .clk(clk), .rst_n(rst_n),
        .s_valid(tx_valid), .s_ready(tx_ready), .s_bit(tx_bit), .s_last(tx_last),
        .m_valid(ev), .m_ready(er), .m_a(ea), .m_b(eb), .m_last(el));
    puncturer u_punct (
        .clk(clk), .rst_n(rst_n), .rate(tx_rate),
        .s_valid(ev), .s_ready(er), .s_a(ea), .s_b(eb), .s_last(el),
        .m_valid(code_valid), .m_ready(code_ready), .m_bit(code_bit), .m_last(code_last));

    wire          dv, dr, dl;
    wire [SW-1:0] da, db;
    wire [1:0]    de;
    depuncturer #(.SW(SW)) u_depunct (
        .clk(clk), .rst_n(rst_n), .rate(rx_rate),
        .s_valid(soft_valid), .s_ready(soft_ready), .s_soft(soft_data), .s_last(soft_last),
        .m_valid(dv), .m_ready(dr), .m_a(da), .m_b(db), .m_erase(de), .m_last(dl));
    viterbi_decoder #(.K(K), .GA(GA), .GB(GB), .SW(SW), .D(D), .TRACE(TRACE), .BEST(BEST)) u_dec (
        .clk(clk), .rst_n(rst_n),
        .s_valid(dv), .s_ready(dr), .s_a(da), .s_b(db), .s_erase(de), .s_last(dl),
        .m_valid(rx_valid), .m_ready(rx_ready), .m_bit(rx_bit), .m_last(rx_last));
endmodule
