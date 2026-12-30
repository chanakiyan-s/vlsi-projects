`timescale 1ns/1ps
// Self-checking testbench for stream_merge. The reference model has one queue for
// each input and an integer round-robin choice. The formal checker runs too.
module tb_merge;
    parameter N = 4, DW = 8, DEPTH = 4, CLOCKS = 20000, SEED = 1;
    localparam SW = (N > 1) ? $clog2(N) : 1;
    reg clk = 0, rst_n = 0, out_ready = 0, track = 0;
    reg  [N-1:0] in_valid = 0;
    reg  [N*DW-1:0] in_data = 0;
    reg  [SW-1:0] watch = 0;
    wire [N-1:0] in_ready;
    wire out_valid;
    wire [DW-1:0] out_data;
    wire [SW-1:0] out_src;
    always #5 clk = ~clk;

    stream_merge #(.N(N), .DW(DW), .DEPTH(DEPTH)) dut (.clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .out_src(out_src));
    merge_checker #(.N(N), .DW(DW), .DEPTH(DEPTH)) chk (.clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .out_src(out_src),
        .watch(watch), .track(track), .m_level(), .t_on(), .t_ahead(), .t_data(), .t_left());

    // reference model: ring buffers with integer pointers that never wrap
    reg [DW-1:0] store [0:N-1][0:1023];
    integer wr [0:N-1], rd [0:N-1];
    integer errors = 0, checks = 0, clocks = 0, words = 0, seed = SEED;
    integer m_last = N - 1, m_held = -1, win, i, k, p_out;
    integer p_in [0:N-1];
    reg [N-1:0] v;

    task fail(input [8*24-1:0] what);
        begin
            if (errors < 5) $display("ERROR clock %0d: %0s", clocks, what);
            errors = errors + 1;
            if ($test$plusargs("stop")) begin $display("TB FAILED at clock %0d", clocks); $finish; end
        end
    endtask

    task step(input [N-1:0] vv, input r, input rn);
        begin
            @(negedge clk);
            in_valid = vv; out_ready = r; rst_n = rn; track = $random(seed);
            for (i = 0; i < N; i = i + 1) in_data[i*DW +: DW] = $random(seed);
            if (!rn) watch = $urandom(seed) % N;
            #4;
            clocks = clocks + 1;
            if (rn) begin
                win = -1;
                if (m_held >= 0) win = m_held;
                for (k = 1; k <= N; k = k + 1) begin
                    i = (m_last + k) % N;
                    if (win < 0 && wr[i] != rd[i]) win = i;
                end
                checks = checks + 1 + N;
                for (i = 0; i < N; i = i + 1)
                    if (in_ready[i] !== (wr[i] - rd[i] < DEPTH)) fail("in_ready");
                if (out_valid !== (win >= 0)) fail("out_valid");
                if (win >= 0) begin
                    checks = checks + 2;
                    if (out_src  !== win)                         fail("out_src");
                    if (out_data !== store[win][rd[win] % 1024])  fail("out_data");
                end
                for (i = 0; i < N; i = i + 1)
                    if (vv[i] && wr[i] - rd[i] < DEPTH) begin
                        store[i][wr[i] % 1024] = in_data[i*DW +: DW];
                        wr[i] = wr[i] + 1;
                    end
                if (win >= 0 && r) begin rd[win] = rd[win] + 1; m_last = win; words = words + 1; end
                m_held = (win >= 0 && !r) ? win : -1;
            end else begin
                m_last = N - 1; m_held = -1;
                for (i = 0; i < N; i = i + 1) begin wr[i] = 0; rd[i] = 0; end
            end
        end
    endtask

    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("sim/merge.vcd"); $dumpvars(0, tb_merge); end
        step(0, 0, 0); step(0, 0, 0);
        repeat (DEPTH + 1)     step({N{1'b1}}, 0, 1);    // fill everything
        repeat (N * DEPTH + 2) step(0, 1, 1);            // drain: sources take turns
        for (i = 0; i < N; i = i + 1) p_in[i] = i;
        for (k = 0; k < N; k = k + 1) begin              // one source alone, then all
            v = 0; v[k] = 1;
            p_out = k;
            step(v, 0, 1); step({N{1'b1}}, 0, 1); step(0, 0, 1);
            repeat (N * DEPTH) step(0, 1, 1);
            k = p_out;
        end
        while (clocks < CLOCKS) begin
            for (i = 0; i < N; i = i + 1) p_in[i] = $urandom(seed) % 101;
            p_out = $urandom(seed) % 101;
            repeat (64) begin
                for (i = 0; i < N; i = i + 1) v[i] = ($urandom(seed) % 100 < p_in[i]);
                step(v, $urandom(seed) % 100 < p_out, $urandom(seed) % 200 != 0);
            end
        end
        $display("merge N=%0d DW=%0d DEPTH=%0d: %0d clocks, %0d words, %0d checks, %0d errors",
                 N, DW, DEPTH, clocks, words, checks, errors);
        if (errors == 0 && words > 100) $display("TB PASSED");
        else $display("TB FAILED");
        $finish;
    end
endmodule
