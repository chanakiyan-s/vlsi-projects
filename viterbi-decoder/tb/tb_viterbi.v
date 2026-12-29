// Self-checking testbench for the convolutional codec.
//   transmit side : coded stream against a bit-level encoder model
//   receive side  : every decoded bit against ref_decoder, plus checks that do
//                   not depend on that model (sent data, brute-force search)
`timescale 1ns/1ps
module tb_viterbi;
    parameter K = 7;
    parameter GA = 91;                 // octal 133
    parameter GB = 121;                // octal 171
    parameter SW = 3;
    parameter D = 64;
    parameter TRACE = 1;
    parameter BEST = 1;
    parameter SCALE = 100;             // amount of random testing, in percent
    parameter SEED = 1;

    localparam FULL = (1 << SW) - 1;
    localparam LAT  = TRACE ? 4*D + 1 : D;
    localparam DFREE = (K == 3) ? 5 : (K == 5) ? 7 : (K == 7) ? 10 : 12;
    // With a survivor memory of about K steps no decoder can promise the right
    // answer, even on a clean channel (at rate 5/6 the paths need far longer to
    // separate). There, only the bit-exact comparison with ref_decoder counts.
    localparam DEEP = (D >= 5*(K-1));
    localparam MAXN = 4096;

    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;

    reg  [1:0] tx_rate = 0, rx_rate = 0;
    reg        tx_valid = 0, tx_bit = 0, tx_last = 0, code_ready = 0;
    wire       tx_ready, code_valid, code_bit, code_last;
    reg        soft_valid = 0, soft_last = 0, rx_ready = 0;
    reg  [SW-1:0] soft_data = 0;
    wire       soft_ready, rx_valid, rx_bit, rx_last;

    conv_codec_top #(.K(K), .GA(GA[K-1:0]), .GB(GB[K-1:0]), .SW(SW), .D(D),
                     .TRACE(TRACE), .BEST(BEST)) dut (.*);
    ref_decoder #(.K(K), .GA(GA), .GB(GB), .SW(SW), .D(D), .TRACE(TRACE), .BEST(BEST)) model ();

    integer checks = 0, errors = 0, seed = SEED;
    integer frames = 0, data_bits = 0, stalls = 0, hard_errs = 0, brute = 0;
    integer cycle = 0;
    always @(posedge clk) cycle = cycle + 1;

    task check(input ok, input [40*8-1:0] what);
        begin
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                if (errors <= 10) $display("ERROR %0t: %0s", $time, what);
                if (errors >= 200) begin
                    $display("RESULT: FAIL (stopped after %0d errors)", errors);
                    $finish;
                end
            end
        end
    endtask

    function integer rnd(input integer m);     // 0 .. m-1
        rnd = $unsigned($random(seed)) % m;
    endfunction

    // ---- Encoder model: explicit pattern strings, history as an array -------
    function keep(input integer rate, input integer is_b, input integer t);
        reg [0:4] p;
        integer len;
        begin
            case ({rate[1:0], is_b[0]})
                3'b000: begin p = 5'b10000; len = 1; end
                3'b001: begin p = 5'b10000; len = 1; end
                3'b010: begin p = 5'b11000; len = 2; end
                3'b011: begin p = 5'b10000; len = 2; end
                3'b100: begin p = 5'b11000; len = 3; end
                3'b101: begin p = 5'b10100; len = 3; end
                3'b110: begin p = 5'b11010; len = 5; end
                default: begin p = 5'b10101; len = 5; end
            endcase
            keep = p[t % len];
        end
    endfunction

    reg     dbits [0:MAXN-1];                  // data bits of the frame
    reg     coded [0:2*MAXN-1];
    integer ncoded;
    function tap(input integer g, input integer t, input integer n);
        integer j;
        begin
            tap = 0;
            for (j = 0; j < K; j = j + 1)
                if (g[K-1-j] && t - j >= 0 && t - j < n) tap = tap ^ dbits[t-j];
        end
    endfunction
    task encode(input integer n, input integer rate);
        integer t;
        begin
            ncoded = 0;
            for (t = 0; t < n + K - 1; t = t + 1) begin
                if (keep(rate, 0, t)) begin coded[ncoded] = tap(GA, t, n); ncoded = ncoded + 1; end
                if (keep(rate, 1, t)) begin coded[ncoded] = tap(GB, t, n); ncoded = ncoded + 1; end
            end
        end
    endtask

    // ---- Transmit side ------------------------------------------------------
    reg [1:0] code_exp [$];                    // {last, bit}
    reg [1:0] ce_front;
    integer   code_ready_pct = 100;
    always @(posedge clk) begin
        if (rst_n && code_valid && code_ready) begin
            if (code_exp.size() == 0) check(0, "unexpected coded bit");
            else begin
                ce_front = code_exp.pop_front();
                check({code_last, code_bit} === ce_front, "coded bit");
            end
            // The rate only counts at the first bit of the frame
            if (!code_last) tx_rate <= #1 rnd(4);
        end
        code_ready <= #1 (rnd(100) < code_ready_pct);
    end

    task send_tx(input integer n, input integer rate, input integer gap_pct);
        integer i;
        begin
            encode(n, rate);
            for (i = 0; i < ncoded; i = i + 1) code_exp.push_back({i == ncoded-1, coded[i]});
            tx_rate = rate;
            for (i = 0; i < n; i = i + 1) begin
                while (rnd(100) < gap_pct) begin tx_valid = 0; @(posedge clk); #1; end
                tx_valid = 1; tx_bit = dbits[i]; tx_last = (i == n-1);
                @(negedge clk); while (!tx_ready) @(negedge clk);
                @(posedge clk); #1;
            end
            tx_valid = 0;
            while (code_exp.size() != 0) @(posedge clk);
            #1;
        end
    endtask

    // ---- Receive side -------------------------------------------------------
    // Follow the steps the decoder takes and give them to the reference
    always @(posedge clk) if (rst_n) begin
        if (dut.dv && dut.dr)
            model.step(1, dut.da, dut.db, dut.de[0], dut.de[1], dut.dl);
        else if (dut.u_dec.do_pad)
            model.step(0, 0, 0, 1, 1, 0);
    end

    // The rebuilt pairs, checked against the pattern and the values sent
    reg [2*SW+2:0] pair_exp [$];               // {last, eb, ea, b, a}
    reg [2*SW+2:0] pf;
    always @(posedge clk) if (rst_n && dut.dv && dut.dr) begin
        if (pair_exp.size() == 0) check(0, "unexpected pair");
        else begin
            pf = pair_exp.pop_front();
            check(dut.dl === pf[2*SW+2] && dut.de === pf[2*SW+1 -: 2] &&
                  (dut.de[0] || dut.da === pf[SW-1:0]) &&
                  (dut.de[1] || dut.db === pf[2*SW-1:SW]), "depunctured pair");
        end
    end

    reg       sent_q [$];                      // data bits really sent
    reg       must_q [$];                      // 1: decoder has to get it right
    integer   len_q [$];                       // frame lengths
    reg       got [0:MAXN-1];
    integer   got_n = 0, frames_out = 0, wrong_allowed = 0;
    integer   last_out_cycle = 0, first_out_cycle = 0;
    reg [1:0] ef;
    reg       sb, mb;
    integer   rx_ready_pct = 100;
    reg       held = 0, hb, hl;
    always @(posedge clk) begin
        if (rst_n) begin
            check((rx_valid === 1'b0) || (rx_valid === 1'b1), "rx_valid is X");
            if (held) check(rx_valid && rx_bit === hb && rx_last === hl, "output changed while waiting");
            held = rx_valid && !rx_ready; hb = rx_bit; hl = rx_last;
            if (held) stalls = stalls + 1;
            if (rx_valid && rx_ready) begin
                if (model.exp_q.size() == 0) check(0, "output with no expected bit");
                else begin
                    ef = model.exp_q.pop_front();
                    check(rx_bit === ef[0], "decoded bit against reference");
                    check(rx_last === ef[1], "rx_last against reference");
                end
                if (sent_q.size() == 0) check(0, "more bits out than sent");
                else begin
                    sb = sent_q.pop_front(); mb = must_q.pop_front();
                    if (mb && DEEP) check(rx_bit === sb, "decoded bit against sent data");
                    else if (rx_bit !== sb) wrong_allowed = wrong_allowed + 1;
                end
                if (got_n == 0) first_out_cycle = cycle;
                got[got_n] = rx_bit; got_n = got_n + 1;
                data_bits = data_bits + 1;
                if (rx_last) begin
                    if (len_q.size() == 0) check(0, "more frames out than sent");
                    else check(got_n == len_q.pop_front(), "frame length");
                    frames_out = frames_out + 1;
                    last_out_cycle = cycle;
                    got_n = 0;
                end
            end
        end
        rx_ready <= #1 (rnd(100) < rx_ready_pct);
    end

    // Channel: noise = 0 clean, otherwise the size of a rough bell-shaped error
    reg [SW-1:0] rx [0:2*MAXN-1];
    function [SW-1:0] noisy(input b, input integer noise);
        integer v, i;
        begin
            v = 0;                             // units of 1/100 of a soft step
            for (i = 0; i < 6; i = i + 1) v = v + rnd(2*noise+1) - noise;
            v = (b ? FULL*100 : 0) + v * FULL;
            v = (v + 50) / 100;
            if (v < 0) v = 0;
            if (v > FULL) v = FULL;
            noisy = v;
        end
    endfunction

    integer drive_first;
    reg     cut = 0;                           // lose the last value of the frame
    task drive_soft(input integer n, input integer rate, input integer gap_pct, input must);
        integer i, t, idx;
        reg [2*SW+2:0] p;
        begin
            for (i = 0; i < n; i = i + 1) begin
                sent_q.push_back(dbits[i]);
                must_q.push_back(must);
            end
            if (n > 0) len_q.push_back(n);
            idx = 0;
            for (t = 0; t < n + K - 1; t = t + 1) begin
                p = 0;
                p[2*SW+2] = (t == n + K - 2);
                p[2*SW]   = !keep(rate, 0, t);
                p[2*SW+1] = !keep(rate, 1, t);
                if (keep(rate, 0, t)) begin p[SW-1:0]    = rx[idx]; idx = idx + 1; end
                if (keep(rate, 1, t)) begin p[2*SW-1:SW] = rx[idx]; idx = idx + 1; end
                pair_exp.push_back(p);
            end
            if (cut) begin                     // the last B is missing: erased
                p = pair_exp.pop_back();
                p[2*SW+1] = 1'b1;
                pair_exp.push_back(p);
                ncoded = ncoded - 1;
            end
            if (n > 0) frames = frames + 1;
            for (i = 0; i < ncoded; i = i + 1) begin
                while (rnd(100) < gap_pct) begin
                    soft_valid = 0; rx_rate = rnd(4); soft_data = rnd(FULL+1); soft_last = rnd(2);
                    @(posedge clk); #1;
                end
                // The rate only counts at the first value of the frame
                rx_rate = (i == 0) ? rate : rnd(4);
                soft_valid = 1; soft_data = rx[i]; soft_last = (i == ncoded-1);
                if (i == 0) drive_first = cycle;
                @(negedge clk); while (!soft_ready) @(negedge clk);
                @(posedge clk); #1;
            end
            soft_valid = 0; soft_last = 0;
        end
    endtask

    task rand_data(input integer n, input integer style);
        integer i;
        for (i = 0; i < n; i = i + 1)
            dbits[i] = (style == 1) ? 1'b0 : (style == 2) ? 1'b1 : (style == 3) ? i[0] : rnd(2);
    endtask

    task rx_frame(input integer n, input integer rate, input integer noise,
                  input integer gap_pct, input must);
        integer i;
        begin
            encode(n, rate);
            for (i = 0; i < ncoded; i = i + 1) rx[i] = noisy(coded[i], noise);
            drive_soft(n, rate, gap_pct, must);
        end
    endtask

    task drain;
        integer to;
        begin
            to = 0;
            while (len_q.size() != 0 && to < 200000) begin @(posedge clk); to = to + 1; end
            check(len_q.size() == 0, "frame stuck in the decoder");
            repeat (LAT + 20) @(posedge clk);
            check(sent_q.size() == 0 && model.exp_q.size() == 0 && pair_exp.size() == 0,
                  "queues empty at the end");
            #1;
        end
    endtask

    // ---- Brute force: try every message, find the smallest cost -------------
    task brute_force(input integer n, input integer rate, input integer noise);
        integer m, i, c, best_c, dut_c;
        begin
            rand_data(n, 0);
            encode(n, rate);
            for (i = 0; i < ncoded; i = i + 1)
                rx[i] = (noise < 0) ? rnd(FULL+1) : noisy(coded[i], noise);
            drive_soft(n, rate, 0, 0);
            while (len_q.size() != 0) @(posedge clk);
            #1;
            best_c = 1 << 30; dut_c = -1;
            for (m = 0; m < (1 << n); m = m + 1) begin
                for (i = 0; i < n; i = i + 1) dbits[i] = m[i];
                encode(n, rate);
                c = 0;
                for (i = 0; i < ncoded; i = i + 1) c = c + (coded[i] ? FULL - rx[i] : rx[i]);
                if (c < best_c) best_c = c;
                for (i = 0; i < n && got[i] === m[i]; i = i + 1) ;
                if (i == n) dut_c = c;
            end
            if (DEEP) begin
                check(dut_c == best_c, "brute force found a better message");
                brute = brute + 1;
            end
        end
    endtask

    integer i, j, k, r, t0, w, pos, first_t, nz;
    reg [0:23] sig_d;
    reg [0:47] sig_c;
    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("sim/tb_viterbi.vcd");
            $dumpvars(0, tb_viterbi);
        end
        repeat (4) @(posedge clk);
        #1 rst_n = 1;
        repeat (2) @(posedge clk); #1;

        // T1: worked example of the IEEE 802.11a proposal (document 99/107, Annex E):
        // SIGNAL field at rate 1/2 and the start of the DATA field at rate 3/4
        if (K == 7 && GA == 91 && GB == 121) begin
            sig_d = 24'b0010_0110_0000_1011_0000_0000;              // last 6 are tail
            sig_c = 48'b0000_1101_1100_1000_1111_1001_0001_0001_1010_0010_0111_0000;
            for (i = 0; i < 18; i = i + 1) dbits[i] = sig_d[i];
            encode(18, 0);
            for (i = 0; i < 48; i = i + 1) check(coded[i] === sig_c[i], "802.11a SIGNAL, model");
            send_tx(18, 0, 0);                                      // RTL encoder
            for (i = 0; i < 48; i = i + 1) rx[i] = sig_c[i] ? FULL : 0;
            drive_soft(18, 0, 0, 1);                                // RTL decoder
            sig_d[0:17] = 18'b0110_1100_0001_1001_10;
            sig_c[0:23] = 24'b0010_1011_0000_1000_1010_0001;
            for (i = 0; i < 18; i = i + 1) dbits[i] = sig_d[i];
            encode(18, 2);
            for (i = 0; i < 24; i = i + 1) check(coded[i] === sig_c[i], "802.11a DATA, model");
            send_tx(18, 2, 0);
            rx_frame(18, 2, 0, 0, 1);
            drain;
            $display("T1 802.11a worked example, rate 1/2 and 3/4: encoded and decoded");
        end

        // T2: encoder and puncturer, all rates, many lengths, random stalls
        for (r = 0; r < 4; r = r + 1) begin
            code_ready_pct = 100;
            for (i = 1; i <= 12; i = i + 1) begin rand_data(i, 0); send_tx(i, r, 0); end
            code_ready_pct = 60;
            for (i = 0; i < 10*SCALE/100 + 1; i = i + 1) begin
                j = 1 + rnd(150); rand_data(j, rnd(5)); send_tx(j, r, 30);
            end
        end
        code_ready_pct = 100;
        $display("T2 encoder and puncturer: %0d checks", checks);

        // T3: clean channel, every length from 1 to a few survivor depths
        for (r = 0; r < 4; r = r + 1)
            for (i = 1; i <= 2*D + 5; i = i + ((i < 2*K) ? 1 : 7 + r)) begin
                rand_data(i, rnd(5)); rx_frame(i, r, 0, 0, 1);
            end
        drain;
        $display("T3 clean channel, all rates: %0d frames", frames);

        // T4: hard errors. A code with free distance df corrects any t errors
        // with 2t < df, wherever they are. Clusters are the hardest case.
        w = (DFREE - 1) / 2;
        for (i = 0; i < 60*SCALE/100 + 1; i = i + 1) begin
            j = 4 + rnd(2*D);
            rand_data(j, rnd(4)); encode(j, 0);
            for (k = 0; k < ncoded; k = k + 1) rx[k] = coded[k] ? FULL : 0;
            first_t = rnd(ncoded);
            for (k = 0; k < w; k = k + 1) begin
                pos = (i % 2) ? (first_t + rnd(2*K)) % ncoded : rnd(ncoded);
                rx[pos] = coded[pos] ? 0 : FULL;
                hard_errs = hard_errs + 1;
            end
            drive_soft(j, 0, 0, 1);
        end
        drain;
        $display("T4 up to %0d hard errors in a frame%0s", w, DEEP ? ": all corrected" : "");

        // T5: latency and throughput
        repeat (3*LAT) @(posedge clk);
        #1; rand_data(3*D, 0);
        rx_frame(3*D, 0, 0, 0, 1);
        t0 = drive_first;
        while (got_n == 0) @(posedge clk);
        #1;
        // The bit of step 0 comes out after step LAT. At rate 1/2 a step takes 2
        // clocks while the frame lasts, and 1 clock during padding.
        i = 3*D + K - 1;                       // steps in this frame
        i = (LAT < i) ? 2*LAT + 2 : 2*i + (LAT - i) + 1;
        check(first_out_cycle - t0 == i + 4, "latency");
        $display("T5 first bit out %0d clocks after the first value (expected %0d)", first_out_cycle - t0, i + 4);
        drain;
        // 5/6 rate back to back: input never waits
        t0 = cycle; k = 0;
        for (i = 0; i < 8; i = i + 1) begin
            rand_data(100, 0); rx_frame(100, 3, 0, 0, 1); k = k + ncoded;
        end
        check(cycle - t0 == k, "input waited although the output was free");
        $display("T5 back-to-back frames: %0d values taken in %0d clocks", k, cycle - t0);
        drain;

        // T6: heavy random noise with gaps and output stalls
        for (i = 0; i < 60*SCALE/100 + 1; i = i + 1) begin
            rx_ready_pct = (i % 3 == 0) ? 100 : (i % 3 == 1) ? 70 : 25;
            r  = rnd(4);
            nz = 10 + rnd(60);
            j  = (rnd(4) == 0) ? 1 + rnd(8) : 1 + rnd(4*D);
            rand_data(j, rnd(5));
            rx_frame(j, r, nz, (i % 4 == 1) ? 40 : 0, 0);
            if (rnd(5) == 0) repeat (rnd(2*LAT)) begin @(posedge clk); #1; end
        end
        // pure noise, all values random
        for (i = 0; i < 10*SCALE/100 + 1; i = i + 1) begin
            j = 1 + rnd(4*D); rand_data(j, 0); encode(j, 0);
            for (k = 0; k < ncoded; k = k + 1) rx[k] = rnd(FULL+1);
            drive_soft(j, 0, 0, 0);
        end
        // worst case for the metrics: strong values that favour one path
        for (i = 0; i < 6; i = i + 1) begin
            rand_data(3*D, 1 + i % 3); rx_frame(3*D, 0, 0, 0, 1);
        end
        drain;
        rx_ready_pct = 100;
        $display("T6 noise, gaps and stalls: %0d frames, %0d stalled clocks", frames, stalls);

        // T7: brute force. The decoder must find the best of all messages
        for (i = 0; i < 40*SCALE/100 + 1; i = i + 1)
            brute_force(1 + rnd(6), rnd(4), (i % 3 == 0) ? -1 : 20 + rnd(50));
        drain;
        $display("T7 brute force: %0d frames are the best of all possible messages", brute);

        // T8: reset in the middle of a frame
        rand_data(50, 0); encode(50, 0);
        for (i = 0; i < 40; i = i + 1) begin
            soft_valid = 1; soft_data = rnd(FULL+1); soft_last = 0; rx_rate = 0;
            rx[i] = soft_data;
            if (i % 2 == 1) begin
                // a short survivor memory may give out some bits before the reset
                pair_exp.push_back({3'b000, rx[i], rx[i-1]});
                sent_q.push_back(1'b0); must_q.push_back(1'b0);
            end
            @(posedge clk); #1;
        end
        soft_valid = 0; rst_n = 0;
        model.n = 0; model.frame_steps = 0; model.restart;
        while (model.exp_q.size() != 0) ef = model.exp_q.pop_front();
        while (pair_exp.size() != 0) pf = pair_exp.pop_front();
        while (sent_q.size() != 0) begin sb = sent_q.pop_front(); mb = must_q.pop_front(); end
        got_n = 0;
        repeat (3) @(posedge clk);
        #1 rst_n = 1;
        for (i = 0; i < 4; i = i + 1) begin rand_data(30, 0); rx_frame(30, i, 0, 0, 1); end
        drain;
        $display("T8 reset inside a frame: clean restart");

        // T9: the receiver loses the last value of a frame (rate 1/2, a B value).
        // The frame still ends, and the next one is not shifted.
        for (i = 0; i < 6; i = i + 1) begin
            cut = (i % 2 == 0);
            rand_data(20 + i, 0); rx_frame(20 + i, 0, 0, 0, 1);
        end
        cut = 0;
        drain;
        $display("T9 frames with a lost last value: decoded, next frame in step");

        // T10: frames shorter than K steps hold no data and must give no output,
        // and must not disturb the frames around them
        for (i = 1; i < K; i = i + 1) begin
            rx_frame(i - (K-1), i % 4, 0, 0, 1);
            if (i % 2) begin rand_data(5 + i, 0); rx_frame(5 + i, 3, 0, 0, 1); end
        end
        drain;
        $display("T10 frames without data: ignored");

        check(frames_out == frames, "frame count");
        $display("frames %0d, data bits %0d, bits lost to heavy noise %0d (same as reference), largest metric spread %0d",
                 frames, data_bits, wrong_allowed, model.max_spread);
        $display("RESULT: %0s  K=%0d SW=%0d D=%0d TRACE=%0d BEST=%0d  %0d checks, %0d errors",
                 errors ? "FAIL" : "PASS", K, SW, D, TRACE, BEST, checks, errors);
        $finish;
    end

    // Stop at once if nothing moves on any port for far longer than the latency
    integer idle = 0;
    always @(posedge clk) begin
        idle = idle + 1;
        if (!rst_n || (tx_valid && tx_ready) || (code_valid && code_ready) ||
            (soft_valid && soft_ready) || (rx_valid && rx_ready)) idle = 0;
        if (idle > 5000 + 10*LAT) begin
            $display("ERROR %0t: nothing moves, the design hangs", $time);
            $display("RESULT: FAIL (hang)");
            $finish;
        end
    end

    initial begin
        #2_000_000_000;
        $display("RESULT: FAIL (timeout)");
        $finish;
    end
endmodule
