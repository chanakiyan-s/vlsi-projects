// Integrated clock-gating cell (ICG).
// The latch is open while clk is low, so the enable can only change the AND
// gate's input while the AND gate is already held at 0 by the clock. That is
// what makes gclk free of glitches and of shortened pulses.
// test_en keeps the clock running during scan shift.
// In a real flow this module is replaced by the library's ICG cell.
(* keep_hierarchy *)
module icg (
    input  wire clk,
    input  wire en,
    input  wire test_en,
    output wire gclk
);
    reg en_lat;
    /* verilator lint_off LATCH */
    always @(*) if (!clk) en_lat = en | test_en;
    /* verilator lint_on LATCH */
    assign gclk = clk & en_lat;
endmodule
