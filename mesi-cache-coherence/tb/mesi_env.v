`timescale 1ns/1ps
// One system under test with its clock, memory, core drivers and checkers.
//
// Two independent reference models:
//  1. A flat memory without any cache. Every finished operation is applied to
//     it at once, and every load must return its present value.
//  2. A protocol table. It follows the bus transactions and predicts the state
//     and tag of every cache line, the command of every transaction, and
//     whether main memory is read or written.
module mesi_env #(
    parameter N = 4, SETS = 8, LINE_WORDS = 4, DW = 32, PROTO = 1, AW = 12,
    parameter NAME = "?"
) (input wire go, output reg finished);
    localparam LB = LINE_WORDS*DW, OFF = $clog2(DW/8), WL = $clog2(LINE_WORDS);
    localparam LA = AW - $clog2(LB/8), CW = (N < 2) ? 1 : $clog2(N);
    localparam WORDS = 1 << (AW - OFF), LINES = 1 << LA;
    localparam [1:0] RD = 0, RDX = 1, UPGR = 2, WB = 3;
    localparam [1:0] LOAD = 0, STORE = 1, ADD = 2, SWAP = 3;
    localparam [2:0] I = 0, S = 1, E = 2, M = 3, O = 4;

    reg clk = 0, rst_n = 0, run = 0;
    initial forever begin wait (run); #5 clk = ~clk; end

    reg  [N-1:0]      cv = 0;
    reg  [2*N-1:0]    cop;
    reg  [AW*N-1:0]   ca;
    reg  [DW*N-1:0]   cw;
    reg  [DW/8*N-1:0] cs;
    wire [N-1:0]      cr, rv;
    wire [DW*N-1:0]   rd;
    wire              mv, mwe, evv;
    reg               mr = 0, mrv = 0;
    wire [LA-1:0]     ma, eva;
    wire [LB-1:0]     mwl;
    reg  [LB-1:0]     mrl;
    wire [CW-1:0]     evc;
    wire [1:0]        evk;

    mesi_system #(.N(N), .AW(AW), .DW(DW), .SETS(SETS), .LINE_WORDS(LINE_WORDS), .PROTO(PROTO)) dut (
        .clk(clk), .rst_n(rst_n), .cpu_valid(cv), .cpu_ready(cr), .cpu_op(cop), .cpu_addr(ca),
        .cpu_wdata(cw), .cpu_wstrb(cs), .cpu_rvalid(rv), .cpu_rdata(rd),
        .mem_valid(mv), .mem_ready(mr), .mem_we(mwe), .mem_addr(ma), .mem_wline(mwl),
        .mem_rvalid(mrv), .mem_rline(mrl),
        .ev_valid(evv), .ev_core(evc), .ev_cmd(evk), .ev_addr(eva));

    // ------------------------------------------------------------ bookkeeping
    integer errors = 0;
    longint checks = 0;
    task err(input [8*70-1:0] m); begin
        errors = errors + 1;
        if (errors <= 10) $display("  ERROR %0s: %0s (t = %0t)", NAME, m, $time);
        if ($test$plusargs("stop")) $finish;
    end endtask
    `define CHK(ok, msg) begin checks = checks + 1; if (!(ok)) err(msg); end

    // ------------------------------------------------------------ main memory
    reg [LB-1:0] mem [0:LINES-1];
    integer stall = 0;                       // chance of a wait, in %
    reg     rpend = 0;
    reg [LA-1:0] raddr;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin mr <= 0; mrv <= 0; rpend <= 0; mrl <= {LB{1'bx}}; end
        else begin
            mr  <= ($urandom % 100 >= stall);
            mrv <= 0; mrl <= {LB{1'bx}};
            if (mv && mr) begin
                if (mwe) mem[ma] <= mwl;
                else begin rpend <= 1; raddr <= ma; end
            end
            if (rpend || (mv && mr && !mwe))
                if ($urandom % 100 >= stall) begin
                    mrv <= 1; mrl <= mem[rpend ? raddr : ma]; rpend <= 0;
                end
        end

    // ------------------------------------------------------------ a look into the caches
    wire [2:0]    ds [0:N-1][0:SETS-1];
    wire [LA-1:0] dl [0:N-1][0:SETS-1];      // line address
    wire [LB-1:0] dd [0:N-1][0:SETS-1];
    genvar g, q;
    generate for (g = 0; g < N; g = g + 1) for (q = 0; q < SETS; q = q + 1) begin : g_look
        assign ds[g][q] = dut.g_core[g].u_cache.state[3*q +: 3];
        assign dl[g][q] = dut.g_core[g].u_cache.tag[q] * SETS + q;
        assign dd[g][q] = dut.g_core[g].u_cache.data[q];
    end endgenerate
    wire [N-1:0] w_clash, w_req; wire [1:0] w_cmd [0:N-1];
    generate for (g = 0; g < N; g = g + 1) begin : g_look2
        assign w_clash[g] = dut.g_core[g].u_cache.clash && dut.g_core[g].u_cache.allowed && dut.g_core[g].u_cache.busy;
        assign w_req[g]   = dut.g_core[g].u_cache.bus_req;
        assign w_cmd[g]   = dut.g_core[g].u_cache.bus_cmd;
    end endgenerate
    wire bus_idle = (dut.u_bus.bs == 0);

    // ------------------------------------------------------------ model 1: flat memory
    reg [DW-1:0] flat [0:WORDS-1];
    reg [N-1:0]  pend = 0;
    reg [1:0]    pop [0:N-1];
    reg [AW-1:0] pa  [0:N-1];
    reg [DW-1:0] pw  [0:N-1];
    reg [DW/8-1:0] ps [0:N-1];
    integer      age [0:N-1], passed [0:N-1];
    longint      ops = 0;
    function [LB-1:0] flat_line(input integer l);
        integer w; for (w = 0; w < LINE_WORDS; w = w + 1) flat_line[DW*w +: DW] = flat[l*LINE_WORDS + w];
    endfunction

    // ------------------------------------------------------------ model 2: protocol table
    reg [2:0]    ts [0:N-1][0:SETS-1];
    reg [LA-1:0] tl [0:N-1][0:SETS-1];
    reg [2:0]    ns [0:N-1];                  // states after the present transaction
    reg          tr_open = 0, exp_r = 0, exp_w = 0;
    reg [LA-1:0] tr_line;
    reg [1:0]    tr_cmd;
    reg [CW-1:0] tr_core;
    // counters and coverage
    integer n_cmd [0:3], n_memr = 0, n_memw = 0, n_c2c = 0, n_inv = 0;
    integer cov_conv = 0, cov_wbsteal = 0, cov_silent = 0, cov_o = 0, cov_clash = 0, cov_same = 0, cov_b2b = 0;
    longint cyc = 0;
    reg [SETS-1:0] touched = 0, look;
    reg [1:0] first_cmd [0:N-1];
    reg [N-1:0] asked = 0;

    task open_transaction;
        integer c, k, s, others, owner; reg [LA-1:0] need; reg [1:0] want;
        begin
            c = evc; need = pa[c] >> (OFF + WL); s = need % SETS;
            `CHK(pend[c], "bus transaction without a request")
            `CHK(!tr_open, "new transaction before the last one ended")
            // what does this request need, given the states now?
            if (ts[c][s] != I && tl[c][s] == need) want = UPGR;
            else if (ts[c][s] == M || ts[c][s] == O) want = WB;
            else want = (pop[c] == LOAD) ? RD : RDX;
            `CHK(evk == want, "wrong bus command")
            `CHK(eva == ((want == WB) ? tl[c][s] : need), "wrong bus address")
            if (want == UPGR && !(ts[c][s] == S || ts[c][s] == O) || want == UPGR && pop[c] == LOAD)
                err("transaction was not necessary");
            if (asked[c] && first_cmd[c] == UPGR && want == RDX) cov_conv = cov_conv + 1;
            if (asked[c] && first_cmd[c] == WB   && want != WB)  cov_wbsteal = cov_wbsteal + 1;
            asked[c] = 0;
            others = 0; owner = -1;
            for (k = 0; k < N; k = k + 1) begin
                ns[k] = ts[k][s];
                if (k != c && ts[k][s] != I && tl[k][s] == need && want != WB) begin
                    others = others + 1;
                    if (ts[k][s] == M || ts[k][s] == O) owner = k;
                    if (want == RD) ns[k] = (owner == k && PROTO == 2) ? O : S;
                    else begin ns[k] = I; n_inv = n_inv + 1; end
                end
            end
            case (want)
                RD:      ns[c] = (others > 0 || PROTO == 0) ? S : E;
                RDX, UPGR: ns[c] = M;
                WB:      ns[c] = I;
            endcase
            exp_r = (want == RD || want == RDX) && owner < 0;
            exp_w = (want == WB) || (want == RD && owner >= 0 && PROTO != 2);
            if (owner >= 0 && want != UPGR) n_c2c = n_c2c + 1;
            if (owner >= 0 && PROTO == 2 && want == RD) cov_o = cov_o + 1;
            n_cmd[want] = n_cmd[want] + 1;
            tr_open = 1; tr_cmd = want; tr_core = c; tr_line = (want == WB) ? tl[c][s] : need;
            for (k = 0; k < N; k = k + 1) begin
                if (k != c && asked[k]) begin
                    passed[k] = passed[k] + 1;
                    `CHK(passed[k] <= N-1, "unfair arbitration")
                end
            end
            passed[c] = 0;
        end
    endtask

    integer c, k, s, w, b, nm, nv, dirtyowner;
    reg [DW-1:0] nw, old;
    reg [LA-1:0] la;
    always @(posedge clk) if (rst_n) begin
        cyc = cyc + 1;
        // ---- bus and memory
        if (evv) open_transaction;
        if (mv) begin
            `CHK(tr_open && ma == tr_line && (mwe ? exp_w : exp_r), "memory access not expected")
            if (mr) begin
                if (mwe) begin n_memw = n_memw + 1; exp_w = 0; `CHK(mwl === flat_line(ma), "wrong data written to memory") end
                else begin n_memr = n_memr + 1; exp_r = 0; end
            end
        end
        if (bus_idle && tr_open) begin        // the transaction is over
            tr_open = 0; touched[tr_line % SETS] = 1;
            `CHK(!exp_r && !exp_w, "memory access missing")
            s = tr_line % SETS;
            for (k = 0; k < N; k = k + 1) ts[k][s] = ns[k];
            if (tr_cmd != WB) tl[tr_core][s] = tr_line;
        end
        // ---- states, and the two coherence rules
        // Every clock for the sets in use, every 32 clocks for all sets
        look = (cyc % 32 == 0) ? {SETS{1'b1}} : touched;
        if (tr_open || evv) look[tr_line % SETS] = 1;
        touched = 0;
        if (tr_open) touched[tr_line % SETS] = 1;
        for (s = 0; s < SETS; s = s + 1) if (look[s]) begin
            for (c = 0; c < N; c = c + 1) if (ds[c][s] != I) begin
                `CHK(dd[c][s] === flat_line(dl[c][s]), "a cache holds an old value")
                nv = 0; dirtyowner = 0;
                for (k = 0; k < N; k = k + 1) if (ds[k][s] != I && dl[k][s] == dl[c][s]) begin
                    nv = nv + 1; if (ds[k][s] == M || ds[k][s] == O) dirtyowner = dirtyowner + 1;
                end
                if (ds[c][s] == M || ds[c][s] == E) `CHK(nv == 1, "a writable copy is not the only copy")
                if (ds[c][s] == O) `CHK(dirtyowner == 1 && PROTO == 2, "two owners")
                if (bus_idle && !dirtyowner) `CHK(mem[dl[c][s]] === flat_line(dl[c][s]), "memory is old, but no cache is dirty")
            end
            if (bus_idle && !tr_open) for (c = 0; c < N; c = c + 1) begin
                `CHK(ds[c][s] === ts[c][s], "state differs from the protocol table")
                if (ts[c][s] != I) `CHK(dl[c][s] === tl[c][s], "tag differs from the protocol table")
            end
        end
        // ---- finished operations: loads first, then writes
        for (c = 0; c < N; c = c + 1) if (rv[c]) begin
            `CHK(pend[c], "answer without a request")
            old = flat[pa[c] >> OFF];
            `CHK(rd[DW*c +: DW] === old, "wrong read data")
            for (k = 0; k < c; k = k + 1) if (rv[k] && (pa[k] >> (OFF+WL)) == (pa[c] >> (OFF+WL))) begin
                cov_same = cov_same + 1;
                `CHK(pop[c] == LOAD && pop[k] == LOAD, "two cores use a line at once, and one writes")
            end
        end
        for (c = 0; c < N; c = c + 1) begin
            if (w_clash[c]) cov_clash = cov_clash + 1;
            if (rv[c]) begin
                ops = ops + 1; pend[c] = 0; asked[c] = 0;
                if (cv[c] && cr[c]) cov_b2b = cov_b2b + 1;
                if (pop[c] != LOAD) begin
                    old = flat[pa[c] >> OFF];
                    nw  = (pop[c] == ADD) ? old + pw[c] : pw[c];
                    for (b = 0; b < DW/8; b = b + 1)
                        if (pop[c] != STORE || ps[c][b]) old[8*b +: 8] = nw[8*b +: 8];
                    flat[pa[c] >> OFF] = old;
                    la = pa[c] >> (OFF + WL); s = la % SETS; touched[s] = 1;
                    if (ts[c][s] == E) begin
                        cov_silent = cov_silent + 1; ts[c][s] = M;
                        // the bus may be busy with another line of this set
                        if (tr_open && tr_core != c && tr_line % SETS == s && ns[c] == E) ns[c] = M;
                    end
                end
            end
            if (pend[c]) begin
                age[c] = age[c] + 1;
                if (age[c] == 3000) begin err("a request never finishes"); $finish; end
                if (w_req[c] && !asked[c]) begin asked[c] = 1; first_cmd[c] = w_cmd[c]; end
            end
            if (cv[c] && cr[c]) begin
                `CHK(!pend[c], "second request accepted too early")
                pend[c] = 1; age[c] = 0; passed[c] = 0;
                pop[c] = cop[2*c +: 2]; pa[c] = ca[AW*c +: AW]; pw[c] = cw[DW*c +: DW]; ps[c] = cs[DW/8*c +: DW/8];
            end
        end
    end

    // ------------------------------------------------------------ driving a core
    // Drive with nonblocking assignments at the clock edge, one operation at a time
    reg [DW-1:0] res [0:N-1];
    integer      lat [0:N-1];
    task automatic op(input integer c, input [1:0] o, input integer addr, input [DW-1:0] d);
        op_strb(c, o, addr, d, {DW/8{1'b1}});
    endtask
    task automatic op_strb(input integer c, input [1:0] o, input integer addr, input [DW-1:0] d, input [DW/8-1:0] st);
        integer t; begin
            cv[c] <= 1; cop[2*c +: 2] <= o; ca[AW*c +: AW] <= addr; cw[DW*c +: DW] <= d; cs[DW/8*c +: DW/8] <= st;
            @(posedge clk); while (!cr[c]) @(posedge clk);
            cv[c] <= 0; t = 0;
            do begin @(posedge clk); t = t + 1; end while (!rv[c]);
            res[c] = rd[DW*c +: DW]; lat[c] = t;
        end
    endtask
    function integer addr_of(input integer l, input integer wd); addr_of = (l*LINE_WORDS + wd) << OFF; endfunction

    task reset; integer i, x; begin
        rst_n = 0; cv = 0; #1;
        for (i = 0; i < LINES; i = i + 1) for (x = 0; x < LINE_WORDS; x = x + 1) flat[i*LINE_WORDS + x] = mem[i][DW*x +: DW];
        for (i = 0; i < N; i = i + 1) begin
            pend[i] = 0; asked[i] = 0; age[i] = 0; passed[i] = 0;
            for (x = 0; x < SETS; x = x + 1) begin ts[i][x] = I; tl[i][x] = 0; end
        end
        tr_open = 0; exp_r = 0; exp_w = 0;
        repeat (2) @(posedge clk);
        rst_n <= 1; repeat (2) @(posedge clk);
    end endtask
    integer b_cyc, b_memr, b_memw, b_cmd [0:3];
    task mark; integer i; begin b_cyc = cyc; b_memr = n_memr; b_memw = n_memw; for (i = 0; i < 4; i = i + 1) b_cmd[i] = n_cmd[i]; end endtask

    // One process per core. A test sets the job and starts all of them.
    integer job = 0, amount = 0, p_ops = 100, hot = 4, p_load = 50;
    reg     start = 0;
    reg [N-1:0] done = 0;
    reg [N-1:0] seen [0:4095];
    integer lit_r [0:3];
    integer dly [0:3];
    localparam BASE = SETS;                   // first line used by the programs
    localparam FLAG_LINE = BASE + (SETS > 1 ? 1 : SETS);
    task automatic program_of(input integer c);
        integer i, a, n; reg got;
        case (job)
        0: begin                              // random traffic, requests back to back
            n = 0; cv[c] <= 0;
            while (n < amount) begin
                @(posedge clk);
                if (!cv[c] || cr[c]) begin
                    if (cv[c]) n = n + 1;
                    cv[c] <= (n < amount) && ($urandom % 100 < p_ops);
                    cop[2*c +: 2] <= ($urandom % 100 < p_load) ? LOAD : 1 + $urandom % 3;
                    a = $urandom % hot;
                    // lines that share sets, so that they also push each other out
                    ca[AW*c +: AW] <= (((a % 2) * SETS + (a / 2) % SETS + (a / (2*SETS)) * 2 * SETS) * LINE_WORDS + $urandom % LINE_WORDS) << OFF;
                    cw[DW*c +: DW] <= {$urandom, $urandom, $urandom, $urandom};
                    cs[DW/8*c +: DW/8] <= $urandom;
                end
            end
            while (pend[c] || cv[c]) @(posedge clk);
        end
        1: for (i = 0; i < amount; i = i + 1) begin     // atomic counter
            op(c, ADD, addr_of(BASE, 0), 1);
            if (seen[res[c] & 4095] != 0) err("two cores got the same ticket");
            seen[res[c] & 4095][c] = 1;
        end
        2: for (i = 0; i < amount; i = i + 1)           // own counters in ONE line (false sharing)
            begin op(c, LOAD, addr_of(BASE, c % LINE_WORDS), 0); op(c, STORE, addr_of(BASE, c % LINE_WORDS), res[c] + 1); end
        3: for (i = 0; i < amount; i = i + 1)           // own counters, one line each
            begin op(c, LOAD, addr_of(BASE + c, 0), 0); op(c, STORE, addr_of(BASE + c, 0), res[c] + 1); end
        4, 5: for (i = 0; i < amount; i = i + 1) begin  // spin lock; the counter update is NOT atomic
            got = 0;
            while (!got) begin
                if (job == 5) begin                     // test and test-and-set: wait on the own copy
                    op(c, LOAD, addr_of(BASE, 0), 0);
                    while (res[c] != 0) op(c, LOAD, addr_of(BASE, 0), 0);
                end
                op(c, SWAP, addr_of(BASE, 0), 1); got = (res[c] == 0);
            end
            op(c, LOAD, addr_of(FLAG_LINE, 0), 0);
            repeat (40) @(posedge clk);
            op(c, STORE, addr_of(FLAG_LINE, 0), res[c] + 1);
            op(c, STORE, addr_of(BASE, 0), 0);
        end
        6: if (c == 0) for (i = 1; i <= amount; i = i + 1) begin   // one writer, all others read
                op(0, STORE, addr_of(BASE, 0), i);
                for (a = 1; a < N; a = a + 1) while (flat[addr_of(FLAG_LINE, 0) >> OFF] != i*(N-1)) @(posedge clk);
           end else for (i = 1; i <= amount; i = i + 1) begin
                op(c, LOAD, addr_of(BASE, 0), 0); while (res[c] != i) op(c, LOAD, addr_of(BASE, 0), 0);
                op(c, ADD, addr_of(FLAG_LINE, 0), 1);
           end
        // litmus tests: X = line BASE, Y = line FLAG_LINE
        10: if (c < 2) begin                            // store buffering
                repeat (dly[c]) @(posedge clk);
                op(c, STORE, addr_of(c ? FLAG_LINE : BASE, 0), 1);
                op(c, LOAD,  addr_of(c ? BASE : FLAG_LINE, 0), 0); lit_r[c] = res[c];
            end
        11: if (c == 0) begin                           // message passing
                repeat (dly[0]) @(posedge clk);
                op(0, STORE, addr_of(BASE, 0), 1); op(0, STORE, addr_of(FLAG_LINE, 0), 1);
            end else if (c == 1) begin
                repeat (dly[1]) @(posedge clk);
                op(1, LOAD, addr_of(FLAG_LINE, 0), 0); lit_r[0] = res[1];
                op(1, LOAD, addr_of(BASE, 0), 0);      lit_r[1] = res[1];
            end
        12: if (c < 2) begin                            // two writers of independent data
                repeat (dly[c]) @(posedge clk);
                op(c, STORE, addr_of(c ? FLAG_LINE : BASE, 0), 1);
            end else if (c < 4) begin                   // two readers, opposite order
                repeat (dly[c]) @(posedge clk);
                op(c, LOAD, addr_of(c == 2 ? BASE : FLAG_LINE, 0), 0); lit_r[2*(c-2)] = res[c];
                op(c, LOAD, addr_of(c == 2 ? FLAG_LINE : BASE, 0), 0); lit_r[2*(c-2)+1] = res[c];
            end
        endcase
    endtask
    generate for (g = 0; g < N; g = g + 1) begin : g_prog
        initial forever begin @(posedge start); program_of(g); done[g] = 1; end
    end endgenerate
    task run_job(input integer j, input integer n); begin
        job = j; amount = n; done = 0; start = 1; wait (&done); start = 0; @(posedge clk);
        while (!bus_idle) @(posedge clk);
        repeat (2) @(posedge clk);
    end endtask

    // ------------------------------------------------------------ directed test helpers
    task expect_state(input integer c, input integer l, input [2:0] e, input [8*70-1:0] m); reg [2:0] is; begin
        while (!bus_idle) @(posedge clk);
        @(negedge clk);
        is = (ds[c][l % SETS] != I && dl[c][l % SETS] == l) ? ds[c][l % SETS] : I;
        checks = checks + 1;
        if (is !== e) begin $display("  core %0d line %0d: state %0d, expected %0d", c, l, is, e); err(m); end
        @(posedge clk);
    end endtask
    task expect_bus(input integer r, input integer x, input integer u, input integer wbk, input integer mrd, input integer mwr, input [8*70-1:0] m); begin
        `CHK(n_cmd[0]-b_cmd[0] == r && n_cmd[1]-b_cmd[1] == x && n_cmd[2]-b_cmd[2] == u && n_cmd[3]-b_cmd[3] == wbk, m)
        `CHK(n_memr-b_memr == mrd && n_memw-b_memw == mwr, m)
        mark;
    end endtask

    reg [DW-1:0] sum_exp;
    integer i, sum, l0, l1, rounds;
    integer L_hit, L_miss, L_c2c, L_upg, L_wb;
    integer t_false, t_sep, x_false, x_sep, x_tas, x_ttas, t_tas, t_ttas;
    initial begin
        finished = 0;
        for (i = 0; i < 4; i = i + 1) n_cmd[i] = 0;
        wait (go); run = 1;
        for (i = 0; i < LINES; i = i + 1) for (w = 0; w < (LB+31)/32; w = w + 1) mem[i] = (mem[i] << 32) | $urandom;
        reset; l0 = 0; l1 = SETS;              // two lines of the same set
        $write("== %0s: %0d cores, %0d sets, %0d x %0d-bit lines, ", NAME, N, SETS, LINE_WORDS, DW);
        if (PROTO == 0) $display("MSI"); else if (PROTO == 1) $display("MESI"); else $display("MOESI");

        // T1: every arc of the state diagram, expected values written by hand
        mark; repeat (3) @(posedge clk);
        op(0, LOAD, addr_of(l0,0), 0); L_miss = lat[0];
        expect_state(0, l0, PROTO == 0 ? S : E, "I, load alone"); expect_bus(1,0,0,0,1,0, "I, load alone");
        op(0, LOAD, addr_of(l0,0), 0); L_hit = lat[0]; expect_bus(0,0,0,0,0,0, "load hit");
        op(0, STORE, addr_of(l0,0), 8'h5A); expect_state(0, l0, M, "store on own clean line");
        expect_bus(0,0,PROTO == 0,0,0,0, "E to M is silent, S to M is not");
        op(1, LOAD, addr_of(l0,0), 0); L_c2c = lat[1]; `CHK(res[1] == 8'h5A, "dirty data from the other cache")
        expect_state(0, l0, PROTO == 2 ? O : S, "M, other core loads"); expect_state(1, l0, S, "I, load, dirty elsewhere");
        expect_bus(1,0,0,0,0,PROTO != 2, "M, other core loads");
        op(1, STORE, addr_of(l0,0), 8'h5B); L_upg = lat[1];
        expect_state(0, l0, I, "S or O, other core stores"); expect_state(1, l0, M, "S, store"); expect_bus(0,0,1,0,0,0, "S, store");
        op(0, STORE, addr_of(l0,0), 8'h5C); expect_state(0, l0, M, "I, store"); expect_state(1, l0, I, "M, other core stores");
        expect_bus(0,1,0,0,0,0, "M, other core stores");
        op(0, LOAD, addr_of(l1,0), 0); L_wb = lat[0]; expect_state(0, l0, I, "M, evicted"); expect_state(0, l1, PROTO == 0 ? S : E, "load after eviction");
        expect_bus(1,0,0,1,1,1, "M, evicted");
        op(0, LOAD, addr_of(l0,0), 0); `CHK(res[0] == 8'h5C, "data after write-back") expect_bus(1,0,0,0,1,0, "clean eviction is silent");
        op(1, LOAD, addr_of(l0,0), 0); expect_state(0, l0, S, "E or S, other core loads"); expect_state(1, l0, S, "load, clean elsewhere");
        expect_bus(1,0,0,0,1,0, "clean line comes from memory");
        op(0, STORE, addr_of(l1,0), 8'h11); expect_state(1, l0, S, "the other copy stays"); expect_state(0, l1, M, "store miss alone");
        expect_bus(0,1,0,0,1,0, "store miss alone");
        op(1, STORE, addr_of(l0,0), 8'h12); expect_state(1, l0, M, "S, store, no other copy"); expect_bus(0,0,1,0,0,0, "S, store, no other copy");
        if (PROTO == 2) begin                  // the Owned state
            op(0, LOAD, addr_of(l0,0), 0); expect_state(1, l0, O, "M to O"); expect_bus(1,0,0,1,0,1, "l1 evicted, l0 from the owner");
            op(1, STORE, addr_of(l0,0), 8'h13); expect_state(1, l0, M, "O, store"); expect_state(0, l0, I, "S, the owner stores"); expect_bus(0,0,1,0,0,0, "O, store");
            op(0, LOAD, addr_of(l0,0), 0); `CHK(res[0] == 8'h13, "data from the owner")
            op(1, LOAD, addr_of(l1,0), 0); expect_state(0, l0, S, "sharer survives the owner"); expect_bus(2,0,0,1,1,1, "O, evicted");
        end
        for (i = 0; i < (1 << (DW/8)); i = i + 1)  // all byte strobes
            begin op_strb(i % N, STORE, addr_of(l0, i % LINE_WORDS), {4{$urandom}}, i); op((i+1) % N, LOAD, addr_of(l0, i % LINE_WORDS), 0); end
        `CHK(L_hit == 1 && L_miss == 6 && L_c2c == 4 && L_upg == 3, "latency")
        $display("  T1 all state changes. Clocks: hit %0d, upgrade %0d, from another cache %0d, from memory %0d, dirty miss %0d", L_hit, L_upg, L_c2c, L_miss, L_wb);

        // T2: races on purpose, with every distance in time
        for (i = 0; i < 24; i = i + 1) begin
            // both share the line, both store
            op(0, LOAD, addr_of(l0,0), 0); op(1, LOAD, addr_of(l0,0), 0);
            sum_exp = flat[addr_of(l0,0) >> OFF] + 2;      // DW bits wide, so it wraps like the RTL
            fork op(0, ADD, addr_of(l0,0), 1); begin repeat (i % 8) @(posedge clk); op(1, ADD, addr_of(l0,0), 1); end join
            `CHK(flat[addr_of(l0,0) >> OFF] == sum_exp, "an update was lost")
            // core 0 writes a dirty line back while core 1 asks for it
            op(0, STORE, addr_of(l0,0), i);
            fork op(0, LOAD, addr_of(l1,0), 0); begin repeat (i % 8) @(posedge clk); op(1, i[3] ? STORE : LOAD, addr_of(l0,0), 77); end join
            `CHK(res[1] == i, "write-back race")
        end
        for (i = 0; i < 24; i = i + 1) begin       // and core 1 asks first
            op(0, STORE, addr_of(l0,0), i);
            fork op(1, i[3] ? STORE : LOAD, addr_of(l0,0), 77); begin repeat (i % 8) @(posedge clk); op(0, LOAD, addr_of(l1,0), 0); end join
            `CHK(res[1] == i, "write-back race, other order")
        end
        $display("  T2 races: upgrade lost to another writer %0d times, write-back no longer needed %0d times", cov_conv, cov_wbsteal);

        // T3: atomic counter
        for (i = 0; i < 4096; i = i + 1) seen[i] = 0;
        op(0, STORE, addr_of(BASE,0), 0);
        rounds = (DW == 8) ? 200/N : 100;
        run_job(1, rounds); sum = 0;
        for (i = 0; i < N*rounds; i = i + 1) sum = sum + (seen[i] != 0);
        `CHK(sum == N*rounds && flat[addr_of(BASE,0) >> OFF] == N*rounds, "atomic counter")
        $display("  T3 %0d atomic increments from %0d cores: counter = %0d, every ticket given once", N*rounds, N, flat[addr_of(BASE,0) >> OFF]);

        // T4: litmus tests for sequential consistency
        begin : litmus
            integer t, both, some, bad; reg [3:0] v;
            for (t = 10; t <= (N >= 4 ? 12 : 11); t = t + 1) begin
                bad = 0; some = 0; both = 0;
                for (i = 0; i < 300; i = i + 1) begin
                    op(i % N, STORE, addr_of(BASE,0), 0); op((i/2) % N, STORE, addr_of(FLAG_LINE,0), 0);
                    if (i[2]) begin op(0, LOAD, addr_of(FLAG_LINE,0), 0); op(1, LOAD, addr_of(BASE,0), 0); end
                    for (k = 0; k < 4; k = k + 1) dly[k] = $urandom % 16;
                    stall = i % 3 * 30;
                    run_job(t, 0);
                    v = {lit_r[3][0], lit_r[2][0], lit_r[1][0], lit_r[0][0]};
                    case (t)
                        10: begin bad = bad + (v[1:0] == 0); both = both + (v[1:0] == 3); some = some + (v[1:0] == 1 || v[1:0] == 2); end
                        11: begin bad = bad + (v[1:0] == 1); both = both + (v[1:0] == 3); some = some + (v[1:0] == 0 || v[1:0] == 2); end
                        12: begin bad = bad + (v == 4'b0101); both = both + (v == 15); some = some + (v != 15); end
                    endcase
                end
                `CHK(bad == 0, "litmus test: forbidden result")
                `CHK(some > 0 && both > 0, "litmus test shows only one kind of result")
                $display("  T4 litmus %0s: 300 runs, forbidden result %0d times", t == 10 ? "SB  " : t == 11 ? "MP  " : "IRIW", bad);
            end
            stall = 0;
        end

        // T5: a lock protects a normal counter
        for (i = 4; i <= 5; i = i + 1) begin
            op(0, STORE, addr_of(BASE,0), 0); op(0, STORE, addr_of(FLAG_LINE,0), 0);
            rounds = 20; mark; run_job(i, rounds);
            `CHK(flat[addr_of(FLAG_LINE,0) >> OFF] == N*rounds, "lock failed")
            if (i == 4) begin t_tas = cyc-b_cyc; x_tas = n_cmd[0]+n_cmd[1]+n_cmd[2]+n_cmd[3]-b_cmd[0]-b_cmd[1]-b_cmd[2]-b_cmd[3]; end
            else       begin t_ttas = cyc-b_cyc; x_ttas = n_cmd[0]+n_cmd[1]+n_cmd[2]+n_cmd[3]-b_cmd[0]-b_cmd[1]-b_cmd[2]-b_cmd[3]; end
        end
        $display("  T5 spin lock, %0d critical sections: test-and-set %0d bus transactions, test-and-test-and-set %0d", N*rounds, x_tas, x_ttas);

        // T6: false sharing (needs a word and a set for each core)
        if (LINE_WORDS >= N && SETS >= N && DW > 8) begin
            for (i = 2; i <= 3; i = i + 1) begin
                for (k = 0; k < N; k = k + 1) begin op(k, STORE, addr_of(BASE,k), 0); op(k, STORE, addr_of(BASE+k,0), 0); end
                mark; run_job(i, 200);
                for (k = 0; k < N; k = k + 1) `CHK(flat[(i == 2 ? addr_of(BASE,k) : addr_of(BASE+k,0)) >> OFF] == 200, "own counter")
                if (i == 2) begin t_false = cyc-b_cyc; x_false = n_cmd[0]+n_cmd[1]+n_cmd[2]+n_cmd[3]-b_cmd[0]-b_cmd[1]-b_cmd[2]-b_cmd[3]; end
                else       begin t_sep = cyc-b_cyc; x_sep = n_cmd[0]+n_cmd[1]+n_cmd[2]+n_cmd[3]-b_cmd[0]-b_cmd[1]-b_cmd[2]-b_cmd[3]; end
            end
            $display("  T6 200 increments per core of its OWN counter: same line %0d clocks, %0d transactions; own line %0d clocks, %0d transactions", t_false, x_false, t_sep, x_sep);
        end

        // T7: what E and O save
        reset; mark;
        for (i = 0; i < SETS; i = i + 1) begin op(0, LOAD, addr_of(i,0), 0); op(0, STORE, addr_of(i,0), i); end
        $display("  T7 load then store, %0d private lines: %0d transactions (%0d upgrades)", SETS, n_cmd[0]+n_cmd[1]+n_cmd[2]-b_cmd[0]-b_cmd[1]-b_cmd[2], n_cmd[2]-b_cmd[2]);
        `CHK(n_cmd[2]-b_cmd[2] == (PROTO == 0 ? SETS : 0), "private lines")
        op(0, STORE, addr_of(BASE,0), 0); op(0, STORE, addr_of(FLAG_LINE,0), 0);
        rounds = (DW == 8) ? 255/N : 100;
        mark; run_job(6, rounds);
        $display("  T7 one writer, %0d readers, %0d rounds: %0d memory writes, %0d memory reads, %0d clocks", N-1, rounds, n_memw-b_memw, n_memr-b_memr, cyc-b_cyc);

        // T8: random traffic
        if (!$value$plusargs("n=%d", rounds)) rounds = 3000;
        for (i = 0; i < 12; i = i + 1) begin
            stall  = (i % 4) * 25;
            p_ops  = (i % 3 == 0) ? 100 : (i % 3 == 1) ? 50 : 10;
            hot    = (i < 4) ? 2 : (i < 8) ? 6 : 3*SETS;
            p_load = (i % 2) ? 80 : 40;
            run_job(0, rounds);
        end
        stall = 30; p_ops = 100; hot = 6; p_load = 40;
        $display("  T8 random traffic: %0d operations finished so far", ops);

        // T9: reset in the middle of the work
        for (i = 0; i < 40; i = i + 1) begin
            job = 0; amount = 1000000; done = 0; start = 1;
            repeat (50 + $urandom % 60) @(posedge clk);
            amount = 0; #2 reset; wait (&done); start = 0; @(posedge clk);
            run_job(0, 30);
        end
        $display("  T9 40 resets during random traffic");

        // coverage
        `CHK(cov_conv > 0 && cov_wbsteal > 0 && cov_clash > 0 && cov_same > 0 && cov_b2b > 0 && n_c2c > 0 && n_inv > 0, "coverage hole")
        `CHK((cov_silent > 0) == (PROTO != 0) && (cov_o > 0) == (PROTO == 2), "coverage hole, E or O")
        $display("  bus: %0d BusRd, %0d BusRdX, %0d BusUpgr, %0d write-backs, %0d cache-to-cache, %0d invalidations", n_cmd[0], n_cmd[1], n_cmd[2], n_cmd[3], n_c2c, n_inv);
        $display("  covered: upgrade turned into RdX %0d, write-back overtaken %0d, write held by snoop %0d, silent E to M %0d", cov_conv, cov_wbsteal, cov_clash, cov_silent);
        $display("  %0d operations, %0d clocks, %0d checks, %0d errors", ops, cyc, checks, errors);
        run = 0; finished = 1;
    end
endmodule
