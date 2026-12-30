`timescale 1ns/1ps
`include "prop.vh"
// =============================================================================
// The specification of stream_merge, as assertions on its pins only.
// It looks at one input, chosen by "watch", and follows one of its words.
// =============================================================================
module merge_checker #(
    parameter N     = 4,
    parameter DW    = 8,
    parameter DEPTH = 4,
    parameter SW    = (N > 1) ? $clog2(N) : 1,
    parameter LW    = $clog2(DEPTH + 1),
    parameter CW    = $clog2(N * DEPTH + 1) + 1,
    parameter TIGHT = 0                       // lower the latency bound by this much
)(
    input  wire            clk, rst_n,
    input  wire [N-1:0]    in_valid, in_ready,
    input  wire [N*DW-1:0] in_data,
    input  wire            out_valid, out_ready,
    input  wire [DW-1:0]   out_data,
    input  wire [SW-1:0]   out_src,
    input  wire [SW-1:0]   watch,
    input  wire            track,
    output reg  [LW-1:0]   m_level,           // words of the watched input inside
    output reg             t_on,
    output reg  [LW-1:0]   t_ahead,
    output reg  [DW-1:0]   t_data,
    output reg  [CW-1:0]   t_left             // output transfers still allowed
);
    wire          push  = in_valid[watch] && in_ready[watch];
    wire          xfer  = out_valid && out_ready;
    wire          pop   = xfer && out_src == watch;
    wire [LW-1:0] ahead = m_level - {{(LW-1){1'b0}}, pop};      // of a word that enters now

    always @(posedge clk)
        if (!rst_n) begin
            m_level <= 0; t_on <= 0; t_ahead <= 0; t_data <= 0; t_left <= 0;
        end else begin
            m_level <= m_level + {{(LW-1){1'b0}}, push} - {{(LW-1){1'b0}}, pop};
            if (!t_on) begin
                if (push && track) begin
                    t_on    <= 1;
                    t_data  <= in_data[watch*DW +: DW];
                    t_ahead <= ahead;
                    t_left  <= (ahead + 1) * N - TIGHT;
                end
            end else begin
                if (xfer) t_left <= t_left - 1'b1;
                if (pop) begin
                    if (t_ahead == 0) t_on <= 0;
                    else              t_ahead <= t_ahead - 1'b1;
                end
            end
        end

    reg          p_stall;
    reg [DW-1:0] p_data;
    reg [SW-1:0] p_src;
    always @(posedge clk) begin
        p_stall <= rst_n && out_valid && !out_ready;
        p_data  <= out_data;
        p_src   <= out_src;
    end
    initial p_stall = 0;

    always @(posedge clk) if (rst_n) begin
        `PROP(M1_ready, in_ready[watch] == (m_level != DEPTH))
        `PROP(M2_busy, m_level == 0 || out_valid)
        `PROP(M3_source, !(out_valid && out_src == watch) || m_level != 0)  // no invented word
        `PROP(M4_range, !out_valid || out_src < N)
        `PROP(M5_stable, !p_stall || (out_valid && out_data == p_data && out_src == p_src))
        `PROP(M6_data, !(t_on && t_ahead == 0 && out_valid && out_src == watch)
                           || out_data == t_data)
        `PROP(M7_wait, !t_on || t_left != 0)           // leaves within (ahead+1)*N transfers
    end
endmodule
