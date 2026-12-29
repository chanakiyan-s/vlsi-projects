`timescale 1ns/1ps
// Reference Viterbi decoder for the testbench. It is written the textbook way
// and shares no code with the RTL: plain integer metrics that never wrap, a
// handicap that is effectively infinite, a list of old decisions, and an
// ordinary traceback loop. It is told only which steps the decoder took.
// Rules it must share with the RTL: ties pick x = 0 and the lowest state, and
// where each traceback starts (every D steps, or every step for register
// exchange).
module ref_decoder #(
    parameter K = 7, parameter GA = 91, parameter GB = 121, parameter SW = 3,
    parameter D = 64, parameter TRACE = 1, parameter BEST = 1
);
    localparam NS = 1 << (K-1);
    localparam FULL = (1 << SW) - 1;
    localparam INF = 1000000;
    localparam H = 4 * D;                       // history length in steps

    integer pm [0:NS-1];
    integer nx [0:NS-1];
    reg     hist [0:H*NS-1];                    // bit that dropped out
    reg     is_data [0:H-1];
    reg     is_last [0:H-1];
    integer n, frame_steps, max_spread;
    reg [1:0] exp_q [$];                        // expected {last, bit}

    task restart;
        integer i;
        for (i = 0; i < NS; i = i + 1) pm[i] = (i == 0) ? 0 : INF;
    endtask

    initial begin
        n = 0; frame_steps = 0; max_spread = 0;
        restart;
    end

    // Parity of the generator taps over the window; bit j of w is j steps old
    function integer coded(input integer g, input integer w);
        integer j;
        begin
            coded = 0;
            for (j = 0; j < K; j = j + 1)
                if ((g / (1 << (K-1-j))) % 2 == 1) coded = coded + (w / (1 << j)) % 2;
            coded = coded % 2;
        end
    endfunction

    function integer cost(input integer bitval, input integer q, input integer erased);
        cost = erased ? 0 : (bitval ? FULL - q : q);
    endfunction

    integer pa [0:2*NS-1];                      // coded bits for each window
    integer pb [0:2*NS-1];
    integer w0;
    initial for (w0 = 0; w0 < 2*NS; w0 = w0 + 1) begin
        pa[w0] = coded(GA, w0);
        pb[w0] = coded(GB, w0);
    end

    // Follow the best path back from step "from". Give the bit of each step in
    // the oldest "count" of "len" steps to the queue, oldest first.
    reg out_tmp [0:H-1];
    task traceback(input integer len, input integer count);
        integer st, j, k, m;
        begin
            st = 0;
            if (BEST) for (j = 1; j < NS; j = j + 1) if (pm[j] < pm[st]) st = j;
            for (j = 0; j < len; j = j + 1) begin
                k = n - j;
                if (k >= 0) begin
                    out_tmp[k % H] = st % 2;
                    st = st / 2 + (hist[(k % H) * NS + st] ? NS / 2 : 0);
                end
            end
            for (j = len - 1; j >= len - count; j = j - 1) begin
                k = n - j;
                if (k >= 0) begin
                    m = k % H;
                    if (is_data[m]) exp_q.push_back({is_last[m], out_tmp[m]});
                end
            end
        end
    endtask

    task step(input integer real_step, input integer a, input integer b,
              input integer ea, input integer eb, input integer last);
        integer s, c0, c1, lo, hi, j, w1;
        begin
            hi = 0; lo = 2 * INF;
            for (s = 0; s < NS; s = s + 1) begin
                w1 = s + NS;
                c0 = pm[s/2]        + cost(pa[s],  a, ea) + cost(pb[s],  b, eb);
                c1 = pm[s/2 + NS/2] + cost(pa[w1], a, ea) + cost(pb[w1], b, eb);
                hist[(n % H) * NS + s] = (c1 < c0);
                nx[s] = (c1 < c0) ? c1 : c0;
                if (nx[s] < lo) lo = nx[s];
                if (nx[s] > hi) hi = nx[s];
            end
            for (s = 0; s < NS; s = s + 1) pm[s] = nx[s];
            is_data[n % H] = real_step;
            is_last[n % H] = 0;
            if (real_step) begin
                frame_steps = frame_steps + 1;
                if (frame_steps >= K && hi - lo > max_spread) max_spread = hi - lo;
                if (last) begin
                    for (j = 0; j < K-1 && j < frame_steps; j = j + 1) is_data[(n - j) % H] = 0;
                    if (frame_steps >= K) is_last[(n - (K-1)) % H] = 1;
                    frame_steps = 0;
                end
            end
            if (last || !real_step) restart;
            if (TRACE) begin
                if ((n + 1) % D == 0) traceback(2 * D, D);
            end else
                traceback(D, 1);
            n = n + 1;
        end
    endtask
endmodule
