// Round-robin arbiter, two-picker "mask" architecture.
//
//  * gnt is combinational: a request can be granted in the clock it arrives.
//  * A transfer happens in a clock where gnt_valid && accept. Only then does
//    the priority move: the winner becomes the LAST choice for next time.
//  * LOCK = 1: a grant that was not accepted stays on the same requester, even
//    if one with better priority arrives. It is released if that requester
//    withdraws. LOCK = 0: the grant may change while the receiver stalls.
module rr_arbiter #(
    parameter N     = 4,
    parameter LOCK  = 1,
    parameter IDX_W = (N > 1) ? $clog2(N) : 1
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire [N-1:0]     req,
    input  wire             accept,
    output wire [N-1:0]     gnt,        // one-hot, or 0 when nobody asks
    output wire [IDX_W-1:0] gnt_idx,
    output wire             gnt_valid
);
    localparam [N-1:0] ONE = 1;

    // mask[i] = 1 for every requester ABOVE the last winner.
    reg  [N-1:0] mask;
    wire [N-1:0] req_hi = req & mask;
    wire [N-1:0] pick_hi, pick_any;

    // Look above the last winner first; if nobody is there, wrap around.
    prio_lsb #(.N(N)) u_hi  (.req(req_hi), .pick(pick_hi));
    prio_lsb #(.N(N)) u_any (.req(req),    .pick(pick_any));
    wire [N-1:0] arb = (|req_hi) ? pick_hi : pick_any;

    // held = the grant of the previous clock, if it was not accepted.
    reg  [N-1:0] held;
    wire         keep = (LOCK != 0) && (|(req & held));

    assign gnt       = keep ? held : arb;
    assign gnt_valid = |req;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mask <= {N{1'b0}};          // nobody above: search starts at 0
            held <= {N{1'b0}};
        end else begin
            held <= accept ? {N{1'b0}} : gnt;
            if (gnt_valid && accept)
                mask <= ~(gnt | (gnt - ONE));
        end
    end

    onehot_to_bin #(.N(N), .IDX_W(IDX_W)) u_idx (.onehot(gnt), .idx(gnt_idx));
endmodule
