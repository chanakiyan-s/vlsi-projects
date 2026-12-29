// Weighted round-robin arbiter.
//
// A requester that wins a turn may make up to weight[i] transfers in a row,
// then the turn moves on in round-robin order.
//  * Weight 0 is treated as 1, so a wrong setting cannot starve anyone.
//  * If the owner stops asking and somebody else makes a transfer, the rest of
//    the owner's turn is lost (credit is not saved up).
//  * The weight is read at the first transfer of a turn.
module wrr_arbiter #(
    parameter N     = 4,
    parameter W     = 3,                // bits per weight
    parameter LOCK  = 1,
    parameter IDX_W = (N > 1) ? $clog2(N) : 1
) (
    input  wire             clk,
    input  wire             rst_n,
    input  wire [N*W-1:0]   weight,     // weight[i*W +: W] belongs to requester i
    input  wire [N-1:0]     req,
    input  wire             accept,
    output wire [N-1:0]     gnt,
    output wire [IDX_W-1:0] gnt_idx,
    output wire             gnt_valid
);
    localparam [N-1:0] ONE  = 1;
    localparam [W-1:0] WONE = 1;

    reg  [N-1:0] mask;                  // requesters above the owner
    reg  [N-1:0] owner;                 // who made the last transfer (one-hot)
    reg  [W-1:0] credit;                // transfers left in the owner's turn
    reg  [N-1:0] held;

    wire [N-1:0] req_hi = req & mask;
    wire [N-1:0] pick_hi, pick_any;
    prio_lsb #(.N(N)) u_hi  (.req(req_hi), .pick(pick_hi));
    prio_lsb #(.N(N)) u_any (.req(req),    .pick(pick_any));

    wire         has_credit = |credit;
    wire         go_on      = has_credit && (|(req & owner));
    wire [N-1:0] arb        = go_on ? owner : (|req_hi) ? pick_hi : pick_any;
    wire         keep       = (LOCK != 0) && (|(req & held));

    assign gnt       = keep ? held : arb;
    assign gnt_valid = |req;

    // AND-OR multiplexer: the winner's weight.
    reg  [W-1:0] win_weight;
    integer i;
    always @* begin
        win_weight = {W{1'b0}};
        for (i = 0; i < N; i = i + 1)
            win_weight = win_weight | (weight[i*W +: W] & {W{gnt[i]}});
    end

    wire same_turn = has_credit && (|(gnt & owner));

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            mask   <= {N{1'b0}};
            owner  <= {N{1'b0}};
            credit <= {W{1'b0}};
            held   <= {N{1'b0}};
        end else begin
            held <= accept ? {N{1'b0}} : gnt;
            if (gnt_valid && accept) begin
                if (same_turn) begin
                    credit <= credit - WONE;
                end else begin
                    owner  <= gnt;
                    mask   <= ~(gnt | (gnt - ONE));
                    credit <= (|win_weight) ? win_weight - WONE : {W{1'b0}};
                end
            end
        end
    end

    onehot_to_bin #(.N(N), .IDX_W(IDX_W)) u_idx (.onehot(gnt), .idx(gnt_idx));
endmodule
