// Add-compare-select for all 2^(K-1) states, one trellis step per clock.
// State = last K-1 data bits, newest in bit 0. State s is entered from
// {x, s[K-2:1]}, where x is the bit that drops out. The decision is x.
// Metrics wrap around: the sign of (a - b) still tells which is smaller as
// long as they are less than half the number range apart.
module acs_array #(
    parameter         K  = 7,
    parameter [K-1:0] GA = 7'o133,
    parameter [K-1:0] GB = 7'o171,
    parameter         SW = 3,
    parameter         MW = 9
) (
    input  wire [4*(SW+1)-1:0]    bm,
    input  wire [MW*2**(K-1)-1:0] pm,
    output wire [MW*2**(K-1)-1:0] pm_next,
    output wire [2**(K-1)-1:0]    dec
);
    localparam NS = 2**(K-1);

    // Coded pair {B,A} on the branch into state s when bit x drops out
    function [1:0] pair(input [K-1:0] xs);
        integer i;
        begin
            pair = 2'b00;
            for (i = 0; i < K; i = i + 1) begin
                pair[0] = pair[0] ^ (xs[i] & GA[K-1-i]);
                pair[1] = pair[1] ^ (xs[i] & GB[K-1-i]);
            end
        end
    endfunction

    genvar s;
    generate
        for (s = 0; s < NS; s = s + 1) begin : g_acs
            localparam       P0 = s / 2;
            localparam       P1 = s / 2 + NS / 2;
            localparam [1:0] C0 = pair(K'(s));
            localparam [1:0] C1 = pair(K'(s + NS));
            wire [MW-1:0] c0 = pm[P0*MW +: MW] + MW'(bm[C0*(SW+1) +: SW+1]);
            wire [MW-1:0] c1 = pm[P1*MW +: MW] + MW'(bm[C1*(SW+1) +: SW+1]);
            wire [MW-1:0] diff = c1 - c0;
            assign dec[s]               = diff[MW-1];          // a tie picks x = 0
            assign pm_next[s*MW +: MW]  = dec[s] ? c1 : c0;
        end
    endgenerate
endmodule
