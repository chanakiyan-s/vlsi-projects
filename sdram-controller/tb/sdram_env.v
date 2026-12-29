`timescale 1ns/1ps
// =============================================================================
// One controller + one chip model + driver, scoreboard and exact-time checks
// The controller pins reach the chip 1.5 ns after the clock edge, the read data
// needs 0.5 ns to come back, like short wires on a board.
// =============================================================================
module sdram_env #(
    parameter CLK_PS = 10000, DW = 16, BA_W = 2, ROW_W = 13, COL_W = 9, BL = 4, CL = 2, DEPTH = 4,
              OPEN_PAGE = 1, ADDR_MAP = 0, REF_MAX = 4, GRADE = 0, OPS = 6000, SEED = 1,
              BENCH = 0                     // 1: only measure speed
)(
    input  wire start,
    output reg  done
);
    localparam LB = $clog2(BL), AW = BA_W + ROW_W + COL_W - LB, W = DW*BL, SW = DW/8*BL;
    localparam RCD = GRADE == 0 ? 20000 : GRADE == 1 ? 18000 : 15000;
    localparam RAS = GRADE == 0 ? 44000 : GRADE == 1 ? 42000 : 37000;
    integer checks = 0, errors = 0, model_errors = 0;
    reg     run = 0, clk = 0, rst_n = 1, power = 0;
    always  begin wait (run);  #(CLK_PS / 2000.0) clk = ~clk; end

    reg            v = 0, we = 0;  reg [AW-1:0] addr = 0;  reg [W-1:0] wd = 0;  reg [SW-1:0] st = 0;
    wire           ready, rv, init_done;  wire [W-1:0] rdata;
    wire           cke, cs_n, ras_n, cas_n, we_n, oe, chip_oe;
    wire [BA_W-1:0] ba;  wire [ROW_W-1:0] a;  wire [DW/8-1:0] dqm;  wire [DW-1:0] dq_o, chip_q, back;
    assign #0.5 back = chip_q;
    sdram_ctrl #(.CLK_PS(CLK_PS), .DW(DW), .BA_W(BA_W), .ROW_W(ROW_W), .COL_W(COL_W), .BL(BL), .CL(CL),
        .DEPTH(DEPTH), .OPEN_PAGE(OPEN_PAGE), .ADDR_MAP(ADDR_MAP), .REF_MAX(REF_MAX),
        .RCD_PS(RCD), .RP_PS(RCD), .RAS_PS(RAS), .RC_PS(GRADE == 0 ? 66000 : 60000),
        .RFC_PS(GRADE == 1 ? 60000 : 66000), .RRD_PS(GRADE == 0 ? 15000 : GRADE == 1 ? 12000 : 14000),
        .WR_PS(GRADE == 0 ? 15000 : GRADE == 1 ? 12000 : 14000)) dut (
        .clk(clk), .rst_n(rst_n), .req_valid(v), .req_ready(ready), .req_we(we), .req_addr(addr),
        .req_wdata(wd), .req_wstrb(st), .rsp_valid(rv), .rsp_rdata(rdata), .init_done(init_done),
        .sd_cke(cke), .sd_cs_n(cs_n), .sd_ras_n(ras_n), .sd_cas_n(cas_n), .sd_we_n(we_n), .sd_ba(ba), .sd_a(a),
        .sd_dqm(dqm), .sd_dq_o(dq_o), .sd_dq_oe(oe), .sd_dq_i(back));

    wire #1.5 b_cke = cke, b_cs = cs_n, b_ras = ras_n, b_cas = cas_n, b_we = we_n, b_oe = oe;
    wire [BA_W-1:0] #1.5 b_ba = ba;  wire [ROW_W-1:0] #1.5 b_a = a;
    wire [DW/8-1:0] #1.5 b_dqm = dqm;  wire [DW-1:0] #1.5 b_dq = dq_o;
    sdram_model #(.DW(DW), .BA_W(BA_W), .ROW_W(ROW_W), .COL_W(COL_W), .GRADE(GRADE), .REF_MAX(REF_MAX)) chip (
        .clk(clk), .cke(b_cke), .cs_n(b_cs), .ras_n(b_ras), .cas_n(b_cas), .we_n(b_we), .ba(b_ba), .a(b_a),
        .dqm(b_dqm), .dq_i(b_dq), .dq_i_oe(b_oe), .dq_o(chip_q), .dq_o_oe(chip_oe), .power_on(power), .restart(!rst_n));

    task err(input [8*48-1:0] m); begin
        errors = errors + 1;
        if (errors <= 5) $display("  ERROR %0s (t = %0.1f ns)", m, $realtime);
    end endtask

    // ---------------- address pool: every address in it has its own reference word ----------------
    localparam NW = 2*AW + 2, NC = 512, NR = 512, NS = 512, NP = NW + NC + NR + NS;
    localparam CLUS = NW, RAND = NW + NC, SEQ = NW + NC + NR;
    reg [AW-1:0] pool [0:NP-1];
    reg [W-1:0]  gold [0:NP-1];
    integer seed, i, j, dup;
    reg [AW-1:0] base;
    reg [BA_W-1:0] tb_;  reg [ROW_W-1:0] tr;  reg [COL_W-1:0] tc;  reg [AW+LB-1:0] f;
    task build_pool; begin
        if ((3 << (BA_W + COL_W - LB)) < NC + 100) begin $display("TEST FAILED: too few columns for the address pool");  $finish; end
        for (i = 0; i < AW; i = i + 1) begin                    // each address line on its own
            pool[i] = {{(AW-1){1'b0}}, 1'b1} << i;  pool[AW+i] = ~pool[i];
        end
        pool[2*AW] = 0;  pool[2*AW+1] = {AW{1'b1}};
        base = $random(seed);
        for (i = 0; i < NS; i = i + 1) pool[SEQ+i] = base + i;  // consecutive bursts
        for (i = CLUS; i < SEQ; i = i + 1) begin
            dup = 1;
            while (dup) begin
                if (i < RAND) begin                             // 3 rows in every bank: hits and conflicts
                    tb_ = $random(seed);  tc = $random(seed);
                    case ($unsigned($random(seed)) % 3) 0: tr = 1;  1: tr = 13'h1234;  2: tr = 13'h0555; endcase
                    f = ADDR_MAP ? {tb_, tr, tc} : {tr, tb_, tc};
                    pool[i] = f >> LB;
                end else pool[i] = $random(seed);
                dup = 0;
                for (j = 0; j < NP; j = j + 1) if (j != i && (j < i || j >= SEQ) && pool[j] == pool[i]) dup = 1;
            end
        end
        for (i = 0; i < NW; i = i + 1)                          // the walking addresses can hit the others
            for (j = NW; j < NP; j = j + 1) if (pool[j] == pool[i]) pool[i] = pool[NW-1];
    end endtask

    // ---------------- scoreboard ----------------
    integer cur = 0, wp = 0, rp = 0, cyc = 0, last_rsp = 0, last_acc = 0, k;
    reg [W-1:0] exp [0:255];
    integer cov_full = 0, cov_urgent = 0, cov_idle = 0, cov_look = 0, cov_mask = 0, cov_drain = 0, cov_pre2 = 0;
    integer cov_wr_rd = 0, cov_rd_wr = 0;  reg last_we = 0;
    // Bad look-ahead decisions cost time but never give wrong data, so the data check
    // can't see them. This one can: every ACTIVATE and PRECHARGE must serve the oldest
    // waiting request of that bank. The list of requests is the testbench's own.
    reg [AW-1:0] wait_a [0:255];  integer w_in = 0, w_out = 0, w;
    task useful(input [BA_W-1:0] b, input [ROW_W-1:0] r, input is_act); begin
        w = w_out;
        while (w < w_in && bank(wait_a[w % 256]) != b) w = w + 1;
        checks = checks + 1;
        if (w == w_in) err("ACTIVATE or PRECHARGE for nobody");
        else if (is_act ? row(wait_a[w % 256]) != r : row(wait_a[w % 256]) == r)
            err(is_act ? "ACTIVATE of the wrong row" : "PRECHARGE of a row that is still needed");
    end endtask

    // Watchdog: a locked-up controller must be reported, not waited for
    integer stuck = 0;  reg quick;  initial quick = $test$plusargs("quick");
    always @(posedge clk) begin
        stuck = (v && !ready) ? stuck + 1 : 0;
        if (stuck > 3000) err("the controller accepts no more requests");
        if (stuck > 3000 || (quick && errors + chip.errors > 20)) begin
            $display("\n*** TEST FAILED : stopped after %0d errors ***\n", errors + chip.errors);  $finish;
        end
    end

    always @(posedge clk) begin
        cyc = cyc + 1;
        if (!rst_n) w_out = w_in;
        else begin
            if (dut.do_act) useful(dut.act_ba, dut.act_row, 1'b1);
            if (dut.do_pre) useful(dut.pre_ba, dut.b_row[dut.pre_ba], 1'b0);
            if (dut.do_rd || dut.do_wr) w_out = w_out + 1;
            if (v && ready) begin wait_a[w_in % 256] = addr;  w_in = w_in + 1; end
            if (rv) begin
                checks = checks + 1;  last_rsp = cyc;
                if (rp == wp) err("a response nobody asked for");
                else begin
                    if (rdata !== exp[rp % 256]) begin
                        err("wrong read data");
                        if (errors <= 5) $display("        expected %h, got %h", exp[rp % 256], rdata);
                    end
                    rp = rp + 1;
                end
            end
            if (v && ready) begin
                last_acc = cyc;
                if (pool[cur] !== addr) err("testbench: address and index differ");
                if (we) begin
                    for (k = 0; k < SW; k = k + 1) if (st[k]) gold[cur][k*8 +: 8] = wd[k*8 +: 8];
                    if (st != {SW{1'b1}}) cov_mask = cov_mask + 1;
                end else begin exp[wp % 256] = gold[cur];  wp = wp + 1; end
            end
            if (v && !ready) cov_full = cov_full + 1;
            if (dut.do_ref && dut.debt > 1) cov_drain = cov_drain + 1;
            if (dut.do_ref && !dut.q_valid[0]) cov_idle = cov_idle + 1;
            if (dut.do_ref &&  dut.q_valid[0]) cov_urgent = cov_urgent + 1;
            if (dut.do_act && !dut.can_act[0]) cov_look = cov_look + 1;
            if (dut.do_pre && !dut.can_pre[0]) cov_pre2 = cov_pre2 + 1;
            if (dut.do_rd) begin if (last_we)  cov_wr_rd = cov_wr_rd + 1;  last_we = 0; end
            if (dut.do_wr) begin if (!last_we) cov_rd_wr = cov_rd_wr + 1;  last_we = 1; end
        end
    end

    // ---------------- driver ----------------
    function [W-1:0] rnd(input integer dummy);
        for (rnd_i = 0; rnd_i < 8; rnd_i = rnd_i + 1) rnd = (rnd << 32) | {{W{1'b0}}, $random(seed)};
    endfunction
    integer rnd_i;
    task send(input integer idx, input w, input [SW-1:0] strb); begin
        cur <= idx;  v <= 1;  we <= w;  addr <= pool[idx];  st <= strb;  wd <= rnd(0);
        @(posedge clk);  while (!ready) @(posedge clk);
        v <= 0;
    end endtask
    task idle(input integer n); repeat (n) @(posedge clk); endtask
    integer guard;
    task drain; begin
        guard = 0;
        while ((rp != wp || dut.q_valid != 0) && guard < 3000) begin @(posedge clk);  guard = guard + 1; end
        if (guard == 3000) err("the controller is stuck");
        idle(12);
    end endtask
    task start_up(input integer cold); integer t0; begin        // cold: power also comes up now
        v <= 0;  #1 rst_n = 0;  if (cold) begin power = 0;  #1 power = 1; end
        run = 1;  #(CLK_PS / 1000.0 * 2.3) rst_n = 1;  t0 = cyc;
        rp = 0;  wp = 0;
        while (!init_done && cyc - t0 < 60000) @(posedge clk);
        checks = checks + 1;
        if (!init_done) err("power-up never ends");
        if (chip.n_lmr == 0 || chip.bl != BL || chip.cl != CL) err("mode register holds the wrong value");
    end endtask
    task fill;     for (n = 0; n < NP; n = n + 1) send(n, 1'b1, {SW{1'b1}}); endtask
    task readback; begin for (n = 0; n < NP; n = n + 1) send(n, 1'b0, {SW{1'b0}});  drain; end endtask

    integer n, idx, seqp, where, wr_pct, gap_pct;
    task traffic(input integer ops); begin                      // random mix, the style changes all the time
        for (n = 0; n < ops; n = n + 1) begin
            if (n % 50 == 0) begin
                where   = $unsigned($random(seed)) % 5;
                wr_pct  = (($unsigned($random(seed)) % 5) * 25);
                gap_pct = ($unsigned($random(seed)) % 3) * 15;
                seqp    = $unsigned($random(seed)) % NS;
            end
            case (where)
                0: idx = $unsigned($random(seed)) % NP;
                1: idx = CLUS + $unsigned($random(seed)) % NC;
                2: begin idx = SEQ + seqp;  seqp = (seqp + 1) % NS; end
                3: idx = SEQ + (seqp & ~7) + $unsigned($random(seed)) % 8;      // a few words, again and again
                4: idx = RAND + $unsigned($random(seed)) % NR;
            endcase
            send(idx, $unsigned($random(seed)) % 100 < wr_pct, ($unsigned($random(seed)) % 3) ? {SW{1'b1}} : rnd(0));
            if ($unsigned($random(seed)) % 100 < gap_pct) idle($unsigned($random(seed)) % 12);
            if ($unsigned($random(seed)) % 1000 == 0) idle(CLK_PS > 9000 ? 900 : 1700);
        end
        drain;
    end endtask

    // ---------------- exact latency, right after a refresh so that no other one can disturb ----------------
    function integer up(input integer ps);  up = (ps + CLK_PS - 1) / CLK_PS; endfunction
    task latency(input integer id, input integer want, input [8*48-1:0] what); integer got; begin
        send(id, 1'b0, {SW{1'b0}});  @(posedge clk) got = last_acc;
        drain;  got = last_rsp - got;  checks = checks + 1;
        if (got != want) begin err(what);  $display("        expected %0d clocks, got %0d", want, got); end
    end endtask
    integer r0, hit, x0, x1, x2, x3;
    task find; begin                                            // four addresses with a known relation
        x0 = CLUS;  x1 = -1;  x2 = -1;  x3 = -1;
        for (i = CLUS + 1; i < CLUS + NC; i = i + 1) begin
            if (bank(pool[i]) == bank(pool[x0]) && row(pool[i]) == row(pool[x0])) x1 = i;
            if (bank(pool[i]) == bank(pool[x0]) && row(pool[i]) != row(pool[x0])) x2 = i;
        end
        for (i = CLUS + 1; i < CLUS + NC; i = i + 1) if (bank(pool[i]) != bank(pool[x0])) x3 = i;
        if (x1 < 0 || x2 < 0 || x3 < 0) err("testbench: address search failed");
    end endtask
    function [BA_W-1:0] bank(input [AW-1:0] p);
        bank = ADDR_MAP ? p >> (AW - BA_W) : p >> (COL_W - LB);
    endfunction
    function [ROW_W-1:0] row(input [AW-1:0] p);
        row = ADDR_MAP ? p >> (COL_W - LB) : p >> (COL_W - LB + BA_W);
    endfunction
    task exact; begin
        find;
        r0 = chip.n_ref;  while (chip.n_ref == r0 || dut.debt != 0) @(posedge clk);   // a batch may be running
        idle(16);
        hit = 2 + CL + BL;
        if (OPEN_PAGE) begin
            latency(x0, hit + up(RCD), "latency, bank closed");
            latency(x1, hit, "latency, row already open");
            latency(x2, hit + 2 * up(RCD), "latency, wrong row open");
            latency(x3, hit + up(RCD), "latency, other bank");
            latency(x2, hit, "latency, row still open");
        end else begin                                          // tRAS must be over when the chip closes the row
            i = (up(RAS) - BL > up(RCD)) ? up(RAS) - BL : up(RCD);
            latency(x0, hit + i, "latency, closed page");
            latency(x1, hit + i, "latency, closed page, same row");
            latency(x3, hit + i, "latency, closed page, other bank");
        end
    end endtask

    // ---------------- speed: share of clocks in which the data bus carries data ----------------
    //  what 0: sequential reads  1: sequential writes  2: random reads  3: random, half writes  4: one bank, new row
    integer b0;  real util;
    task bench(input integer what, input integer ops); begin
        drain;  b0 = cyc;
        for (n = 0; n < ops; n = n + 1) case (what)
            0: send(SEQ + n % NS, 1'b0, {SW{1'b1}});
            1: send(SEQ + n % NS, 1'b1, {SW{1'b1}});
            2: send(RAND + $unsigned($random(seed)) % NR, 1'b0, {SW{1'b1}});
            3: send(RAND + $unsigned($random(seed)) % NR, $random(seed), {SW{1'b1}});
            4: send(n[0] ? x0 : x2, 1'b0, {SW{1'b1}});
        endcase
        while (dut.q_valid != 0) @(posedge clk);
        util = 100.0 * ops * BL / (cyc - b0);
        drain;
    end endtask

    integer u0;
    initial begin
        done = 0;  seed = SEED;
        wait (start);
        build_pool;
        start_up(1);  fill;
        if (!BENCH) begin
            readback;
            exact;
            traffic(OPS);
            bench(0, 4000);  u0 = 9400;                         // refresh costs a little
            checks = checks + 1;
            if (OPEN_PAGE && DEPTH > 1 && BL > 2 && util < 94.0) err("sequential reads are slower than promised");
            // (with depth 1 the queue is empty after each request, so refreshes never pile up)
            // reset while idle: the chip keeps its data and starts up again
            drain;  start_up(0);  readback;
            // reset in the middle of traffic
            fork begin : t for (n = 0; n < 200; n = n + 1) send(n, n[0], {SW{1'b1}}); end
                 begin idle(150);  disable t; end join
            start_up(0);  fill;  traffic(OPS / 4);  readback;
            checks = checks + 1;
            if (cov_full == 0 || cov_urgent == 0 || cov_idle == 0 || cov_mask == 0 || cov_wr_rd == 0 || cov_rd_wr == 0
                || (REF_MAX > 1 && DEPTH > 1 && cov_drain == 0) || (DEPTH > 1 && BL > 1 && cov_look == 0)
                || (DEPTH > 1 && OPEN_PAGE && cov_pre2 == 0)) err("coverage hole: a difficult case never happened");
            finish_line;
        end
        done = 1;  if (!BENCH) run = 0;
    end
    task finish_line; begin
        model_errors = chip.errors;
        $display("[%4.0f MHz x%-2d CL%0d BL%0d %s depth %0d map %0d ref %0d %0d banks] %7d reads %7d writes %6d ACT %4d refresh | look-ahead %5d, urgent %3d, idle %3d | %0s",
            1.0e6 / CLK_PS, DW, CL, BL, OPEN_PAGE ? "open  " : "closed", DEPTH, ADDR_MAP, REF_MAX, 1 << BA_W,
            chip.n_rd, chip.n_wr, chip.n_act, cov_urgent + cov_idle, cov_look, cov_urgent, cov_idle,
            errors + chip.errors ? "FAIL" : "ok");
        checks = checks + chip.n_rd + chip.n_wr + chip.n_act + chip.n_pre + cov_urgent + cov_idle;   // each one is checked by the chip
        errors = errors + chip.errors;
    end endtask
endmodule
