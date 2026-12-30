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
endmodule
