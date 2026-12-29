`timescale 1ns/1ps
`include "bp_types.vh"
// =============================================================================
// One configuration of the predictor inside an imitation pipeline.
//   fetch -> LAT-1 waiting stages -> resolve
// The pipeline follows the PREDICTED path, so it fetches wrong-path instructions
// just like a CPU. An "oracle" walks the program the way the software would. Every
// instruction that reaches resolve must be the one the oracle expects next.
// All outputs are compared with bp_ref in every clock.
// =============================================================================
module bp_env #(
    parameter ID = 0, PCW = 32, PRED = 2, BHT_AW = 8, GHR_W = 8, BTB_SET_AW = 4, BTB_WAYS = 2,
              BTB_TAG_W = PCW - 2 - BTB_SET_AW, RAS_AW = 3, LAT = 2
) (input wire go, output reg done, output reg [31:0] errors, output reg [31:0] checks);
    localparam META_W = 2 + GHR_W + RAS_AW + (RAS_AW + 1) + (PCW - 2);
    localparam N = 1024;                            // program size, instructions
    localparam FULLTAG = (BTB_TAG_W == PCW - 2 - BTB_SET_AW);
    // The tiny configurations cannot hold the directed programs: there only the reference
    // model decides, and rules such as "must never miss" do not apply.
    localparam ROOMY = (BTB_WAYS << BTB_SET_AW) >= 24;
    localparam SETS = 1 << BTB_SET_AW, DEPTH = 1 << RAS_AW;
    localparam [PCW-1:0] BASE = {4'h8, {(PCW-4){1'b0}}};

    reg clk = 0, rst_n = 1, en = 1, running = 0;
    always #5 if (running) clk = ~clk;

    reg               if_valid = 0, ex_valid = 0, ex_taken = 0, ex_pt = 0;
    reg  [PCW-1:0]    if_pc = 0, ex_pc = 0, ex_target = 0, ex_ptgt = 0;
    reg  [2:0]        ex_type = 0;
    reg  [META_W-1:0] ex_meta = 0;
    wire              pred_taken, mispredict;
    wire [PCW-1:0]    pred_target, pred_next_pc, redirect_pc;
    wire [META_W-1:0] pred_meta;

    branch_predictor #(.PCW(PCW), .PRED(PRED), .BHT_AW(BHT_AW), .GHR_W(GHR_W), .BTB_SET_AW(BTB_SET_AW),
        .BTB_WAYS(BTB_WAYS), .BTB_TAG_W(BTB_TAG_W), .RAS_AW(RAS_AW)) dut (
        .clk(clk), .rst_n(rst_n), .en(en), .if_valid(if_valid), .if_pc(if_pc),
        .pred_taken(pred_taken), .pred_target(pred_target), .pred_next_pc(pred_next_pc), .pred_meta(pred_meta),
        .ex_valid(ex_valid), .ex_pc(ex_pc), .ex_type(ex_type), .ex_taken(ex_taken), .ex_target(ex_target),
        .ex_pred_taken(ex_pt), .ex_pred_target(ex_ptgt), .ex_meta(ex_meta),
        .mispredict(mispredict), .redirect_pc(redirect_pc));

    bp_ref #(.PCW(PCW), .PRED(PRED), .BHT_AW(BHT_AW), .GHR_W(GHR_W), .BTB_SET_AW(BTB_SET_AW),
        .BTB_WAYS(BTB_WAYS), .BTB_TAG_W(BTB_TAG_W), .RAS_AW(RAS_AW)) rm ();

    // ---------------- checking ----------------
    task chk(input ok, input [8*48-1:0] what); begin
        checks = checks + 1;
        if (!ok) begin
            errors = errors + 1;
            if (errors <= 5) $display("  [ERR] cfg %0d %0d ns: %0s", ID, $time, what);
            if ($test$plusargs("stop")) begin $display("*** TEST FAILED ***"); $finish; end
        end
    end endtask

    // private random numbers: every configuration sees the same workload
    reg [31:0] seed = 1, oseed = 1;
    function [31:0] xs(input [31:0] s); reg [31:0] t; begin
        t = s; t = t ^ (t << 13); t = t ^ (t >> 17); t = t ^ (t << 5); xs = t; end endfunction
    task rnd(output [31:0] r); begin seed = xs(seed); r = seed * 32'h9E3779B1; r = r >> 4; end endtask

    // ---------------- program and oracle ----------------
    integer kind [0:N-1], tgt [0:N-1], beh [0:N-1], par [0:N-1], occ [0:N-1];
    localparam NEVER = 0, ALWAYS = 1, LOOP = 2, RANDOM = 3, XORH = 4, ANDH = 5, PATTERN = 6;
    reg [PCW-1:0] arch_pc, stk [0:4095];
    reg           lost [0:4095], arch_clean;
    integer       asp, h1, h2;
    integer       o_kind, o_taken, o_match;
    reg [PCW-1:0] o_tgt;
    reg [31:0]    r;
    integer       wild;                             // percent of returns that go elsewhere

    function integer ix(input [PCW-1:0] pc); ix = (pc >> 2) % N; endfunction
    function [PCW-1:0] ad(input integer i); ad = BASE + 4 * i; endfunction

    task oracle(input [PCW-1:0] pc); integer i; begin
        i = ix(pc); o_kind = kind[i]; o_taken = (o_kind != `BP_NONE); o_match = 0;
        o_tgt = ad(tgt[i]);
        oseed = xs(oseed); r = (oseed * 32'h9E3779B1) >> 8;
        case (o_kind)
            `BP_COND: begin
                case (beh[i])
                    NEVER:   o_taken = 0;
                    ALWAYS:  o_taken = 1;
                    LOOP:    o_taken = (occ[i] % par[i]) != par[i] - 1;
                    RANDOM:  o_taken = (r % 100) < par[i];
                    XORH:    o_taken = h1 ^ h2;
                    ANDH:    o_taken = h1 & h2;
                    default: o_taken = (par[i] >> (occ[i] % 8)) & 1;
                endcase
                n_cond = n_cond + 1; n_taken = n_taken + o_taken;
                n_btfn = n_btfn + ((o_tgt <= pc) != o_taken);
                h2 = h1; h1 = o_taken;
            end
            `BP_IND: o_tgt = ad((tgt[i] + 16 * (occ[i] % par[i])) % N);
            `BP_RET, `BP_RETCALL: if (asp > 0) begin
                asp = asp - 1;
                if ((r % 100) >= wild) begin o_tgt = stk[asp]; o_match = !lost[asp]; end
            end
        endcase
        if (o_kind == `BP_CALL || o_kind == `BP_RETCALL) begin
            if (asp == 4096) asp = 0;
            stk[asp] = pc + 4; lost[asp] = 0;
            asp = asp + 1;
            // DEPTH entries on the stack: a wrong-path push may overwrite the oldest one
            if (asp >= DEPTH) lost[asp - DEPTH] = 1;
        end
        occ[i] = occ[i] + 1;
        arch_pc = o_taken ? o_tgt : pc + 4;
    end endtask

    // ---------------- statistics ----------------
    integer n_cyc, n_ins, n_cond, n_taken, n_btfn, n_mis, m_cond, n_ret, m_ret, b_ret;
    integer c_wrong_ras = 0, c_wrong_ghr = 0, c_prio = 0, c_freeze = 0, c_perfect = 0, c_phantom = 0,
            c_retcall = 0, c_samebr = 0;
    task clear_stats; begin n_cyc = 0; n_ins = 0; n_cond = 0; n_taken = 0; n_btfn = 0; n_mis = 0; m_cond = 0;
        n_ret = 0; m_ret = 0; b_ret = 0; end endtask

    // ---------------- pipeline ----------------
    // slot 0 is the newest instruction, slot LAT-1 the one at resolve
    reg               s_v [0:LAT], s_pt [0:LAT];
    reg [PCW-1:0]     s_pc [0:LAT], s_ptgt [0:LAT];
    reg [META_W-1:0]  s_meta [0:LAT];
    integer s_h [0:LAT], s_sp [0:LAT], s_d [0:LAT], s_b [0:LAT], s_g [0:LAT], s_k [0:LAT];
    reg [63:0] s_top [0:LAT], s_btb [0:LAT];
    reg [PCW-1:0] pc;
    integer p_bubble, p_freeze, exp_mis, frozen, q;
    reg [PCW-1:0] exp_red;
    reg accept;
    wire [GHR_W-1:0] d_ghr = pred_meta[PCW-2 + 2*RAS_AW + 1 +: GHR_W];
    wire [RAS_AW:0]  d_cnt = pred_meta[PCW-2 +: RAS_AW+1];

    // short addresses for a readable waveform
    wire [11:0] w_if_pc = if_pc, w_pred_next = pred_next_pc, w_ex_pc = ex_pc, w_redirect = redirect_pc;

    task flush_pipe; for (q = 0; q <= LAT; q = q + 1) s_v[q] = 0; endtask

    task one_clock; begin
        @(negedge clk);
        rnd(r); frozen = (r % 100) < p_freeze;
        // ---- resolve stage ----
        ex_valid = s_v[LAT-1] && !frozen;
        ex_pc = s_pc[LAT-1]; ex_pt = s_pt[LAT-1]; ex_ptgt = s_ptgt[LAT-1]; ex_meta = s_meta[LAT-1];
        exp_mis = 0;
        if (ex_valid) begin
            chk(ex_pc === arch_pc, "wrong-path instruction was executed");
            oracle(ex_pc);
            ex_type = o_kind; ex_taken = o_taken; ex_target = o_tgt;
            if (!o_taken) begin rnd(r); ex_target = {r, r} ; end       // must be ignored
            exp_mis = (o_taken != ex_pt) || (o_taken && o_tgt != ex_ptgt);
            exp_red = arch_pc;
            n_ins = n_ins + 1; n_mis = n_mis + exp_mis;
            if (o_kind == `BP_COND) m_cond = m_cond + exp_mis;
            if (o_kind == `BP_NONE && ex_pt) c_phantom = c_phantom + 1;
            if (o_kind == `BP_RETCALL) c_retcall = c_retcall + 1;
            if (o_kind == `BP_RET) begin
                n_ret = n_ret + 1; m_ret = m_ret + exp_mis; b_ret = b_ret + (s_btb[LAT-1] != o_tgt);
            end
            // With one wrong-path fetch at most, the repaired stack must be perfect.
            if (arch_clean && LAT == 2 && FULLTAG && o_match && s_k[LAT-1] == o_kind) begin
                chk(!exp_mis, "return address stack was not perfect"); c_perfect = c_perfect + 1;
            end
        end else begin                                                 // rubbish without valid
            rnd(r); ex_type = r; ex_taken = r[3]; rnd(r); ex_target = {r, r};
            if (frozen) c_freeze = c_freeze + 1;
        end
        // ---- fetch stage ----
        if_pc = pc;
        rnd(r); accept = !frozen && !exp_mis && (r % 100) >= p_bubble;
        if_valid = accept || (exp_mis && r[8]);                        // repair must win over fetch
        if (exp_mis && if_valid) c_prio = c_prio + 1;
        rm.predict(pc, en);
        #2;
        chk(mispredict === (exp_mis != 0), "mispredict");
        if (exp_mis) chk(redirect_pc === exp_red, "redirect_pc");
        chk(pred_taken === (rm.p_taken != 0), "pred_taken");
        chk(pred_next_pc === rm.p_next[PCW-1:0], "pred_next_pc");
        if (rm.p_taken) chk(pred_target === rm.p_tgt[PCW-1:0], "pred_target");
        chk(d_ghr === rm.hist[GHR_W-1:0], "global history");
        chk(d_cnt === rm.depth[RAS_AW:0], "return stack depth");
        // capture before the edge what a pipeline register would capture
        s_v[LAT] = 0;
        if (!frozen) begin
            for (q = LAT; q > 0; q = q - 1) begin
                s_v[q] = s_v[q-1] && !exp_mis; s_pc[q] = s_pc[q-1]; s_pt[q] = s_pt[q-1]; s_ptgt[q] = s_ptgt[q-1];
                s_meta[q] = s_meta[q-1]; s_h[q] = s_h[q-1]; s_sp[q] = s_sp[q-1]; s_d[q] = s_d[q-1];
                s_b[q] = s_b[q-1]; s_g[q] = s_g[q-1]; s_k[q] = s_k[q-1]; s_top[q] = s_top[q-1]; s_btb[q] = s_btb[q-1];
            end
            s_v[0] = accept; s_pc[0] = pc; s_pt[0] = pred_taken; s_ptgt[0] = pred_target; s_meta[0] = pred_meta;
            s_h[0] = rm.hist; s_sp[0] = rm.sp; s_d[0] = rm.depth; s_top[0] = rm.p_top;
            s_b[0] = rm.p_b; s_g[0] = rm.p_g; s_k[0] = rm.p_hit ? rm.p_kind : 0; s_btb[0] = rm.p_btb_tgt;
        end
        if (exp_mis) pc = exp_red; else if (accept) pc = pred_next_pc;
        // coverage: a wrong-path fetch is being undone
        if (exp_mis && en) begin
            if (rm.sp != s_sp[LAT] || rm.depth != s_d[LAT]) c_wrong_ras = c_wrong_ras + 1;
            if (rm.hist != s_h[LAT]) c_wrong_ghr = c_wrong_ghr + 1;
        end
        @(posedge clk);
        n_cyc = n_cyc + 1;
        // the model changes only variables, no DUT input, so there is no race
        if (en) begin
            if (exp_mis) rm.repair(ex_pc, o_kind, o_taken, s_h[LAT], s_sp[LAT], s_d[LAT], s_top[LAT]);
            else if (accept) rm.fetch(if_pc);
            if (ex_valid) rm.train(ex_pc, o_kind, o_taken, o_tgt, exp_mis, s_h[LAT], s_b[LAT], s_g[LAT]);
        end
    end endtask

    task run(input integer count); integer t0, limit; begin          // run until `count` instructions executed
        t0 = n_ins; limit = 0;
        while (n_ins - t0 < count && limit < 100 * count + 1000) begin one_clock; limit = limit + 1; end
        chk(n_ins - t0 >= count, "pipeline is stuck");
    end endtask

    task clear_prog; for (q = 0; q < N; q = q + 1) begin kind[q] = `BP_NONE; tgt[q] = 0; beh[q] = 0; par[q] = 1; occ[q] = 0; end endtask
    task put(input integer i, input integer k, input integer t, input integer b, input integer p);
        begin kind[i] = k; tgt[i] = t; beh[i] = b; par[i] = p; end endtask
    task restart(input integer i); begin
        ex_valid = 0; if_valid = 0;
        @(negedge clk); #1 rst_n = 0; #1;                              // between clock edges
        if_pc = ad(5); #1;
        chk(pred_taken === 1'b0 && d_cnt === 0 && d_ghr === 0, "reset did not clear at once");
        #1 rst_n = 1;
        rm.reset; flush_pipe; pc = ad(i); arch_pc = ad(i); asp = 0; h1 = 0; h2 = 0; oseed = 77;
        arch_clean = 1; for (q = 0; q < N; q = q + 1) occ[q] = 0;
        clear_stats;
    end endtask

    task quiet; begin p_bubble = 0; p_freeze = 0; wild = 0; en = 1; end endtask

    // ---------------- directed tests ----------------
    integer k, prev, deep_ret, deep_mis;
    reg [15:0] seen;
    task d_counter; begin
        // one branch in a loop with outcome pattern T T T T N T N N (bit 0 first)
        clear_prog; put(4, `BP_COND, 0, PATTERN, 8'b0010_1111); put(5, `BP_JUMP, 0, 0, 1); quiet; restart(0);
        seen = 0;
        for (k = 0; k < 8; k = k + 1) begin prev = m_cond;
            while (n_cond == k) one_clock; seen[k] = (m_cond != prev); end
        // counter: 1->2->3->3->3->2->3->2->1. Wrong: first (BTB empty) and every N.
        if (PRED == 0) chk(seen[7:0] === 8'b1101_0001, "2-bit counter sequence");
        else chk(seen[0] === 1'b1, "first taken branch cannot be known");
    end endtask

    task d_loop; begin
        clear_prog; put(3, `BP_COND, 0, LOOP, 10); put(6, `BP_JUMP, 0, 0, 1); quiet; restart(0);
        run(2000); clear_stats; while (n_cond < 1000) one_clock;
        if (PRED == 0) chk(m_cond == 100, "bimodal: exactly one miss per loop exit");
        if (PRED == 1 && GHR_W >= 10) chk(m_cond == 0, "gshare: loop exit is learned");
    end endtask

    task d_never; begin                                                // never taken: no entry, no cost
        clear_prog; for (k = 0; k < 40; k = k + 1) put(k, `BP_COND, 60, NEVER, 1);
        put(40, `BP_JUMP, 0, 0, 1); quiet; restart(0); run(500);
        if (ROOMY) chk(m_cond == 0, "never-taken branch mispredicted");
        if (ROOMY) chk(n_mis == 1, "only the first jump may miss");
    end endtask

    task d_nextpc; begin                                               // jump to the very next instruction
        clear_prog; put(2, `BP_CALL, 3, 0, 1); put(3, `BP_RET, 0, 0, 1); put(4, `BP_JUMP, 0, 0, 1);
        quiet; restart(0); run(300);
        // 2: call 3; 3: returns to 3; 3: stack is empty now -> address 0
        chk(n_ret > 50, "call to the next address");
    end endtask

    task d_ways(input integer nb, input integer expect_hits); begin   // nb jumps, all in one set
        clear_prog;
        for (k = 0; k < nb; k = k + 1) put(k * SETS, `BP_JUMP, ((k + 1) % nb) * SETS, 0, 1);
        quiet; restart(0); run(4 * nb); clear_stats; run(20 * nb);
        if (expect_hits) chk(n_mis == 0, "branches that fit in one set must all hit");
        else             chk(n_mis == n_ins, "one branch too many: rotating victim misses always");
        if (expect_hits) chk(n_cyc <= n_ins + LAT, "one jump per clock");
    end endtask

    task d_ras(input integer deep); begin                              // recursion, then unwinding
        clear_prog;
        put(1, `BP_CALL, 100, 0, 1); put(2, `BP_JUMP, 0, 0, 1);
        put(100, `BP_COND, 104, LOOP, 1);                              // par 1: never taken
        put(101, `BP_COND, 110, LOOP, deep);                           // taken deep-1 times: recurse
        put(102, `BP_RET, 0, 0, 1);
        put(110, `BP_CALL, 100, 0, 1); put(111, `BP_RET, 0, 0, 1);
        quiet; restart(0); run(40 * deep); clear_stats; while (n_ret < 20 * deep) one_clock;
        deep_ret = n_ret; deep_mis = m_ret;
        if (ROOMY && deep < DEPTH) chk(m_ret == 0, "return stack: nesting that fits must never miss");
        // Too deep: the oldest addresses are overwritten. The BTB then guesses the last target.
        if (deep > DEPTH && LAT == 2) chk(m_ret > 0 && m_ret <= 20 * (deep - DEPTH + 1), "return stack: overflow cost");
    end endtask

    task d_sites; begin                                                // one function, 7 call sites
        clear_prog;
        for (k = 0; k < 7; k = k + 1) put(3 * k, `BP_CALL, 200, 0, 1);
        put(21, `BP_JUMP, 0, 0, 1); put(202, `BP_RET, 0, 0, 1);
        quiet; restart(0); run(300); clear_stats; run(4000);
        if (ROOMY) chk(m_ret == 0, "return stack: many call sites");
        if (ROOMY) chk(b_ret == n_ret, "BTB alone would always be wrong here");
    end endtask

    task d_enable; begin
        clear_prog; put(3, `BP_COND, 0, ALWAYS, 1); quiet; restart(0); en = 0; run(200);
        chk(n_mis == n_taken, "disabled: every taken branch redirects");
        clear_stats; en = 1; while (n_cond < 1) one_clock;
        chk(m_cond == 1, "disabled unit must not have learned anything");
        clear_stats; run(200); chk(m_cond <= (PRED == 0 ? 1 : GHR_W + 1), "enabled again: learns");
    end endtask

    // ---------------- random programs ----------------
    task rand_slot(input integer i, input integer span); integer kk, bb, t; begin
        rnd(r); kk = r % 100; rnd(r); t = r % span; rnd(r); bb = r % 7;
        rnd(r);
        if      (kk < 50) put(i, `BP_NONE, 0, 0, 1);
        else if (kk < 77) begin
            if (r % 3 != 0) t = (i + 1 + (r >> 8) % 12) % span;        // mostly short forward jumps
            put(i, `BP_COND, t, bb, bb == LOOP ? 2 + (r >> 4) % 12 : bb == RANDOM ? (r >> 4) % 101 : (r >> 4) % 256);
        end
        else if (kk < 81) put(i, `BP_JUMP, t, 0, 1);
        else if (kk < 89) put(i, `BP_CALL, t, 0, 1);
        else if (kk < 96) put(i, `BP_RET, t, 0, 1);
        else if (kk < 99) put(i, `BP_IND, t, 0, 1 + (r >> 4) % 4);
        else              put(i, `BP_RETCALL, t, 0, 1);
    end endtask

    task random_test(input integer programs, input integer len, input integer mutate); integer g, span, z; begin
        for (g = 0; g < programs; g = g + 1) begin
            rnd(r); span = (r % 3 == 0) ? 32 : (r % 3 == 1) ? 128 : N;
            clear_prog; for (z = 0; z < N; z = z + 1) rand_slot(z, span);
            rnd(r); p_bubble = (r % 3) * 15; rnd(r); p_freeze = (r % 3) * 15; rnd(r); wild = (r % 2) * 5; en = 1;
            rnd(r); restart(r % span);
            for (z = 0; z < len; z = z + 1) begin
                one_clock;
                if (mutate) begin
                    rnd(r); if (r % 8 == 0)   begin rnd(r); rand_slot(ix(arch_pc + 4 * (r % 32)), span); arch_clean = 0; end
                    rnd(r); if (r % 400 == 0) begin en = 0; arch_clean = 0; end
                    if (!en && r % 20 == 0) en = 1;
                end
            end
        end
    end endtask

    // ---------------- accuracy on known workloads ----------------
    integer acc [0:6];                      // mispredicted conditional branches per 10000
    integer st_nt [0:6], st_btfn [0:6];
    task measure(input integer id); begin
        run(4000); clear_stats; while (n_cond < 5000) one_clock;
        acc[id] = 2 * m_cond; st_nt[id] = 2 * n_taken; st_btfn[id] = 2 * n_btfn;
    end endtask
    task workloads; begin
        quiet;
        // 0: inner loop of 7 passes inside an endless outer loop
        clear_prog; put(5, `BP_COND, 2, LOOP, 7); put(8, `BP_JUMP, 0, 0, 1); restart(0); measure(0);
        // 1: alternating branch: every second pass
        clear_prog; put(3, `BP_COND, 6, PATTERN, 8'h55); put(8, `BP_JUMP, 0, 0, 1); restart(0); measure(1);
        // 2: if (a) ..; if (b) ..; if (a != b) ..   with random a and b
        clear_prog; put(2, `BP_COND, 4, RANDOM, 50); put(6, `BP_COND, 8, RANDOM, 50); put(10, `BP_COND, 12, XORH, 0);
        put(14, `BP_JUMP, 0, 0, 1); restart(0); measure(2);
        // 3: 24 branches with a strong habit, 95% one way, half of them each way
        clear_prog;
        for (k = 0; k < 24; k = k + 1) put(3 * k, `BP_COND, 3 * k + 2, RANDOM, (k * 7 % 16 < 8) ? 95 : 5);
        put(73, `BP_JUMP, 0, 0, 1); restart(0); measure(3);
        // 4: everything together
        clear_prog; put(5, `BP_COND, 2, LOOP, 7); put(8, `BP_COND, 10, PATTERN, 8'h55);
        put(12, `BP_COND, 14, RANDOM, 50); put(16, `BP_COND, 18, RANDOM, 50); put(20, `BP_COND, 22, XORH, 0);
        for (k = 0; k < 10; k = k + 1) put(30 + 3 * k, `BP_COND, 32 + 3 * k, RANDOM, (k % 2) ? 95 : 5);
        put(62, `BP_JUMP, 0, 0, 1); restart(0); measure(4);
    end endtask

    integer c0, full_ret, full_mis;
    initial begin
        done = 0; errors = 0; checks = 0; quiet; clear_stats; flush_pipe; rm.reset; arch_pc = 0; pc = 0;
        wait (go); running = 1; seed = 32'h1234_5678;
        if (ID == 0 && $test$plusargs("wave")) begin
            $dumpfile("sim/bp.vcd"); $dumpvars(0, clk, if_valid, w_if_pc, pred_taken, w_pred_next, ex_valid, w_ex_pc,
                ex_type, ex_taken, mispredict, w_redirect, d_cnt); end
        d_sites;
        if (ID == 0) $dumpoff;
        d_counter; d_loop; d_never; d_nextpc;
        d_ways(BTB_WAYS, 1); d_ways(BTB_WAYS + 1, 0);
        d_ras(DEPTH > 2 ? DEPTH - 1 : 1); d_ras(DEPTH);
        full_ret = deep_ret; full_mis = deep_mis; d_ras(DEPTH + 3);
        d_enable;
        c0 = checks;
        random_test(50, 400, 0); random_test(50, 400, 1);
        // every interesting situation must have happened
        chk(c_wrong_ras > 20, "coverage: wrong-path push or pop repaired");
        chk(c_wrong_ghr > 20, "coverage: wrong-path history repaired");
        chk(c_prio > 20 && c_freeze > 20, "coverage: fetch against repair, frozen pipeline");
        chk(c_phantom > 5 && rm.c_drop > 5, "coverage: stale entry hit and dropped");
        chk(rm.c_evict > 20 && rm.c_overflow > 5 && rm.c_empty > 5, "coverage: eviction, stack over/underflow");
        chk(c_retcall > 5, "coverage: pop and push");
        if (LAT == 2 && FULLTAG) chk(c_perfect > 500, "coverage: perfect stack rule");
        if (PRED == 2) chk(rm.c_gwin > 20 && rm.c_bwin > 20, "coverage: chooser trained both ways");
        if (ID <= 2) workloads;                                        // the comparable ones
        $display("[cfg %0d] PRED=%0d BHT=2^%0d GHR=%0d BTB=%0dx%0d tag=%0d RAS=%0d PC=%0d resolve after %0d : %0d checks, %0d errors",
            ID, PRED, BHT_AW, GHR_W, SETS, BTB_WAYS, BTB_TAG_W, DEPTH, PCW, LAT, checks, errors);
        $display("        repaired: stack %0d, history %0d | stale entries %0d | evictions %0d | stack overflow %0d, empty %0d | perfect returns %0d",
            c_wrong_ras, c_wrong_ghr, c_phantom, rm.c_evict, rm.c_overflow, rm.c_empty, c_perfect);
        $display("        returns missed at nesting depth %0d: %0d of %0d, at depth %0d: %0d of %0d",
            DEPTH, full_mis, full_ret, DEPTH + 3, deep_mis, deep_ret);
        running = 0; done = 1;
    end
endmodule
