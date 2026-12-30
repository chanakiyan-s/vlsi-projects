`include "prop.vh"
// Proof harness: arbiter + checker.
module f_arb #(parameter N = 4, parameter BOUND = N - 1) (
    input wire clk, rst_in, accept,
    input wire [N-1:0] req
);
    localparam SW = (N > 1) ? $clog2(N) : 1;
    reg started = 0;
    always @(posedge clk) started <= 1;
    wire rst_n = started && !rst_in;

    (* anyconst *) wire [SW-1:0] pick;        // free, but the same in every clock
    wire [SW-1:0] watch = (pick < N) ? pick : 0;
    wire [N-1:0] gnt, last, p_gnt;
    wire [SW:0] waited;
    rr_arbiter #(.N(N)) dut (.*);
`ifndef ARB_LEMMAS                           // then the checker sits inside the arbiter
    arb_checker #(.N(N), .BOUND(BOUND)) chk (.*);
`endif

`ifdef COVERS
    always @(posedge clk) if (rst_n) begin       // "this never happens", must be refuted
        `PROP(C1_longest_wait, waited != N - 1)
        `PROP(C2_held_against_better, !((p_gnt & req) != 0 && last[N-1] && p_gnt[N-1] && req[0]))
        `PROP(C3_gives_up, !(p_gnt != 0 && (p_gnt & req) == 0 && req != 0))
        `PROP(C4_same_winner_twice, !(last == gnt && accept && watch == 0 && gnt[N-1]))
        `PROP(C5_wrap, !(last[N-1] && gnt[0] && accept && req[N-1]))
    end
`endif
endmodule
