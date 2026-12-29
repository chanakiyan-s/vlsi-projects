// Maximal-length linear feedback shift register, W = 2 to 32.
// It visits all 2^W - 1 non-zero states. The all-zero state never leaves
// itself, so a zero seed is replaced by 1.
//
//   GALOIS = 0 : Fibonacci form, one XOR chain computes the new bit
//   GALOIS = 1 : Galois form, one 2-input XOR per tap (faster)
module lfsr #(
    parameter W      = 16,
    parameter GALOIS = 0
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         load,
    input  wire [W-1:0] seed,
    input  wire         en,
    output reg  [W-1:0] q
);
    `include "poly.vh"
    localparam [31:0]  P32 = prim_poly(W);
    localparam [W-1:0] P   = P32[W-1:0];

    // The Fibonacci taps are the same polynomial read backwards.
    wire [W-1:0] tap;
    genvar i;
    generate for (i = 0; i < W; i = i + 1) begin : g_rev
        assign tap[i] = P[W-1-i];
    end endgenerate

    wire [W-1:0] nxt = (GALOIS != 0) ? ({q[W-2:0], 1'b0} ^ (P & {W{q[W-1]}}))
                                     : {q[W-2:0], ^(q & tap)};

    localparam [W-1:0] ONE = {{(W-1){1'b0}}, 1'b1};
    always @(posedge clk or negedge rst_n)
        if (!rst_n)    q <= ONE;
        else if (load) q <= (seed == {W{1'b0}}) ? ONE : seed;
        else if (en)   q <= nxt;
endmodule
