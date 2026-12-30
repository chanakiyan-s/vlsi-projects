`timescale 1ns/1ps
`include "prop.vh"
// =============================================================================
// The specification of the round-robin arbiter, as assertions on its pins only.
// "watch" selects one requester. In a proof it is a free constant, so a proof
// about the watched requester is a proof about all of them.
// =============================================================================
module arb_checker #(
    parameter N     = 4,
    parameter SW    = (N > 1) ? $clog2(N) : 1,
    parameter BOUND = N - 1                   // allowed transfers of others while waiting
)(
    input  wire          clk, rst_n,
    input  wire [N-1:0]  req, gnt,
    input  wire          accept,
    input  wire [SW-1:0] watch,
    output reg  [N-1:0]  last,                // last winner, one-hot
    output reg  [N-1:0]  p_gnt,               // stalled grant of the previous clock
    output reg  [SW:0]   waited               // transfers of others while watch waits
);
    wire xfer = (gnt != 0) && accept;

    always @(posedge clk)
        if (!rst_n) begin
            last   <= {1'b1, {(N-1){1'b0}}};  // so that requester 0 is first
            p_gnt  <= 0;
            waited <= 0;
        end else begin
            p_gnt <= accept ? {N{1'b0}} : gnt;
            if (xfer) last <= gnt;
            if (!req[watch] || (gnt[watch] && accept)) waited <= 0;
            else if (xfer)                             waited <= waited + 1'b1;
        end

    // Specification of the order: start behind the last winner and take the first
    // requester. This is slow and simple on purpose, unlike the design.
    reg [N-1:0] expect_gnt, pos;
    reg         found;
    integer k;
    always @(*) begin
        pos = last; expect_gnt = 0; found = 0;
        for (k = 0; k < N; k = k + 1) begin
            pos = (pos << 1) | (pos >> (N - 1));             // next one, in a circle
            if (!found && (pos & req) != 0) begin expect_gnt = pos; found = 1; end
        end
        if ((p_gnt & req) != 0) expect_gnt = p_gnt;          // a stalled grant stays
    end

    always @(posedge clk) if (rst_n) begin
        `PROP(A1_onehot, (gnt & (gnt - 1'b1)) == 0)       // at most one grant
        `PROP(A2_legal, (gnt & ~req) == 0)               // only to a requester
        `PROP(A3_busy, req == 0 || gnt != 0)            // never idle with work waiting
        `PROP(A4_stable, (p_gnt & req) == 0 || gnt == p_gnt)
        `PROP(A5_wait, !(req[watch] && !gnt[watch]) || waited < BOUND)
        `PROP(A6_order, gnt == expect_gnt)
    end
endmodule
