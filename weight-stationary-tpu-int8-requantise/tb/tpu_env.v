`timescale 1ns/1ps
// One TPU configuration with driver, reference model and monitors.
// The reference model knows nothing about tiles in flight, skew or weight registers: it is the
// matrix formula in nested loops, applied to a byte-by-byte copy of the memories.
module tpu_env #(
    parameter N = 8, parameter FAST = 1, parameter UAW = 8, parameter WAW = 9,
    parameter QAW = 5, parameter MAW = 6, parameter BW = 6
);
    localparam UD = 1 << UAW, WD = 1 << WAW, QD = 1 << QAW, MD = 1 << MAW;
    localparam TP = (FAST != 0) ? N : 2*N - 1;      // clocks to replace the weights
    localparam SCR = 8;                             // top words of the buffer: background host traffic

    reg clk = 0, rst_n = 0;
    reg on = 0;                     // no clock before and after the tests of this configuration
    initial begin wait (on); while (on) #5 clk = ~clk; end

    reg              t_we = 0, t_re = 0, wt_we = 0, q_we = 0, cmd_valid = 0;
    reg  [UAW-1:0]   t_wa = 0, t_ra = 0;
    reg  [8*N-1:0]   t_wd = 0, wt_wd = 0;
    reg  [WAW-1:0]   wt_wa = 0;
    reg  [QAW-1:0]   q_wa = 0;
    reg  [$clog2(N)-1:0] q_wcol = 0;
    reg  [53:0]      q_wd = 0;
    reg  [UAW-1:0]   c_in = 0, c_out = 0;
    reg  [WAW-1:0]   c_wt = 0;
    reg  [QAW-1:0]   c_q = 0;
    reg  [MAW:0]     c_m = 0;
    reg  [BW-1:0]    c_kb = 0, c_pb = 0;
    reg  [7:0]       c_zp = 0, c_lo = 0, c_hi = 0;
    wire             wready, rready, rvalid, cmd_ready, busy, done, err;
    wire [8*N-1:0]   rdata;

    // background host traffic during runs
    reg              bg = 0, b_we = 0, b_re = 0;
    reg  [UAW-1:0]   b_wa = 0, b_ra = 0;
    reg  [8*N-1:0]   b_wd = 0;

    tpu_top #(.N(N), .FAST(FAST), .UAW(UAW), .WAW(WAW), .QAW(QAW), .MAW(MAW), .BW(BW)) dut (
        .clk(clk), .rst_n(rst_n),
        .ub_we(bg ? b_we : t_we), .ub_wready(wready), .ub_waddr(bg ? b_wa : t_wa), .ub_wdata(bg ? b_wd : t_wd),
        .ub_re(bg ? b_re : t_re), .ub_rready(rready), .ub_raddr(bg ? b_ra : t_ra),
        .ub_rvalid(rvalid), .ub_rdata(rdata),
        .wt_we(wt_we), .wt_waddr(wt_wa), .wt_wdata(wt_wd),
        .q_we(q_we), .q_waddr(q_wa), .q_wcol(q_wcol), .q_wdata(q_wd),
        .cmd_valid(cmd_valid), .cmd_ready(cmd_ready), .cmd_in(c_in), .cmd_out(c_out), .cmd_wt(c_wt), .cmd_q(c_q),
        .cmd_m(c_m), .cmd_kb(c_kb), .cmd_pb(c_pb), .cmd_zp(c_zp), .cmd_lo(c_lo), .cmd_hi(c_hi),
        .busy(busy), .done(done), .err(err));

    integer checks = 0, errors = 0, layers = 0;
    integer cov_lo = 0, cov_in = 0, cov_hi = 0, cov_tie = 0, cov_full = 0, cov_hw = 0, cov_hr = 0, cov_wait = 0;
    task chk(input ok, input [40*8-1:0] what, input integer a, input integer b);
        begin
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("ERROR N=%0d FAST=%0d t=%0t: %0s (got %0d, expected %0d)", N, FAST, $time, what, a, b);
                if ($test$plusargs("stop")) $finish;        // used by the bug injection
            end
        end
    endtask

    // ------------------------------------------------ reference model
    reg signed [7:0]  gu [0:UD*N-1];
    reg signed [7:0]  gw [0:WD*N-1];
    reg signed [31:0] gb [0:QD*N-1];
    reg        [15:0] gm [0:QD*N-1];
    reg        [5:0]  gs [0:QD*N-1];
    reg signed [7:0]  tmp [0:UD*N-1];

    // value of prod / 2^s rounded to the nearest integer, ties to even, computed by division
    function signed [63:0] rnd(input signed [63:0] p, input integer s);
        reg signed [63:0] d, q, r;
        begin
            if (s >= 62) rnd = 0;                   // |p| < 2^47
            else begin
                d = 64'sd1 << s;
                q = p / d;                          // towards zero
                r = p - q * d;
                if (r < 0) begin q = q - 1; r = r + d; end
                if (2*r > d || (2*r == d && q[0])) q = q + 1;
                rnd = q;
            end
        end
    endfunction

    function legal(input integer ib, ob, wb, qb, m, kb, pb);
        legal = m > 0 && kb > 0 && pb > 0 && m <= MD && ib + m*kb <= UD && ob + m*pb <= UD
                && wb + kb*pb*N <= WD && qb + pb <= QD;
    endfunction

    task model(input integer ib, ob, wb, qb, m, kb, pb, zp, lo, hi);
        integer i, j, x, ch;
        reg signed [31:0] acc;
        reg signed [63:0] pr, v;
        begin
            for (i = 0; i < m; i = i + 1)
                for (j = 0; j < pb*N; j = j + 1) begin
                    ch  = qb*N + j;
                    acc = gb[ch];
                    for (x = 0; x < kb*N; x = x + 1)
                        acc = acc + gu[(ib + (x/N)*m + i)*N + x%N]
                                  * gw[(wb + ((j/N)*kb + x/N)*N + x%N)*N + j%N];
                    pr = acc;
                    pr = pr * $signed({48'd0, gm[ch]});
                    if (gs[ch] > 0 && gs[ch] < 48 && (pr & ((64'd1 << gs[ch]) - 1)) == (64'd1 << (gs[ch]-1)))
                        cov_tie = cov_tie + 1;
                    v = rnd(pr, gs[ch]) + zp;
                    if (v < lo)      begin v = lo; cov_lo = cov_lo + 1; end
                    else if (v > hi) begin v = hi; cov_hi = cov_hi + 1; end
                    else                   cov_in = cov_in + 1;
                    tmp[((j/N)*m + i)*N + j%N] = v[7:0];
                end
            for (i = 0; i < m*pb*N; i = i + 1) gu[ob*N + i] = tmp[i];
        end
    endtask

    // clocks from accepting a command to `done`, for an idle engine
    function integer clocks(input integer m, kb, pb);
        clocks = 3*N + 10 + (kb*pb - 1) * (m > TP ? m : TP) + m;
    endfunction

    // ------------------------------------------------ monitors
    integer cyc = 0, n_done = 0, n_cmd = 0;
    integer d_cyc [0:63];           // clock of each done pulse
    integer a_cyc [0:63];           // clock in which each command was accepted
    integer n_acc = 0;
    reg     d_err [0:63];
    always @(posedge clk) begin
        cyc <= cyc + 1;
        if (rst_n) begin
            if (cmd_valid && cmd_ready) begin a_cyc[n_acc % 64] = cyc; n_acc = n_acc + 1; end
            if (done === 1'b1) begin
                d_cyc[n_done % 64] = cyc;
                d_err[n_done % 64] = err;
                n_done = n_done + 1;
            end
            if (done === 1'bx || err === 1'bx || busy === 1'bx || wready === 1'bx || rready === 1'bx)
                chk(0, "X on a control output", 0, 0);
            if (err && !done) chk(0, "err without done", 0, 0);
            if (cmd_valid && !cmd_ready) cov_full = cov_full + 1;
            // the accumulator must not be read while a newer value is on its way to it
            if (dut.g_lane[0].u_lane.c_v && !dut.g_lane[0].u_lane.c_first &&
                ((dut.g_lane[0].u_lane.n_v && !dut.g_lane[0].u_lane.n_last && dut.g_lane[0].u_lane.n_m == dut.g_lane[0].u_lane.c_m) ||
                 (dut.g_lane[0].u_lane.v1 && !dut.g_lane[0].u_lane.last1 && dut.g_lane[0].u_lane.m1 == dut.g_lane[0].u_lane.c_m)))
                chk(0, "accumulator read before write", 0, 0);
        end
    end

    reg [8*N-1:0] scr [0:SCR-1];
    reg [8*N-1:0] b_exp;
    reg           b_chk = 0;
    integer bi;
    always @(posedge clk) if (bg) begin
        if (rvalid !== b_chk) chk(0, "host rvalid", 32'(rvalid), 32'(b_chk));
        if (b_chk) chk(rdata === b_exp, "host read during a run", rdata[31:0], b_exp[31:0]);
        b_chk <= b_re && rready;
        b_exp <= scr[b_ra % SCR];
        if (b_we && wready) begin
            scr[b_wa % SCR] <= b_wd;
            for (bi = 0; bi < N; bi = bi + 1) gu[b_wa*N + bi] <= b_wd[8*bi +: 8];
            cov_hw = cov_hw + 1;
        end
        if (b_we && !wready) cov_wait = cov_wait + 1;
        if (b_re && rready) cov_hr = cov_hr + 1;
        if (!b_we || wready) begin
            b_we <= ($urandom % 3) != 0;
            b_wa <= UAW'(UD - SCR + $urandom % SCR);
            b_wd <= (8*N)'({$urandom, $urandom, $urandom, $urandom});
        end
        if (!b_re || rready) begin
            b_re <= ($urandom % 3) != 0;
            b_ra <= UAW'(UD - SCR + $urandom % SCR);
        end
    end else begin
        b_we <= 0; b_re <= 0; b_chk <= 0;
    end

    // ------------------------------------------------ driver
    task put_ub(input integer a);                   // copy word a of the model into the design
        integer i;
        begin
            t_we <= 1; t_wa <= a[UAW-1:0];
            for (i = 0; i < N; i = i + 1) t_wd[8*i +: 8] <= gu[a*N + i];
            @(posedge clk);
            t_we <= 0;
        end
    endtask
    task put_wt(input integer a);
        integer i;
        begin
            wt_we <= 1; wt_wa <= a[WAW-1:0];
            for (i = 0; i < N; i = i + 1) wt_wd[8*i +: 8] <= gw[a*N + i];
            @(posedge clk);
            wt_we <= 0;
        end
    endtask
    task put_q(input integer ch);
        begin
            q_we <= 1; q_wa <= QAW'(ch / N); q_wcol <= ($clog2(N))'(ch % N);
            q_wd <= {gs[ch], gm[ch], gb[ch]};
            @(posedge clk);
            q_we <= 0;
        end
    endtask

    function signed [7:0] rbyte(input integer mode);
        case (mode)
            0:       rbyte = 8'($urandom);
            1:       rbyte = ($urandom % 2) ? 8'h80 : 8'h7f;
            2:       rbyte = 8'h80;
            default: rbyte = 8'($urandom % 7) - 8'sd3;
        endcase
    endfunction

    task fill_ub(input integer a, n, mode);
        integer i, j;
        for (i = a; i < a + n; i = i + 1) begin
            for (j = 0; j < N; j = j + 1) gu[i*N + j] = rbyte(mode);
            put_ub(i);
        end
    endtask
    task fill_wt(input integer a, n, mode);
        integer i, j;
        for (i = a; i < a + n; i = i + 1) begin
            for (j = 0; j < N; j = j + 1) gw[i*N + j] = rbyte(mode);
            put_wt(i);
        end
    endtask
    // scales around the size of the sums, so that results land below, inside and above the limits
    task fill_q(input integer a, n, kb, mode);
        integer i;
        for (i = a*N; i < (a + n)*N; i = i + 1) begin
            case (mode)
                0: begin gb[i] = $signed($urandom) >>> 14; gm[i] = 16'h8000 | 16'($urandom);
                         gs[i] = 6'(20 + $urandom % 4 + $clog2(kb*N)/2); end
                1: begin gb[i] = $urandom; gm[i] = 16'($urandom); gs[i] = 6'($urandom); end
                2: begin gb[i] = $signed($urandom) >>> 22; gm[i] = 16'h8000; gs[i] = 6'(16 + $urandom % 4); end
                default: begin gb[i] = 0; gm[i] = 16'h8000; gs[i] = 6'd15; end      // scale 1
            endcase
            put_q(i);
        end
    endtask

    integer e_cyc [0:63];           // predicted clocks
    reg     e_err [0:63];
    task push(input integer ib, ob, wb, qb, m, kb, pb, zp, lo, hi);
        reg ok;
        begin
            ok = legal(ib, ob, wb, qb, m, kb, pb);
            e_err[n_cmd % 64] = !ok;
            e_cyc[n_cmd % 64] = ok ? clocks(m, kb, pb) : 4;
            cmd_valid <= 1;
            c_in <= ib[UAW-1:0]; c_out <= ob[UAW-1:0]; c_wt <= wb[WAW-1:0]; c_q <= qb[QAW-1:0];
            c_m <= m[MAW:0]; c_kb <= kb[BW-1:0]; c_pb <= pb[BW-1:0];
            c_zp <= zp[7:0]; c_lo <= lo[7:0]; c_hi <= hi[7:0];
            #1;
            while (!cmd_ready) begin @(posedge clk); #1; end
            @(posedge clk);
            cmd_valid <= 0;
            c_in <= UAW'($urandom); c_out <= UAW'($urandom); c_wt <= WAW'($urandom); c_m <= (MAW+1)'($urandom);
            c_zp <= 8'($urandom); c_lo <= 8'($urandom); c_hi <= 8'($urandom); c_kb <= BW'($urandom);
            n_cmd = n_cmd + 1;
            layers = layers + 1;
            if (ok) model(ib, ob, wb, qb, m, kb, pb, zp, lo, hi);
        end
    endtask

    // wait for all commands of a batch, compare flags, clocks and the complete buffer
    integer b0 = 0;                 // first command of the batch
    task finish(input exact);
        integer i, j, to, prev;
        begin
            to = 0;
            while (n_done < n_cmd && to < 200000) begin @(posedge clk); to = to + 1; end
            chk(n_done == n_cmd, "number of done pulses", n_done, n_cmd);
            @(posedge clk); @(posedge clk);
            chk(busy === 1'b0, "busy after the last command", 32'(busy), 0);
            if (n_done == n_cmd) begin
                prev = a_cyc[b0%64];
                for (i = b0; i < n_cmd; i = i + 1) begin
                    chk(d_err[i%64] === e_err[i%64], "err flag", 32'(d_err[i%64]), 32'(e_err[i%64]));
                    // a waiting command starts one clock earlier: it is already in the queue
                    if (exact) chk(d_cyc[i%64] - prev == e_cyc[i%64] - (i == b0 ? 0 : 1), "clock count",
                                   d_cyc[i%64] - prev, e_cyc[i%64] - (i == b0 ? 0 : 1));
                    prev = d_cyc[i%64];
                end
            end
            bg = 0;
            repeat (3) @(posedge clk);
            n_done = n_cmd; b0 = n_cmd;
            for (i = 0; i < UD; i = i + 1) begin
                t_re <= 1; t_ra <= i[UAW-1:0];
                @(posedge clk);
                #1;
                for (j = 0; j < N; j = j + 1)
                    chk(rdata[8*j +: 8] === gu[i*N + j], "buffer content", 32'($signed(rdata[8*j +: 8])), 32'(gu[i*N + j]));
            end
            t_re <= 0;
            @(posedge clk);
        end
    endtask

    task reset_all;
        integer i;
        begin
            rst_n = 0; cmd_valid <= 0; bg = 0;
            repeat (3) @(posedge clk);
            #1 rst_n = 1;
            @(posedge clk);
            n_done = 0; n_cmd = 0; n_acc = 0; b0 = 0;
            fill_ub(0, UD, 0);
            for (i = 0; i < SCR; i = i + 1) scr[i] = 0;
            for (i = 0; i < SCR*N; i = i + 1) gu[(UD-SCR)*N + i] = 0;
            for (i = UD - SCR; i < UD; i = i + 1) put_ub(i);
        end
    endtask

    function integer mn(input integer a, b); mn = a < b ? a : b; endfunction
    function integer rr(input integer a, b); rr = a + $urandom % (b - a + 1); endfunction

    // one random legal shape inside the first UD-SCR words, input and output apart
    integer s_m, s_kb, s_pb, s_ib, s_ob, s_wb, s_qb;
    task shape(input integer mmax);
        integer half;
        begin
            half = (UD - SCR) / 2;
            s_m  = rr(1, mn(mn(mmax, MD), half));
            s_kb = rr(1, mn(mn(half / s_m, 5), WD / N));
            s_pb = rr(1, mn(mn(mn(half / s_m, 5), WD / N / s_kb), QD));
            if ($urandom % 2) begin s_ib = rr(0, half - s_m*s_kb); s_ob = half + rr(0, half - s_m*s_pb); end
            else              begin s_ob = rr(0, half - s_m*s_pb); s_ib = half + rr(0, half - s_m*s_kb); end
            s_wb = rr(0, WD - s_kb*s_pb*N);
            s_qb = rr(0, QD - s_pb);
        end
    endtask

    integer i0, i1, i2, lo0, hi0, zp0, cnt;
    task limits;
        begin
            lo0 = -128; hi0 = 127; zp0 = rr(-128, 127);
            if ($urandom % 2) begin lo0 = rr(-128, 127); hi0 = rr(lo0, 127); end
            if ($urandom % 4 == 0) lo0 = mn(zp0, hi0);          // ReLU
        end
    endtask

    task run(input integer nr);
        begin
            on = 1;
            reset_all;
            // T1: one weight at a time. The value 1 at input r, column c moves x[r] to y[c]
            for (i0 = 0; i0 < N; i0 = i0 + 1)
                for (i1 = 0; i1 < N; i1 = i1 + 1) if (N <= 8 || i0 == i1 || $urandom % 8 == 0) begin
                    for (i2 = 0; i2 < N*N; i2 = i2 + 1) gw[i2] = (i2 == i0*N + i1);
                    for (i2 = 0; i2 < N; i2 = i2 + 1) begin put_wt(i2); gu[i2] = 8'(3*i2 + 1); gu[N+i2] = 8'(-5*i2 - 2); end
                    put_ub(0); put_ub(1);
                    if (i0 + i1 == 0) fill_q(0, 1, 1, 3);
                    push(0, 4, 0, 0, 2, 1, 1, 0, -128, 127);
                    finish(1);
                end

            // T2: largest sums of both signs, extreme scales
            for (i0 = 0; i0 < 6; i0 = i0 + 1) begin
                i1 = mn(mn(WD / N, (UD - SCR) / 4), (1 << BW) - 1);
                fill_ub(0, 2*i1, (i0 % 3 == 0) ? 2 : 1);
                fill_wt(0, i1*N, (i0 < 3) ? 2 : 1);
                fill_q(0, 1, i1, 0);
                for (i2 = 0; i2 < N; i2 = i2 + 1) begin
                    gb[i2] = (i0 == 5) ? ((i2 % 2) ? 32'h8000_0000 : 32'h7fff_ffff) : 0;
                    gm[i2] = (i0 == 4) ? 16'hffff : 16'h8000;
                    gs[i2] = (i0 == 5) ? 6'(40 + i2 % 8) : 6'(22 + i2 % 8 + $clog2(i1*N));
                    put_q(i2);
                end
                push(0, 2*i1, 0, 0, 2, i1, 1, 0, -128, 127);
                push(0, 2*i1 + 2, 0, 0, 2, 1, 1, 0, -128, 127);
                finish(1);
            end
            // T3: rounding. Unit weights, so the sum is x + bias; scales with exact halves
            for (i0 = 0; i0 < 8; i0 = i0 + 1) begin
                for (i2 = 0; i2 < N*N; i2 = i2 + 1) gw[i2] = (i2 / N == i2 % N);
                for (i2 = 0; i2 < N; i2 = i2 + 1) put_wt(i2);
                fill_ub(0, mn(MD, 16), 3);
                fill_q(0, 1, 1, 2);
                push(0, 32, 0, 0, mn(MD, 16), 1, 1, rr(-3, 3), -128, 127);
                finish(1);
            end

            // T4: every batch size around the reload time, with 1 to 3 blocks each way
            for (i0 = 1; i0 <= mn(MD, 2*N + 3); i0 = i0 + 1)
                for (i1 = 1; i1 <= 3; i1 = i1 + 1)
                    for (i2 = 1; i2 <= 3; i2 = i2 + 1)
                        if (i0*(i1 + i2) <= UD - SCR && i1*i2*N <= WD && i2 <= QD && (N <= 8 || (i0 + i1 + i2) % 3 == 0)) begin
                            fill_ub(0, i0*i1, 0);
                            fill_wt(0, i1*i2*N, 0);
                            fill_q(0, i2, i1, 0);
                            limits;
                            push(0, i0*i1, 0, 0, i0, i1, i2, zp0, lo0, hi0);
                            finish(1);
                        end

            // T5: random layers, the host reads and writes the buffer at the same time
            for (cnt = 0; cnt < nr; cnt = cnt + 1) begin
                shape(($urandom % 2) ? MD : 2*N);
                fill_ub(s_ib, s_m*s_kb, $urandom % 4);
                fill_wt(s_wb, s_kb*s_pb*N, $urandom % 4);
                fill_q(s_qb, s_pb, s_kb, $urandom % 8 == 0 ? 1 : $urandom % 4 == 0 ? 2 : 0);
                limits;
                bg = $urandom % 4 != 0;
                push(s_ib, s_ob, s_wb, s_qb, s_m, s_kb, s_pb, zp0, lo0, hi0);
                finish(1);
            end

            // T6: queued commands. Any layer may read what an earlier one wrote; some are illegal
            for (cnt = 0; cnt < nr; cnt = cnt + 1) begin
                fill_ub(0, UD - SCR, 0);
                fill_wt(0, WD, 0);
                fill_q(0, QD, 2, 0);
                bg = $urandom % 2;
                i1 = (cnt == 0) ? 9 : rr(2, 9);          // the first batch always fills the queue
                for (i0 = 0; i0 < i1; i0 = i0 + 1) begin
                    shape(N + 2);
                    limits;
                    if (cnt > 0 && $urandom % 5 == 0) s_m = ($urandom % 2) ? 0 : 2*MD - 1;
                    push(s_ib, s_ob, s_wb, s_qb, s_m, s_kb, s_pb, zp0, lo0, hi0);
                end
                finish(1);
            end

            // T7: result written over the input (allowed with one output block)
            for (cnt = 0; cnt < 4 + nr/8; cnt = cnt + 1) begin
                shape(MD);
                fill_ub(s_ib, s_m*s_kb, 0);
                fill_wt(0, s_kb*N, 0);
                fill_q(0, 1, s_kb, 0);
                push(s_ib, s_ib, 0, 0, s_m, s_kb, 1, 5, -128, 127);
                finish(1);
            end

            // T8: each limit exactly reached (legal) and exceeded by one (refused)
            fill_ub(0, UD, 0); fill_wt(0, WD, 0); fill_q(0, QD, 2, 0);
            for (i0 = 0; i0 < 2; i0 = i0 + 1) begin
                push(UD - 6 + i0, 0,           0,              0,           3,       2, 1, 1, -128, 127);
                push(0,           UD - 3 + i0, 0,              0,           3,       1, 1, 1, -128, 127);
                push(0,           8,           WD - 2*N + i0,  0,           1,       2, 1, 1, -128, 127);
                push(0,           8,           0,              QD - 2 + i0, 1,       1, 2, 1, -128, 127);
                if (i0 == 0 || UD > MD) push(0, 0, 0,          0,           MD + i0, 1, 1, 1, -128, 127);
                finish(1);
            end
            push(0, 8, 0, 0, 2, 0, 1, 0, -128, 127);
            push(0, 8, 0, 0, 2, 1, 0, 0, -128, 127);
            push(0, 8, 0, 0, 0, 1, 1, 0, -128, 127);
            push(0, 8, 0, 0, 2, (1<<BW) - 1, (1<<BW) - 1, 0, -128, 127);
            finish(1);

            // T9: reset at a random moment, everything must work again afterwards
            for (cnt = 0; cnt < 5; cnt = cnt + 1) begin
                shape(2*N);
                push(s_ib, s_ob, s_wb, s_qb, s_m, s_kb, s_pb, 0, -128, 127);
                push(s_ib, s_ob, s_wb, s_qb, s_m, s_kb, s_pb, 0, -128, 127);
                repeat ($urandom % clocks(s_m, s_kb, s_pb)) @(posedge clk);
                reset_all;
                shape(2*N);
                fill_wt(s_wb, s_kb*s_pb*N, 0);
                push(s_ib, s_ob, s_wb, s_qb, s_m, s_kb, s_pb, 0, -128, 127);
                finish(1);
            end

            chk(cov_lo > 100 && cov_in > 100 && cov_hi > 100, "coverage: clamp cases", cov_lo, cov_hi);
            chk(cov_tie > 20,  "coverage: exact halves", cov_tie, 20);
            chk(cov_full > 0,  "coverage: command queue full", cov_full, 1);
            chk(cov_hw > 0 && cov_hr > 0 && cov_wait > 0, "coverage: host traffic", cov_hw, cov_hr);
            $display("N=%0d %0s: %0d checks, %0d errors | %0d layers | results below/inside/above the limits: %0d/%0d/%0d, exact halves: %0d | host accesses during runs: %0d",
                     N, FAST ? "tagged loading" : "shift loading ", checks, errors, layers, cov_lo, cov_in, cov_hi, cov_tie, cov_hw + cov_hr);
            on = 0;
        end
    endtask

    // a small readable case for the waveform
    task demo;
        begin
            on = 1;
            reset_all;
            fill_wt(0, 4*N, 0); fill_q(0, 2, 2, 0);
            push(0, 100, 0, 0, N + 2, 2, 2, 0, -128, 127);
            finish(1);
        end
    endtask
endmodule
