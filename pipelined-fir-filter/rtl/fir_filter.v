`timescale 1ns/1ps
// =============================================================================
// FIR filter: out[n] = h[0]*in[n] + h[1]*in[n-1] + ... + h[N-1]*in[n-N+1]
// -----------------------------------------------------------------------------
// Four architectures with the same ports and bit-identical results:
//   ARCH 0  direct      N multipliers,   1 sample/clock, everything in one clock
//   ARCH 1  transposed  N multipliers,   1 sample/clock, 1 adder per stage
//   ARCH 2  symmetric   N/2 multipliers, 1 sample/clock, 1 adder per stage
//   ARCH 3  serial      1 multiplier,    1 sample every N clocks
// Data: signed, DW bits. Coefficients: signed, CW bits, value = integer / 2^(CW-1).
// COEFS holds h[0] in its lowest CW bits. The sum is kept in full precision, and
// rounded and clamped once, at the end. After reset all older samples count as 0.
// Default: 32-tap low-pass, passband 0.10 fs, stopband 0.20 fs (tools/gen_coefs.py)
// =============================================================================
module fir_filter #(
    parameter ARCH = 2,
    parameter N    = 32,                    // taps, at least 2
    parameter DW   = 16,
    parameter CW   = 16,                    // at least 3
    parameter [N*CW-1:0] COEFS = {
        16'h002A, 16'h002F, 16'hFFEB, 16'hFF60, 16'hFF0B, 16'hFF99, 16'h011F, 16'h0285,
        16'h0209, 16'hFEDC, 16'hFAAF, 16'hF976, 16'hFEF0, 16'h0B63, 16'h1A49, 16'h246E,
        16'h246E, 16'h1A49, 16'h0B63, 16'hFEF0, 16'hF976, 16'hFAAF, 16'hFEDC, 16'h0209,
        16'h0285, 16'h011F, 16'hFF99, 16'hFF0B, 16'hFF60, 16'hFFEB, 16'h002F, 16'h002A}
)(
    input  wire                 clk,
    input  wire                 rst_n,      // asynchronous, active low
    input  wire                 in_valid,
    output wire                 in_ready,
    input  wire signed [DW-1:0] in_data,
    output wire                 out_valid,
    input  wire                 out_ready,
    output wire signed [DW-1:0] out_data,
    output wire                 out_sat     // this sample was clamped
);
    generate
        if (ARCH == 0) begin : g_direct
            fir_direct #(.N(N), .DW(DW), .CW(CW), .COEFS(COEFS)) u_core (
                .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
                .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .out_sat(out_sat));
        end else if (ARCH == 1) begin : g_transposed
            fir_transposed #(.N(N), .DW(DW), .CW(CW), .COEFS(COEFS)) u_core (
                .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
                .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .out_sat(out_sat));
        end else if (ARCH == 2) begin : g_symmetric
            fir_symmetric #(.N(N), .DW(DW), .CW(CW), .COEFS(COEFS)) u_core (
                .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
                .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .out_sat(out_sat));
        end else begin : g_serial
            fir_serial #(.N(N), .DW(DW), .CW(CW), .COEFS(COEFS)) u_core (
                .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
                .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .out_sat(out_sat));
        end
    endgenerate
endmodule
