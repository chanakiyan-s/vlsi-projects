`timescale 1ns/1ps
// =============================================================================
// Self-checking I2C master testbench. Two masters, two slave memories and a
// "rogue" driver share one open-drain bus with slow (RC-like) rising edges.
//  T1  directed transfers in Standard, Fast and Fast-mode Plus
//  T2  refused address, refused data, wrong commands
//  T3  clock stretching and the stuck-SCL timeout
//  T4  arbitration lost in every possible place, one by one
//  T5  freeing a slave that holds SDA low, from every bit position
//  T6  glitches on the pins
//  T7  random transfers in all three speeds, with stretching and refusals
//  T8  two masters fighting for the bus
// ref_mem predicts all data. i2c_checker measures every edge on the wires.
// =============================================================================
module tb_i2c_master;
    localparam [2:0] OK = 0, NACK = 1, ARB = 2, TMO = 3, CERR = 4, STUCK = 5;
    localparam [5:0] S = 6'b100000, W = 6'b010000, R = 6'b001000, P = 6'b000100, N = 6'b000010, REC = 6'b000001;
    localparam [6:0] A0 = 7'h50, A1 = 7'h2B;

    reg clk = 0, rst_n = 0, rst_b = 0;
    always #10 clk = ~clk;                       // 50 MHz

    // ---------------- the bus ----------------
    wire a_scl, a_sda, b_scl, b_sda, s0_scl, s0_sda, s1_scl, s1_sda;
    reg  x_scl = 0, x_sda = 0;                   // rogue driver
    integer t_rise = 200;
    wire scl_up = !(a_scl | b_scl | s0_scl | s1_scl | x_scl);
    wire sda_up = !(a_sda | b_sda | s0_sda | s1_sda | x_sda);
    wire scl, sda;                               // the wires after rise and fall time
    od_wire w_scl (.up(scl_up), .t_rise(t_rise), .line(scl));
    od_wire w_sda (.up(sda_up), .t_rise(t_rise), .line(sda));
    reg g_scl = 0, g_sda = 0;                    // glitches, seen by master A only

    i2c_host A (.clk(clk), .rst_n(rst_n), .scl_i(scl ^ g_scl), .sda_i(sda ^ g_sda), .scl_pull(a_scl), .sda_pull(a_sda));
    i2c_host B (.clk(clk), .rst_n(rst_b), .scl_i(scl), .sda_i(sda), .scl_pull(b_scl), .sda_pull(b_sda));
    i2c_slave_model #(.ADDR(A0), .SEED(11)) s0 (.scl(scl), .sda(sda), .scl_pull(s0_scl), .sda_pull(s0_sda));
    i2c_slave_model #(.ADDR(A1), .SEED(22)) s1 (.scl(scl), .sda(sda), .scl_pull(s1_scl), .sda_pull(s1_sda));
    reg [1:0] mode = 1; reg chk_en = 1;
    i2c_checker chk (.scl(scl), .sda(sda), .mode(mode), .enable(chk_en));

    // The master must keep SDA still for a while after it pulls SCL low, because
    // other chips may see the slow falling edge of SCL late (UM10204, tHD;DAT note)
    real t_ascl = 0; integer hold_errors = 0;
    always @(posedge a_scl) t_ascl = $realtime;
    always @(a_sda) if (a_scl && chk_en && $realtime - t_ascl < (mode == 2 ? 120 : 300)) hold_errors = hold_errors + 1;

    // ---------------- scoreboard ----------------
    integer errors = 0, checks = 0, seed = 32'h1234;
    reg [7:0] ref_mem [0:511];
    task check(input integer got, input integer exp, input [8*32-1:0] what); begin
        checks = checks + 1;
        if (got !== exp) begin
            errors = errors + 1;
            if (errors < 20) $display("  [ERR] %0s: got %0h, expected %0h, t=%0t", what, got, exp, $time);
            if (errors == 200) begin $display("*** TEST FAILED: 200 errors, stopped ***"); $finish; end
        end
    end endtask
    function integer rnd(input integer n); rnd = $unsigned($random(seed)) % n; endfunction
    integer q;
    task check_mems; begin
        for (q = 0; q < 256; q = q + 1) begin
            check(s0.mem[q], ref_mem[q], "slave 0 memory");
            check(s1.mem[q], ref_mem[256+q], "slave 1 memory");
        end
    end endtask

    task set_mode(input [1:0] m); begin
        mode = m;
        case (m)
            0: begin A.t_low = 265; A.t_high = 205; t_rise = 600; end
            1: begin A.t_low = 70;  A.t_high = 50;  t_rise = 200; end
            2: begin A.t_low = 27;  A.t_high = 17;  t_rise = 80;  end
        endcase
        B.t_low = A.t_low; B.t_high = A.t_high;
        #30000;
    end endtask

    integer j, k, m, s_cnt, p_cnt, len, lim;
    reg [6:0] ad; reg [7:0] pt; reg [31:0] seen;
    // Write through master A, then compare status, bytes accepted and STARTs/STOPs
    task do_write(input [6:0] a, input [7:0] p, input integer n, input integer limit); begin
        s_cnt = chk.n_start; p_cnt = chk.n_stop;
        s0.nack_from = limit; s1.nack_from = limit;
        for (k = 0; k < n; k = k + 1) A.buff[k] = rnd(256);
        A.mem_write(a, p, n);
        lim = (limit >= 0 && limit < n) ? limit : n;
        check(A.st, (a != A0 && a != A1) || lim < n ? NACK : OK, "write status");
        if (a == A0 || a == A1) begin
            check(A.sent, lim, "bytes accepted");
            for (k = 0; k < lim; k = k + 1) ref_mem[{a == A1, p + 8'(k)}] = A.buff[k];
        end
        check(chk.n_start - s_cnt, 1, "STARTs in a write");
        check(chk.n_stop - p_cnt, 1, "STOPs in a write");
        s0.nack_from = -1; s1.nack_from = -1;
    end endtask
    task do_read(input [6:0] a, input [7:0] p, input integer n); begin
        s_cnt = chk.n_start; p_cnt = chk.n_stop;
        A.mem_read(a, p, n);
        check(A.st, OK, "read status");
        for (k = 0; k < n; k = k + 1) check(A.buff[k], ref_mem[{a == A1, p + 8'(k)}], "read data");
        check(chk.n_start - s_cnt, 2, "STARTs in a read");
        check(chk.n_stop - p_cnt, 1, "STOPs in a read");
    end endtask

    // The rogue driver finishes "its" transfer: SDA low, SCL high, SDA high = STOP
    task rogue_stop; begin
        check({a_scl, a_sda, A.owner}, 0, "loser has left the bus");
        #3000 check(A.bus_busy, 1, "bus busy until STOP");
        x_sda = 0; #1000 check(A.bus_busy, 0, "bus idle after STOP");
    end endtask
    task reset_a; begin rst_n = 0; #200 rst_n = 1; end endtask

    // Glitches: too short to cover FILTER = 3 clock edges, at random moments
    reg glitch_on = 0; integer n_glitch = 0, gs = 77;
    always begin
        #(300 + $unsigned($random(gs)) % 900);
        if (glitch_on) begin
            n_glitch = n_glitch + 1;
            if ($random(gs) & 1) begin g_scl = 1; #(5 + $unsigned($random(gs)) % 34) g_scl = 0; end
            else                 begin g_sda = 1; #(5 + $unsigned($random(gs)) % 34) g_sda = 0; end
        end
    end

    // ---------------- T8: each master owns alternate 8-byte blocks ----------------
    integer na, nb, ia, ib, la, lb, sa = 5, sb = 6, ra, rb; reg [6:0] aa, ab; reg [7:0] pa, pb;
    integer both_won;
    localparam N8 = 300;

    initial begin
        #500_000_000 $display("*** TEST FAILED: watchdog, the design hangs ***"); $finish;
    end

    integer per0, per1, per2;
    initial begin
        $dumpfile("sim/i2c.vcd");
        $dumpvars(1, tb_i2c_master); $dumpvars(1, A); $dumpvars(1, A.dut);
        for (q = 0; q < 256; q = q + 1) begin
            s0.mem[q] = q ^ 8'h5A; ref_mem[q] = q ^ 8'h5A;
            s1.mem[q] = ~q;        ref_mem[256+q] = {24'd0, ~q[7:0]};
        end
        #205 rst_n = 1; rst_b = 1;

        // ---- T1 ----
        for (m = 1; m < 4; m = m + 1) begin
            set_mode(m % 3);
            chk.min_period = 1.0e9;
            do_write(A0, 8'h10, 1, -1); do_read(A0, 8'h10, 1);
            if (m == 1) $dumpoff;
            do_write(A1, 8'hFC, 8, -1); do_read(A1, 8'hFC, 8);   // the pointer wraps
            do_read(A0, 8'h00, 4);
            do_write(A0, 8'h22, 0, -1);                          // pointer only, then ...
            A.cmd(S|W, {A0, 1'b1}); A.cmd(R|N|P, 0);             // ... read from it
            check(A.rd, ref_mem[8'h22], "current-address read");
            case (m % 3) 0: per0 = chk.min_period; 1: per1 = chk.min_period; 2: per2 = chk.min_period; endcase
        end
        $display("[T1] fastest SCL: Standard %0d kHz, Fast %0d kHz, Fast-mode Plus %0d kHz",
                 1000000/per0, 1000000/per1, 1000000/per2);

        // ---- T2 ----
        set_mode(1);
        do_write(7'h33, 8'h00, 2, -1);                           // nobody at this address
        for (j = 0; j < 4; j = j + 1) do_write(A0, 8'h40, 4, j); // refuse data byte j
        A.cmd(S|W|P, {7'h33, 1'b0}); check(A.st, NACK, "NACK kept through STOP");
        check(A.owner, 0, "bus released after STOP");
        s_cnt = chk.n_start;
        A.cmd(W, 8'h00);   check(A.st, CERR, "write without START");
        A.cmd(P, 0);       check(A.st, CERR, "STOP without START");
        A.cmd(0, 0);       check(A.st, CERR, "empty command");
        A.cmd(S|W|R, 0);   check(A.st, CERR, "write and read together");
        A.cmd(REC|S, 0);   check(A.st, CERR, "recover and START together");
        check(chk.n_start, s_cnt, "wrong commands stay off the bus");
        A.cmd(S, 0); check(A.st, OK, "START alone");
        #50000 check({scl, A.owner}, 2'b01, "bus held between commands");
        A.cmd(W, {A0, 1'b0}); check(A.st, OK, "address after a pause");
        A.cmd(P, 0); check(A.st, OK, "STOP alone");
        $display("[T2] refused bytes and wrong commands reported correctly");

        // ---- T3 ----
        s0.stretch_pct = 100; s0.stretch_max = 20000;
        do_write(A0, 8'h60, 4, -1); do_read(A0, 8'h60, 4);
        s0.stretch_pct = 0; s0.stretch_max = 0;
        chk_en = 0; A.timeout = 5000;                            // 100 us
        A.cmd(S|W, {A0, 1'b0});
        x_scl = 1; q = $time; A.cmd(W, 8'h00); x_scl = 0;
        check(A.st, TMO, "SCL stuck low");
        check(($time - q) > 100_000 && ($time - q) < 105_000, 1, "timeout length");
        check({a_scl, a_sda, A.owner}, 0, "bus released after timeout");
        check(A.bus_busy, 1, "no STOP seen yet");
        A.cmd(S|W, {A0, 1'b0}); check(A.st, OK, "START after an idle time");
        A.cmd(P, 0);
        x_scl = 1; #1000 A.cmd(S, 0); check(A.st, TMO, "START with SCL stuck low"); x_scl = 0;
        A.timeout = 0;
        #20000 chk_en = 1; do_read(A0, 8'h60, 2);
        $display("[T3] %0d clock stretches, timeouts checked", s0.n_stretch);

        // ---- T4 ---- the rogue pulls SDA low exactly while A sends a 1
        for (j = 0; j < 8; j = j + 1) begin
            fork
                A.cmd(S|W, 8'hFF);
                begin @(negedge sda); repeat (j + 1) @(negedge scl); #400 x_sda = 1; end
            join
            check(A.st, ARB, "arbitration lost, data bit");
            check(chk.n_scl, j + 1, "bit in which it was lost");
            rogue_stop;
        end
        A.cmd(S|W, {A0, 1'b1});                                  // NACK slot of a read
        fork A.cmd(R|N, 0); begin repeat (8) @(posedge scl); @(negedge scl) #400 x_sda = 1; end join
        check(A.st, ARB, "arbitration lost, NACK bit"); rogue_stop;
        A.cmd(S|W, {A0, 1'b0});                                  // repeated START
        x_sda = 1; A.cmd(S, 0); check(A.st, ARB, "arbitration lost, repeated START"); rogue_stop;
        A.cmd(S|W, {A0, 1'b0});                                  // STOP
        x_sda = 1; A.cmd(P, 0); check(A.st, ARB, "arbitration lost, STOP"); rogue_stop;
        A.cmd(S|W, {A0, 1'b0});                                  // SCL taken away during STOP
        fork A.cmd(P, 0); begin @(posedge scl) #700 x_sda = 1; x_scl = 1; end join
        check(A.st, ARB, "SCL pulled low during STOP"); #2000 x_scl = 0; rogue_stop;
        // A slave ACK or a slave 0 is not a lost arbitration (all other tests rely on it).
        // START has to wait while somebody else uses the bus
        #2000 x_sda = 1; #2000; s_cnt = chk.n_start;
        fork A.cmd(S|W|P, {A0, 1'b0}); begin #100000 check(chk.n_start, s_cnt, "START waits"); x_sda = 0; end join
        check(A.st, OK, "START after the other STOP"); check(chk.n_start, s_cnt + 1, "one START");
        // Harder: the other master sends a long 1, so both lines are high but the bus is taken
        #5000 x_sda = 1; #2000 x_scl = 1; #1000 x_sda = 0; #1000 x_scl = 0; s_cnt = chk.n_start;
        fork
            A.cmd(S|W|P, {A0, 1'b0});
            begin
                #30000 check(chk.n_start, s_cnt, "START waits, lines high");
                x_scl = 1; #1000 x_sda = 1; #1000 x_scl = 0; #1000 x_sda = 0;
            end
        join
        check(A.st, OK, "START after a long 1"); check(chk.n_start, s_cnt + 1, "one START after a long 1");
        $display("[T4] arbitration lost in 8 data bits, NACK, repeated START and STOP");

        // ---- T5 ---- reset the master in the middle of a transfer, at every bit
        chk_en = 0; seen = 0;
        s0.mem[8'h70] = 8'h00; ref_mem[8'h70] = 8'h00; s0.mem[8'h71] = 8'hA5; ref_mem[8'h71] = 8'hA5;
        for (j = 0; j < 19; j = j + 1) begin
            A.cmd(S|W, {A0, 1'b0}); A.cmd(W, 8'h70);
            if (j < 18) A.cmd(S|W, {A0, 1'b1});
            fork : cut
                begin if (j < 18) begin A.cmd(R, 0); A.cmd(R, 0); end else A.cmd(W, 8'h00); end
                begin repeat (j < 18 ? j + 1 : 9) @(posedge scl); #300 reset_a; disable cut; end
            join
            A.cmd_valid = 0; #2000;
            if (!sda) seen = seen + 1;                           // the slave really is stuck
            A.cmd(REC, 0); check(A.st, OK, "recovery");
            #2000 check({scl, sda, A.owner, A.bus_busy}, 4'b1100, "idle after recovery");
            ref_mem[8'h70] = 8'h00;
            do_read(A0, 8'h70, 2);
        end
        x_sda = 1; #2000 q = chk.n_rise;
        A.cmd(REC, 0); check(A.st, STUCK, "recovery gives up");
        check(chk.n_rise - q, 9, "nine recovery clocks");
        check({a_scl, a_sda, A.owner}, 0, "released after failed recovery");
        x_sda = 0; #20000;
        check_mems;
        chk_en = 1;
        $display("[T5] 19 cut transfers, slave was holding SDA low in %0d of them, all freed", seen);

        // ---- T6 ----
        glitch_on = 1;
        for (j = 0; j < 60; j = j + 1) begin
            do_write(rnd(2) ? A0 : A1, rnd(256), 1 + rnd(4), -1);
            do_read (rnd(2) ? A0 : A1, rnd(256), 1 + rnd(4));
        end
        glitch_on = 0; #1000;
        $display("[T6] %0d glitches, no effect", n_glitch);

        // ---- T7 ----
        for (m = 0; m < 3; m = m + 1) begin
            set_mode(m);
            s0.stretch_max = 5000; s1.stretch_max = 15000;
            for (j = 0; j < (m == 0 ? 40 : 300); j = j + 1) begin
                s0.stretch_pct = rnd(4) ? 0 : 20; s1.stretch_pct = rnd(3) ? 0 : 10;
                s0.t_hold = 60 + rnd(m == 2 ? 100 : 400); s1.t_hold = s0.t_hold;
                pt = rnd(256); len = 1 + rnd(8);
                ad = rnd(2) ? A0 : A1;
                case (rnd(10))
                    0:       do_write(7'h60 + rnd(8), pt, len, -1);
                    1, 2:    do_write(ad, pt, len, rnd(8));
                    3, 4, 5: do_write(ad, pt, len, -1);
                    default: do_read(ad, pt, len);
                endcase
                if (!rnd(4)) #(rnd(20000));
            end
        end
        s0.stretch_max = 0; s1.stretch_max = 0; s0.t_hold = 100; s1.t_hold = 100;
        check_mems;
        $display("[T7] 640 random transfers in three speeds, %0d stretches", s0.n_stretch + s1.n_stretch);

        // ---- T8 ---- B has a longer low time and a shorter high time than A
        set_mode(1); B.t_low = 90; B.t_high = 40;
        // identical writes at the same time: nobody can notice the other one
        for (k = 0; k < 4; k = k + 1) begin A.buff[k] = 8'h3C + k; B.buff[k] = 8'h3C + k; ref_mem[8'h80+k] = 8'h3C + k; end
        s_cnt = chk.n_start;
        #20000;
        fork A.mem_write(A0, 8'h80, 4); B.mem_write(A0, 8'h80, 4); join
        both_won = (chk.n_start - s_cnt == 1);
        check(both_won, 1, "identical transfers merge");
        // Random traffic. The bus-free times are nearly equal: with 70 and 90 clocks
        // A would always start first and B would starve (see the README).
        #20000 B.t_low = 72; B.t_high = 42;
        s0.stretch_max = 3000; s1.stretch_max = 3000; s0.stretch_pct = 3; s1.stretch_pct = 3;
        fork
            for (na = 0; na < N8; na = na + 1) begin
                if (!($random(sa) & 3)) #($unsigned($random(sa)) % 300000);
                aa = ($random(sa) & 1) ? A0 : A1; pa = $random(sa) & 8'hF0;
                la = 1 + $unsigned($random(sa)) % 8;
                if ($random(sa) & 1) begin
                    for (ia = 0; ia < la; ia = ia + 1) A.buff[ia] = $random(sa);
                    A.mem_write(aa, pa, la); check(A.st, OK, "master A write");
                    for (ia = 0; ia < la; ia = ia + 1) ref_mem[{aa == A1, pa + 8'(ia)}] = A.buff[ia];
                end else begin
                    A.mem_read(aa, pa, la); check(A.st, OK, "master A read");
                    for (ia = 0; ia < la; ia = ia + 1) check(A.buff[ia], ref_mem[{aa == A1, pa + 8'(ia)}], "master A data");
                end
            end
            for (nb = 0; nb < N8; nb = nb + 1) begin
                if (!($random(sb) & 3)) #($unsigned($random(sb)) % 300000);
                ab = ($random(sb) & 1) ? A0 : A1; pb = ($random(sb) & 8'hF0) | 8'h08;
                lb = 1 + $unsigned($random(sb)) % 8;
                if ($random(sb) & 1) begin
                    for (ib = 0; ib < lb; ib = ib + 1) B.buff[ib] = $random(sb);
                    B.mem_write(ab, pb, lb); check(B.st, OK, "master B write");
                    for (ib = 0; ib < lb; ib = ib + 1) ref_mem[{ab == A1, pb + 8'(ib)}] = B.buff[ib];
                end else begin
                    B.mem_read(ab, pb, lb); check(B.st, OK, "master B read");
                    for (ib = 0; ib < lb; ib = ib + 1) check(B.buff[ib], ref_mem[{ab == A1, pb + 8'(ib)}], "master B data");
                end
            end
        join
        check_mems;
        check(A.n_retry > 50 && B.n_retry > 50, 1, "both masters lose sometimes");
        $display("[T8] 600 transfers from two masters, arbitration lost %0d times by A, %0d by B", A.n_retry, B.n_retry);

        errors = errors + chk.errors + hold_errors;
        $display("%0d checks, %0d STARTs and %0d STOPs on the bus, %0d timing violations",
                 checks, chk.n_start, chk.n_stop, chk.errors + hold_errors);
        if (errors == 0) $display("*** ALL TESTS PASSED ***");
        else             $display("*** TEST FAILED: %0d errors ***", errors);
        $finish;
    end
endmodule
