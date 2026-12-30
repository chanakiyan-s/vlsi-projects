// Helper invariants ("lemmas") for the k-induction proof of rr_arbiter.
// This file is included INSIDE the arbiter.
`include "prop.vh"
localparam SW = (N > 1) ? $clog2(N) : 1;
(* anyconst *) wire [SW-1:0] pick_w;
wire [SW-1:0] watch = (pick_w < N) ? pick_w : 0;
wire [N-1:0]  last, p_gnt;
wire [SW:0]   waited;
arb_checker #(.N(N)) chk (.*);

// dist = steps in the circle from the last winner to the watched requester
reg [SW:0] dist;
reg        beyond;           // the stalled grant is not on the way to "watch"
reg [N-1:0] p;
integer d;
always @(*) begin
    dist = N; p = last; beyond = (p_gnt != 0);
    for (d = 1; d < N; d = d + 1) begin
        p = (p << 1) | (p >> (N - 1));
        if (dist == N) begin
            if (p[watch]) dist = d;
            if ((p & p_gnt) != 0) beyond = 0;
        end
    end
end
always @(posedge clk) if (rst_n) begin
    `PROP(L1_last, last != 0 && (last & (last - 1'b1)) == 0)
    `PROP(L2_stall, (p_gnt & (p_gnt - 1'b1)) == 0)
    `PROP(L3_above, above == (N'(~(last | (last - 1'b1)))))   // 1100, never 1010
    `PROP(L4_held, held == p_gnt)
    `PROP(L5_dist, waited + dist <= N)          // each transfer of others brings the turn closer
    `PROP(L6_late, !beyond || waited == 0)      // a stalled grant out of order was there first
end
