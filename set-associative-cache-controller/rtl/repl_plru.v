`timescale 1ns/1ps
// =============================================================================
// Tree pseudo-LRU replacement for one set (combinational, state kept outside)
// -----------------------------------------------------------------------------
// WAYS-1 bits form a binary tree. Node n has children 2n and 2n+1, the root is
// node 1, and the ways are the leaves WAYS .. 2*WAYS-1.
//  * Each bit points to the half that should be replaced next (0 = lower).
//  * Using a way makes every node on its path point to the other half.
//  * Victim: follow the bits from the root to a leaf.
// Cheap, but only approximate: it knows which half was used last, not the
// complete order.
// =============================================================================
module repl_plru #(
    parameter WAYS = 4,              // a power of two, 2 or more
    parameter SW   = 3               // state width, WAYS-1
)(
    input  wire [SW-1:0]   state,    // state[n-1] is node n
    input  wire [WAYS-1:0] used,     // one-hot
    output reg  [SW-1:0]   next,
    output reg  [WAYS-1:0] victim    // one-hot
);
    integer w, n;
    always @* begin
        next = state;
        for (w = 0; w < WAYS; w = w + 1) begin
            victim[w] = 1'b1;
            // climb from leaf w to the root; n[0] says which child we came from
            for (n = w + WAYS; n > 1; n = n / 2) begin
                if (used[w]) next[n/2-1] = ~n[0];
                if (state[n/2-1] != n[0]) victim[w] = 1'b0;
            end
        end
    end
endmodule
