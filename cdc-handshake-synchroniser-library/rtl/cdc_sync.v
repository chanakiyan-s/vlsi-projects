`timescale 1ns/1ps
// N-flop synchroniser. Every other module in the library uses this one.
// Rules for the user:
//  * d must come straight from a flip-flop, never from logic that can glitch.
//  * with W > 1, at most one bit of d may change at a time (Gray code).
module cdc_sync #(
    parameter W      = 1,
    parameter STAGES = 2            // 2 is usual, 3 or more for very fast clocks
)(
    input  wire         clk,        // destination clock
    input  wire         rst_n,
    input  wire [W-1:0] d,
    output wire [W-1:0] q
);
    (* ASYNC_REG = "TRUE" *) reg [W-1:0] meta;                 // may go metastable
    (* ASYNC_REG = "TRUE" *) reg [W*(STAGES-1)-1:0] settle;    // time to settle
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            meta   <= {W{1'b0}};
            settle <= {(W*(STAGES-1)){1'b0}};
        end else begin
            meta   <= d;
            // the oldest value sits in the top W bits
            settle <= (settle << W) | {{(W*(STAGES-1)-W){1'b0}}, meta};
        end
    assign q = settle[W*(STAGES-1)-1 -: W];
endmodule
