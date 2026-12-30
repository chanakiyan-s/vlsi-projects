`timescale 1ns/1ps
// =============================================================================
// Round-robin arbiter. The second device under proof.
//  * gnt is one-hot and appears in the same clock as req.
//  * The turn moves on only when accept = 1.
//  * A grant that was not accepted stays, even if a better request arrives.
//  * above[i] = 1 means: i is above the last winner, so it is served first.
// =============================================================================
module rr_arbiter #(
    parameter N = 4
)(
    input  wire         clk,
    input  wire         rst_n,
    input  wire [N-1:0] req,
    input  wire         accept,
    output wire [N-1:0] gnt
);
    reg [N-1:0] above;                        // like 1100: all ones on the left
    reg [N-1:0] held;                         // grant of a stalled transfer

    wire [N-1:0] first  = req & above;
    wire [N-1:0] pool   = (first != 0) ? first : req;
    wire [N-1:0] pick   = pool & (~pool + 1'b1);        // lowest set bit
    wire [N-1:0] keep   = held & req;

    assign gnt = (keep != 0) ? keep : pick;

    always @(posedge clk)
        if (!rst_n) begin
            above <= 0; held <= 0;
        end else if (gnt == 0 || accept) begin
            held <= 0;
            if (gnt != 0) above <= ~(gnt | (gnt - 1'b1));
        end else
            held <= gnt;

`ifdef ARB_LEMMAS
    `include "arb_lemmas.vh"                  // only for the k-induction runs
`endif
endmodule
