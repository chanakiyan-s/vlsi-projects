// Register bank with a load enable, built in one of two ways:
//   GATE = 0  the clock always runs; a mux in front of every flop recirculates q
//   GATE = 1  one ICG stops the clock of the whole bank; no muxes needed
// Datapath registers have no reset: a valid bit elsewhere says when q matters.
module en_reg #(
    parameter W    = 8,
    parameter GATE = 1
) (
    input  wire         clk,
    input  wire         en,
    input  wire         test_en,
    input  wire [W-1:0] d,
    output reg  [W-1:0] q
);
    generate
        if (GATE != 0) begin : g_icg
            wire gclk;
            icg u_icg (.clk(clk), .en(en), .test_en(test_en), .gclk(gclk));
            always @(posedge gclk) q <= d;
        end else begin : g_mux
            wire unused = test_en;
            always @(posedge clk) if (en) q <= d;
        end
    endgenerate
endmodule
