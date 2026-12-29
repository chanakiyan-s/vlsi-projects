`timescale 1ns/1ps
// =============================================================================
// The classic two-input glitch-free clock mux
// -----------------------------------------------------------------------------
// Each side may switch on only after it has seen the other side switch off, and
// each enable changes only while its own clock is low.
//
// Rule for the user: after changing sel, hold it until the switch is complete.
// If sel turns back too early, both enables can be on together (see the README).
// Both clocks must be running. clkmux_safe has neither restriction.
// =============================================================================
module clkmux2 (
    input  wire clk0,
    input  wire clk1,
    input  wire rst_n,
    input  wire sel,
    output wire clk_o
);
    reg  en0, en1;
    wire s0, s1;
    sync_2ff u_s0 (.clk(clk0), .rst_n(rst_n), .d(!sel && !en1), .q(s0));
    sync_2ff u_s1 (.clk(clk1), .rst_n(rst_n), .d( sel && !en0), .q(s1));

    always @(negedge clk0 or negedge rst_n) if (!rst_n) en0 <= 1'b0; else en0 <= s0;
    always @(negedge clk1 or negedge rst_n) if (!rst_n) en1 <= 1'b0; else en1 <= s1;

    wire g0, g1;
    clk_and2        u_a0 (.a(clk0), .b(en0), .y(g0));
    clk_and2        u_a1 (.a(clk1), .b(en1), .y(g1));
    clk_or #(.N(2)) u_or (.a({g1, g0}), .y(clk_o));
endmodule
