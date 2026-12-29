`timescale 1ns/1ps
// Driver, sink and scoreboard for one valid/ready word crossing. It knows nothing
// about the insides of the design, only the rules that any crossing must obey:
//  * every accepted word arrives once, in order, with no X
//  * d_valid never drops and d_data never moves until d_ready
//  * the latency of a word that meets an idle crossing is within exact limits
// s_data is X whenever s_valid is low, so capturing at the wrong time shows up.
module stream_env #(parameter DW = 8, parameter STAGES = 2, parameter GRAY = 0) (
    input  wire          s_clk, s_rst_n,
    output reg           s_valid,
    input  wire          s_ready,
    output reg  [DW-1:0] s_data,
    input  wire          d_clk, d_rst_n,
    input  wire          d_valid,
    output reg           d_ready,
    input  wire [DW-1:0] d_data,
    input  wire          en,            // send while high
    input  wire [3:0]    ps, pd,        // chance out of 8 to send, to accept
    input  real          td             // destination period
);
    integer errors = 0, checks = 0, total = 0;
    integer wp = 0, rp = 0;
    integer lat_n = 0, lat_min = 999, lat_max = 0;
    real    lat_ns = 0, lat_ns_max = 0;
    reg [DW-1:0] sb [0:4095];
    task err(input [8*48-1:0] m); begin errors = errors + 1; if (errors < 6) $display("  [ERR] %m %0s, t=%0t", m, $time); end endtask

    // ------------------------------------------------------------------ source
    initial begin s_valid = 0; s_data = {DW{1'bx}}; d_ready = 0; end
    real t_acc = 0, t_dclk = 0;
    integer edges = 0; reg timing = 0, same = 0;
    always @(posedge s_clk or negedge s_rst_n)
        if (!s_rst_n) begin s_valid <= 0; s_data <= {DW{1'bx}}; end
        else begin
            if (s_ready === 1'bx) err("s_ready is X");
            if (s_valid && s_ready) begin
                if (wp == rp && pd == 8 && !d_valid) begin
                    timing = 1; edges = 0; t_acc = $realtime; same = (t_acc - t_dclk <= cdc_cfg.hold);
                end else timing = 0;
                sb[wp % 4096] = s_data; wp = wp + 1;
            end
            if (!s_valid || s_ready) begin
                if (en && $urandom % 8 < ps) begin s_valid <= 1; s_data <= {$urandom, $urandom}; end
                else                         begin s_valid <= 0; s_data <= {DW{1'bx}}; end
            end
        end

    // -------------------------------------------------------------------- sink
    reg p_v = 0, p_r = 0; reg [DW-1:0] p_d = 0;
    integer lo, hi;
    always @(posedge d_clk or negedge d_rst_n)
        if (!d_rst_n) begin d_ready <= 0; p_v = 0; end
        else begin
            if ($realtime == t_acc) same = 1; else edges = edges + 1;   // clocks in step
            t_dclk = $realtime;
            if (d_valid === 1'bx) err("d_valid is X");
            if (p_v && !p_r) begin
                checks = checks + 1;
                if (!d_valid || d_data !== p_d) err("output changed before it was accepted");
            end
            if (d_valid && !(p_v && !p_r)) begin          // a new word has appeared
                checks = checks + 1;
                if (rp >= wp) err("word that was never sent");
                else if (d_data !== sb[rp % 4096]) err("wrong word");
                if (timing && wp == rp + 1) begin
                    // STAGES edges to synchronise, 1 to capture, 1 to be sampled here.
                    // A change that hits the window costs one more edge.
                    lo = STAGES + 2 - (same ? 1 : 0);
                    hi = STAGES + 2 + ((cdc_cfg.window > 0 || GRAY) ? $rtoi($ceil((cdc_cfg.window + (GRAY ? cdc_cfg.skew : 0.0)) / td)) : 0);
                    checks = checks + 1; lat_n = lat_n + 1;
                    if (edges < lat_min) lat_min = edges;
                    if (edges > lat_max) lat_max = edges;
                    if (edges < lo || edges > hi) err("latency outside the limits");
                end
                timing = 0;
            end
            if (d_valid && d_ready) begin rp = rp + 1; total = total + 1; end
            p_v = d_valid; p_r = d_ready; p_d = d_data;
            d_ready <= ($urandom % 8 < pd);
        end
    // words on the way are dropped by a reset of either side, by definition
    always @(negedge s_rst_n or negedge d_rst_n) begin wp = 0; rp = 0; timing = 0; end
endmodule
