// Concurrent SystemVerilog assertions for the arbiters.
//
// This file never touches the RTL. `bind` puts one checker inside every
// arbiter instance, wherever it is in the design. The checker sees the ports
// only, so it works for all three architectures.
//
// Run with Verilator (make sva). Icarus does not support concurrent assertions.
module rr_sva #(
    parameter N         = 4,
    parameter LOCK      = 1,
    parameter IDX_W     = 2,
    parameter WEIGHTED  = 0,
    parameter MAX_OTHER = N - 1     // most transfers by others while one waits
) (
    input logic             clk,
    input logic             rst_n,
    input logic [N-1:0]     req,
    input logic             accept,
    input logic [N-1:0]     gnt,
    input logic [IDX_W-1:0] gnt_idx,
    input logic             gnt_valid
);
    // 1 if no reset happened since the previous clock edge. The |=> checks need
    // it: an asynchronous reset may come and go between two edges. By the
    // standard `disable iff` cancels the check then, but Verilator looks at it
    // only on the clock edge.
    logic prev_ok;
    always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) prev_ok <= 1'b0; else prev_ok <= 1'b1;

    // ---- true in every clock
    a_onehot:       assert property (@(posedge clk) disable iff (!rst_n)
            $onehot0(gnt));
    a_no_ghost:     assert property (@(posedge clk) disable iff (!rst_n)
            (gnt & ~req) == '0);
    a_work_conserv: assert property (@(posedge clk) disable iff (!rst_n)
            (|req) |-> $onehot(gnt));
    a_valid:        assert property (@(posedge clk) disable iff (!rst_n)
            gnt_valid == |gnt);
    a_index:        assert property (@(posedge clk) disable iff (!rst_n)
            gnt_valid |-> gnt[gnt_idx]);

    // ---- a stalled grant may only change if that requester gives up
    if (LOCK != 0) begin : g_lock
        a_grant_stable: assert property (@(posedge clk) disable iff (!rst_n)
            gnt_valid && !accept |=> !prev_ok || $stable(gnt) || (req & $past(gnt)) == '0);
        c_stall: cover property (@(posedge clk) disable iff (!rst_n)
            gnt_valid && !accept && req != gnt);
        int unsigned n_stall = 0, n_busy = 0;   // same cover as a counter, for the report
        always @(posedge clk) if (rst_n && gnt_valid && !accept && req != gnt) n_stall++;
        always @(posedge clk) if (rst_n && !accept) n_busy++;
        final if (N > 1 && n_busy != 0 && n_stall == 0) $display("COVER NOT HIT %m.c_stall");
    end

    // ---- fairness: after a win you are the last choice
    if (WEIGHTED == 0) begin : g_rr
        a_winner_last: assert property (@(posedge clk) disable iff (!rst_n)
            gnt_valid && accept |=> !prev_ok || gnt != $past(gnt) || req == gnt);
    end

    // ---- no starvation: count transfers made by others while i waits
    for (genvar i = 0; i < N; i++) begin : g_wait
        int unsigned waited;
        always_ff @(posedge clk or negedge rst_n)
            if (!rst_n)                  waited <= 0;
            else if (!req[i])            waited <= 0;
            else if (gnt_valid && accept) waited <= gnt[i] ? 0 : waited + 1;
        a_bounded_wait: assert property (@(posedge clk) disable iff (!rst_n)
            waited <= MAX_OTHER);
        c_served: cover property (@(posedge clk) disable iff (!rst_n)
            gnt[i] && accept);
        int unsigned n_served = 0;
        always @(posedge clk) if (rst_n && gnt[i] && accept) n_served++;
        final if (n_served == 0) $display("COVER NOT HIT %m.c_served");
    end
endmodule

bind rr_arbiter        rr_sva #(.N(N), .LOCK(LOCK), .IDX_W(IDX_W)) u_sva (.*);
bind rr_arbiter_rotate rr_sva #(.N(N), .LOCK(LOCK), .IDX_W(IDX_W)) u_sva (.*);
// The largest weight is 2^W - 1, so that is the longest turn of each rival.
bind wrr_arbiter       rr_sva #(.N(N), .LOCK(LOCK), .IDX_W(IDX_W), .WEIGHTED(1),
                                .MAX_OTHER((N - 1) * ((1 << W) - 1))) u_sva (.*);
