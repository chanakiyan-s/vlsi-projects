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
endmodule
