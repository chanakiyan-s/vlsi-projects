`timescale 1ns/1ps
// Decides when to ask the other side to stop. Two levels (hysteresis) avoid a
// storm of pause frames. While the FIFO stays high the request is repeated at
// half of its time, so the other side never wakes up too early.
module pause_ctrl #(
    parameter LW = 14,
    parameter XOFF_LEVEL = 4096,
    parameter XON_LEVEL  = 2048,
    parameter [15:0] QUANTA = 16'hFFFF
)(
    input  wire          clk,
    input  wire          rst_n,
    input  wire          enable,
    input  wire [LW-1:0] level,
    output reg           send,
    output reg  [15:0]   quanta
);
    reg        stopped;
    reg [20:0] timer;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            stopped <= 1'b0; timer <= 0; send <= 1'b0; quanta <= 0;
        end else begin
            send <= 1'b0;
            if (timer != 0) timer <= timer - 1'b1;
            if (!stopped ? (enable & (level >= XOFF_LEVEL[LW-1:0]))
                         : (enable & (level > XON_LEVEL[LW-1:0]) & (timer == 0))) begin
                send    <= 1'b1;
                quanta  <= QUANTA;
                stopped <= 1'b1;
                timer   <= {QUANTA, 5'd0};       // quanta x 64 clocks / 2
            end else if (stopped & (!enable | (level <= XON_LEVEL[LW-1:0]))) begin
                send    <= 1'b1;
                quanta  <= 16'd0;                // "you may go on"
                stopped <= 1'b0;
            end
        end
endmodule
