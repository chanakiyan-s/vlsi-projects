`include "prop.vh"
// Proof harness: stream_merge + checker.
module f_merge #(parameter N = 2, parameter DW = 1, parameter DEPTH = 2, parameter TIGHT = 0) (
    input wire clk, rst_in, out_ready, track,
    input wire [N-1:0] in_valid,
    input wire [N*DW-1:0] in_data
);
    localparam SW = (N > 1) ? $clog2(N) : 1;
    localparam LW = $clog2(DEPTH + 1);
    localparam CW = $clog2(N * DEPTH + 1) + 1;
    reg started = 0;
    always @(posedge clk) started <= 1;
    wire rst_n = started && !rst_in;

    (* anyconst *) wire [SW-1:0] pick;
    wire [SW-1:0] watch = (pick < N) ? pick : 0;
    wire [N-1:0] in_ready;
    wire out_valid, t_on;
    wire [DW-1:0] out_data, t_data;
    wire [SW-1:0] out_src;
    wire [LW-1:0] m_level, t_ahead;
    wire [CW-1:0] t_left;
    stream_merge #(.N(N), .DW(DW), .DEPTH(DEPTH)) dut (.*);
    merge_checker #(.N(N), .DW(DW), .DEPTH(DEPTH), .TIGHT(TIGHT)) chk (.*);

`ifdef COVERS
    always @(posedge clk) if (rst_n) begin       // "this never happens", must be refuted
        `PROP(C1_all_full, in_ready != 0)
        `PROP(C2_longest_wait, !(t_on && t_left == 1 && t_ahead == 0 && t_data == 0))
        `PROP(C3_word_got_out, !(t_on && t_ahead == 0 && out_valid && out_ready && out_src == watch))
        `PROP(C4_stalled_full, !(m_level == DEPTH && out_valid && !out_ready))
    end
`endif
endmodule
