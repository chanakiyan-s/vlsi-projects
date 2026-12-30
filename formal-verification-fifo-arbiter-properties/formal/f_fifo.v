`include "prop.vh"
// Proof harness: FIFO + checker. Inputs of this module are free, the solver
// chooses them in every clock. Reset may come back at any time.
module f_fifo #(parameter DW = 8, parameter DEPTH = 4) (
    input wire clk, rst_in, in_valid, out_ready, track,
    input wire [DW-1:0] in_data
);
    localparam LW = $clog2(DEPTH + 1);
    reg started = 0;                          // reset is active in the first clock
    always @(posedge clk) started <= 1;
    wire rst_n = started && !rst_in;

    wire in_ready, out_valid, t_on;
    wire [DW-1:0] out_data, t_data;
    wire [LW-1:0] level, m_level, t_ahead;
    sync_fifo #(.DW(DW), .DEPTH(DEPTH)) dut (.*);
`ifndef FIFO_LEMMAS                          // then the checker sits inside the FIFO
    fifo_checker #(.DW(DW), .DEPTH(DEPTH)) chk (.*);
`endif

`ifdef COVERS
    // Each line claims "this never happens". The engine must refute every one.
    // That shows that the interesting situations can be reached in the proof.
    reg [LW:0] pushes = 0;
    always @(posedge clk)
        if (!rst_n) pushes <= 0;
        else if (in_valid && in_ready && !(&pushes)) pushes <= pushes + 1'b1;
    always @(posedge clk) if (rst_n) begin
        `PROP(C1_full, m_level != DEPTH)
        `PROP(C2_full_after_wrap, !(m_level == DEPTH && pushes > DEPTH))
        `PROP(C3_followed_word_is_last, !(t_on && t_ahead == DEPTH - 1))
        `PROP(C4_last_word_got_out, !(t_on && t_ahead == 0 && m_level == 1 && out_ready && pushes > DEPTH))
        `PROP(C5_push_and_pop, !(in_valid && in_ready && out_valid && out_ready))
        `PROP(C6_refused, !(in_valid && !in_ready && out_ready))
    end
`endif
endmodule
