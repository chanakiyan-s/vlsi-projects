`timescale 1ns/1ps
// Self-checking testbench for sync_fifo. The reference model is a SystemVerilog
// queue. Every output is compared in every clock. The formal checker runs too.
module tb_fifo;
    parameter DW = 8, DEPTH = 4, CLOCKS = 20000, SEED = 1;
    localparam LW = $clog2(DEPTH + 1);
    reg clk = 0, rst_n = 0, in_valid = 0, out_ready = 0, track = 0;
    reg  [DW-1:0] in_data = 0;
    wire in_ready, out_valid;
    wire [DW-1:0] out_data;
    wire [LW-1:0] level;
    always #5 clk = ~clk;

    sync_fifo #(.DW(DW), .DEPTH(DEPTH)) dut (.clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .level(level));
    fifo_checker #(.DW(DW), .DEPTH(DEPTH)) chk (.clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .level(level),
        .track(track), .m_level(), .t_on(), .t_ahead(), .t_data());

    reg [DW-1:0] q [$];
    integer errors = 0, checks = 0, clocks = 0, words = 0, fulls = 0, seed = SEED;
    integer i, p_in, p_out;

    task fail(input [8*24-1:0] what);
        begin
            if (errors < 5) $display("ERROR clock %0d: %0s", clocks, what);
            errors = errors + 1;
            if ($test$plusargs("stop")) begin
                $display("TB FAILED at clock %0d", clocks); $finish;
            end
        end
    endtask

    // one clock: drive after the falling edge, compare just before the rising edge
    task step(input v, input r, input rn);
        reg psh, pp;
        begin
            @(negedge clk);
            in_valid = v; out_ready = r; rst_n = rn; in_data = $random(seed); track = $random(seed);
            #4;
            clocks = clocks + 1;
            if (rn) begin
                checks = checks + 3;
                if (in_ready  !== (q.size() < DEPTH)) fail("in_ready");
                if (out_valid !== (q.size() > 0))     fail("out_valid");
                if (level     !== q.size())           fail("level");
                if (q.size() > 0) begin
                    checks = checks + 1;
                    if (out_data !== q[0]) fail("out_data");
                end
                psh = v && q.size() < DEPTH;
                pp  = r && q.size() > 0;
                if (q.size() == DEPTH) fulls = fulls + 1;
                if (pp)  void'(q.pop_front());
                if (psh) begin q.push_back(in_data); words = words + 1; end
            end else q.delete();
        end
    endtask

    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("sim/fifo.vcd"); $dumpvars(0, tb_fifo); end
        step(0, 0, 0); step(1, 1, 0);
        // directed: overfill, both at once while full, overdrain, both at once while empty
        repeat (DEPTH + 2) step(1, 0, 1);
        repeat (3)         step(1, 1, 1);
        repeat (DEPTH + 2) step(0, 1, 1);
        repeat (3)         step(1, 1, 1);
        step(0, 1, 1);
        // directed: hold each level for two laps with a push and a pop in every clock
        for (i = 1; i < DEPTH; i = i + 1) begin
            step(1, 0, 1);
            repeat (2 * DEPTH) step(1, 1, 1);
        end
        step(1, 1, 0);                                   // reset with words inside
        // random traffic: the balance and the reset change every 64 clocks
        while (clocks < CLOCKS) begin
            p_in = $urandom(seed) % 101; p_out = $urandom(seed) % 101;
            repeat (64) step($urandom(seed) % 100 < p_in, $urandom(seed) % 100 < p_out,
                             $urandom(seed) % 200 != 0);
        end
        $display("fifo DW=%0d DEPTH=%0d: %0d clocks, %0d words, %0d clocks full, %0d checks, %0d errors",
                 DW, DEPTH, clocks, words, fulls, checks, errors);
        if (errors == 0 && fulls > 0 && words > DEPTH) $display("TB PASSED");
        else $display("TB FAILED");
        $finish;
    end
endmodule
