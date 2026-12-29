`timescale 1ns/1ps
// =============================================================================
// True LRU replacement for one set (combinational, the state is kept outside)
// -----------------------------------------------------------------------------
// One bit per pair of ways: bit(i,j), i < j, is 1 when way i was used more
// recently than way j. That needs WAYS*(WAYS-1)/2 bits.
//  * Using way w: w becomes newer than every other way.
//  * Victim: the way that is older than every other way.
// The all-zero reset state means "way 0 is the oldest, then way 1, ...".
// =============================================================================
module repl_lru #(
    parameter WAYS = 4,
    parameter SW   = 6               // state width, WAYS*(WAYS-1)/2
)(
    input  wire [SW-1:0]   state,
    input  wire [WAYS-1:0] used,     // one-hot: the way being used now
    output reg  [SW-1:0]   next,
    output reg  [WAYS-1:0] victim    // one-hot
);
    integer i, j, k;
    always @* begin
        next   = state;
        victim = {WAYS{1'b1}};
        k = 0;                       // k walks over the pairs (i,j)
        for (i = 0; i < WAYS; i = i + 1)
            for (j = i + 1; j < WAYS; j = j + 1) begin
                if (used[i]) next[k] = 1'b1;
                if (used[j]) next[k] = 1'b0;
                if (state[k]) victim[i] = 1'b0;   // i is newer than j
                else          victim[j] = 1'b0;   // j is newer than i
                k = k + 1;
            end
    end
endmodule
