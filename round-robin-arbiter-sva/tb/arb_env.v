// Test environment for ONE arbiter: DUT + reference model + stimulus + checks.
//   KIND 0 = rr_arbiter, 1 = rr_arbiter_rotate, 2 = wrr_arbiter
//
// The model has no mask, no pointer and no bit tricks. It keeps a list of the
// requesters, best priority first, and moves people to the back of the queue.
// Inputs change after the falling edge; outputs are checked just before the
// rising edge, so there are no races.
`timescale 1ns/1ps
module arb_env #(
    parameter KIND = 0,
    parameter N    = 4,
    parameter LOCK = 1,
    parameter W    = 3,
    parameter SEED = 1,
    parameter RAND = 20000
) (
    input  wire clk,
    input  wire start,
    output reg  done
);
    localparam IDX_W = (N > 1) ? $clog2(N) : 1;

    reg              rst_n;
    reg  [N-1:0]     req;
    reg              accept;
    reg  [N*W-1:0]   weight;
    wire [N-1:0]     gnt;
    wire [IDX_W-1:0] gnt_idx;
    wire             gnt_valid;

    generate
        if (KIND == 0) begin : g
            rr_arbiter #(.N(N), .LOCK(LOCK)) dut (.clk(clk), .rst_n(rst_n), .req(req),
                .accept(accept), .gnt(gnt), .gnt_idx(gnt_idx), .gnt_valid(gnt_valid));
        end else if (KIND == 1) begin : g
            rr_arbiter_rotate #(.N(N), .LOCK(LOCK)) dut (.clk(clk), .rst_n(rst_n), .req(req),
                .accept(accept), .gnt(gnt), .gnt_idx(gnt_idx), .gnt_valid(gnt_valid));
        end else begin : g
            wrr_arbiter #(.N(N), .W(W), .LOCK(LOCK)) dut (.clk(clk), .rst_n(rst_n),
                .weight(weight), .req(req), .accept(accept), .gnt(gnt),
                .gnt_idx(gnt_idx), .gnt_valid(gnt_valid));
        end
    endgenerate

    // ------------------------------------------------------------- model ---
    integer order [0:N-1];      // order[0] = best priority, order[N-1] = last owner
    integer left;               // transfers left in the owner's turn
    integer held;               // requester with a grant that was not accepted, or -1
    integer exp;                // expected winner, or -1

    integer checks, errors;
    reg [31:0] seed;
    integer count   [0:N-1];    // transfers per requester
    integer waited  [0:N-1];    // transfers by others since this one began to ask
    integer maxwait [0:N-1];
    reg [N-1:0] served;         // who made a transfer in the last cycle
    // coverage
    integer cv_wrap, cv_hold, cv_drop, cv_lost, cv_cont, cv_idle_acc;

    function integer eff_w(input integer i);
        begin
            eff_w = (KIND == 2) ? weight[i*W +: W] : 1;
            if (eff_w == 0) eff_w = 1;
        end
    endfunction

    task model_reset;
        integer i;
        begin
            for (i = 0; i < N; i = i + 1) begin order[i] = i; waited[i] = 0; end
            left = 0; held = -1;
        end
    endtask

    task clear_stats;
        integer i;
        for (i = 0; i < N; i = i + 1) begin count[i] = 0; waited[i] = 0; maxwait[i] = 0; end
    endtask

    task model_predict;
        integer i;
        begin
            exp = -1;
            if (LOCK != 0 && held >= 0 && req[held])   exp = held;
            else if (left > 0 && req[order[N-1]])      exp = order[N-1];
            else for (i = N-1; i >= 0; i = i - 1)
                if (req[order[i]]) exp = order[i];
        end
    endtask

    task model_update;
        integer i, t;
        begin
            served = {N{1'b0}};
            if (exp >= 0 && held >= 0 && LOCK != 0 && !req[held]) cv_drop = cv_drop + 1;
            if (exp >= 0 && held >= 0 && exp == held && (req & ~(1 << held)) != 0) cv_hold = cv_hold + 1;
            if (exp < 0 && accept) cv_idle_acc = cv_idle_acc + 1;
            held = (exp >= 0 && !accept) ? exp : -1;
            if (exp >= 0 && accept) begin
                served[exp] = 1'b1;
                if (left > 0 && exp == order[N-1]) begin
                    left = left - 1; cv_cont = cv_cont + 1;
                end else begin
                    if (left > 0) cv_lost = cv_lost + 1;
                    if (exp < order[N-1]) cv_wrap = cv_wrap + 1;
                    left = eff_w(exp) - 1;
                    while (order[N-1] != exp) begin     // rotate the queue
                        t = order[0];
                        for (i = 0; i < N-1; i = i + 1) order[i] = order[i+1];
                        order[N-1] = t;
                    end
                    if (N == 1) order[0] = 0;
                end
                count[exp] = count[exp] + 1;
            end
            for (i = 0; i < N; i = i + 1)
                if (!req[i] || served[i]) waited[i] = 0;
                else if (served != 0) begin
                    waited[i] = waited[i] + 1;
                    if (waited[i] > maxwait[i]) maxwait[i] = waited[i];
                end
        end
    endtask

    task fail(input [40*8-1:0] what);
        begin
            errors = errors + 1;
            if (errors <= 5)
                $display("  ERR %m t=%0t %0s: req=%b accept=%b gnt=%b idx=%0d valid=%b expected=%0d",
                         $time, what, req, accept, gnt, gnt_idx, gnt_valid, exp);
            if ($test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end
        end
    endtask

    // one clock: apply inputs, compare every output, update the model
    task cycle(input [N-1:0] r, input a);
        reg [N-1:0] want;
        begin
            @(negedge clk); req = r; accept = a;
            #4;
            model_predict;
            want = {N{1'b0}};
            if (exp >= 0) want[exp] = 1'b1;
            checks = checks + 3;
            if (gnt !== want)                          fail("wrong grant");
            if (gnt_valid !== (exp >= 0))              fail("wrong gnt_valid");
            if (gnt_idx !== ((exp >= 0) ? exp[IDX_W-1:0] : {IDX_W{1'b0}})) fail("wrong index");
            model_update;
        end
    endtask

    task expect_int(input integer got, input integer want, input [40*8-1:0] what);
        begin
            checks = checks + 1;
            if (got != want) begin
                errors = errors + 1;
                $display("  ERR %m t=%0t %0s: got %0d, expected %0d", $time, what, got, want);
                if ($test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end
            end
        end
    endtask

    task reset_dut;
        begin
            @(negedge clk); rst_n = 0; req = 0; accept = 0; model_reset;
            @(negedge clk); rst_n = 1;
        end
    endtask

    // xorshift32: our own generator, so every simulator sees the same stimulus.
    // A task and not a function: Verilator 5.020 crashes on nested functions
    // that change a module variable.
    task draw;
        begin
            seed = seed ^ (seed << 13);
            seed = seed ^ (seed >> 17);
            seed = seed ^ (seed << 5);
        end
    endtask
    reg hit;
    task roll(input integer p);                     // hit = 1 with p percent chance
        begin draw; hit = (seed % 100) < p; end
    endtask

    task set_weights(input integer mode);           // 0: all 1, 1: 1,2,3.., 2: random
        integer i;
        for (i = 0; i < N; i = i + 1) begin
            draw;
            weight[i*W +: W] = (mode == 0) ? 1 : (mode == 1) ? (i % ((1<<W)-1)) + 1 : seed[8 +: W];
        end
    endtask

    // ------------------------------------------------------------- tests ---
    integer i, j, k, p, r, sumw, bound, p_req, p_acc;
    reg [N-1:0] rr;

    initial begin
        done = 0; rst_n = 0; req = 0; accept = 0; weight = 0; seed = 32'h1234_5678 + SEED * 32'h9E37_79B1;
        checks = 0; errors = 0; served = 0;
        cv_wrap = 0; cv_hold = 0; cv_drop = 0; cv_lost = 0; cv_cont = 0; cv_idle_acc = 0;
        clear_stats; model_reset; set_weights(1);
        wait (start);

        // T1: everybody asks all the time. The answer is written out here by
        // hand (0,0..,1,1..,2..), so this test does not depend on the model.
        reset_dut;
        for (r = 0; r < 3; r = r + 1)
            for (i = 0; i < N; i = i + 1)
                for (j = 0; j < eff_w(i); j = j + 1) begin
                    cycle({N{1'b1}}, 1'b1);
                    expect_int(gnt_idx, i, "T1 sequence");
                end

        // T2: every last-winner x every request pattern x accept 0 and 1.
        if (N <= 8)
            for (p = 0; p < N; p = p + 1)
                for (r = 0; r < (1 << N); r = r + 1)
                    for (k = 0; k < 2; k = k + 1) begin
                        cycle({N{1'b0}}, 1'b1);         // releases a held grant
                        cycle(1 << p, 1'b1);            // p becomes the last winner
                        cycle(r[N-1:0], k[0]);
                        cycle({N{1'b1}}, 1'b1);         // shows where the priority went
                    end

        // T3: the receiver stalls. LOCK=1 must keep the grant while others
        // arrive; then the held requester gives up and the next one is taken.
        for (p = 0; p < N; p = p + 1) begin
            reset_dut;
            cycle(1 << p, 1'b0);
            for (k = 0; k < 5; k = k + 1) begin
                cycle({N{1'b1}}, 1'b0);
                if (LOCK != 0) expect_int(gnt_idx, p, "T3 held grant");
                else           expect_int(gnt_idx, 0, "T3 unlocked grant");
            end
            cycle(~({{N{1'b0}}} | (1 << p)), 1'b0);
            cycle({N{1'b1}}, 1'b1);
        end

        // T4: exact shares. In 20 full rounds everybody gets 20 x weight.
        reset_dut; clear_stats;
        sumw = 0;
        for (i = 0; i < N; i = i + 1) sumw = sumw + eff_w(i);
        for (k = 0; k < 20 * sumw; k = k + 1) cycle({N{1'b1}}, 1'b1);
        for (i = 0; i < N; i = i + 1) begin
            expect_int(count[i], 20 * eff_w(i), "T4 share");
            expect_int(maxwait[i], sumw - eff_w(i), "T4 longest wait");
        end

        // T5: well-behaved clients: ask, keep asking until served. Nobody may
        // wait for more transfers than one full turn of all the others.
        for (r = 0; r < 6; r = r + 1) begin
            set_weights(r % 3); reset_dut; clear_stats;
            sumw = 0;
            for (i = 0; i < N; i = i + 1) sumw = sumw + eff_w(i);
            rr = 0;
            for (k = 0; k < RAND / 6; k = k + 1) begin
                for (i = 0; i < N; i = i + 1)
                    if (!rr[i] || served[i]) begin roll(10 + 15 * r); rr[i] = hit; end
                roll(100 - 15 * r);
                cycle(rr, hit);
            end
            for (i = 0; i < N; i = i + 1) begin
                bound = sumw - eff_w(i);
                checks = checks + 1;
                if (maxwait[i] > bound) fail("T5 waited too long");
            end
        end

        // T6: no rules: requests come and go, weights change at any time, and
        // now and then a reset hits in the middle.
        for (k = 0; k < RAND; k = k + 1) begin
            if (k % 64 == 0) begin draw; p_req = seed % 101; draw; p_acc = seed % 101; end
            // after the rising edge, so DUT and model see the same weight
            roll(2);
            if (hit) begin if (!clk) @(posedge clk); #1 set_weights(2); end
            for (i = 0; i < N; i = i + 1) begin roll(p_req); rr[i] = hit; end
            roll(p_acc);
            cycle(rr, hit);
            if (k % 401 == 400) begin
                // Asynchronous pulse between a rising and the next falling edge:
                // no clock edge sees it, so only an async reset works here.
                #2 rst_n = 0; model_reset; served = 0;
                #1 rst_n = 1;
            end
        end
        cycle({N{1'b0}}, 1'b0);

        // a corner that was never reached was never tested
        if (N > 1) begin
            if (cv_wrap == 0) fail("coverage: wrap");
            if (cv_hold == 0) fail("coverage: hold with rivals");
            if (LOCK != 0 && cv_drop == 0) fail("coverage: held request withdrawn");
            if (cv_idle_acc == 0) fail("coverage: accept with no request");
            if (KIND == 2 && (cv_lost == 0 || cv_cont == 0)) fail("coverage: turn lost/continued");
        end
        $display("%s  N=%2d LOCK=%0d : %7d checks, %0d errors  (wrap %0d, held against rivals %0d, held then withdrawn %0d, turn continued %0d, turn lost %0d)",
                 (KIND == 0) ? "rr_arbiter       " : (KIND == 1) ? "rr_arbiter_rotate" : "wrr_arbiter      ",
                 N, LOCK, checks, errors, cv_wrap, cv_hold, cv_drop, cv_cont, cv_lost);
        done = 1;
    end
endmodule
