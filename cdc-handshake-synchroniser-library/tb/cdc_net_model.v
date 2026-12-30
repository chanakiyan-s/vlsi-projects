`timescale 1ns/1ps
// Simulation model of cdc_net, compiled instead of rtl/cdc_net.v.
//  GRAY = 0: a bit that changes is X until cdc_cfg.dly has passed. If the design
//            captures the bus too early, the X reaches the scoreboard.
//  GRAY = 1: each bit has its own delay between 0 and cdc_cfg.skew. One bit has the
//            smallest and one the largest, and which ones changes now and then.
module cdc_net #(parameter W = 1, parameter GRAY = 0) (
    input  wire [W-1:0] i,
    output reg  [W-1:0] o
);
    initial o = i;
    genvar g;
    generate
        if (GRAY == 0) begin : g_data
            for (g = 0; g < W; g = g + 1) begin : g_bit
                integer n = 0, tick = 0;
                always @(i[g]) begin
                    n = n + 1;
                    if (cdc_cfg.dly > 0) begin
                        o[g] = 1'bx; cdc_cfg.xs = cdc_cfg.xs + 1;
                        tick <= #(cdc_cfg.dly) n;
                    end else o[g] = i[g];
                end
                always @(tick) if (tick == n) o[g] = i[g];   // the latest change has arrived
            end
        end else begin : g_gray
            integer slow = 0, fast = 1;
            always @(i) if ($urandom % 16 == 0) begin
                slow = $urandom % W; fast = (slow + 1 + $urandom % (W > 1 ? W - 1 : 1)) % W;
            end
            for (g = 0; g < W; g = g + 1) begin : g_bit
                real own, t; integer n = 0, tick = 0;
                initial own = ($urandom % 1000) / 1000.0;
                always @(i[g]) begin
                    t = (g == slow) ? cdc_cfg.skew : (g == fast) ? 0.0 : own * cdc_cfg.skew;
                    n = n + 1;
                    if (cdc_cfg.skew > 0) tick <= #(t) n;
                    else                  o[g] = i[g];
                end
                always @(tick) if (tick == n) o[g] = i[g];
            end
        end
    endgenerate
endmodule
