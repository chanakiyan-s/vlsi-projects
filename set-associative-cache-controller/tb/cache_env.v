`timescale 1ns/1ps
// =============================================================================
// Test environment for one cache configuration: DUT + memory + reference model
// The top level starts it with go and collects the results after done.
// =============================================================================
module cache_env #(
    parameter ID = 0, WAYS = 4, SETS = 16, LINE_WORDS = 4, REPL = 0,
    parameter N_RANDOM = 20000
)(
    input  wire clk_in,
    input  wire go,
    output reg  done
);
    wire clk = clk_in && go && !done;             // idle environments cost no run time

    localparam ADDR_W = 14;                       // 16 KB, so every tag bit is used
    localparam WORDS  = 1 << (ADDR_W-2);
    localparam LINE_B = LINE_WORDS*4;             // bytes in a line
    localparam WAY_B  = LINE_B*SETS;              // same set again after this many bytes
    localparam TAGS   = (1 << ADDR_W) / WAY_B;

    reg               rst_n = 0;
    reg               v = 0, we = 0, flush_req = 0;
    reg  [ADDR_W-1:0] addr = 0;
    reg  [31:0]       wd = 0;
    reg  [3:0]        be = 0;
    reg  [6:0]        stall = 0;
    wire              rdy, rv, flush_done, hit_p, miss_p, wb_p;
    wire [31:0]       rd;
    wire              mqv, mqr, mqw, mwv, mwr, mwl, mrv;
    wire [ADDR_W-1:0] mqa;
    wire [31:0]       mwd, mrd;

    cache_controller #(.ADDR_W(ADDR_W), .WAYS(WAYS), .SETS(SETS),
                       .LINE_WORDS(LINE_WORDS), .REPL(REPL)) dut (
        .clk(clk), .rst_n(rst_n),
        .cpu_req_valid(v), .cpu_req_ready(rdy), .cpu_req_we(we), .cpu_req_addr(addr),
        .cpu_req_wdata(wd), .cpu_req_wstrb(be), .cpu_resp_valid(rv), .cpu_resp_rdata(rd),
        .flush_req(flush_req), .flush_done(flush_done),
        .mem_req_valid(mqv), .mem_req_ready(mqr), .mem_req_we(mqw), .mem_req_addr(mqa),
        .mem_wvalid(mwv), .mem_wready(mwr), .mem_wdata(mwd), .mem_wlast(mwl),
        .mem_rvalid(mrv), .mem_rdata(mrd),
        .evt_hit(hit_p), .evt_miss(miss_p), .evt_writeback(wb_p));

    mem_model #(.ADDR_W(ADDR_W), .LINE_WORDS(LINE_WORDS)) mem (
        .clk(clk), .rst_n(rst_n), .stall(stall),
        .req_valid(mqv), .req_ready(mqr), .req_we(mqw), .req_addr(mqa),
        .wvalid(mwv), .wready(mwr), .wdata(mwd), .wlast(mwl), .rvalid(mrv), .rdata(mrd));

    ref_model #(.ADDR_W(ADDR_W), .WAYS(WAYS), .SETS(SETS),
                .LINE_WORDS(LINE_WORDS), .REPL(REPL)) gold ();

    // ------------------------------------------------------------- scoreboard
    integer checks = 0, errors = 0;
    integer cyc = 0, n_resp = 0, last_resp = 0, last_acc = 0;
    integer c_hit = 0, c_miss = 0, c_wb = 0;
    integer cov_fwd = 0, cov_b2b = 0;
    reg              prev_wr = 0;
    reg [ADDR_W-3:0] prev_word = 0;
    reg [33:0]       er;
    reg [ADDR_W:0]   ec;
    reg [31:0]       ew;

    task check(input [8*36-1:0] what, input [63:0] got, input [63:0] want);
        begin
            checks = checks + 1;
            if (got !== want) begin
                errors = errors + 1;
                if (errors <= 5)
                    $display("  [ERR] cfg%0d %0s: got %0h, expected %0h, t=%0t", ID, what, got, want, $time);
            end
        end
    endtask

    always @(posedge clk) begin
        cyc = cyc + 1;
        if (rst_n) begin
            if (rv) begin                                         // response
                n_resp = n_resp + 1; last_resp = cyc;
                if (gold.q_resp.size() == 0) check("unexpected response", 1, 0);
                else begin
                    er = gold.q_resp.pop_front();
                    if (!er[33]) check("read data", rd, er[31:0]);
                    check("hit or miss", hit_p, er[32]);
                end
            end else if (rv !== 1'b0) check("resp_valid is X", 1, 0);
            if (mqv && mqr) begin                                 // memory command
                if (gold.q_cmd.size() == 0) check("unexpected memory command", 1, 0);
                else begin
                    ec = gold.q_cmd.pop_front();
                    check(ec[ADDR_W] ? "write-back command" : "refill command", {mqw, mqa}, ec);
                end
            end
            if (mwv && mwr) begin                                 // write-back data
                if (gold.q_wdat.size() == 0) check("unexpected write-back data", 1, 0);
                else begin
                    ew = gold.q_wdat.pop_front();
                    check("write-back data", mwd, ew);
                end
            end
            if (hit_p) c_hit = c_hit + 1;
            if (miss_p) c_miss = c_miss + 1;
            if (wb_p) c_wb = c_wb + 1;
            // must come after the response check: this request answers later
            if (v && rdy) begin
                if (prev_wr && !we && addr[ADDR_W-1:2] == prev_word && last_acc == cyc-1)
                    cov_fwd = cov_fwd + 1;
                if (last_acc == cyc-1) cov_b2b = cov_b2b + 1;
                prev_wr = we && be != 0; prev_word = addr[ADDR_W-1:2];
                last_acc = cyc;
                gold.access(we, addr, wd, be);
            end
        end
    end

    // a design that stops answering is a failure, and +stop ends at the first error
    integer quiet = 0;
    always @(posedge clk) begin
        quiet = (rv || flush_done || (v && rdy) || !(v || flush_req || gold.q_resp.size() != 0)) ? 0 : quiet + 1;
        if (quiet > 3000) begin
            $display("*** TEST FAILED: cfg%0d hangs, no answer for 3000 clocks, t=%0t ***", ID, $time);
            $finish(0);
        end
        if (errors + mem.viol > 0 && $test$plusargs("stop")) begin
            $display("*** TEST FAILED ***");
            $finish(0);
        end
    end

    // ---------------------------------------------------------------- drivers
    task req(input w, input [ADDR_W-1:0] a, input [31:0] d, input [3:0] s);
        reg ok;
        begin
            v = 1; we = w; addr = a; wd = d; be = s;
            ok = 0;
            while (!ok) begin @(posedge clk); ok = rdy; end
            #1 v = 0;
        end
    endtask
    task rd1(input [ADDR_W-1:0] a); req(0, a, 32'hDEADBEEF, 4'hF); endtask
    task wr1(input [ADDR_W-1:0] a, input [31:0] d); req(1, a, d, 4'hF); endtask
    task drain;                                                   // wait for all answers
        begin
            while (gold.q_resp.size() != 0) @(posedge clk);
            #1;
        end
    endtask
    task do_flush;
        reg ok;
        begin
            flush_req = 1;
            #1 gold.flush;
            ok = 0;
            while (!ok) begin @(posedge clk); ok = flush_done; end
            #1 flush_req = 0;
        end
    endtask
    task do_reset;                                                // memory keeps its data
        integer i;
        begin
            #1 rst_n = 0; v = 0; flush_req = 0;
            gold.clear;
            repeat (3) @(posedge clk);
            // lines that were still dirty are lost: the program now sees memory
            for (i = 0; i < WORDS; i = i + 1) gold.arch[i] = mem.mem[i];
            c_hit = 0; c_miss = 0; c_wb = 0;
            gold.n_acc = 0; gold.n_hit = 0; gold.n_miss = 0; gold.n_wb = 0;
            #1 rst_n = 1;
        end
    endtask
    task compare_memory;
        integer i, diff;
        begin
            diff = 0;
            for (i = 0; i < WORDS; i = i + 1) if (mem.mem[i] !== gold.arch[i]) diff = diff + 1;
            check("memory equals the program's view", diff, 0);
        end
    endtask
    task idle_check;
        begin
            check("all responses seen", gold.q_resp.size(), 0);
            check("all commands seen",  gold.q_cmd.size(), 0);
            check("all write-backs seen", gold.q_wdat.size(), 0);
            check("hit counter",        c_hit,  gold.n_hit);
            check("miss counter",       c_miss, gold.n_miss);
            check("write-back counter", c_wb,   gold.n_wb);
        end
    endtask
    function [ADDR_W-1:0] at(input integer tag, input integer set, input integer word);
        at = (tag % TAGS)*WAY_B + set*LINE_B + word*4;
    endfunction
    function integer rnd(input integer n);
        rnd = $unsigned($random) % n;
    endfunction

    // ------------------------------------------------------------------ tests
    integer i, j, t0, h0, m0, lat_hit, lat_clean, lat_dirty, thr, flush_clk;
    integer hr_loop, hr_copy, hr_local;
    integer base, hot;

    task random_traffic(input integer n, input integer gap, input integer wr_pct);
        integer r, a;
        begin
            hot = rnd(SETS);
            for (r = 0; r < n; r = r + 1) begin
                if (rnd(200) == 0) hot = rnd(SETS);
                case (rnd(10))
                    0:       a = rnd(1 << ADDR_W);                                   // anywhere
                    1, 2, 3: a = at(rnd(WAYS+2), rnd(SETS), rnd(LINE_WORDS));        // some tags
                    4:       a = addr;                                               // same word again
                    default: a = at(rnd(WAYS+2), (hot + rnd(2)) % SETS, rnd(LINE_WORDS));
                endcase
                req(rnd(100) < wr_pct, a, $random, (rnd(3) == 0) ? $random : 4'hF);
                if (gap > 0 && rnd(3) == 0) repeat (rnd(gap) + 1) begin @(posedge clk); #1; end
                if (rnd(4000) == 0) do_flush;
            end
            drain;
        end
    endtask

    initial begin
        done = 0;
        for (i = 0; i < WORDS; i = i + 1) mem.mem[i] = $random;
        wait (go);
        do_reset;

        // T1: latency with a memory that never waits
        stall = 0;
        repeat (3) @(posedge clk); #1;
        rd1(at(0,1,0)); drain; lat_clean = last_resp - last_acc;
        rd1(at(0,1,1)); drain; lat_hit   = last_resp - last_acc;
        for (i = 0; i < WAYS; i = i + 1) wr1(at(i,1,0), 32'hA0 + i);
        drain;
        rd1(at(WAYS,1,0)); drain; lat_dirty = last_resp - last_acc;
        check("hit latency",         lat_hit,   1);
        check("clean miss latency",  lat_clean, LINE_WORDS + 4);
        check("dirty miss latency",  lat_dirty, 2*LINE_WORDS + 5);

        // T2: every byte-strobe pattern, read back in the very next clock
        for (i = 0; i < 16; i = i + 1) begin
            wr1(at(0,2,1), 32'h11223344 * (i+1));
            req(1, at(0,2,1), 32'hA5C3F00F ^ (i * 32'h01010101), i);
            rd1(at(0,2,1));
            rd1(at(0,2,0));                                       // neighbour is untouched
        end
        // same set and word, different tag: must not receive forwarded bytes
        if (WAYS > 1) begin
            rd1(at(0,3,1)); rd1(at(1,3,1));
            for (i = 0; i < 4; i = i + 1) begin
                wr1(at(0,3,1), $random); rd1(at(1,3,1));
                wr1(at(1,3,1), $random); rd1(at(0,3,1));
            end
        end
        drain;

        // T3: replacement order. Fill a set, touch it in many orders, then force
        // evictions and look at which lines survived (the model knows).
        for (j = 0; j < 40; j = j + 1) begin
            for (i = 0; i < 2*WAYS; i = i + 1) req(rnd(2), at(rnd(WAYS), 4 % SETS, 0), $random, 4'hF);
            rd1(at(WAYS + rnd(3), 4 % SETS, 0));
        end
        // a write with no strobes must not make the line dirty
        do_flush;
        req(1, at(5,0,0), 32'hFFFFFFFF, 4'h0);
        for (i = 6; i < 6 + WAYS; i = i + 1) rd1(at(i,0,0));
        drain;
        idle_check;

        // T4: flush writes back all dirty lines, empties the cache
        for (i = 0; i < SETS*WAYS; i = i + 1)
            if (i % 3 != 0) wr1(i*LINE_B, $random); else rd1(i*LINE_B);
        do_flush;                                                 // right behind a request
        compare_memory;
        t0 = cyc; do_flush; flush_clk = cyc - t0;                 // nothing left to do
        rd1(at(0,0,0));                                           // must miss now
        drain; idle_check;

        // T5: one hit per clock
        for (i = 0; i < LINE_WORDS; i = i + 1) rd1(at(0,0,i));
        drain;
        t0 = cyc; h0 = n_resp;
        for (i = 0; i < 200; i = i + 1) req(i & 1, at(0,0,i % LINE_WORDS), $random, 4'hF);
        drain;
        thr = last_resp - t0;
        check("200 hits, clocks", thr, 201);
        check("200 hits, answers", n_resp - h0, 200);

        // T6: random traffic, several memory speeds
        random_traffic(N_RANDOM/4, 0, 40);
        stall = 30; random_traffic(N_RANDOM/4, 0, 40);
        stall = 80; random_traffic(N_RANDOM/8, 3, 60);
        stall = 10; random_traffic(N_RANDOM/4, 2, 20);
        stall = 50; random_traffic(N_RANDOM/8, 0, 90);
        do_flush; compare_memory; idle_check;

        // T7: reset at a random moment, usually in the middle of a miss
        stall = 40;
        for (j = 0; j < 60; j = j + 1) begin
            fork : race
                begin random_traffic(400, 0, 60); disable race; end
                begin repeat (20 + rnd(200)) @(posedge clk); disable race; end
            join
            do_reset;
            check("no old response after reset", rv, 0);
            random_traffic(20, 0, 50);
        end
        do_flush; compare_memory; idle_check;

        // T8: hit rates of three known access patterns (no pass/fail target, but
        // every access is still checked against the model)
        stall = 0;
        // (a) loop over WAYS+1 lines of one set
        do_flush; h0 = c_hit; m0 = c_miss;
        for (j = 0; j < 200; j = j + 1)
            for (i = 0; i <= WAYS; i = i + 1) rd1(at(i,0,0));
        drain; hr_loop = 1000*(c_hit - h0) / (c_hit - h0 + c_miss - m0);
        // (b) C[i] = A[i] + B[i], arrays of 64 words placed 1 KB apart, 4 passes
        do_flush; h0 = c_hit; m0 = c_miss;
        for (j = 0; j < 4; j = j + 1)
            for (i = 0; i < 64; i = i + 1) begin
                rd1(i*4); rd1(14'h0400 + i*4); wr1(14'h0800 + i*4, $random);
            end
        drain; hr_copy = 1000*(c_hit - h0) / (c_hit - h0 + c_miss - m0);
        // (c) a window of 2 KB with a strong preference for its start
        do_flush; h0 = c_hit; m0 = c_miss;
        for (j = 0; j < 8000; j = j + 1) begin
            base = rnd(2048); base = (base * rnd(2048)) / 2048;
            req(rnd(4) == 0, base, $random, 4'hF);
        end
        drain; hr_local = 1000*(c_hit - h0) / (c_hit - h0 + c_miss - m0);
        do_flush; compare_memory; idle_check;

        // coverage: a test that never reached a corner proves nothing about it
        check("covered: forwarding",        cov_fwd > 100, 1);
        check("covered: back to back",      cov_b2b > 1000, 1);
        check("covered: write data stall",  mem.cov_wstall > 100, 1);
        check("covered: command stall",     mem.cov_cstall > 100, 1);
        check("covered: clean victim",      gold.cov_clean_vic > 100, 1);
        check("covered: flush write-back",  gold.cov_flush_wb > 50, 1);
        for (i = 0; i < WAYS; i = i + 1) begin
            check("covered: hit in each way",    gold.cov_hit_way[i] > 50, 1);
            check("covered: victim in each way", gold.cov_vic_way[i] > 50, 1);
        end
        check("protocol violations", mem.viol, 0);
        done = 1;
    end
endmodule
