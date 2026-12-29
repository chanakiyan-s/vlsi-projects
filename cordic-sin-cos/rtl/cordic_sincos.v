`timescale 1ns/1ps
// =============================================================================
// Sine and cosine of any angle, without a multiplier or a sine table
// -----------------------------------------------------------------------------
//  phase    : unsigned, 2^PW = one full turn, so it wraps by itself
//  sin, cos : signed, 2 integer bits and W-2 fraction bits (1.0 = 2^(W-2))
//  PIPELINED = 1 : a result every clock          (cordic_pipe)
//  PIPELINED = 0 : a result every N+1 clocks     (cordic_iter)
//  Both give exactly the same bits, N+2 clocks after the angle is accepted.
// Limits: PW >= 4, G >= 1, 3 <= N <= 32, max(W, PW) + G <= 47.
// =============================================================================
module cordic_sincos #(
    parameter PIPELINED = 1,
    parameter W  = 16,              // output width
    parameter PW = 16,              // angle width
    parameter N  = 16,              // rotations
    parameter G  = 6                // guard bits, extra precision inside
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire                in_valid,
    output wire                in_ready,
    input  wire [PW-1:0]       phase,
    output wire                out_valid,
    input  wire                out_ready,
    output wire signed [W-1:0] sin,
    output wire signed [W-1:0] cos
);
    generate
        if (PIPELINED != 0) begin : g_pipe
            cordic_pipe #(.W(W), .PW(PW), .N(N), .G(G)) u_core (.clk(clk), .rst_n(rst_n),
                .in_valid(in_valid), .in_ready(in_ready), .phase(phase),
                .out_valid(out_valid), .out_ready(out_ready), .sin(sin), .cos(cos));
        end else begin : g_iter
            cordic_iter #(.W(W), .PW(PW), .N(N), .G(G)) u_core (.clk(clk), .rst_n(rst_n),
                .in_valid(in_valid), .in_ready(in_ready), .phase(phase),
                .out_valid(out_valid), .out_ready(out_ready), .sin(sin), .cos(cos));
        end
    endgenerate
endmodule
