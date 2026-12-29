`timescale 1ns/1ps
// Test environment for one configuration of the unit: driver, reference model, checks.
//
// The model knows nothing about how the RTL calculates. Results come from the simulator's
// own * / % on wider signed numbers. Timing comes from the formulas in the README. So the
// model predicts req_ready, resp_valid, resp_data and resp_tag on EVERY clock.
module muldiv_env #(
    parameter XLEN = 32, parameter MUL_ARCH = 1, parameter DIV_ARCH = 0, parameter SKIP = 1,
    parameter FUSE = 1, parameter WORD = 0, parameter NRAND = 1000, parameter EXHAUST = 0,
    parameter SEED = 1
) (
    input  wire    go,
    output reg     finished,
    output integer checks,
    output integer errors,
    output integer ops
);
    localparam X = XLEN, H = XLEN/2, TW = 5;
    reg clk = 0, rst_n = 0, flush = 0;
    reg req_valid = 0, req_word = 0, resp_ready = 1;
    reg [2:0] req_op = 0;
    reg [X-1:0] req_a = 0, req_b = 0;
    reg [TW-1:0] req_tag = 0;
    wire req_ready, resp_valid;
    wire [X-1:0] resp_data;
    wire [TW-1:0] resp_tag;

    muldiv_unit #(.XLEN(X), .MUL_ARCH(MUL_ARCH), .DIV_ARCH(DIV_ARCH), .SKIP(SKIP), .FUSE(FUSE),
                  .WORD(WORD), .TAG_W(TW)) dut (
        .clk(clk), .rst_n(rst_n), .flush(flush), .req_valid(req_valid), .req_ready(req_ready),
        .req_op(req_op), .req_word(req_word), .req_a(req_a), .req_b(req_b), .req_tag(req_tag),
        .resp_valid(resp_valid), .resp_ready(resp_ready), .resp_data(resp_data), .resp_tag(resp_tag));

    always if (go && !finished) #5 clk = ~clk; else @(go or finished);

    // ================================================================ reference model
    function is_w(input [2:0] op, input w);
        is_w = (WORD != 0) && w && (op == 0 || op >= 4);
    endfunction

    function [X-1:0] ref_result(input [2:0] op, input w, input [X-1:0] a, input [X-1:0] b);
        reg signed [2*X+3:0] sa, sb, r;
        reg as, bs;
        begin
            as = (op == 0 || op == 1 || op == 2 || op == 4 || op == 6);
            bs = (op == 0 || op == 1 || op == 4 || op == 6);
            sa = {{X+4{as & a[X-1]}}, a};
            sb = {{X+4{bs & b[X-1]}}, b};
            if (is_w(op, w)) begin
                sa = {{2*X+4-H{as & a[H-1]}}, a[H-1:0]};
                sb = {{2*X+4-H{bs & b[H-1]}}, b[H-1:0]};
            end
            case (op)
                0:       r = sa * sb;
                1, 2, 3: r = (sa * sb) >>> X;
                4, 5:    r = (sb == 0) ? -1 : sa / sb;
                default: r = (sb == 0) ? sa : sa % sb;
            endcase
            ref_result = is_w(op, w) ? {{X-H{r[H-1]}}, r[H-1:0]} : r[X-1:0];
        end
    endfunction

    function integer bitlen(input [X-1:0] v);
        integer i;
        begin bitlen = 0; for (i = 0; i < X; i = i + 1) if (v[i]) bitlen = i + 1; end
    endfunction

    // clocks from the accepted request to the response, if nothing can be reused
    function integer ref_latency(input [2:0] op, input w, input [X-1:0] a, input [X-1:0] b);
        reg [X-1:0] n, d;
        integer bits;
        begin
            n = a; d = b;
            if (is_w(op, w)) begin
                n = {{X-H{!op[0] & a[H-1]}}, a[H-1:0]};
                d = {{X-H{!op[0] & b[H-1]}}, b[H-1:0]};
            end
            if (op < 4) ref_latency = (MUL_ARCH == 0) ? X + 2 : (MUL_ARCH == 1) ? X/2 + 3 : 2;
            else if (d == 0) ref_latency = 2;
            else begin
                if (!op[0] && n[X-1]) n = -n;
                if (!op[0] && d[X-1]) d = -d;
                bits = X;
                if (SKIP) begin
                    bits = bitlen(n) - bitlen(d) + 1;
                    if (bits < 0) bits = 0;
                end
                ref_latency = 3 + ((DIV_ARCH == 2) ? (bits + 1)/2 : bits)
                                + ((SKIP || DIV_ARCH == 2) ? 1 : 0)
                                + ((DIV_ARCH == 1 && bits > 0) ? 1 : 0);
            end
        end
    endfunction

    // model state
    reg            pend = 0;               // an operation is in flight or waits for resp_ready
    integer        age = 0, lat = 0;
    reg [X-1:0]    exp_data = 0;
    reg [TW-1:0]   exp_tag = 0;
    reg [X-1:0]    la = 0, lb = 0;         // operands of the last operation
    reg            mok = 0, dok = 0;       // its product / quotient is still there
    reg [2:0]      mop = 0, dop = 0;
    reg            dw = 0, cur_div = 0, cur_hit = 0;
    reg            e_ready, e_valid, hit;
    reg            reset_seen = 0;
    // functional coverage
    integer cov_op [0:15];
    integer cov_hit = 0, cov_hit_x = 0, cov_div0 = 0, cov_ovf = 0, cov_flush_run = 0, cov_flush_resp = 0;
    integer cov_flush_req = 0, cov_wait = 0, cov_b2b = 0, cov_nostep = 0, cov_full = 0, cov_rst = 0;
    integer ci;
    initial for (ci = 0; ci < 16; ci = ci + 1) cov_op[ci] = 0;

    task fail(input [8*28-1:0] what);
        begin
            errors = errors + 1;
            if (errors <= 3)
                $display("  ERROR %0s | X=%0d mul=%0d div=%0d skip=%0d fuse=%0d t=%0t | op=%0d w=%b a=%h b=%h | v=%b r=%b data=%h exp=%h tag=%0d exp=%0d age=%0d lat=%0d",
                    what, X, MUL_ARCH, DIV_ARCH, SKIP, FUSE, $time, last_op, last_w, la, lb,
                    resp_valid, req_ready, resp_data, exp_data, resp_tag, exp_tag, age, lat);
            if ($test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end
        end
    endtask
    reg [2:0] last_op = 0;
    reg       last_w = 0;

    always @(negedge rst_n) begin pend = 0; mok = 0; dok = 0; la = 0; lb = 0; reset_seen = 1; end

    always @(posedge clk) if (rst_n) begin
        if (pend) age = age + 1;
        e_valid = pend && age >= lat;
        e_ready = !flush && (!pend || (e_valid && resp_ready));
        checks = checks + 2;
        if (resp_valid !== e_valid) fail("resp_valid");
        if (req_ready !== e_ready)  fail("req_ready");
        if (e_valid) begin
            checks = checks + 2;
            if (resp_data !== exp_data) fail("result");
            if (resp_tag !== exp_tag)   fail("tag");
            if (!resp_ready) cov_wait = cov_wait + 1;
        end
        // a result becomes reusable one clock before it is offered, unless it is flushed then
        if (pend && !cur_hit && age == lat - 1 && !flush) begin
            if (cur_div) dok = 1; else mok = 1;
        end
        if (flush) begin
            if (pend && !e_valid) cov_flush_run  = cov_flush_run + 1;
            if (e_valid)          cov_flush_resp = cov_flush_resp + 1;
            if (req_valid)        cov_flush_req  = cov_flush_req + 1;
            pend = 0;
        end else begin
            if (e_valid && resp_ready) pend = 0;
            if (req_valid && e_ready) begin
                if (e_valid) cov_b2b = cov_b2b + 1;
                hit = 0;
                if (req_a !== la || req_b !== lb) begin mok = 0; dok = 0; end
                else if (FUSE) begin
                    if (req_op == 0)     hit = mok;
                    else if (req_op < 4) hit = mok && ((req_op == mop) || (req_op == 1 && mop == 0));
                    else                 hit = dok && dop[0] == req_op[0] && dw == is_w(req_op, req_word);
                end
                cur_hit = hit; cur_div = req_op[2];
                if (hit) begin
                    cov_hit = cov_hit + 1;
                    if (req_op != last_op) cov_hit_x = cov_hit_x + 1;
                end else if (req_op[2]) begin dok = 0; dop = req_op; dw = is_w(req_op, req_word); end
                else begin mok = 0; mop = req_op; end
                la = req_a; lb = req_b; last_op = req_op; last_w = req_word;
                exp_data = ref_result(req_op, req_word, req_a, req_b);
                exp_tag  = req_tag;
                lat = hit ? 1 : ref_latency(req_op, req_word, req_a, req_b);
                age = 0; pend = 1; ops = ops + 1;
                cov_op[{is_w(req_op, req_word), req_op}] = cov_op[{is_w(req_op, req_word), req_op}] + 1;
                if (req_op >= 4 && !hit) begin
                    if (lat == 2) cov_div0 = cov_div0 + 1;
                    if (lat == 4 && SKIP) cov_nostep = cov_nostep + 1;
                    if (lat >= 3 + ((DIV_ARCH == 2) ? X/2 : X)) cov_full = cov_full + 1;
                    if (!req_op[0] && req_a == {1'b1, {X-1{1'b0}}} && &req_b) cov_ovf = cov_ovf + 1;
                end
            end
        end
    end

    // ================================================================ driver
    // inputs change 1 ns after the clock edge
    task tick; begin @(posedge clk); #1; end endtask

    task op(input [2:0] o, input w, input [X-1:0] a, input [X-1:0] b);
        begin
            req_valid = 1; req_op = o; req_word = w; req_a = a; req_b = b; req_tag = $random;
            #1; while (!req_ready) begin tick; end
            tick; req_valid = 0;
        end
    endtask
    integer guard;
    task drain;
        begin
            guard = 0;
            while ((pend || resp_valid) && guard < 4*X + 50) begin tick; guard = guard + 1; end
            if (guard >= 4*X + 50) fail("no answer");
        end
    endtask

    // published values and values worked out separately in Python: is the MODEL right?
    task known(input [2:0] o, input w, input [63:0] a, input [63:0] b, input [63:0] e);
        begin
            checks = checks + 1;
            if (ref_result(o, w, a[X-1:0], b[X-1:0]) !== e[X-1:0]) begin
                errors = errors + 1;
                $display("  ERROR model: op=%0d a=%h b=%h gives %h, not %h", o, a, b,
                         ref_result(o, w, a[X-1:0], b[X-1:0]), e);
            end
            op(o, w, a[X-1:0], b[X-1:0]); drain;
        end
    endtask

    integer seed;
    function [X-1:0] rnd(input integer dummy);
        rnd = {$random(seed), $random(seed), $random(seed)};
    endfunction
    function [X-1:0] operand(input integer dummy);
        reg [X-1:0] v;
        begin
            v = rnd(0);
            case ($random(seed) & 15)
                0: v = 0;
                1: v = 1;
                2: v = {X{1'b1}};
                3: v = {1'b1, {X-1{1'b0}}};
                4: v = {1'b0, {X-1{1'b1}}};
                5: v = 1 << ($unsigned($random(seed)) % X);
                6: v = ~(1 << ($unsigned($random(seed)) % X));
                7, 8, 9, 10: v = v >> ($unsigned($random(seed)) % X);
                11, 12: v = -(v >> ($unsigned($random(seed)) % X));
                default: ;
            endcase
            operand = v;
        end
    endfunction

    integer i, j, k, m, nops, wr, wf;
    reg [X-1:0] ra, rb;
    reg [3:0] ca, cb;

    // a random request, often with the same operands as before
    task new_request;
        begin
            req_op = $random(seed); req_word = $random(seed); req_tag = $random(seed);
            case ($random(seed) & 7)
                0, 1, 2: ;                                             // same operands
                3: req_a = operand(0);
                4: begin req_b = operand(0);                          // close to a multiple
                         req_a = req_b * (rnd(0) >> ($unsigned($random(seed)) % X)) + ($random(seed) % 2); end
                default: begin req_a = operand(0); req_b = operand(0); end
            endcase
            req_valid = 1;
        end
    endtask

    task traffic(input integer n, input integer pv, input integer pr, input integer pf, input integer px);
        // chances in percent (reset: per 1000): request, resp_ready, flush, reset
        begin
            for (k = 0; k < n; k = k + 1) begin
                if (!req_valid || took) begin
                    req_valid = 0;
                    if ($unsigned($random(seed)) % 100 < pv) new_request;
                end
                resp_ready = $unsigned($random(seed)) % 100 < pr;
                flush      = $unsigned($random(seed)) % 100 < pf;
                #2 took = req_valid && req_ready;
                if ($unsigned($random(seed)) % 1000 < px) begin        // reset shorter than a clock
                    #1 rst_n = 0; #2 rst_n = 1; cov_rst = cov_rst + 1;
                    #1 took = req_valid && req_ready;
                end
                tick;
            end
            req_valid = 0; flush = 0; resp_ready = 1; drain;
        end
    endtask
    reg took = 0;

    // kill an operation after exactly c clocks, by flush or reset, then see if the next one works
    task kill_at(input [2:0] o, input integer c, input by_reset);
        begin
            resp_ready = (c & 1);
            op(o, 0, {1'b1, {X-1{1'b0}}} + 5, 3);
            repeat (c) tick;
            if (by_reset) begin rst_n = 0; #3 rst_n = 1; cov_rst = cov_rst + 1; end
            else begin flush = 1; tick; flush = 0; end
            resp_ready = 1;
            op(o ^ 2, 0, {1'b1, {X-1{1'b0}}} + 5, 3); drain;   // same operands: nothing stale
            op(o, 0, 11, 2); drain;
        end
    endtask

    task cover_point(input integer n, input [8*20-1:0] name);
        if (n == 0) begin
            errors = errors + 1;
            $display("  ERROR coverage hole: %0s (X=%0d mul=%0d div=%0d skip=%0d fuse=%0d)", name, X, MUL_ARCH, DIV_ARCH, SKIP, FUSE);
        end
    endtask

    initial begin
        finished = 0; checks = 0; errors = 0; ops = 0; seed = SEED;
        wait (go);
        #12 rst_n = 1; tick;

        // ---- known answers
        if (X == 32) begin
            // RISC-V specification, table "Semantics for division by zero and division overflow"
            known(4, 0, 32'd1234,     0, 32'hffffffff);  known(5, 0, 32'd1234,     0, 32'hffffffff);
            known(6, 0, 32'd1234,     0, 32'd1234);      known(7, 0, 32'd1234,     0, 32'd1234);
            known(6, 0, -32'd77,      0, -32'd77);
            known(4, 0, 32'h80000000, 32'hffffffff, 32'h80000000);
            known(6, 0, 32'h80000000, 32'hffffffff, 0);
            // rounds toward zero, the remainder has the sign of the dividend
            known(4, 0, 20, 6, 3);        known(4, 0, -32'd20, 6, -32'd3);
            known(4, 0, 20, -32'd6, -32'd3); known(4, 0, -32'd20, -32'd6, 3);
            known(6, 0, 20, 6, 2);        known(6, 0, -32'd20, 6, -32'd2);
            known(6, 0, 20, -32'd6, 2);   known(6, 0, -32'd20, -32'd6, -32'd2);
            known(5, 0, -32'd20, 6, 32'd715827879); known(7, 0, -32'd20, 6, 2);
            // products from Python
            known(0, 0, 32'h00007e00, 32'hb6db6db7, 32'h00001200);
            known(1, 0, 32'haaaaaaab, 32'h0002fe7d, 32'hffff0081);
            known(2, 0, 32'h80000000, 32'hffff8000, 32'h80004000);
            known(3, 0, 32'haaaaaaab, 32'h0002fe7d, 32'h0001fefe);
            known(3, 0, 32'hffffffff, 32'hffffffff, 32'hfffffffe);
            known(1, 0, 32'h80000000, 32'h80000000, 32'h40000000);
        end
        if (X == 64) begin
            known(4, 0, 64'h8000000000000000, 64'hffffffffffffffff, 64'h8000000000000000);
            known(6, 0, 64'h8000000000000000, 64'hffffffffffffffff, 0);
            known(4, 0, 99, 0, 64'hffffffffffffffff);  known(6, 0, 99, 0, 99);
            known(3, 0, 64'hffffffffffffffff, 64'hffffffffffffffff, 64'hfffffffffffffffe);
            if (WORD) begin
                known(4, 1, 64'h80000000, 64'hffffffff, 64'hffffffff80000000);
                known(6, 1, 64'h80000000, 64'hffffffff, 0);
                known(5, 1, 64'h80000000, 1, 64'hffffffff80000000);   // DIVUW sign-extends too
                known(7, 1, 64'h12345678_80000000, 0, 64'hffffffff80000000);
                known(5, 1, 5, 64'h12345678_00000000, 64'hffffffffffffffff);
                known(0, 1, 64'h7fffffff, 2, 64'hfffffffffffffffe);
            end
        end

        // ---- all corner pairs, all operations
        for (i = 0; i < 100; i = i + 1) for (j = 0; j < 16; j = j + 1) if (j < 8 || WORD) begin
            for (m = 0; m < 2; m = m + 1) begin
                case (m ? i/10 : i%10)
                    0: ra = 0;  1: ra = 1;  2: ra = 2;  3: ra = {X{1'b1}};  4: ra = {X{1'b1}} - 1;
                    5: ra = {1'b1, {X-1{1'b0}}};  6: ra = {1'b0, {X-1{1'b1}}};  7: ra = {H{2'b01}};
                    8: ra = {{H{1'b1}}, {H{1'b0}}} ^ (1 << (H-1));  default: ra = 3;
                endcase
                if (m == 0) rb = ra;
            end
            op(j[2:0], j[3], ra, rb);
        end
        drain;

        // ---- kill at every clock of every operation
        nops = X + 6;
        for (i = 0; i <= nops; i = i + 1) for (j = 0; j < 8; j = j + 1) begin
            kill_at(j[2:0], i, 0);
            if (j[0]) kill_at(j[2:0], i, 1);
        end

        // ---- every input, and every operation after every other on the same operands
        if (EXHAUST) begin
            for (j = 0; j < 16; j = j + 1) if (j < 8 || WORD)
                for (i = 0; i < (1 << 2*X); i = i + 1) op(j[2:0], j[3], i[2*X-1:X], i[X-1:0]);
            if (X == 4 && FUSE) for (i = 0; i < 256; i = i + 1)
                for (j = 0; j < 16; j = j + 1) for (m = 0; m < 16; m = m + 1) if (WORD || (j < 8 && m < 8)) begin
                    op(j[2:0], j[3], i[7:4], i[3:0]); op(m[2:0], m[3], i[7:4], i[3:0]);
                end
            drain;
        end

        // ---- random traffic
        traffic(NRAND,   100, 100, 0, 0);
        traffic(NRAND,    60,  50, 0, 0);
        traffic(NRAND,    80,  60, 4, 0);
        traffic(NRAND/2,  90,  90, 25, 0);
        traffic(NRAND/2,  80,  70, 2, 20);

        // ---- was everything really tested?
        for (i = 0; i < 16; i = i + 1)
            if (i < 8 || (WORD && (i == 8 || i >= 12))) cover_point(cov_op[i], "operation");
        cover_point(cov_div0, "division by zero");   cover_point(cov_ovf, "overflow");
        cover_point(cov_flush_run, "flush in flight"); cover_point(cov_flush_resp, "flush of a response");
        cover_point(cov_flush_req, "flush + request"); cover_point(cov_wait, "response waits");
        cover_point(cov_b2b, "back to back");        cover_point(cov_full, "longest division");
        cover_point(cov_rst, "short reset");
        if (SKIP) cover_point(cov_nostep, "no step at all");
        if (FUSE) begin cover_point(cov_hit, "reuse"); cover_point(cov_hit_x, "reuse, other op"); end
        else if (cov_hit != 0) fail("reuse without FUSE");
        finished = 1;
    end
endmodule
