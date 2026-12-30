`timescale 1ns/1ps
`include "prop.vh"
// =============================================================================
// The specification of a FIFO, as assertions on its pins only.
// The same file is used by the formal proofs and by the simulation.
//
// The checker counts words itself (m_level) and follows ONE word through the
// FIFO. "track" is a free input. The solver may raise it at any push, so a proof
// about the followed word is a proof about every word.
// =============================================================================
module fifo_checker #(
    parameter DW    = 8,
    parameter DEPTH = 4,
    parameter LW    = $clog2(DEPTH + 1)
)(
    input  wire          clk, rst_n,
    input  wire          in_valid, in_ready,
    input  wire [DW-1:0] in_data,
    input  wire          out_valid, out_ready,
    input  wire [DW-1:0] out_data,
    input  wire [LW-1:0] level,
    input  wire          track,
    output reg  [LW-1:0] m_level,             // how many words are inside
    output reg           t_on,                // a word is being followed
    output reg  [LW-1:0] t_ahead,             // how many words are in front of it
    output reg  [DW-1:0] t_data               // its value
);
    wire push = in_valid  && in_ready;
    wire pop  = out_valid && out_ready;

    always @(posedge clk)
        if (!rst_n) begin
            m_level <= 0; t_on <= 0; t_ahead <= 0; t_data <= 0;
        end else begin
            m_level <= m_level + {{(LW-1){1'b0}}, push} - {{(LW-1){1'b0}}, pop};
            if (!t_on) begin
                if (push && track) begin
                    t_on    <= 1;
                    t_data  <= in_data;
                    t_ahead <= m_level - {{(LW-1){1'b0}}, pop};
                end
            end else if (pop) begin
                if (t_ahead == 0) t_on <= 0;
                else              t_ahead <= t_ahead - 1'b1;
            end
        end

    // values of the previous clock, for the stability rule
    reg          p_stall;
    reg [DW-1:0] p_data;
    always @(posedge clk) begin
        p_stall <= rst_n && out_valid && !out_ready;
        p_data  <= out_data;
    end
    initial p_stall = 0;

    always @(posedge clk) if (rst_n) begin
        `PROP(F1_ready, in_ready  == (m_level != DEPTH))
        `PROP(F2_valid, out_valid == (m_level != 0))
        `PROP(F3_level, level == m_level)
        `PROP(F4_stable, !p_stall || (out_valid && out_data == p_data))
        `PROP(F5_data, !(t_on && t_ahead == 0) || (out_valid && out_data == t_data))
    end
endmodule
