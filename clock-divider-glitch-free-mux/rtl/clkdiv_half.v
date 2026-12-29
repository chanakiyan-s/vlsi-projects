`timescale 1ns/1ps
// =============================================================================
// Exact divide by M/2 for odd M: M = 3 divides by 1.5, M = 5 by 2.5, and so on
// -----------------------------------------------------------------------------
// All rising edges are equally spaced, unlike the fractional divider. Every
// second output pulse must start on a falling input edge, so one pulse comes from
// a posedge flop and the next from a negedge flop. The input clock needs a 50%
// duty cycle, or the output periods alternate between two lengths.
// =============================================================================
module clkdiv_half #(
    parameter M = 5                 // odd, 3 or more
)(
    input  wire clk,
    input  wire rst_n,
    output wire clk_o
);
    localparam CW = $clog2(M);
    localparam integer H   = (M + 2) / 4;       // high time in clocks, near M/4
    localparam integer MID = (M - 1) / 2;       // clock in which the 2nd pulse starts
    localparam integer LAST = M - 1;
    localparam integer HL   = H - 1;
    localparam integer ML   = MID + H - 1;

    reg [CW-1:0] cnt;                           // M clocks hold two output periods
    reg          pos, neg;

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin cnt <= LAST[CW-1:0]; pos <= 1'b0; end
        else begin
            cnt <= (cnt == LAST[CW-1:0]) ? {CW{1'b0}} : cnt + 1'b1;
            if      (cnt == LAST[CW-1:0]) pos <= 1'b1;
            else if (cnt == HL[CW-1:0])   pos <= 1'b0;
        end

    always @(negedge clk or negedge rst_n)
        if (!rst_n) neg <= 1'b0;
        else        neg <= (cnt >= MID[CW-1:0]) && (cnt <= ML[CW-1:0]);

    clk_or #(.N(2)) u_or (.a({neg, pos}), .y(clk_o));
endmodule
