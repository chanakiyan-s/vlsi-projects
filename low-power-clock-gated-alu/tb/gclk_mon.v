`timescale 1ns/1ps
// Checks one gated clock.
//  - it pulses in exactly the cycles in which its bank must load. A missing
//    pulse loses data. An extra pulse only wastes power, so no functional test
//    would ever notice it.
//  - every pulse is a complete copy of the clk high phase (no glitches)
module gclk_mon (input wire clk, on, want, scan, gclk);
    integer errors = 0, pulses = 0, checks = 0;
    realtime tr = 0, tf = 0;
    reg w;
    always @(posedge clk) begin
        tr = $realtime; w = want | scan;
        #0.5 checks = checks + 1;
        if (on && gclk !== w) errors = errors + 1;
        if (gclk === 1'b1) pulses = pulses + 1;
    end
    always @(negedge clk) begin tf = $realtime; #0.5 if (on && gclk !== 1'b0) errors = errors + 1; end
    always @(posedge gclk) if (on) #0 if ($realtime != tr) errors = errors + 1;
    always @(negedge gclk) if (on) #0 if ($realtime != tf) errors = errors + 1;
endmodule
