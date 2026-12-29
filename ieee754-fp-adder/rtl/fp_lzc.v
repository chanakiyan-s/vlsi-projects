`timescale 1ns/1ps
// =============================================================================
// Leading-zero counter for 2^L bits, built as a tree (combinational)
// -----------------------------------------------------------------------------
// Each half counts its own zeros. If the upper half is all zero, the answer is
// half the width + the count of the lower half. Depth grows with log2(width).
// =============================================================================
module fp_lzc #(
    parameter L = 5
)(
    input  wire [(1<<L)-1:0] in,
    output wire [L-1:0]      cnt,        // only valid when zero = 0
    output wire              zero
);
    generate if (L == 1) begin : g_leaf
        assign cnt  = !in[1];
        assign zero = !(|in);
    end else begin : g_node
        localparam H = 1 << (L-1);
        wire [L-2:0] ch, cl;
        wire         zh, zl;
        fp_lzc #(.L(L-1)) u_hi (.in(in[2*H-1:H]), .cnt(ch), .zero(zh));
        fp_lzc #(.L(L-1)) u_lo (.in(in[H-1:0]),   .cnt(cl), .zero(zl));
        assign cnt  = {zh, zh ? cl : ch};
        assign zero = zh && zl;
    end endgenerate
endmodule
