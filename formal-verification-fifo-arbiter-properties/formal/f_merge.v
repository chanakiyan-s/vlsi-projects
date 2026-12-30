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
endmodule
