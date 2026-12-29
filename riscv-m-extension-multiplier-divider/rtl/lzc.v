`timescale 1ns/1ps
// Leading-zero counter by binary search: is the top half empty? Then add half the
// width to the count and look at the lower half. Depth grows with log2(W).
// d = 0 gives W.
module lzc #(parameter W = 32, parameter CW = $clog2(W + 1)) (
    input  wire [W-1:0]  d,
    output wire [CW-1:0] n
);
    localparam L = $clog2(W);
    localparam P = 1 << L;                       // next power of two
    reg [P-1:0] v;
    reg [L:0]   c;
    integer i;
    always @(*) begin
        v = {P{1'b0}};
        v[P-1 -: W] = d;                         // the padding sits below d
        c = {L+1{1'b0}};
        for (i = L - 1; i >= 0; i = i - 1)
            if ((v >> (P - (1 << i))) == {P{1'b0}}) begin
                c = c | ({{L{1'b0}}, 1'b1} << i);
                v = v << (1 << i);
            end
        if (d == {W{1'b0}}) c = W[L:0];
    end
    assign n = c[CW-1:0];
endmodule
