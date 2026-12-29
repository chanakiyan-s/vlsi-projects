`timescale 1ns/1ps
// =============================================================================
// Numerically controlled oscillator: a phase accumulator feeding the CORDIC
// -----------------------------------------------------------------------------
//  output frequency = step * (sample rate) / 2^AW
// The accumulator overflows once per output period. That overflow is the wrap
// from 360 back to 0 degrees, so it needs no special handling. A new step takes
// effect at the next sample and the phase stays continuous.
// =============================================================================
module cordic_nco #(
    parameter PIPELINED = 1,
    parameter AW = 32,              // accumulator width, at least PW
    parameter W  = 16,
    parameter PW = 16,
    parameter N  = 16,
    parameter G  = 6
)(
    input  wire                clk,
    input  wire                rst_n,
    input  wire                enable,      // 0: start no new samples
    input  wire                clear,       // restart the phase at 0
    input  wire [AW-1:0]       step,        // frequency
    input  wire [AW-1:0]       offset,      // phase shift
    output wire                out_valid,
    input  wire                out_ready,
    output wire signed [W-1:0] sin,
    output wire signed [W-1:0] cos
);
    reg  [AW-1:0] acc;
    wire          core_ready;
    /* verilator lint_off UNUSEDSIGNAL */   // low bits set the frequency only
    wire [AW-1:0] now = acc + offset;
    /* verilator lint_on UNUSEDSIGNAL */

    always @(posedge clk or negedge rst_n)
        if (!rst_n)                              acc <= {AW{1'b0}};
        else if (clear)                          acc <= {AW{1'b0}};
        else if (enable && core_ready)           acc <= acc + step;

    cordic_sincos #(.PIPELINED(PIPELINED), .W(W), .PW(PW), .N(N), .G(G)) u_cordic (
        .clk(clk), .rst_n(rst_n), .in_valid(enable && !clear), .in_ready(core_ready),
        .phase(now[AW-1 -: PW]), .out_valid(out_valid), .out_ready(out_ready), .sin(sin), .cos(cos));
endmodule
