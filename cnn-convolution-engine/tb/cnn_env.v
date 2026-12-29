// Test environment for one configuration of conv_engine.
// The reference model stores the whole image and evaluates the convolution
// formula directly, one output at a time. It shares no structure with the RTL.
`timescale 1ns/1ps
module cnn_env #(
    parameter PO = 4, MAXCIN = 32, MAXCOUT = 32, LBD = 1024, WDEPTH = 256, PLD = 512,
    parameter SEED = 1, NRAND = 100, WAVE = 0
) (
    input  wire    go,
    output reg     finished,
    output integer checks,
    output integer errors
);
    localparam DIMW = 12;
    localparam CW = $clog2(MAXCIN+1), OW = $clog2(MAXCOUT+1), WA = $clog2(WDEPTH);
    localparam LNW = (PO > 1) ? $clog2(PO) : 1, OA = (MAXCOUT > 1) ? $clog2(MAXCOUT) : 1;
    localparam MAXPIX = 8192;
    localparam LIM = 60;            // largest channel count that the model arrays hold

    reg clk = 0, rst_n = 0;
    initial finished = 0;
    initial begin       // the clock runs only while this environment has work
        wait (go);
        while (!finished) #5 clk = ~clk;
    end

    reg             start = 0;
    wire            busy, done;
    wire [1:0]      err;
    reg  [DIMW-1:0] cfg_w, cfg_h;
    reg  [CW-1:0]   cfg_cin;
    reg  [OW-1:0]   cfg_cout;
    reg             cfg_pad, cfg_stride2, cfg_dw, cfg_pool;
    reg  signed [7:0] cfg_zp_in, cfg_zp_out, cfg_act_min, cfg_act_max;
    reg             wt_we = 0, q_we = 0;
    reg  [LNW-1:0]  wt_lane;
    reg  [WA-1:0]   wt_addr;
    reg  [71:0]     wt_data;
    reg  [OA-1:0]   q_addr;
    reg  [53:0]     q_data;
    reg             s_valid = 0, s_last = 0, m_ready = 0;
    wire            s_ready, m_valid, m_last;
    reg  signed [7:0] s_data;
    wire signed [7:0] m_data;

    conv_engine #(.PO(PO), .MAXCIN(MAXCIN), .MAXCOUT(MAXCOUT), .LBD(LBD), .WDEPTH(WDEPTH),
                  .PLD(PLD), .DIMW(DIMW)) dut (
        .clk(clk), .rst_n(rst_n), .start(start), .busy(busy), .done(done), .err(err),
        .cfg_w(cfg_w), .cfg_h(cfg_h), .cfg_cin(cfg_cin), .cfg_cout(cfg_cout), .cfg_pad(cfg_pad),
        .cfg_stride2(cfg_stride2), .cfg_dw(cfg_dw), .cfg_pool(cfg_pool), .cfg_zp_in(cfg_zp_in),
        .cfg_zp_out(cfg_zp_out), .cfg_act_min(cfg_act_min), .cfg_act_max(cfg_act_max),
        .wt_we(wt_we), .wt_lane(wt_lane), .wt_addr(wt_addr), .wt_data(wt_data),
        .q_we(q_we), .q_addr(q_addr), .q_data(q_data),
        .s_valid(s_valid), .s_ready(s_ready), .s_data(s_data), .s_last(s_last),
        .m_valid(m_valid), .m_ready(m_ready), .m_data(m_data), .m_last(m_last));

    // ---------------------------------------------------------------- helpers
    // Own generator (xorshift), so that every simulator runs the same tests
    reg [31:0] seed = 32'h9E3779B9 * SEED;
    function [31:0] r32(input integer dummy);
        begin
            seed = seed ^ (seed << 13);
            seed = seed ^ (seed >> 17);
            seed = seed ^ (seed << 5);
            r32  = seed;
        end
    endfunction
    function integer rnd(input integer lo, input integer hi);   // lo..hi
        rnd = lo + $signed((r32(0) >> 4) % (hi - lo + 1));
    endfunction
    function integer byte_rnd(input integer mode);              // mode 1: mostly extremes
        byte_rnd = (mode == 1 && rnd(0, 3) != 0) ? (rnd(0, 1) ? 127 : -128) : rnd(-128, 127);
    endfunction
    task check(input ok, input [8*48-1:0] what);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                if (errors < 15)
                    $display("  ERROR PO=%0d t=%0t: %0s (w%0d h%0d ci%0d co%0d pad%0d s2%0d dw%0d pool%0d)",
                        PO, $time, what, W, H, CI, CO, PAD, S2, DW, PL);
            end
        end
    endtask

    // ------------------------------------------------------- current test case
    integer W, H, CI, CO, PAD, S2, DW, PL, ZI, ZO, AMIN, AMAX, OWD, OHT, NEXP, NIN;
    integer img  [0:MAXPIX-1];                  // [(y*W + x)*CI + c]
    integer wgt  [0:LIM*LIM*9-1];               // [(co*CI + ci)*9 + 3*row + col]
    integer bias [0:LIM-1];
    integer mult [0:LIM-1];
    integer shft [0:LIM-1];
    integer conv [0:MAXPIX-1];
    integer expv [0:MAXPIX-1];
    integer pct_in = 100, pct_out = 100, stray = 0, badlast = -1;
    integer cover_mode [0:15];
    integer n_low = 0, n_mid = 0, n_high = 0;
    integer cyc = 0, t_start, t_first, t_done;
    always @(posedge clk) cyc = cyc + 1;

    task reference;
        integer x, y, o, c, r, k, yy, xx, st, m;
        reg signed [63:0] a, v;
        begin
            st  = S2 ? 2 : 1;
            OWD = (W + 2*PAD - 3) / st + 1;
            OHT = (H + 2*PAD - 3) / st + 1;
            for (y = 0; y < OHT; y = y + 1) for (x = 0; x < OWD; x = x + 1)
            for (o = 0; o < CO; o = o + 1) begin
                a = bias[o];
                for (c = 0; c < CI; c = c + 1) if (!DW || c == o)
                    for (r = 0; r < 3; r = r + 1) for (k = 0; k < 3; k = k + 1) begin
                        yy = y*st - PAD + r;
                        xx = x*st - PAD + k;
                        if (yy >= 0 && yy < H && xx >= 0 && xx < W)
                            a = a + wgt[(DW ? o : o*CI + c)*9 + 3*r + k] * (img[(yy*W + xx)*CI + c] - ZI);
                    end
                a = a * mult[o];
                if (shft[o] > 0) a = (a + (64'sd1 <<< (shft[o] - 1))) >>> shft[o];
                v = a + ZO;
                if (v < AMIN)      begin v = AMIN; n_low  = n_low + 1; end
                else if (v > AMAX) begin v = AMAX; n_high = n_high + 1; end
                else               n_mid = n_mid + 1;
                conv[(y*OWD + x)*CO + o] = v;
            end
            NEXP = 0;
            if (!PL) begin
                NEXP = OWD*OHT*CO;
                for (x = 0; x < NEXP; x = x + 1) expv[x] = conv[x];
            end else
                for (y = 0; y < OHT/2; y = y + 1) for (x = 0; x < OWD/2; x = x + 1)
                for (o = 0; o < CO; o = o + 1) begin
                    m = -999;
                    for (r = 0; r < 2; r = r + 1) for (k = 0; k < 2; k = k + 1)
                        if (conv[((2*y+r)*OWD + 2*x+k)*CO + o] > m) m = conv[((2*y+r)*OWD + 2*x+k)*CO + o];
                    expv[NEXP] = m;
                    NEXP = NEXP + 1;
                end
        end
    endtask

    // Clocks from start to done when nobody waits. An independent timing model:
    // it follows whole columns and windows, not registers.
    function integer predict(input integer dummy);
        integer x, y, nx, ny, st, p, tp, tk, t0, e, left, n, sl, lastiss, lastn;
        begin
            st = S2 ? 2 : 1;
            nx = W + ((PAD && (!S2 || W % 2)) ? 1 : 0);
            ny = H + ((PAD && (!S2 || H % 2)) ? 1 : 0);
            p = 0; left = CO; lastn = 0; sl = 0;
            while (left > 0) begin                          // clocks per window
                n = DW ? 1 : (left > PO ? PO : left);
                sl = DW ? 1 : (n > CI ? n : CI);
                p = p + sl; left = left - n; lastn = n;
            end
            tp = -1; tk = 0; e = 0; lastiss = 0;
            for (y = 0; y < ny; y = y + 1) for (x = 0; x < nx; x = x + 1) begin
                t0 = (tp + 1 > tk) ? tp + 1 : tk;
                tp = t0 + (x == W ? 0 : CI - 1);
                tk = (tp + 1 > e) ? tp + 1 : e;
                if (x >= 2 - PAD && y >= 2 - PAD && (x - 2 + PAD) % st == 0 && (y - 2 + PAD) % st == 0) begin
                    e = tk + p;
                    lastiss = e - sl + (DW ? 1 : CI) + lastn;
                end
            end
            // Fixed pipeline delays. A last value that pooling drops leaves one clock earlier.
            lastiss = lastiss + 18 - ((PL && (OWD % 2 || OHT % 2)) ? 1 : 0);
            predict = 8 + (lastiss > tk + 1 ? lastiss : tk + 1);
        end
    endfunction

    // ------------------------------------------------------------- generation
    task random_case(input integer maxw, input integer maxc);
        integer lim;
        begin
            PAD = rnd(0,1); S2 = rnd(0,1); DW = (rnd(0,3) == 0); PL = (rnd(0,2) == 0);
            CI = rnd(1, maxc < MAXCIN ? maxc : MAXCIN);
            CO = rnd(1, maxc < MAXCOUT ? maxc : MAXCOUT);
            if (DW) begin if (CO < CI) CI = CO; CO = CI; end
            lim = LBD / CI; if (lim > maxw) lim = maxw;
            W = rnd(PAD ? 1 : 3, lim);
            H = rnd(PAD ? 1 : 3, maxw);
            fix_case;
            random_data(rnd(0, 5) == 0, rnd(0, 4) == 0);
        end
    endtask
    task fix_case;      // make the case legal
        integer a, b;
        begin
            while (!DW && ((CO + PO - 1) / PO) * CI > WDEPTH) CO = CO - 1;
            a = (W + 2*PAD - 3) / (S2+1) + 1;
            b = (H + 2*PAD - 3) / (S2+1) + 1;
            if (a < 2 || b < 2 || (a/2)*CO > PLD) PL = 0;
        end
    endtask
    task random_data(input integer extreme, input integer wild);
        integer i, l2;
        begin
            ZI = rnd(-128,127); ZO = rnd(-128,127);
            if (extreme) begin ZI = rnd(0,1) ? 127 : -128; end
            AMIN = rnd(0,1) ? ZO : -128;                    // ReLU or none
            AMAX = 127;
            if (rnd(0,3) == 0) begin AMIN = rnd(-128,127); AMAX = rnd(AMIN,127); end
            NIN = W*H*CI;
            for (i = 0; i < NIN; i = i + 1) img[i] = byte_rnd(extreme);
            for (i = 0; i < CI*(DW ? 1 : CO)*9; i = i + 1) wgt[i] = byte_rnd(extreme);
            l2 = $clog2((DW ? 1 : CI)*9 + 1) / 2 + 12;      // typical size of the sum
            for (i = 0; i < CO; i = i + 1) begin
                bias[i] = $signed(r32(0)) >>> (32 - l2);
                mult[i] = rnd(32768, 65535);
                shft[i] = 16 + l2 - 7 + rnd(-1, 2);
                if (wild) begin
                    bias[i] = rnd(0,1) ? 2047483647 : -2047483647;      // 100 million below the limit
                    mult[i] = rnd(0, 65535);
                    shft[i] = rnd(0, 63);
                    if (rnd(0,1)) shft[i] = rnd(37, 40);
                end
            end
        end
    endtask

    // ----------------------------------------------------------------- driving
    task junk_cfg;
        begin
            {cfg_w, cfg_h} = r32(0); {cfg_cin, cfg_cout} = r32(0);
            {cfg_pad, cfg_stride2, cfg_dw, cfg_pool} = r32(0);
            {cfg_zp_in, cfg_zp_out, cfg_act_min, cfg_act_max} = r32(0);
        end
    endtask
    task set_cfg;
        begin
            cfg_w = W; cfg_h = H; cfg_cin = CI; cfg_cout = CO; cfg_pad = PAD; cfg_stride2 = S2;
            cfg_dw = DW; cfg_pool = PL; cfg_zp_in = ZI; cfg_zp_out = ZO; cfg_act_min = AMIN; cfg_act_max = AMAX;
        end
    endtask
    task load_weights;
        integer o, c, k;
        begin
            for (o = 0; o < (DW ? 1 : CO); o = o + 1) for (c = 0; c < CI; c = c + 1) begin
                @(negedge clk);
                wt_we = 1; wt_lane = o % PO; wt_addr = (o / PO) * CI + c;
                for (k = 0; k < 9; k = k + 1) wt_data[8*k +: 8] = wgt[(o*CI + c)*9 + k];
            end
            @(negedge clk); wt_we = 0; wt_data = 72'hx;
            for (o = 0; o < CO; o = o + 1) begin
                q_we = 1; q_addr = o; q_data = {shft[o][5:0], mult[o][15:0], bias[o]};
                @(negedge clk);
            end
            q_we = 0; q_data = 54'hx;
        end
    endtask

    integer ip, op;
    reg running = 0;
    // Input driver. While s_valid is low the data lines carry garbage.
    task feed(input integer n);
        begin
            ip = 0;
            while (ip < n && !cut) begin
                @(negedge clk);
                if (!(s_valid && !took)) begin
                    s_valid = (rnd(1,100) <= pct_in);
                    s_data  = s_valid ? img[ip] : r32(0);
                    s_last  = s_valid ? (ip == NIN-1) ^ (ip == badlast) : r32(0);
                end
                @(posedge clk);
                took = s_valid && s_ready;
                if (took) begin
                    if (ip == 0) t_first = cyc;
                    ip = ip + 1;
                end
            end
            @(negedge clk); s_valid = 0; took = 0;
        end
    endtask
    reg took = 0, cut = 0;

    // Output side and permanent monitors
    reg       p_wait = 0;
    reg [8:0] p_m;
    always @(negedge clk) m_ready = (rnd(1,100) <= pct_out);
    always @(posedge clk) if (rst_n) begin
        if (^{m_valid, s_ready, busy, done, err} === 1'bx) check(0, "X on a control output");
        if (p_wait) check(m_valid && {m_last, m_data} === p_m, "output changed while waiting");
        p_wait = m_valid && !m_ready;
        p_m    = {m_last, m_data};
        if (m_valid && m_ready) begin
            if (!running || op >= NEXP) check(0, "extra output");
            else begin
                check(m_data === expv[op][7:0], "wrong value");
                check(m_last === (op == NEXP-1), "m_last");
            end
            op = op + 1;
        end
        if (s_ready && !busy) check(0, "s_ready while idle");
        // credit flow control must make these impossible
        if (dut.u_fifo.wr && (dut.u_fifo.wp - dut.u_fifo.rp) == dut.FD) check(0, "FIFO overflow");
        if (dut.land && dut.ser_n > 1) check(0, "results overwritten");
    end else p_wait = 0;
    // Stray writes during a run must be ignored
    always @(negedge clk) if (stray && running && busy) begin
        wt_we = rnd(0,1); wt_lane = r32(0); wt_addr = rnd(0, 7); wt_data = {3{r32(0)}};
        q_we  = rnd(0,1); q_addr = rnd(0, CO-1); q_data = {2{r32(0)}};
        start = rnd(0,1);
    end

    task launch;
        begin
            @(negedge clk);
            set_cfg; start = 1; op = 0;
            @(posedge clk); t_start = cyc;
            #1 running = 1;
            check(busy, "busy after start");
            @(negedge clk); start = 0; junk_cfg;
        end
    endtask
    task run_case(input integer load);
        integer guard;
        begin
            reference;
            if (load) load_weights;
            launch;
            fork
                feed(NIN);
                begin
                    guard = 0;
                    while (!done && guard < 100000) begin @(posedge clk); #1 guard = guard + 1; end
                    t_done = cyc;
                    if (!done) begin
                        check(0, "engine hangs");
                        $display("TEST FAILED");
                        $finish;
                    end
                    check(ip == NIN, "done before all input was read");
                end
            join
            running = 0;
            #1 start = 0; wt_we = 0; q_we = 0;
            check(op == NEXP, "number of outputs");
            check(err === {badlast >= 0, 1'b0}, "err flags");
            cover_mode[{PAD[0], S2[0], DW[0], PL[0]}] = cover_mode[{PAD[0], S2[0], DW[0], PL[0]}] + 1;
        end
    endtask
    task rejected(input [8*48-1:0] what);
        integer g;
        begin
            NEXP = 0;
            launch;
            g = 0;
            while (!done && g < 50) begin
                @(posedge clk); #1 g = g + 1;
                if (s_ready) check(0, "input taken for illegal settings");
            end
            check(done && err === 2'b01 && !busy, what);
            running = 0;
        end
    endtask

    task simple(input integer w0, h0, ci0, co0, pad0, s20, dw0, pl0);
        begin
            W = w0; H = h0; CI = ci0; CO = co0; PAD = pad0; S2 = s20; DW = dw0; PL = pl0;
            random_data(0, 0);
        end
    endtask

    // ------------------------------------------------------------------- tests
    integer i, j, n, macs, e0;
    initial begin
        checks = 0; errors = 0; op = 0; NEXP = 0; took = 0;
        for (i = 0; i < 16; i = i + 1) cover_mode[i] = 0;
        junk_cfg;
        wait (go);
        repeat (3) @(negedge clk);
        rst_n = 1;

        // One small layer for the waveform in the README
        simple(4, 3, MAXCIN < 3 ? MAXCIN : 3, MAXCOUT < 6 ? MAXCOUT : 6, 1, 0, 0, 0);
        run_case(1);
        // T1: one weight = 1 at every kernel position, plain scale 1: the output is a shifted image
        for (i = 0; i < 9; i = i + 1) begin
            simple(5, 4, MAXCIN > 1 ? 2 : 1, MAXCOUT > 1 ? 2 : 1, 1, 0, 0, 0);
            for (j = 0; j < CI*CO*9; j = j + 1) wgt[j] = 0;
            for (j = 0; j < CO; j = j + 1) begin
                wgt[(j*CI + (j % CI))*9 + i] = 1;
                bias[j] = 0; mult[j] = 1; shft[j] = 0;
            end
            ZI = 0; ZO = 0; AMIN = -128; AMAX = 127;
            run_case(1);
        end
        // T2: largest possible sums, both signs, and rounding at exact halves
        for (i = 0; i < 4; i = i + 1) begin
            simple(3, 3, MAXCIN < WDEPTH ? MAXCIN : WDEPTH, 1, 0, 0, 0, 0);
            if (W*CI <= LBD) begin
                ZI = i[0] ? 127 : -128;
                for (j = 0; j < NIN; j = j + 1) img[j] = i[0] ? -128 : 127;
                for (j = 0; j < CI*9; j = j + 1) wgt[j] = i[1] ? -128 : 127;
                bias[0] = 0; mult[0] = 65535; shft[0] = 16 + $clog2(CI*9*255*128) - 6; ZO = 0; AMIN = -128; AMAX = 127;
                run_case(1);
            end
        end
        for (i = -12; i <= 12; i = i + 1) begin
            simple(3, 3, 1, 1, 0, 0, 0, 0);
            for (j = 0; j < 9; j = j + 1) wgt[j] = 0;
            bias[0] = i; mult[0] = 1; shft[0] = 1 + (i & 1); ZO = 3; AMIN = -128; AMAX = 127;
            run_case(1);
        end
        // T3: every size from 1x1 to 7x7 with every mode
        for (i = 1; i <= 7; i = i + 1) for (j = 1; j <= 7; j = j + 1)
            for (n = 0; n < 16; n = n + 1) if (n[0] || (i > 2 && j > 2)) begin
                simple(i, j, 1 + (i + n) % (MAXCIN < 3 ? MAXCIN : 3), 1 + (j + n) % (MAXCOUT < 5 ? MAXCOUT : 5),
                       n[0], n[1], n[2], n[3]);
                if (DW) begin if (CO < CI) CI = CO; CO = CI; end
                if (W*CI > LBD) CI = 1;
                if (DW) CO = CI;
                fix_case; random_data(0, 0);
                run_case(1);
            end
        // Pool memory full, with an odd last column that must not wrap around in it
        for (i = 1; i <= MAXCOUT; i = i + 1) begin
            j = PLD / i;
            if (j > (LBD - 1) / 2) j = (LBD - 1) / 2;
            if (j <= 20 && (i + PO - 1) / PO <= WDEPTH) begin
                simple(2*j + 1, 4, 1, i, 1, 0, 0, 1);
                run_case(1);
            end
        end
        // T4: exact clock count when nobody waits
        for (i = 0; i < NRAND; i = i + 1) begin
            random_case(9, 20);
            run_case(1);
            n = predict(0);
            check(t_done - t_start == n, "clock count");
            if (t_done - t_start != n && errors < 15) $display("    measured %0d, predicted %0d", t_done - t_start, n);
        end
        // T5: random cases at nine speeds
        for (i = 0; i < 2*NRAND; i = i + 1) begin
            case (i % 3) 0: pct_in = 100; 1: pct_in = 50; default: pct_in = 8; endcase
            case ((i / 3) % 3) 0: pct_out = 100; 1: pct_out = 50; default: pct_out = 8; endcase
            stray = i[0];
            random_case(8, 16);
            run_case(1);
        end
        pct_in = 100; pct_out = 100; stray = 0;
        // T6: weights stay loaded: three images in a row with one set
        simple(6, 5, MAXCIN < 4 ? MAXCIN : 4, MAXCOUT < 4 ? MAXCOUT : 4, 1, 0, 0, 0);
        for (i = 0; i < 3; i = i + 1) begin
            for (j = 0; j < NIN; j = j + 1) img[j] = rnd(-128,127);
            run_case(i == 0);
        end
        // T7: misplaced s_last is reported, the result is still right
        badlast = NIN - 1; run_case(0);
        badlast = 3;       run_case(0);
        badlast = -1;      run_case(0);
        // T8: illegal settings are refused, the next image is right
        simple(6, 5, 1, 1, 1, 0, 0, 0); load_weights;
        W = 0;                       rejected("w = 0");               W = 6;
        H = 0;                       rejected("h = 0");               H = 5;
        CI = 0;                      rejected("cin = 0");             CI = 1;
        CO = 0;                      rejected("cout = 0");            CO = 1;
        PAD = 0; W = 2;              rejected("w = 2, no padding");   W = 6;
        H = 2;                       rejected("h = 2, no padding");   H = 5; PAD = 1;
        W = LBD + 1;                 rejected("line memory too small"); W = 6;
        W = 1; PL = 1;               rejected("pooling a 1-wide output"); W = 6;
        H = 1;                       rejected("pooling a 1-high output"); H = 5; PL = 0;
        if (2*PLD + 2 <= LBD) begin W = 2*PLD + 2; PL = 1; rejected("pool memory too small"); W = 6; PL = 0; end
        if ((1 << CW) - 1 > MAXCIN) begin CI = MAXCIN + 1; rejected("cin too large"); CI = 1; end
        if ((1 << OW) - 1 > MAXCOUT) begin CO = MAXCOUT + 1; rejected("cout too large"); CO = 1; end
        if (MAXCOUT > 1) begin DW = 1; CO = 2; rejected("depthwise with cin != cout"); DW = 0; CO = 1; end
        if (((MAXCOUT + PO - 1) / PO) * MAXCIN > WDEPTH) begin
            W = 3; CI = MAXCIN; CO = MAXCOUT;
            if (W*CI <= LBD) rejected("weight memory too small");
        end
        simple(6, 5, 1, 1, 1, 0, 0, 0); run_case(1);
        // T9: reset at random moments
        for (i = 0; i < NRAND/4 + 5; i = i + 1) begin
            random_case(6, 8);
            reference; load_weights; launch;
            n = rnd(0, 300);
            fork
                feed(NIN);
                begin repeat (n) @(negedge clk); cut = 1; end
            join
            #1 cut = 0; rst_n = 0; running = 0; s_valid = 0; took = 0;
            #1 check(!busy && !m_valid && !s_ready && !done, "outputs in reset");
            repeat (2) @(negedge clk);
            rst_n = 1;
            if (i[0]) random_case(6, 8);
            run_case(1);
        end
        // Coverage: every mode ran, and results fell below, inside and above the limits
        for (i = 0; i < 16; i = i + 1)
            check(cover_mode[i] > 0, "mode never tested");
        check(n_low > 100 && n_mid > 100 && n_high > 100, "clamp coverage");
        $display("PO=%0d cin<=%0d cout<=%0d: %0d checks, %0d errors | results below/inside/above the limits: %0d/%0d/%0d",
                 PO, MAXCIN, MAXCOUT, checks, errors, n_low, n_mid, n_high);
        finished = 1;
    end

endmodule
