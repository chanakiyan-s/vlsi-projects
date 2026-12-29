`timescale 1ns/1ps
// =============================================================================
// Refresh bookkeeping
// One refresh falls due every T_REFI clocks. `debt` counts refreshes that are due
// but not done yet, so they can be postponed until the controller is idle.
// When REF_MAX of them are waiting, the refresh becomes urgent.
// =============================================================================
module sdram_refresh #(
    parameter T_REFI  = 781,
    parameter REF_MAX = 4                   // 1 to 8
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       run,
    input  wire       done_one,             // a refresh command goes out now
    output reg  [3:0] debt,
    output wire       urgent
);
    localparam [31:0] C_REFI = T_REFI - 1, C_MAX = REF_MAX;
    reg [12:0] timer;
    wire tick = run && (timer == 0);
    assign urgent = (debt >= C_MAX[3:0]);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            timer <= C_REFI[12:0];
            debt  <= 4'd0;
        end else begin
            if (run) timer <= tick ? C_REFI[12:0] : timer - 1'b1;
            debt <= debt + {3'b0, tick} - {3'b0, done_one};
        end
endmodule
