`timescale 1ns/1ps
// =============================================================================
// Refresh counter on its own
// "A refresh falls due in the same clock in which one is done" is rare in the full
// system. Here the interval is only 20 clocks and refreshes come at random moments,
// so it happens hundreds of times.
// =============================================================================
module tb_refresh_unit (input wire start, output reg done);
    integer checks = 0, errors = 0, same = 0, due = 0, sent = 0, age = 0, i, seed = 5;
    reg clk = 0, rst_n = 1, run = 0, one = 0;
    wire [3:0] debt;  wire urgent;
    sdram_refresh #(.T_REFI(20), .REF_MAX(5)) dut (.clk(clk), .rst_n(rst_n), .run(run), .done_one(one), .debt(debt), .urgent(urgent));
    initial begin
        done = 0;  wait (start);
        #1 rst_n = 0;  #1 rst_n = 1;  run = 1;
        for (i = 0; i < 200000; i = i + 1) begin
            one = (due != sent) && ($unsigned($random(seed)) % 25 == 0 || due - sent > 9);
            #4 clk = 1;
            age = age + 1;                              // one refresh is due every 20 clocks
            if (one && age % 20 == 0) same = same + 1;
            due = age / 20;  sent = sent + one;
            #1 checks = checks + 1;
            if (debt !== due - sent || urgent !== (due - sent >= 5)) begin
                errors = errors + 1;
                if (errors <= 3) $display("  ERROR refresh counter: debt %0d, should be %0d", debt, due - sent);
            end
            #1 clk = 0;
        end
        if (same < 100) begin errors = errors + 1;  $display("  ERROR refresh counter: rare case not reached"); end
        done = 1;
    end
endmodule
