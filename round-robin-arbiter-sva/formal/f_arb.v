// Formal harness: one arbiter with completely free inputs and a black-box
// checker that only looks at the ports. The rules are the same as in
// sva/rr_sva.sv, written as plain logic because the open-source Yosys front
// end does not read |-> and |=>.
//   KIND 0 = rr_arbiter, 1 = rr_arbiter_rotate, 2 = wrr_arbiter
//   TIGHT = 1 lowers the waiting bound by one. That proof must FAIL.
module f_arb #(
    parameter KIND  = 0,
    parameter N     = 4,
    parameter W     = 2,
    parameter LOCK  = 1,
    parameter TIGHT = 0
) (
    input wire           clk,
    input wire           rst_in,
    input wire [N-1:0]   req,
    input wire           accept,
    input wire [N*W-1:0] weight_in
);
    localparam IDX_W = (N > 1) ? $clog2(N) : 1;

    // The first clock is always a reset; later resets may come at any time.
    reg started = 1'b0;
    always @(posedge clk) started <= 1'b1;
    wire rst_n = started && !rst_in;

    // Any weights at all, but constant between two resets.
    reg [N*W-1:0] weight = 0;
    always @(posedge clk) if (!rst_n) weight <= weight_in;

    wire [N-1:0]     gnt;
    wire [IDX_W-1:0] gnt_idx;
    wire             gnt_valid;
    generate
        if (KIND == 0)
            rr_arbiter #(.N(N), .LOCK(LOCK)) dut (.clk(clk), .rst_n(rst_n), .req(req),
                .accept(accept), .gnt(gnt), .gnt_idx(gnt_idx), .gnt_valid(gnt_valid));
        else if (KIND == 1)
            rr_arbiter_rotate #(.N(N), .LOCK(LOCK)) dut (.clk(clk), .rst_n(rst_n), .req(req),
                .accept(accept), .gnt(gnt), .gnt_idx(gnt_idx), .gnt_valid(gnt_valid));
        else
            wrr_arbiter #(.N(N), .W(W), .LOCK(LOCK)) dut (.clk(clk), .rst_n(rst_n),
                .weight(weight), .req(req), .accept(accept), .gnt(gnt),
                .gnt_idx(gnt_idx), .gnt_valid(gnt_valid));
    endgenerate

    // ---- history needed by the rules
    reg         p_ok = 0, p_xfer = 0, p_stall = 0;
    reg [N-1:0] p_gnt = 0;
    always @(posedge clk) begin
        p_ok    <= rst_n;
        p_xfer  <= rst_n && gnt_valid && accept;
        p_stall <= rst_n && gnt_valid && !accept;
        p_gnt   <= gnt;
    end

    wire one_hot = (gnt != 0) && ((gnt & (gnt - 1'b1)) == 0);
    always @* if (rst_n) begin
        assert ((gnt == 0) || one_hot);                 // at most one grant
        assert ((gnt & ~req) == 0);                     // only to a requester
        assert ((req == 0) || one_hot);                 // never idle while asked
        assert (gnt_valid == (gnt != 0));
        assert (!gnt_valid || gnt[gnt_idx]);
        if (LOCK != 0 && p_ok && p_stall)               // stable while stalled
            assert (gnt == p_gnt || (req & p_gnt) == 0);
        if (KIND != 2 && p_ok && p_xfer)                // winner is last choice
            assert (gnt != p_gnt || req == gnt);
    end

    // ---- no starvation: requester i waits for at most one full turn of all
    // others. Counted in transfers: one for plain RR, max(weight, 1) for WRR.
    localparam CW = 8;
    genvar i, j;
    generate
        for (i = 0; i < N; i = i + 1) begin : w
            wire [CW*(N+1)-1:0] part;       // running sum of the others' weights
            assign part[CW-1:0] = 0;
            for (j = 0; j < N; j = j + 1) begin : s
                wire [W-1:0]  wj = weight[j*W +: W];
                wire [CW-1:0] t  = (i == j) ? 0 : (KIND == 2 && wj != 0) ? wj : 1;
                assign part[(j+1)*CW +: CW] = part[j*CW +: CW] + t;
            end
            wire [CW-1:0] bound = part[N*CW +: CW];
            reg  [CW-1:0] waited = 0;
            always @(posedge clk)
                if (!rst_n || !req[i])         waited <= 0;
                else if (gnt_valid && accept)  waited <= gnt[i] ? 0 : waited + 1'b1;
            always @* if (rst_n) assert (waited + TIGHT <= bound);
        end
    endgenerate
endmodule
