`timescale 1ns/1ps
// =============================================================================
// Memory test for one configuration.
//
// The model keeps a SHADOW copy of the RAM contents, code words included, and
// predicts from it: every answer and its exact clock, the ready signal, both
// counters, the whole error log, and the RAM contents after every clock. It decodes
// by comparing with the code word that should be there, and never uses a syndrome,
// except to predict the logged syndrome.
// Bit flips are put straight into the RAM array, as a particle would do it.
// =============================================================================
module mem_env #(parameter DW = 32, AW = 5, HSIAO = 1, ADDR_ECC = 1, CNTW = 16, PATIENCE = 16,
                 OPS = 6000, SEED = 1, DUMP = 0)
                (input wire start, output reg done);
    localparam K  = DW + (ADDR_ECC ? AW : 0);
    localparam CW = K <= 4 ? 4 : K <= 11 ? 5 : K <= 26 ? 6 : K <= 57 ? 7 : K <= 120 ? 8 : 9;
    localparam N = DW + CW, NB = DW/8, DEPTH = 1 << AW, LAT = 3;
    integer checks = 0, errors = 0, seed = SEED;

    reg clk = 0, rst_n = 1, on = 0;
    always #5 if (on) clk = ~clk;
    reg req_valid = 0, req_we = 0, scrub_en = 0, inj_load = 0, log_clr = 0;
    reg [AW-1:0] req_addr = 0; reg [DW-1:0] req_wdata = 0; reg [NB-1:0] req_wstrb = 0;
    reg [15:0] scrub_gap = 0; reg [N-1:0] inj_mask = 0; reg [CNTW-1:0] ce_limit = 0;
    wire init_done, req_ready, rsp_valid, rsp_we, rsp_ce, rsp_ue, scrub_pass;
    wire log_valid, log_ue, log_scrub, irq_ce, irq_ue;
    wire [DW-1:0] rsp_rdata; wire [CNTW-1:0] ce_count, ue_count;
    wire [AW-1:0] log_addr; wire [CW-1:0] log_synd;

    ecc_mem #(.DW(DW), .AW(AW), .HSIAO(HSIAO), .ADDR_ECC(ADDR_ECC), .CNTW(CNTW), .PATIENCE(PATIENCE)) dut (
        .clk(clk), .rst_n(rst_n), .init_done(init_done), .req_valid(req_valid), .req_ready(req_ready),
        .req_we(req_we), .req_addr(req_addr), .req_wdata(req_wdata), .req_wstrb(req_wstrb),
        .rsp_valid(rsp_valid), .rsp_we(rsp_we), .rsp_rdata(rsp_rdata), .rsp_ce(rsp_ce), .rsp_ue(rsp_ue),
        .scrub_en(scrub_en), .scrub_gap(scrub_gap), .scrub_pass(scrub_pass),
        .inj_load(inj_load), .inj_mask(inj_mask), .log_clr(log_clr), .ce_limit(ce_limit),
        .ce_count(ce_count), .ue_count(ue_count), .log_valid(log_valid), .log_ue(log_ue),
        .log_scrub(log_scrub), .log_addr(log_addr), .log_synd(log_synd), .irq_ce(irq_ce), .irq_ue(irq_ue));

    ecc_ref #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_ref ();
    // the complete word that belongs in row a
    function [N-1:0] word(input [AW-1:0] a, input [DW-1:0] d);
        reg [DW+AW-1:0] x;
        begin x = {a, d}; word = {u_ref.enc(x[K-1:0]), d}; end
    endfunction

    task chk(input ok, input [8*40-1:0] m); begin
        checks = checks + 1;
        if (ok !== 1'b1) begin
            errors = errors + 1;
            if (errors < 6) $display("  [ERR] DW=%0d HSIAO=%0d AE=%0d %0s, t=%0t", DW, HSIAO, ADDR_ECC, m, $time);
            if ($test$plusargs("stop")) $finish;         // used by the bug injection
        end
    end endtask

    // ---------------- the model ----------------
    reg [N-1:0]  shadow [0:DEPTH-1];      // expected RAM contents
    reg [DW-1:0] gold   [0:DEPTH-1];      // data that software believes is stored
    integer      ver    [0:DEPTH-1];      // counts user writes to the RAM, to notice newer data
    reg          alien  [0:DEPTH-1];      // row was overwritten with another row's word
    // three-stage prediction pipeline: [0] was accepted in the last clock
    reg          p_v [0:LAT-1], p_scr [0:LAT-1], p_we [0:LAT-1], p_rmw [0:LAT-1], p_ce [0:LAT-1], p_ue [0:LAT-1];
    reg [DW-1:0] p_d [0:LAT-1], p_new [0:LAT-1];
    reg [AW-1:0] p_a [0:LAT-1];
    reg [CW-1:0] p_s [0:LAT-1];
    integer      p_ver [0:LAT-1];
    reg [CNTW-1:0] m_ce, m_ue;
    reg m_lv, m_lue, m_lscr; reg [AW-1:0] m_la; reg [CW-1:0] m_ls;
    reg [N-1:0]  m_inj;
    reg [AW-1:0] m_scr;
    reg          m_run, m_pass, wrote; integer m_init;
    integer      forced_low, scr_age, i, b;
    // coverage
    integer cov_ce = 0, cov_ue = 0, cov_scr_ce = 0, cov_scr_ue = 0, cov_cancel = 0, cov_rmw_ce = 0, cov_rmw_ue = 0,
            cov_inj = 0, cov_force = 0, cov_b2b = 0, cov_addr = 0, cov_sat = 0, cov_repair = 0, cov_pass = 0, cov_clrhit = 0,
            n_ops = 0, n_upset = 0;

    reg [N-1:0] raw, good, x; reg [DW-1:0] dd; reg a_v, a_scr, e_ce, e_ue, ready_exp, hit; integer nx;
    task model_reset; begin
        for (i = 0; i < LAT; i = i + 1) begin
            p_v[i] = 0; p_scr[i] = 0; p_we[i] = 0; p_rmw[i] = 0; p_ce[i] = 0; p_ue[i] = 0; p_ver[i] = 0;
            p_d[i] = 0; p_new[i] = 0; p_a[i] = 0; p_s[i] = 0;
        end
        m_ce = 0; m_ue = 0; m_lv = 0; m_lue = 0; m_lscr = 0; m_la = 0; m_ls = 0; m_inj = 0; m_scr = 0;
        m_run = 0; m_init = 0; m_pass = 0; forced_low = 0; scr_age = 0;
    end endtask

    always @(negedge rst_n) model_reset;

    // Everything is sampled just before the clock edge. Inputs change after it.
    always @(posedge clk) if (rst_n) begin
        // ---- outputs that belong to this clock
        chk(init_done === m_run, "init_done");
        chk(rsp_valid === (p_v[2] && !p_scr[2]), "answer missing, late or unexpected");
        if (p_v[2] && !p_scr[2]) begin
            chk(rsp_we === p_we[2] && rsp_ce === p_ce[2] && rsp_ue === p_ue[2], "wrong status");
            if (!p_we[2]) chk(rsp_rdata === p_d[2], "wrong read data");
        end
        // the error found by the request that is now in its last clock
        chk(ce_count === m_ce && ue_count === m_ue, "error counters");
        chk(log_valid === m_lv && log_ue === m_lue && log_scrub === m_lscr, "log flags");
        chk(log_addr === m_la && log_synd === m_ls, "log address or syndrome");
        chk(irq_ce === (ce_limit != 0 && m_ce >= ce_limit) && irq_ue === (m_ue != 0), "interrupts");
        chk(scrub_pass === m_pass, "scrub_pass");

        // ---- RAM writes that happen at this edge: repairs and merged words
        wrote = 0;
        if (p_v[2]) begin
            if (p_rmw[2] && !p_ue[2]) begin
                shadow[p_a[2]] = word(p_a[2], p_new[2]) ^ m_inj; ver[p_a[2]] = ver[p_a[2]] + 1;
                if (m_inj != 0) cov_inj = cov_inj + 1;
                m_inj = 0; wrote = 1;
            end else if (p_ce[2] && !p_rmw[2]) begin
                if (ver[p_a[2]] == p_ver[2]) begin
                    shadow[p_a[2]] = word(p_a[2], p_d[2]); wrote = 1; cov_repair = cov_repair + 1;
                end else cov_cancel = cov_cancel + 1;
            end
        end
        // ---- ready: exact, except for a slot that the scrubber asks for
        ready_exp = m_run && !wrote && !(p_v[0] && p_rmw[0]) && !(p_v[1] && p_rmw[1]);
        if (ready_exp && !req_ready && scrub_en) begin
            forced_low = forced_low + 1; cov_force = cov_force + 1;
            chk(forced_low <= 1, "ready low too long for the scrubber");
        end else begin
            chk(req_ready === ready_exp, "req_ready");
            if (ready_exp) forced_low = 0;
        end

        // ---- a request or a scrub read starts at this edge
        a_v   = req_valid && req_ready;
        a_scr = dut.scrub_go;
        chk(!(a_scr && (a_v || wrote || !ready_exp)), "scrubber took a busy clock");
        m_pass = a_scr && (&m_scr);
        if (m_pass) cov_pass = cov_pass + 1;
        // A scrub read must come soon after the gap, whatever the traffic does.
        scr_age = (a_scr || !scrub_en) ? 0 : scr_age + 1;
        chk(scr_age <= scrub_gap + PATIENCE + 8 || !m_run, "scrubber starves");
        if (a_scr) chk(dut.ram_addr === m_scr, "scrubber skips an address");

        // error counting, one clock before the answer
        hit = p_v[1] && (p_ce[1] || p_ue[1]);
        if (log_clr) begin
            m_ce = 0; m_ue = 0; m_lv = 0; m_lue = 0; m_lscr = 0; m_la = 0; m_ls = 0;
            if (hit) cov_clrhit = cov_clrhit + 1;
        end
        if (hit) begin
            if (p_ce[1]) begin if (&m_ce) cov_sat = cov_sat + 1; else m_ce = m_ce + 1; end
            if (p_ue[1] && !(&m_ue)) m_ue = m_ue + 1;
            if (!m_lv || (p_ue[1] && !m_lue)) begin
                m_lv = 1; m_lue = p_ue[1]; m_lscr = p_scr[1]; m_la = p_a[1]; m_ls = p_s[1];
            end
        end
        // shift
        for (i = LAT-1; i > 0; i = i - 1) begin
            p_v[i] = p_v[i-1]; p_scr[i] = p_scr[i-1]; p_we[i] = p_we[i-1]; p_rmw[i] = p_rmw[i-1]; p_ce[i] = p_ce[i-1];
            p_ue[i] = p_ue[i-1]; p_d[i] = p_d[i-1]; p_new[i] = p_new[i-1]; p_a[i] = p_a[i-1]; p_s[i] = p_s[i-1]; p_ver[i] = p_ver[i-1];
        end
        p_v[0] = a_v || a_scr; p_scr[0] = a_scr; p_we[0] = a_v && req_we;
        p_rmw[0] = a_v && req_we && !(&req_wstrb); p_ce[0] = 0; p_ue[0] = 0;
        p_a[0] = a_scr ? m_scr : req_addr;
        if (a_scr) m_scr = m_scr + 1;
        if (a_v) n_ops = n_ops + 1;
        if (a_v && req_we && (&req_wstrb)) begin                 // full write
            shadow[req_addr] = word(req_addr, req_wdata) ^ m_inj;
            if (m_inj != 0) cov_inj = cov_inj + 1;
            m_inj = 0; gold[req_addr] = req_wdata; ver[req_addr] = ver[req_addr] + 1; alien[req_addr] = 0;
        end else if (p_v[0]) begin                                // reads the RAM
            raw  = shadow[p_a[0]];
            good = word(p_a[0], gold[p_a[0]]);
            x    = raw ^ good;
            nx   = 0; for (b = 0; b < N; b = b + 1) nx = nx + x[b];
            e_ce = !alien[p_a[0]] && nx == 1;
            e_ue = alien[p_a[0]] || nx > 1;
            p_ce[0] = e_ce; p_ue[0] = e_ue;
            p_d[0]  = e_ce ? gold[p_a[0]] : raw[DW-1:0];
            x       = word(p_a[0], raw[DW-1:0]) ^ raw;
            p_s[0]  = x[N-1:DW];
            p_ver[0] = ver[p_a[0]];
            if (e_ce && a_scr) cov_scr_ce = cov_scr_ce + 1;
            if (e_ue && a_scr) cov_scr_ue = cov_scr_ue + 1;
            if (e_ce && p_rmw[0]) cov_rmw_ce = cov_rmw_ce + 1;
            if (e_ue && p_rmw[0]) cov_rmw_ue = cov_rmw_ue + 1;
            if (e_ce) begin cov_ce = cov_ce + 1; if (p_v[1] && p_ce[1]) cov_b2b = cov_b2b + 1; end
            if (e_ue) cov_ue = cov_ue + 1;
            if (alien[p_a[0]]) cov_addr = cov_addr + 1;
            if (p_rmw[0]) begin
                dd = gold[p_a[0]];
                for (b = 0; b < NB; b = b + 1) if (req_wstrb[b]) dd[b*8 +: 8] = req_wdata[b*8 +: 8];
                p_new[0] = dd;
                if (!e_ue) gold[p_a[0]] = dd;
            end
        end
        if (inj_load) m_inj = inj_mask;
        if (!m_run) begin
            shadow[m_init] = word(m_init, {DW{1'b0}}); gold[m_init] = 0; alien[m_init] = 0; ver[m_init] = ver[m_init] + 1;
            m_init = m_init + 1; m_run = m_init == DEPTH;
        end
    end

    // Whole RAM against the shadow copy, in the middle of every clock
    integer q; reg same;
    always @(negedge clk) if (rst_n && m_run) begin
        same = 1;
        for (q = 0; q < DEPTH; q = q + 1) if (dut.u_ram.mem[q] !== shadow[q]) same = 0;
        chk(same, "RAM contents differ from the model");
    end

    // ---------------- stimulus ----------------
    function integer rn(input integer m); rn = $unsigned($random(seed)) % m; endfunction
    task rword(output [DW-1:0] v); integer z; begin for (z = 0; z < NB; z = z + 1) v[z*8 +: 8] = $random(seed); end endtask
    task tick; begin @(posedge clk); #1; end endtask
    task idle(input integer n); begin req_valid = 0; repeat (n) tick; end endtask
    task go; reg r; begin req_valid = 1; r = 0; while (!r) begin @(negedge clk); r = req_ready; tick; end req_valid = 0; end endtask
    task wr(input [AW-1:0] a, input [DW-1:0] d); begin req_we = 1; req_addr = a; req_wdata = d; req_wstrb = {NB{1'b1}}; go; end endtask
    task wp(input [AW-1:0] a, input [DW-1:0] d, input [NB-1:0] s); begin req_we = 1; req_addr = a; req_wdata = d; req_wstrb = s; go; end endtask
    task rd(input [AW-1:0] a); begin req_we = 0; req_addr = a; go; end endtask
    // A particle hits bit n of row a. Never more than two wrong bits in one row.
    task upset(input [AW-1:0] a, input integer n); integer z, c; reg [N-1:0] y; begin
        y = shadow[a] ^ word(a, gold[a]); y[n] = ~y[n]; c = 0;
        for (z = 0; z < N; z = z + 1) c = c + y[z];
        if (c <= 2 && !alien[a] && !rmw_open(a)) begin
            dut.u_ram.mem[a][n] = ~dut.u_ram.mem[a][n]; shadow[a][n] = ~shadow[a][n]; n_upset = n_upset + 1;
        end
    end endtask
    // Between the read and the write of a partial write, gold is already the new data.
    function rmw_open(input [AW-1:0] a); integer z; begin
        rmw_open = 0; for (z = 0; z < LAT; z = z + 1) if (p_v[z] && p_rmw[z] && !p_ue[z] && p_a[z] == a) rmw_open = 1;
    end endfunction
    // Row b now returns the word of row a, as with a broken address line.
    task misroute(input [AW-1:0] a, input [AW-1:0] b2); begin
        dut.u_ram.mem[b2] = dut.u_ram.mem[a]; shadow[b2] = shadow[a];
        if (ADDR_ECC) alien[b2] = 1; else gold[b2] = gold[a];     // without address ECC nobody notices
    end endtask
    task reset(input integer fill); integer z; begin
        #2 rst_n = 0; #1 req_valid = 0; inj_load = 0; log_clr = 0; scrub_en = 0;
        if (fill) for (z = 0; z < DEPTH; z = z + 1) begin dut.u_ram.mem[z] = {N{1'b0}} ^ {(N+31)/32{$random(seed)}}; end
        #20 @(negedge clk); rst_n = 1; tick;
    end endtask

    integer t, u, c0, hot; reg [DW-1:0] v; reg [AW-1:0] a1; reg [NB-1:0] st; reg r1;
    task busy_traffic(input integer ops, input integer pidle, input integer pupset, input integer hotrows);
        begin
            for (t = 0; t < ops; t = t + 1) begin
                if (rn(100) < pupset) begin
                    u = rn(hotrows); #1 upset(u, rn(N));
                    if (rn(6) == 0) upset(u, rn(N));
                end
                inj_load = rn(60) == 0;
                if (inj_load) begin inj_mask = 0; inj_mask[rn(N)] = 1; if (rn(3) == 0) inj_mask[rn(N)] = 1; end
                log_clr = rn(80) == 0;
                rword(v); st = $random(seed); if (rn(3) != 0) st = {NB{1'b1}};
                req_valid = rn(100) >= pidle; req_we = rn(2); req_addr = rn(hotrows); req_wdata = v; req_wstrb = st;
                // hold the request until it is accepted; the other inputs are one-clock pulses
                r1 = !req_valid;
                while (!r1) begin @(negedge clk); r1 = req_ready; if (!r1) begin tick; inj_load = 0; log_clr = 0; end end
                tick;
            end
            req_valid = 0; inj_load = 0; log_clr = 0;
        end
    endtask

    initial begin
        done = 0; model_reset;
        for (i = 0; i < DEPTH; i = i + 1) begin ver[i] = 0; alien[i] = 0; gold[i] = 0; shadow[i] = 0; end
        wait (start && u_ref.ready); rst_n = 0; on = 1;
        // T1: random power-up contents, then every row reads as a valid zero
        reset(1); wait (init_done); tick;
        for (t = 0; t < DEPTH; t = t + 1) rd(t);
        idle(5); chk(ce_count == 0 && ue_count == 0, "errors after init");
        // T2: speed. Full writes and reads take one clock, partial writes four.
        c0 = $time; for (t = 0; t < DEPTH; t = t + 1) begin rword(v); wr(t, v); end
        chk(($time - c0) == 10 * DEPTH, "full writes are not one per clock");
        c0 = $time; for (t = 0; t < DEPTH; t = t + 1) rd(t);
        chk(($time - c0) == 10 * DEPTH, "reads are not one per clock");
        idle(4); c0 = $time; for (t = 0; t < 8; t = t + 1) begin rword(v); wp(t, v, 0); end
        chk(($time - c0) == 10 * (4*7 + 1), "partial writes are not one per 4 clocks");
        idle(5);
        if (NB > 1) for (t = 0; t < NB; t = t + 1) begin rword(v); wp(3, v, 1 << t); rd(3); end
        idle(5);
        // T3: every bit of one row flips, is corrected and repaired
        for (t = 0; t < N; t = t + 1) begin upset(5, t); rd(5); idle(4); rd(5); end
        idle(5); chk(ce_count == (N < (1 << CNTW) ? N : (1 << CNTW) - 1) && ue_count == 0, "count after single errors");
        // T4: double error, partial write refused, full write heals
        log_clr = 1; tick; log_clr = 0;
        upset(6, 0); upset(6, N-1); rd(6); rword(v); wp(6, v, 1 % (1 << (NB-1))); rd(6); idle(5);
        chk(ue_count == 3 && irq_ue, "damaged word must stay damaged");
        rword(v); wr(6, v); rd(6); idle(5); chk(ue_count == 3, "full write must heal the word");
        // T5: repair races. A write follows the bad read after 0, 1, 2 or 3 idle clocks.
        for (t = 0; t < 4; t = t + 1) begin
            rword(v); upset(7, 2); rd(7); idle(t); wr(7, v); rd(7); idle(5); rd(7); idle(5);
            rword(v); upset(7, 2); rd(7); idle(t); wp(7, v, 1); rd(7); idle(5); rd(7); idle(5);
        end
        upset(7, 1); rd(7); rd(7); rd(7); rd(7); idle(5);
        // T6: wrong row, one or two address bits different
        for (t = 0; t < AW; t = t + 1) for (u = t; u < AW; u = u + 1) begin
            a1 = 4 ^ (1 << t); if (u != t) a1 = a1 ^ (1 << u);
            rword(v); wr(4, v); rword(v); wr(a1, v); idle(1);
            misroute(4, a1); rd(a1); wp(a1, v, 0); idle(5); rword(v); wr(a1, v); rd(a1); idle(4);
        end
        // T7: scrubber alone. All single errors vanish in one pass, without any read.
        scrub_gap = 3; scrub_en = 1;
        for (t = 0; t < DEPTH; t = t + 1) upset(t, rn(N));
        repeat (DEPTH * 5 + 20) tick;
        for (t = 0; t < DEPTH; t = t + 1) chk(dut.u_ram.mem[t] === word(t, gold[t]), "scrubber left an error");
        // T8: injection port, single and double. The mask works once.
        inj_mask = 0; inj_mask[1] = 1; inj_load = 1; tick; inj_load = 0; rword(v); wr(2, v); wr(3, v); rd(2); rd(3);
        inj_mask[DW] = 1; inj_load = 1; tick; inj_load = 0; wp(2, v, 0); rd(2); wr(2, v); idle(5);
        // T9: random traffic
        ce_limit = 5; scrub_gap = 0;
        busy_traffic(OPS/4, 30, 20, DEPTH);
        ce_limit = 0; scrub_gap = 20;
        busy_traffic(OPS/4, 0, 5, DEPTH);                          // no idle clock at all
        busy_traffic(OPS/4, 10, 50, 4);                            // few rows: many races
        // reset in the middle of traffic
        reset(1); scrub_en = 0; ce_limit = 3; wait (init_done); tick;
        busy_traffic(OPS/4, 5, 30, 3);
        idle(6);
        if (cov_ce == 0 || cov_ue == 0 || cov_scr_ce == 0 || cov_scr_ue == 0 || cov_cancel == 0 || cov_rmw_ce == 0 ||
            cov_rmw_ue == 0 || cov_inj == 0 || cov_force == 0 || cov_b2b == 0 || cov_repair == 0 || cov_pass == 0 ||
            cov_clrhit == 0 || (ADDR_ECC && cov_addr == 0) || (CNTW <= 6 && cov_sat == 0)) begin
            errors = errors + 1; $display("  [ERR] coverage hole");
        end
        $display("  %0s DW=%3d+%0d AW=%0d addr=%0d cnt=%2d: %7d checks, %0d errors | %0d ops, %0d upsets, %0d CE, %0d UE, %0d repairs, %0d cancelled, %0d RMW on bad words, %0d wrong-row reads, %0d forced scrub slots",
            HSIAO ? "Hsiao  " : "Hamming", DW, CW, AW, ADDR_ECC, CNTW, checks, errors, n_ops, n_upset, cov_ce, cov_ue, cov_repair, cov_cancel, cov_rmw_ce + cov_rmw_ue, cov_addr, cov_force);
        on = 0; done = 1;
    end
endmodule
