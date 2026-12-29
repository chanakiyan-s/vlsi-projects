`timescale 1ns/1ps
// =============================================================================
// Every gate that a clock passes through lives in this file.
// -----------------------------------------------------------------------------
// In a chip these become hand-picked library cells (clock AND, clock OR, ICG).
// keep_hierarchy stops the synthesis tool from merging them with other logic,
// because a rearranged clock gate can glitch even when its truth table is right.
// =============================================================================
(* keep_hierarchy *)
module clk_and2 (input wire a, input wire b, output wire y);
    assign y = a & b;
endmodule

(* keep_hierarchy *)
module clk_or #(parameter N = 2) (input wire [N-1:0] a, output wire y);
    assign y = |a;
endmodule

// Integrated clock gate: the enable may change only while clk is low.
(* keep_hierarchy *)
module icg (input wire clk, input wire en, output wire gclk);
    reg en_l;
    /* verilator lint_off LATCH */
    always @(*) if (!clk) en_l = en;
    /* verilator lint_on LATCH */
    assign gclk = clk & en_l;
endmodule
