`timescale 1ns/1ps
// Behavioural power switch (testbench only).
//   pwr_en 1: the supply is good after a random delay, then ack rises
//   pwr_en 0: the supply is lost at once, ack falls after a random delay
// ack is therefore still high for a while after the supply has gone.
module pwr_switch (input wire pwr_en, output reg rail_ok = 0, output reg ack = 0);
    event go;
    always @(pwr_en) begin
        disable ramp;                   // forget the ramp that was in progress
        if (!pwr_en) rail_ok = 0;
        #0.01 -> go;
    end
    always @(go) begin : ramp
        if (pwr_en) begin
            #(20 + $urandom % 150) rail_ok = 1;
            #(1 + $urandom % 30)   ack = 1;
        end else
            #(1 + $urandom % 90)   ack = 0;
    end
endmodule
