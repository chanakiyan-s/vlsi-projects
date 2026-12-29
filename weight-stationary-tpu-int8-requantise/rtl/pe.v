// Processing element: one multiplier, one adder and two weight registers.
//   activation  moves right, one column per clock
//   partial sum moves down,  one row per clock
//   the weight stays: w_act is used, w_sh is already being filled for the next tile
// swap_in travels together with the first activation of a tile and copies w_sh to w_act.
//
// FAST = 0: the w_sh registers of a column form a shift chain. The chain may only move after the
//           LAST row has swapped, so a new tile can start every 2N-1 clocks at best.
// FAST = 1: weights run down in a separate register (w_run) with a row number. Each PE picks its
//           own weight. Row r is refilled as soon as row r has swapped: one tile every N clocks.
module pe #(
    parameter FAST = 1,
    parameter ROW  = 0,
    parameter RW   = 3,                 // bits of a row number
    parameter SW   = 19                 // bits of a partial sum
) (
    input  wire                 clk, rst_n,
    input  wire signed [7:0]    a_in,
    input  wire                 swap_in,
    output reg  signed [7:0]    a_out,
    output reg                  swap_out,
    input  wire                 wv_in,
    input  wire        [RW-1:0] wr_in,
    input  wire signed [7:0]    w_in,
    output wire                 wv_out,
    output wire        [RW-1:0] wr_out,
    output wire signed [7:0]    w_out,
    input  wire signed [SW-1:0] s_in,
    output reg  signed [SW-1:0] s_out
);
    reg signed [7:0] w_sh, w_act;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) swap_out <= 1'b0;
        else        swap_out <= swap_in;

    wire signed [15:0] prod = a_out * w_act;

    always @(posedge clk) begin
        a_out <= a_in;
        if (swap_in) w_act <= w_sh;     // reads the old w_sh, even if it is reloaded on this edge
        s_out <= s_in + {{(SW-16){prod[15]}}, prod};
    end

    generate
        if (FAST != 0) begin : g_fast
            reg                 v_run;
            reg        [RW-1:0] r_run;
            reg signed [7:0]    w_run;
            always @(posedge clk or negedge rst_n)
                if (!rst_n) v_run <= 1'b0;
                else        v_run <= wv_in;
            always @(posedge clk) begin
                r_run <= wr_in;
                w_run <= w_in;
                if (wv_in && wr_in == ROW[RW-1:0]) w_sh <= w_in;
            end
            assign wv_out = v_run;
            assign wr_out = r_run;
            assign w_out  = w_run;
        end else begin : g_shift
            always @(posedge clk) if (wv_in) w_sh <= w_in;
            assign wv_out = wv_in;      // the whole column shifts together
            assign wr_out = wr_in;
            assign w_out  = w_sh;
        end
    endgenerate
endmodule
