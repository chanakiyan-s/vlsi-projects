`timescale 1ns/1ps
// Self-checking test of the trusted design: the core, the core with its guard, and the
// guard alone against a core that misbehaves on purpose.
//   T1 published test vectors      T2 random traffic and back-pressure, every output
//   T3 one-hot keys and plaintexts    predicted on every clock
//   T4 reset in the middle         T5 guard against 11 kinds of faulty core
module tb_present;
    `include "present_ref.vh"
    parameter N = 600, FAULTS = 800;
    reg clk = 0, rst_n = 0;  always #5 clk = ~clk;
    integer errors = 0, checks = 0;
    task expect_(input ok, input [8*44-1:0] m);
        begin checks = checks + 1; if (ok !== 1'b1) begin errors = errors + 1; if (errors < 15) $display("  [ERR] %0s, t=%0t", m, $time); end end
    endtask

    // ---- [0] the core, [1] the core with guard: same stimulus style, own handshake ----
    reg  [1:0]  iv = 0, ordy = 0; reg [79:0] key [0:1]; reg [63:0] pt [0:1];
    wire [1:0]  irdy, ov; wire [63:0] ct [0:1]; wire [2:0] alarm;
    present80_core   u_core (.clk(clk), .rst_n(rst_n), .in_valid(iv[0]), .in_ready(irdy[0]), .in_key(key[0]), .in_pt(pt[0]),
                             .out_valid(ov[0]), .out_ready(ordy[0]), .out_ct(ct[0]));
    present80_secure u_sec  (.clk(clk), .rst_n(rst_n), .in_valid(iv[1]), .in_ready(irdy[1]), .in_key(key[1]), .in_pt(pt[1]),
                             .out_valid(ov[1]), .out_ready(ordy[1]), .out_ct(ct[1]), .alarm(alarm));
    stream_model #(31, 1) m_core (clk, rst_n, 1'b1, iv[0], irdy[0], key[0], pt[0], ov[0], ordy[0], ct[0]);
    stream_model #(64, 0) m_sec  (clk, rst_n, 1'b1, iv[1], irdy[1], key[1], pt[1], ov[1], ordy[1], ct[1]);
    always @(posedge clk) if (rst_n) expect_(alarm === 3'b000, "false alarm on the trusted core");

    task do_reset; begin
        @(negedge clk) rst_n = 0; iv <= 0; ordy <= 0; #1;
        expect_(irdy === 2'b11 && ov === 2'b00 && ct[0] === 0 && ct[1] === 0, "outputs during reset");
        repeat (2) @(negedge clk); rst_n = 1;
    end endtask

    // one block through DUT w, result returned
    task one(input integer w, input [79:0] k, input [63:0] p, output [63:0] c); begin
        @(negedge clk); iv[w] = 1; key[w] = k; pt[w] = p; ordy[w] = 1; #1;
        while (!irdy[w]) @(negedge clk) #1;
        @(negedge clk) iv[w] = 0;
        while (!ov[w]) @(negedge clk);
        c = ct[w]; @(negedge clk) ordy[w] = 0;
    end endtask

    task automatic traffic(input integer w, input integer n, input integer pi, input integer po);
        integer goal; begin
            goal = (w ? m_sec.blocks : m_core.blocks) + n;
            while ((w ? m_sec.blocks : m_core.blocks) < goal) begin
                @(negedge clk);
                iv[w] = ($urandom % 8 < pi); ordy[w] = ($urandom % 8 < po);
                key[w] = {$urandom, $urandom, $urandom}; pt[w] = {$urandom, $urandom};
            end
            iv[w] = 0; ordy[w] = 1; repeat (70) @(negedge clk); ordy[w] = 0;
        end
    endtask

    // ---- guard alone with the faulty core ----
    reg f_iv = 0, f_ordy = 0, f_rst_n = 0; reg [79:0] f_key = 0; reg [63:0] f_pt = 0;
    reg [3:0] kind = 0; reg [5:0] arg = 0; reg [63:0] junk = 0;
    wire f_irdy, f_ov; wire [63:0] f_ct; wire [2:0] f_alarm;
    wire civ, cir, cov_, cor; wire [79:0] ck; wire [63:0] cp, cc;
    present80_guard u_g (.clk(clk), .rst_n(f_rst_n), .u_in_valid(f_iv), .u_in_ready(f_irdy), .u_in_key(f_key), .u_in_pt(f_pt),
        .u_out_valid(f_ov), .u_out_ready(f_ordy), .u_out_ct(f_ct), .c_in_valid(civ), .c_in_ready(cir), .c_in_key(ck), .c_in_pt(cp),
        .c_out_valid(cov_), .c_out_ready(cor), .c_out_ct(cc), .alarm(f_alarm));
    faulty_core u_f (clk, f_rst_n, kind, arg, junk, civ, cir, ck, cp, cov_, cor, cc);
    always @(posedge clk) if (f_rst_n) begin
        expect_(civ || (ck === 0 && cp === 0), "guard shows key or data to an idle core");
        expect_(f_ov || f_ct === 0, "ciphertext visible without valid");
    end

    integer seen [0:11]; integer t_alarm, x_time; reg [2:0] x_code;
    // what = 0: random kind, 1 to 10
    task fault_case(input integer what, input [5:0] which); integer good, j; reg [63:0] want; begin
        @(negedge clk) f_rst_n = 0; kind = 0; f_iv = 0; f_ordy = 1; @(negedge clk) f_rst_n = 1;
        good = $urandom % 3;
        for (j = 0; j < good; j = j + 1) begin          // honest blocks first, must pass
            f_iv = 1; f_key = {$urandom, $urandom, $urandom}; f_pt = {$urandom, $urandom}; want = ref_enc(f_pt, f_key);
            @(negedge clk) f_iv = 0; repeat (64) @(negedge clk);
            expect_(f_ov && f_ct === want && f_alarm === 0, "honest block refused");
            @(negedge clk);
        end
        // the fault is switched on between two clock edges while the guard is idle
        kind = what ? what : 1 + $urandom % 10; seen[kind] = seen[kind] + 1; junk = {$urandom, $urandom};
        case (kind) 1: arg = $urandom; 2, 7: arg = 1 + $urandom % 30; 11: arg = which; default: arg = 1 + $urandom % 40; endcase
        f_iv = !(kind >= 8 && kind <= 9) || ($urandom & 1);
        f_key = {$urandom, $urandom, $urandom}; f_pt = {$urandom, $urandom};
        case (kind)
            2, 7:    begin x_code = 3'b010; x_time = 32 - arg; end
            3, 4:    begin x_code = 3'b010; x_time = 32; end
            8, 9:    begin x_code = 3'b100; x_time = 0; end
            default: begin x_code = 3'b001; x_time = 64; end
        endcase
        t_alarm = -1;
        for (j = 0; j < 90; j = j + 1) begin
            @(negedge clk) f_iv = $urandom; #1;
            if (t_alarm < 0 && f_alarm !== 0) begin
                t_alarm = j; expect_(f_alarm === x_code, "wrong alarm code");
            end
            expect_(!f_ov, "unchecked ciphertext released");
            if (t_alarm >= 0) expect_(!f_irdy && !civ && f_alarm === x_code && {u_g.pt, u_g.ct, u_g.dec, u_g.rk} === 0, "guard not locked and erased");
        end
        expect_(t_alarm == x_time, "alarm missing or in the wrong clock");
        if (t_alarm != x_time && errors < 15) $display("       kind %0d arg %0d: alarm %0d, expected %0d", kind, arg, t_alarm, x_time);
    end endtask

    reg [63:0] c; integer i, w;
    task kat(input [79:0] k, input [63:0] p, input [63:0] x); begin
        expect_(ref_enc(p, k) === x, "reference model against the published vector");
        for (w = 0; w < 2; w = w + 1) begin one(w, k, p, c); expect_(c === x, "published vector"); end
    end endtask

    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("sim/tb_present.vcd"); $dumpvars(0, tb_present); end
        for (i = 0; i <= 11; i = i + 1) seen[i] = 0;
        key[0] = 0; key[1] = 0; pt[0] = 0; pt[1] = 0;
        do_reset;
        kat(80'h0,                      64'h0,                64'h5579C1387B228445);
        kat(80'hFFFFFFFFFFFFFFFFFFFF,   64'h0,                64'hE72C46C0F5945049);
        kat(80'h0,                      64'hFFFFFFFFFFFFFFFF, 64'hA112FFC72F68417B);
        kat(80'hFFFFFFFFFFFFFFFFFFFF,   64'hFFFFFFFFFFFFFFFF, 64'h3333DCD3213210D2);
        $display("[T1] 4 published PRESENT-80 vectors: core, guarded core and reference model");

        fork
            begin traffic(0, N, 8, 8); traffic(0, N, 4, 8); traffic(0, N, 8, 1); end
            begin traffic(1, N/2, 8, 8); traffic(1, N/2, 3, 3); end
        join
        $display("[T2] random traffic: core %0d blocks (%0d back to back, %0d stalled clocks), guarded core %0d blocks",
                 m_core.blocks, m_core.b2b, m_core.stalls, m_sec.blocks);

        for (i = 0; i < 80; i = i + 1) for (w = 0; w < 2; w = w + 1) one(w, 80'h1 << i, 64'h0, c);
        for (i = 0; i < 64; i = i + 1) for (w = 0; w < 2; w = w + 1) one(w, 80'h0, 64'h1 << i, c);
        $display("[T3] 80 one-hot keys and 64 one-hot plaintexts");

        for (i = 0; i < 140; i = i + 1) begin
            @(negedge clk) iv = 2'b11; ordy = i[1:0]; key[0] = {$urandom, $urandom, $urandom}; key[1] = key[0]; pt[0] = {$urandom, $urandom}; pt[1] = pt[0];
            @(negedge clk) iv = 0; repeat (i % 70) @(negedge clk);
            do_reset;
            one(0, key[0], ~pt[0], c); one(1, key[1], ~pt[1], c);
        end
        $display("[T4] 140 resets at every point of a block, next block correct");

        for (i = 0; i < FAULTS; i = i + 1) fault_case(0, 0);
        // A random wrong ciphertext decrypts to garbage. Only these cases show that the guard
        // compares every single bit of the plaintext.
        for (i = 0; i < 64; i = i + 1) fault_case(11, i[5:0]);
        for (i = 1; i <= 11; i = i + 1) expect_(seen[i] > 0, "fault kind never used");
        $display("[T5] guard against %0d faulty blocks of 11 kinds: %0s", FAULTS + 64,
                 errors == 0 ? "every one stopped, in the exact clock expected" : "see the errors above");

        expect_(m_core.b2b > 0 && m_core.stalls > 0 && m_sec.stalls > 0, "coverage hole");
        errors = errors + m_core.errors + m_sec.errors; checks = checks + m_core.checks + m_sec.checks;
        if (errors == 0) $display("\n*** TEST PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
    initial begin #60_000_000 $display("*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
