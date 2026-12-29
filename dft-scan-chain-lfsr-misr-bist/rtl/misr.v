// Multiple-input signature register, W = 2 to 32, N inputs with N <= W.
// A Galois LFSR with one data bit XORed into each of the first N stages.
// Mathematically it keeps the remainder of a polynomial division.
module misr #(
    parameter W = 16,
    parameter N = 4
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         clr,
    input  wire         en,
    input  wire [N-1:0] d,
    output reg  [W-1:0] sig
);
    `include "poly.vh"
    localparam [31:0]  P32 = prim_poly(W);
    localparam [W-1:0] P   = P32[W-1:0];

    reg [W-1:0] din;
    integer i;
    always @* begin
        din = {W{1'b0}};
        for (i = 0; i < N; i = i + 1) din[i] = d[i];
    end

    always @(posedge clk or negedge rst_n)
        if (!rst_n)   sig <= {W{1'b0}};
        else if (clr) sig <= {W{1'b0}};
        else if (en)  sig <= {sig[W-2:0], 1'b0} ^ (P & {W{sig[W-1]}}) ^ din;
endmodule
