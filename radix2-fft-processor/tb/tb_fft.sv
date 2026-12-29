`timescale 1ns/1ps
// =============================================================================
// Self-checking testbench for both FFT architectures
// -----------------------------------------------------------------------------
//  ARCH 0  fft_r2sdf, natural order     1  fft_r2sdf, bit-reversed order
//       2  fft_iter
//  Every output word is compared, bit for bit, with a reference model that is
//  written from the arithmetic rules only (real-valued cos/sin for the
//  twiddles, division and remainder for the rounding). Other tests use facts
//  about the DFT and don't need the model: impulse, constant, pure tone, round
//  trip. While s_valid is low the inputs are X, and so are s_sched and
//  s_inverse after the first sample of a frame.
//  +wave writes a VCD, +dump writes all frames for tools/crosscheck.py
// =============================================================================
module tb_fft;
    parameter LOGN = 4, W = 16, TW = 16, RND = 2, MUL3 = 0, ARCH = 0;
    parameter FRAMES = 60, SEED = 1;
    localparam N    = 1 << LOGN;
    localparam FMAX = (1 << (W-1)) - 1, FMIN = -(1 << (W-1));
    localparam ALL1 = N - 1;                 // schedule with every stage halved

    reg clk = 0, rst_n = 0;
    always #5 clk = !clk;

    reg                 s_valid = 0, m_ready = 0, s_inverse = 0;
    reg  signed [W-1:0] s_re = 0, s_im = 0;
    reg  [LOGN-1:0]     s_sched = 0;
    wire                s_ready, m_valid, m_last, m_ovf;
    wire signed [W-1:0] m_re, m_im;
    wire [LOGN-1:0]     m_index;

    generate
        if (ARCH == 2) begin : g
            fft_iter #(.LOGN(LOGN), .W(W), .TW(TW), .RND(RND), .MUL3(MUL3)) dut (.*);
        end else begin : g
            fft_r2sdf #(.LOGN(LOGN), .W(W), .TW(TW), .RND(RND), .MUL3(MUL3),
                        .NATURAL(ARCH == 0)) dut (.*);
        end
    endgenerate

    integer errors = 0, checks = 0, seed = SEED;
    task fail(input [8*40-1:0] what);
        begin
            errors = errors + 1;
            if (errors <= 10) $display("  ERROR %0s at %0t: index %0d", what, $time, m_index);
        end
    endtask
    function integer rnd(input integer n);   // 0 .. n-1
        rnd = $unsigned($random(seed)) % n;
    endfunction
    function integer bitrev(input integer v);
        integer i;
        begin
            bitrev = 0;
            for (i = 0; i < LOGN; i = i + 1) if ((v >> i) & 1) bitrev = bitrev + (N >> (i+1));
        end
    endfunction

    // ------------------------------------------------------- reference model
    longint xr [0:N-1], xi [0:N-1];          // the frame to send
    longint vr [0:N-1], vi [0:N-1];
    reg     vo [0:N-1];
    reg     clamped;
    integer seen_ovf = 0;

    function longint divide(input longint x, input integer sh);
        longint den, q, r;
        begin
            den = 1; den = den << sh;
            q = x / den;
            if (q * den > x) q = q - 1;      // floor
            r = x - q * den;
            if (RND == 1 && 2*r >= den && den > 1) q = q + 1;
            if (RND == 2 && (2*r > den || (2*r == den && (q % 2) != 0))) q = q + 1;
            if (q > FMAX) begin q = FMAX; clamped = 1; end
            if (q < FMIN) begin q = FMIN; clamped = 1; end
            divide = q;
        end
    endfunction

    task model(input inv, input integer sched);
        integer st, half, base, k, i, j, h;
        longint ar, ai, br, bi, c, s, t;
        real ang, one;
        reg  tainted;
        begin
            one = 2.0 ** (TW-2);
            for (i = 0; i < N; i = i + 1) begin
                vr[i] = inv ? xi[i] : xr[i];
                vi[i] = inv ? xr[i] : xi[i];
                vo[i] = 0;
            end
            for (st = 0; st < LOGN; st = st + 1) begin
                half = N >> (st+1);
                h = (sched >> st) & 1;
                for (k = 0; k < half; k = k + 1) begin
                    ang = -3.14159265358979323846 * k / half;
                    c = $rtoi($floor($cos(ang) * one + 0.5));
                    s = $rtoi($floor($sin(ang) * one + 0.5));
                    for (base = 0; base < N; base = base + 2*half) begin
                        i = base + k; j = i + half;
                        ar = vr[i]; ai = vi[i]; br = vr[j]; bi = vi[j];
                        tainted = vo[i] | vo[j];   // both results use both inputs
                        clamped = tainted;
                        vr[i] = divide(ar + br, h);
                        vi[i] = divide(ai + bi, h);
                        vo[i] = clamped;
                        clamped = tainted;
                        vr[j] = divide((ar-br)*c - (ai-bi)*s, TW-2+h);
                        vi[j] = divide((ar-br)*s + (ai-bi)*c, TW-2+h);
                        vo[j] = clamped;
                    end
                end
            end
        end
    endtask

    // ------------------------------------------------------- driver
    reg [LOGN+2*W:0] inq [$];                // {inverse, sched, re, im}
    reg [LOGN+2*W+1:0] exq [$];              // {last, index, ovf, im, re}
    integer pv = 100, pr = 100;              // chance of valid and ready, percent
    integer scnt = 0;                        // position in the frame being sent
    integer gaps = 0, stalls = 0, frames_sent = 0;
    integer fin = 0, fout = 0;
    reg [LOGN+2*W:0] h;

    always @(posedge clk) if (rst_n) begin
        m_ready <= rnd(100) < pr;
        if (!s_valid || s_ready) begin
            if (inq.size() > 0 && rnd(100) < pv) begin
                h = inq.pop_front();
                s_valid <= 1;
                s_re <= h[2*W-1:W];
                s_im <= h[W-1:0];
                s_inverse <= (scnt == 0) ? h[LOGN+2*W] : 1'bx;
                s_sched   <= (scnt == 0) ? h[LOGN+2*W-1:2*W] : {LOGN{1'bx}};
                scnt = (scnt + 1) % N;
            end else begin
                if (inq.size() > 0) gaps = gaps + 1;
                s_valid <= 0;
                s_re <= 'x; s_im <= 'x; s_inverse <= 'x; s_sched <= 'x;
            end
        end
    end

    task send(input inv, input integer sched);
        integer i, b;
        reg signed [W-1:0] r, m;
        reg [LOGN-1:0] ix;
        begin
            model(inv, sched);
            if (fin != 0) $fdisplay(fin, "F %0d %0d", inv, sched);
            for (i = 0; i < N; i = i + 1) begin
                r = xr[i]; m = xi[i];
                ix = sched;
                inq.push_back({inv, ix, r, m});
                if (fin != 0) $fdisplay(fin, "%0d %0d", xr[i], xi[i]);
            end
            for (i = 0; i < N; i = i + 1) begin
                b = (ARCH == 1) ? bitrev(i) : i;
                ix = b;
                r = inv ? vi[bitrev(b)] : vr[bitrev(b)];
                m = inv ? vr[bitrev(b)] : vi[bitrev(b)];
                if (vo[bitrev(b)]) seen_ovf = seen_ovf + 1;
                exq.push_back({i == N-1, ix, vo[bitrev(b)], m, r});
            end
            frames_sent = frames_sent + 1;
        end
    endtask

    // ------------------------------------------------------- monitor
    integer cyc = 0, t_in = -1, t_out = -1, t_end = -1, nout = 0, busy = 0;
    longint yr [0:N-1], yi [0:N-1];          // last output frame, natural order
    reg [LOGN+2*W+1:0] e, held;
    reg was_stalled = 0;
    wire [LOGN+2*W+1:0] got = {m_last, m_index, m_ovf, m_im, m_re};
    always @(posedge clk) begin
        cyc = cyc + 1;
        if (!rst_n) was_stalled = 0;
        else begin
            if (m_valid === 1'bx || s_ready === 1'bx) fail("X on a handshake signal");
            if (s_valid && s_ready && t_in < 0) t_in = cyc;
            if (s_valid && !s_ready) busy = busy + 1;
            if (m_valid && t_out < 0) t_out = cyc;
            if (was_stalled) begin
                checks = checks + 1;
                if (!m_valid || got !== held) fail("output changed while stalled");
            end
            was_stalled = m_valid && !m_ready;
            held = got;
            if (was_stalled) stalls = stalls + 1;
            if (m_valid && m_ready) begin
                checks = checks + 1;
                t_end = cyc;
                nout = nout + 1;
                if (exq.size() == 0) fail("unexpected output");
                else begin
                    e = exq.pop_front();
                    if (got !== e) fail("wrong output word");
                end
                yr[m_index] = m_re;
                yi[m_index] = m_im;
                if (fout != 0) $fdisplay(fout, "%0d %0d %0d %0d", m_index, m_re, m_im, m_ovf);
            end
        end
    end

    // Waits until everything has come out. Gives up after a long time without
    // any progress, so that a hung design ends the run quickly.
    task drain;
        integer idle, last;
        begin
            idle = 0;
            last = -1;
            while ((inq.size() > 0 || exq.size() > 0) && idle < 4*N*(LOGN+4) + 1000) begin
                @(negedge clk);
                idle = (inq.size() + exq.size() == last) ? idle + 1 : 0;
                last = inq.size() + exq.size();
            end
            if (exq.size() > 0) begin
                fail("timeout, outputs missing");
                $display("RESULT hung: %0d checks, %0d errors", checks, errors);
                $finish;
            end
            repeat (3) @(negedge clk);
        end
    endtask

    // ------------------------------------------------------- stimulus shapes
    task shape(input integer kind);
        integer i, a, p, q;
        real ph, amp;
        begin
            a = 1 + rnd(FMAX);
            p = rnd(N);
            ph = 6.283185307179586 * rnd(1000) / 1000.0;
            for (i = 0; i < N; i = i + 1) case (kind)
                0: begin xr[i] = FMIN + rnd(FMAX - FMIN + 1); xi[i] = FMIN + rnd(FMAX - FMIN + 1); end
                1: begin xr[i] = (i == p) ? FMIN : 0; xi[i] = (i == p) ? a : 0; end
                2: begin xr[i] = a; xi[i] = -a; end
                3: begin
                    amp = FMAX * 0.99;
                    xr[i] = $rtoi(amp * $cos(6.283185307179586 * ((i*p) % N) / N + ph));
                    xi[i] = $rtoi(amp * $sin(6.283185307179586 * ((i*p) % N) / N + ph));
                end
                4: begin xr[i] = rnd(2) ? FMAX : FMIN; xi[i] = rnd(2) ? FMAX : FMIN; end
                5: begin xr[i] = rnd(9) - 4; xi[i] = rnd(9) - 4; end
                6: begin xr[i] = (i & 1) ? FMIN : FMAX; xi[i] = (i & 1) ? FMAX : FMIN; end
                7: begin xr[i] = (i < N/2) ? FMIN : FMAX; xi[i] = (i < N/2) ? FMIN : FMAX; end
                default: begin xr[i] = FMIN; xi[i] = FMIN; end
            endcase
        end
    endtask

    longint tr [0:N-1], ti [0:N-1];
    task near(input longint got_v, input longint want, input integer tol);
        begin
            checks = checks + 1;
            if (got_v - want > tol || want - got_v > tol) begin
                fail("DFT property");
                if (errors <= 10) $display("    got %0d, expected %0d +- %0d", got_v, want, tol);
            end
        end
    endtask

    integer i, k, f, tol, amp, e0, lat, per, okgap, nsched;
    real    ang;
    reg [N-1:0] sched_seen;
    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("sim/fft.vcd");
            $dumpvars(0, tb_fft);
        end
        if ($test$plusargs("dump")) begin
            fin  = $fopen("sim/frames_in.txt");
            fout = $fopen("sim/frames_out.txt");
        end
        repeat (3) @(negedge clk);
        rst_n = 1;
        @(negedge clk);

        // T1: impulses. x = A at n0 gives |X| = A everywhere. At n0 = 0 it is exact
        amp = FMAX / 2;
        for (i = 0; i < N; i = i + 1) begin xr[i] = 0; xi[i] = 0; end
        xr[0] = amp;
        send(0, 0); drain;
        for (k = 0; k < N; k = k + 1) begin near(yr[k], amp, 0); near(yi[k], 0, 0); end
        for (f = 0; f < N; f = f + ((N > 64) ? N/16 + 1 : 1)) begin
            for (i = 0; i < N; i = i + 1) begin xr[i] = 0; xi[i] = 0; end
            xi[f] = amp;
            send(0, ALL1);
        end
        drain;

        // T2: a constant input gives one bin, exact at full scale with DFT/N
        for (i = 0; i < N; i = i + 1) begin xr[i] = FMIN; xi[i] = FMAX; end
        send(0, ALL1); drain;
        for (k = 0; k < N; k = k + 1) begin
            near(yr[k], k == 0 ? FMIN : 0, 0);
            near(yi[k], k == 0 ? FMAX : 0, 0);
        end

        // T3: a tone in bin f gives one line at f, and at N-f for the inverse
        tol = 2 + LOGN + (amp >> (TW-3)) * LOGN;
        for (f = 0; f < N; f = f + ((N > 64) ? N/8 + 3 : 1)) for (k = 0; k < 2; k = k + 1) begin
            for (i = 0; i < N; i = i + 1) begin
                ang = 6.283185307179586 * ((i*f) % N) / N;
                xr[i] = $rtoi($floor(amp * $cos(ang) + 0.5));
                xi[i] = $rtoi($floor(amp * $sin(ang) + 0.5));
            end
            send(k, ALL1); drain;
            for (i = 0; i < N; i = i + 1) begin
                near(yr[i], i == (k ? (N-f) % N : f) ? amp : 0, tol);
                near(yi[i], 0, tol);
            end
        end

        // T4: round trip. Forward without scaling, then inverse with 1/N
        if (W >= LOGN + 4) for (f = 0; f < 3; f = f + 1) begin
            amp = (1 << (W-2-LOGN));
            for (i = 0; i < N; i = i + 1) begin
                xr[i] = rnd(2*amp) - amp; xi[i] = rnd(2*amp) - amp;
                tr[i] = xr[i]; ti[i] = xi[i];
            end
            send(0, 0); drain;
            for (i = 0; i < N; i = i + 1) begin xr[i] = yr[i]; xi[i] = yi[i]; end
            send(1, ALL1); drain;
            tol = 2 + LOGN/2 + (amp >> (TW-3)) * LOGN;
            for (i = 0; i < N; i = i + 1) begin near(yr[i], tr[i], tol); near(yi[i], ti[i], tol); end
        end
        $display("  directed tests done: %0d checks, %0d errors", checks, errors);

        // T5: random frames, each with its own direction and scaling schedule,
        //     and random gaps on both sides
        sched_seen = 0;
        for (f = 0; f < FRAMES; f = f + 1) begin
            shape(rnd(9));
            e0 = (rnd(4) == 0) ? ALL1 : rnd(N);
            sched_seen[e0] = 1;
            send(rnd(2), e0);
            if (f % 5 == 4) begin
                case (rnd(5))
                    0: begin pv = 100; pr = 100; end
                    1: begin pv = 100; pr = 40;  end
                    2: begin pv = 40;  pr = 100; end
                    3: begin pv = 60;  pr = 60;  end
                    default: begin pv = 15; pr = 90; end
                endcase
                drain;
            end
        end
        drain;
        nsched = 0;
        for (i = 0; i < N; i = i + 1) nsched = nsched + sched_seen[i];

        // T6: reset in the middle of traffic leaves nothing behind
        for (f = 0; f < 12; f = f + 1) begin
            pv = 100; pr = 70;
            repeat (3) begin shape(0); send(rnd(2), rnd(N)); end
            repeat (1 + rnd(ARCH == 2 ? N*(LOGN+6)/2 : 5*N)) @(negedge clk);
            rst_n = 0; s_valid = 0; m_ready = 0;
            inq.delete(); exq.delete(); scnt = 0;
            repeat (2) @(negedge clk);
            checks = checks + 1;
            if (m_valid !== 0 || s_ready !== 0) fail("handshake high in reset");
            rst_n = 1;
            shape(0); send(rnd(2), ALL1);
            drain;
        end

        // T7: exact clock counts. One frame alone, then five back to back
        pv = 100; pr = 100;
        repeat (4) @(negedge clk);
        for (k = 1; k <= 5; k = k + 4) begin
            t_in = -1; t_out = -1; nout = 0; busy = 0;
            repeat (k) begin shape(0); send(0, ALL1); end
            drain;
            lat = (ARCH == 2) ? N + LOGN*(N/2 + 5) + 1 :
                  (N - 1) + 5*(LOGN-2) + 6 + (ARCH == 0 ? N + 1 : 0);
            per = (ARCH == 2) ? 2*N + 1 + LOGN*(N/2 + 5) : N;
            near(t_out - t_in, lat, 0);
            near(t_end - t_out, (k-1)*per + N - 1, 0);
            if (ARCH != 2) near(busy, 0, 0);
        end
        $display("  latency %0d clocks, one frame every %0d clocks", lat, per);

        // The tests above must really have happened
        if (seen_ovf == 0 || gaps == 0 || stalls == 0) fail("coverage hole");
        $display("  frames %0d, schedules %0d of %0d, clamped bins %0d, input gaps %0d, output stalls %0d",
                 frames_sent, nsched, N, seen_ovf, gaps, stalls);
        $display("RESULT arch=%0d N=%0d W=%0d TW=%0d RND=%0d MUL3=%0d: %0d checks, %0d errors",
                 ARCH, N, W, TW, RND, MUL3, checks, errors);
        if (fin != 0) begin $fclose(fin); $fclose(fout); end
        $finish;
    end
endmodule
