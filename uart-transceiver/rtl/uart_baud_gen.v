`timescale 1ns/1ps
// Baud-rate generator: produces a 1-clock tick at 16 x BAUD (oversampling clock)
// using a fractional (phase-accumulator) divider, so any CLK/BAUD ratio works
// with < 0.01 % average error.
module uart_baud_gen #(
    parameter CLK_FREQ = 50_000_000,
    parameter BAUD     = 115_200
)(
    input  wire clk,
    input  wire rst_n,
    output reg  tick16      // 16x baud enable
);
    localparam ACC_W = 24;
    // increment = 2^ACC_W * (16*BAUD) / CLK_FREQ
    localparam [63:0]    INC64 = ((64'd16 * BAUD) << ACC_W) / CLK_FREQ;
    localparam [ACC_W:0] INC   = INC64[ACC_W:0];

    reg [ACC_W:0] acc;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            acc <= 0; tick16 <= 1'b0;
        end else begin
            acc    <= {1'b0, acc[ACC_W-1:0]} + INC;
            tick16 <= acc[ACC_W];
        end
    end
endmodule
