`timescale 1ns/1ps
// One detector with its own driver, reference model, scoreboard and monitors.
// The tests write whole images into a stimulus list. The reference model works
// on the stored image with the textbook 3x3 sums, and writes the expected
// output list before the first pixel is sent.
module sobel_env #(parameter DW = 8, MAXW = 64, YW = 12, ID = 0, FRAMES = 300) (input wire start, output reg done);
    localparam XW = $clog2(MAXW + 1), MAXH = 40, N = 1 << 18;
    localparam PMAX = (1 << DW) - 1;
    localparam CFGW = XW + YW + DW + 3 + 4;

    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    reg  [CFGW-1:0] cfg = 0;
    reg             s_valid = 0, s_user = 0, s_last = 0, m_ready = 0;
    reg  [DW-1:0]   s_data = 0;
    wire            s_ready, m_valid, m_user, m_last, m_edge;
    wire [DW-1:0]   m_data;
    wire [1:0]      m_dir;
    wire [2:0]      err;
    wire [XW-1:0]   cfg_w; wire [YW-1:0] cfg_h; wire [DW+2:0] cfg_thr; wire [1:0] cfg_shift; wire cfg_l1, cfg_bin;
    assign {cfg_w, cfg_h, cfg_thr, cfg_shift, cfg_l1, cfg_bin} = cfg;

    sobel_edge #(.DW(DW), .MAXW(MAXW), .YW(YW)) dut (.clk(clk), .rst_n(rst_n),
        .cfg_w(cfg_w), .cfg_h(cfg_h), .cfg_thr(cfg_thr), .cfg_shift(cfg_shift), .cfg_l1(cfg_l1), .cfg_bin(cfg_bin),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data), .s_user(s_user), .s_last(s_last),
        .m_valid(m_valid), .m_ready(m_ready), .m_data(m_data), .m_dir(m_dir), .m_edge(m_edge),
        .m_user(m_user), .m_last(m_last), .err(err));

    integer errors = 0, checks = 0;
    task fail(input [8*60-1:0] m); begin
        errors = errors + 1;
        if (errors <= 5) $display("  ERROR [env %0d] %0s, t=%0t", ID, m, $time);
        if ($test$plusargs("stop")) begin $display("*** TEST FAILED : stopped at the first error ***"); $finish; end
    end endtask

    // ---------------- lists ----------------
    reg [CFGW+DW+1:0] stim [0:N-1];                 // {cfg, data, user, last}
    reg [DW+4:0]      expd [0:N-1];                 // {data, dir, edge, user, last}
    integer ns = 0, ne = 0, si = 0, ei = 0;
    integer x_early = 0, x_line = 0, x_drop = 0, n_early = 0, n_line = 0, n_drop = 0;
    reg     model_active = 0;                       // last frame in the list is incomplete

    // ---------------- reference model ----------------
    integer img [0:MAXW*MAXH-1];
    integer iw, ih;
    function integer pix(input integer x, input integer y);
        integer u, v;
        begin
            u = x < 0 ? 0 : x >= iw ? iw - 1 : x;
            v = y < 0 ? 0 : y >= ih ? ih - 1 : y;
            pix = img[v*iw + u];
        end
    endfunction
    // coverage
    integer c_dir [0:3], c_sat = 0, c_edge = 0, c_noedge = 0, c_big = 0, c_overlap = 0, c_flush = 0, c_cut = 0,
            c_stall = 0, c_w1 = 0, c_h1 = 0, c_maxw = 0, c_resize = 0, c_part = 0, c_eq = 0;

    task model(input integer sent, input integer thr, input integer sh, input l1, input bin);
        integer x, y, i, j, gx, gy, k, a, b, s, need, dir, d, e;
        for (y = 0; y < ih; y = y + 1) for (x = 0; x < iw; x = x + 1) begin
            // A pixel can be computed once its lower right neighbour was sent.
            // Pixels of the last row only need the frame to be complete.
            need = (y == ih - 1) ? iw*ih : (y + 1)*iw + ((x == iw - 1) ? x : x + 1) + 1;
            if (sent >= need) begin
                gx = 0; gy = 0;
                for (j = -1; j <= 1; j = j + 1) for (i = -1; i <= 1; i = i + 1) begin
                    k = pix(x + i, y + j);
                    gx = gx + k * i * (j == 0 ? 2 : 1);
                    gy = gy + k * j * (i == 0 ? 2 : 1);
                end
                a = gx < 0 ? -gx : gx; b = gy < 0 ? -gy : gy;
                if (128*b <= 53*a)      dir = 0;
                else if (128*a <= 53*b) dir = 2;
                else                    dir = ((gx > 0) == (gy > 0)) ? 1 : 3;
                if (b > a) begin s = a; a = b; b = s; end
                if (l1) s = a + b;
                else begin s = a - a/8 + b/2; if (s < a) s = a; end
                e = (s >= thr);
                d = s >> sh;
                if (d > PMAX) begin d = PMAX; c_sat = c_sat + 1; end
                if (bin) d = e ? PMAX : 0;
                expd[ne] = {d[DW-1:0], dir[1:0], e[0], (x == 0 && y == 0), (x == iw - 1)};
                ne = ne + 1;
                c_dir[dir] = c_dir[dir] + 1;
                if (e) c_edge = c_edge + 1; else c_noedge = c_noedge + 1;
                if (s == thr) c_eq = c_eq + 1;
                if (s == 8*PMAX || (!l1 && a == 4*PMAX)) c_big = c_big + 1;
            end
        end
    endtask

    // ---------------- stimulus: one frame ----------------
    function [CFGW-1:0] rnd_cfg(input integer dummy); rnd_cfg = {$random, $random}; endfunction
    task frame(input integer w, input integer h, input integer kind, input integer thr, input integer sh,
               input l1, input bin, input integer sent, input integer badlast);
        integer x, y, i, p, q; reg last;
        begin
            iw = w; ih = h; p = $urandom % (w + h); q = $urandom & PMAX;
            for (y = 0; y < h; y = y + 1) for (x = 0; x < w; x = x + 1)
                case (kind)
                    0: img[y*w+x] = $urandom & PMAX;                         // noise
                    1: img[y*w+x] = ($urandom & 1) ? PMAX : 0;               // black and white noise
                    2: img[y*w+x] = q;                                       // flat
                    3: img[y*w+x] = (x >= p) ? PMAX : 0;                     // vertical edge
                    4: img[y*w+x] = (y >= p) ? 0 : PMAX;                     // horizontal edge
                    5: img[y*w+x] = (x + y >= p) ? PMAX : 0;                 // diagonals
                    6: img[y*w+x] = (x - y >= p - h) ? PMAX : 0;
                    7: img[y*w+x] = (x*5 + y*3 + p) & PMAX;                  // slope
                    8: img[y*w+x] = ((x ^ y) & 1) ? PMAX : 0;                // checkerboard
                    default: img[y*w+x] = (y*w + x == p) ? PMAX : 0;         // one bright pixel
                endcase
            if (model_active) x_early = x_early + 1;
            for (i = 0; i < sent; i = i + 1) begin
                last = (i % w == w - 1);
                if (i == badlast) begin last = !last; x_line = x_line + 1; end
                // settings are only valid with the first pixel, garbage otherwise
                stim[ns] = {i == 0 ? {w[XW-1:0], h[YW-1:0], thr[DW+2:0], sh[1:0], l1, bin} : rnd_cfg(0),
                            img[i][DW-1:0], i == 0, last};
                ns = ns + 1;
            end
            model(sent, thr, sh, l1, bin);
            model_active = (sent < w*h);
            if (sent < w*h) c_part = c_part + 1;
            if (w == 1) c_w1 = c_w1 + 1;
            if (h == 1) c_h1 = c_h1 + 1;
            if (w == MAXW) c_maxw = c_maxw + 1;
        end
    endtask
    // pixels that the detector must ignore: no frame, or a frame of illegal size
    // Without a start marker, pixels after a cut frame would simply continue it, so
    // there the first one always carries the marker of an illegal frame.
    task junk(input integer n, input want_sof);
        integer i;
        reg bad_sof;
        reg [XW-1:0] w; reg [YW-1:0] h;
        begin
            bad_sof = want_sof || model_active;
            for (i = 0; i < n; i = i + 1) begin
                w = 3; h = 3;
                case ($urandom % 3) 0: w = 0; 1: h = 0; default: w = MAXW + 1; endcase
                if (MAXW + 1 >= (1 << XW) && w == 0) h = 0;
                stim[ns] = {w, h, {(DW+7){1'b0}}, {DW{1'b1}}, bad_sof && i == 0, 1'b0};
                ns = ns + 1; x_drop = x_drop + 1;
            end
            if (bad_sof && model_active) begin x_early = x_early + 1; model_active = 0; end
        end
    endtask

    // ---------------- driver ----------------
    integer pv = 8, pr = 8;                         // chance out of 8 per clock
    reg holding = 0;
    task drive;                                     // called just after each clock edge
        begin
            if (!holding) begin
                if (si < ns && $urandom % 8 < pv) begin
                    {cfg, s_data, s_user, s_last} = stim[si]; s_valid = 1; holding = 1;
                end else begin
                    cfg = rnd_cfg(0); s_data = $random; s_user = $random; s_last = $random; s_valid = 0;
                end
            end
            m_ready = ($urandom % 8 < pr);
        end
    endtask

    // ---------------- monitors, sampled at the clock edge ----------------
    integer cyc = 0, blocked = 0, t_in0 = 0, t_inN = 0, t_out0 = 0, t_outN = 0, t_mark = 0;
    reg          was_stalled = 0;
    reg [DW+4:0] held = 0;
    wire [DW+4:0] mword = {m_data, m_dir, m_edge, m_user, m_last};
    always @(posedge clk) if (rst_n) begin
        cyc = cyc + 1;
        if (^{s_ready, m_valid, err} === 1'bx) fail("X on a control output");
        if (was_stalled && (!m_valid || mword !== held)) fail("output changed while it was waiting");
        was_stalled = m_valid && !m_ready; held = mword;
        if (was_stalled) c_stall = c_stall + 1;
        if (m_valid && m_ready) begin
            if (ei >= ne) fail("more output pixels than expected");
            else if (mword !== expd[ei]) begin
                if (errors < 5) $display("  ERROR detail: pixel %0d, got %h.%0d.%b user/last %b, expected %h.%0d.%b %b", ei,
                    m_data, m_dir, m_edge, {m_user, m_last}, expd[ei][5+:DW], expd[ei][4:3], expd[ei][2], expd[ei][1:0]);
                fail("wrong output pixel");
            end
            if (ei == 0) t_out0 = cyc;
            t_outN = cyc; ei = ei + 1; checks = checks + 1;
        end
        n_early = n_early + err[0]; n_line = n_line + err[1]; n_drop = n_drop + err[2];
        if (s_valid && !s_ready) blocked = blocked + 1;
        if (s_valid && s_ready) begin
            if (si == 0) t_in0 = cyc;
            if (si == iw + 1) t_mark = cyc;
            t_inN = cyc; si = si + 1;
        end
        if (dut.u_ctrl.start) begin
            if (dut.u_ctrl.cut) c_cut = c_cut + 1; else c_flush = c_flush + 1;
            if (s_valid && s_user && dut.u_ctrl.resize) c_resize = c_resize + 1;
        end
        if (dut.u_ctrl.sof && dut.u_ctrl.tail) c_overlap = c_overlap + 1;
        if (s_valid && s_ready) holding <= #1 0;
    end
    always @(posedge clk) #2 if (rst_n) drive;

    // ---------------- run the lists ----------------
    task clear; begin
        ns = 0; ne = 0; si = 0; ei = 0; blocked = 0; model_active = 0;
        x_early = 0; x_line = 0; x_drop = 0; n_early = 0; n_line = 0; n_drop = 0;
    end endtask
    integer guard;
    task run(input integer pv_, input integer pr_);
        begin
            pv = pv_; pr = pr_; guard = 0;
            while ((si < ns || ei < ne) && guard < 40*(ns + 4*MAXW) + 1000) begin @(negedge clk); guard = guard + 1; end
            repeat (3*MAXW + 40) @(negedge clk);    // nothing more may come out
            if (si != ns) fail("input stuck");
            if (ei != ne) fail("output pixels missing");
            if (n_early != x_early) fail("early start of frame: wrong error count");
            if (n_line  != x_line)  fail("line length: wrong error count");
            if (n_drop  != x_drop)  fail("dropped pixels: wrong error count");
            checks = checks + 5;
        end
    endtask
    task reset; begin
        @(negedge clk) rst_n = 0; s_valid = 0; holding = 0; clear; was_stalled = 0;
        repeat (3) @(negedge clk); if (m_valid) fail("m_valid during reset"); rst_n = 1;
    end endtask

    function integer rthr(input integer d);
        case ($urandom % 6) 0: rthr = 0; 1: rthr = 8*PMAX; 2: rthr = 4*PMAX; default: rthr = $urandom % (4*PMAX); endcase
    endfunction
    integer f, w, h, w0, h0, r, tot, nf;
    task random_frame(input integer full);
        begin
            if ($urandom % 3 != 0 || w0 == 0) begin
                w0 = 1 + $urandom % (MAXW < 12 ? MAXW : 12); h0 = 1 + $urandom % 8;
                if ($urandom % 12 == 0) begin w0 = MAXW; h0 = 1 + $urandom % 5; end
            end
            tot = w0*h0;
            frame(w0, h0, $urandom % 10, rthr(0), $urandom % 4, $urandom, $urandom % 4 == 0,
                  (full || $urandom % 3) ? tot : 1 + $urandom % tot, full ? -1 : $urandom % (4*tot));
            if (!full && $urandom % 4 == 0) junk(1 + $urandom % 6, $urandom);
        end
    endtask

    initial begin
        done = 0; w0 = 0; nf = $test$plusargs("quick") ? FRAMES/5 : FRAMES; for (f = 0; f < 4; f = f + 1) c_dir[f] = 0;
        wait (start); reset;

        // T1: one small frame, then two frames back to back, then idle
        frame(6 > MAXW ? MAXW : 6, 4, 5, 100, 2, 0, 0, (6 > MAXW ? MAXW : 6)*4, -1); run(8, 8); clear;
        // T2: every image type in a normal size, both strength formulas
        for (f = 0; f < 20; f = f + 1) frame(MAXW < 9 ? MAXW : 9, 7, f % 10, 2*PMAX, 2, f >= 10, 0, (MAXW < 9 ? MAXW : 9)*7, -1);
        run(8, 8); clear;

        // T3: exact speed. Equal sizes: the input is never blocked and there is
        // one output per clock without a gap, also from frame to frame.
        w = MAXW; h = 9;
        for (f = 0; f < 4; f = f + 1) frame(w, h, 0, PMAX, 2, 0, 0, w*h, -1);
        run(8, 8);
        checks = checks + 5;
        if (blocked != 0)                  fail("input blocked at full speed");
        if (t_inN - t_in0 != 4*w*h - 1)    fail("input not one pixel per clock");
        if (t_outN - t_out0 != 4*w*h - 1)  fail("output not one pixel per clock");
        if (t_out0 - t_mark != 8)          fail("latency is not 8 clocks after the lower right neighbour");
        // the last line only waits for the W flush columns
        if (t_outN - t_inN != w + 9)       fail("last line not flushed at once");
        clear;
        // a new size costs exactly one flushed line
        frame(w, 3, 0, PMAX, 2, 0, 0, w*3, -1); frame(w - 1, 3, 0, PMAX, 2, 0, 0, (w-1)*3, -1);
        run(8, 8); checks = checks + 1;
        if (blocked != w) fail("size change does not cost W clocks");
        clear;

        // T4: every size from 1x1 up to 7x5, alone and in pairs
        for (w = 1; w <= 7 && w <= MAXW; w = w + 1) for (h = 1; h <= 5; h = h + 1) begin
            for (r = 0; r < 3; r = r + 1) frame(w, h, r == 2 ? 1 : 0, rthr(0), r, r, 0, w*h, -1);
        end
        run(8, 8); clear;

        // T5: a frame cut after every possible number of pixels. The complete
        // frame before it and the one after it must not be damaged.
        for (r = 0; r < 2; r = r + 1) begin
            w = MAXW < 5 ? MAXW : 5; h = 4;
            for (f = 1; f < w*h; f = f + 1) begin
                frame(w, h, 0, rthr(0), 1, 0, 0, w*h, -1);
                frame(w, h, 0, rthr(0), 1, 1, 0, f, -1);
                if (r) frame(w - 1, h, 0, rthr(0), 1, 0, 0, (w-1)*h, -1);
            end
            frame(w, h, 0, 5, 1, 0, 0, w*h, -1);
            run(8, r ? 5 : 8); clear;
        end

        // T6: random frames, all mixes of input and output speed
        for (r = 0; r < 9; r = r + 1) begin
            for (f = 0; f < nf; f = f + 1) random_frame(1);
            run(r % 3 == 0 ? 8 : r % 3 == 1 ? 5 : 1, r / 3 == 0 ? 8 : r / 3 == 1 ? 4 : 1); clear;
        end
        // T7: the same with cut frames, wrong line ends and stray pixels
        for (r = 0; r < 9; r = r + 1) begin
            for (f = 0; f < nf; f = f + 1) random_frame(0);
            random_frame(1);
            run(r % 3 == 0 ? 8 : r % 3 == 1 ? 5 : 1, r / 3 == 0 ? 8 : r / 3 == 1 ? 4 : 1); clear;
        end

        // T8: reset at random moments
        for (r = 0; r < 20; r = r + 1) begin
            for (f = 0; f < 5; f = f + 1) random_frame(1);
            pv = 7; pr = 6; repeat ($urandom % 150) @(negedge clk);
            reset;
            random_frame(1); run(8, 8); clear;
        end

        if (c_dir[0] == 0 || c_dir[1] == 0 || c_dir[2] == 0 || c_dir[3] == 0 || c_sat == 0 || c_edge == 0 || c_noedge == 0 ||
            c_big == 0 || c_overlap == 0 || c_flush == 0 || c_cut == 0 || c_stall == 0 || c_w1 == 0 || c_h1 == 0 ||
            c_maxw == 0 || c_resize == 0 || c_part == 0 || c_eq == 0) fail("coverage hole");
        $display("[env %0d] %2d-bit pixels, lines up to %3d : %7d checks, %0d errors", ID, DW, MAXW, checks, errors);
        $display("        directions %0d/%0d/%0d/%0d, saturated %0d, full scale %0d, strength = threshold %0d", c_dir[0], c_dir[1], c_dir[2], c_dir[3], c_sat, c_big, c_eq);
        $display("        frames joined %0d, flushed %0d (%0d for a new size, %0d after a cut), cut %0d, W=1 %0d, H=1 %0d, stalls %0d",
                 c_overlap, c_flush + c_cut, c_resize, c_cut, c_part, c_w1, c_h1, c_stall);
        done = 1;
    end
endmodule
