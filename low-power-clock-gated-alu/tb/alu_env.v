`timescale 1ns/1ps
// One DUT with its driver, reference model and checkers. The top testbench
// makes one of these for every configuration.
module alu_env #(
    parameter W = 32, GATE = 1, ISO = 2, PG = 1, IDLE = 16
) ();
    localparam SW = $clog2(W);
    localparam PGE = PG && GATE && ISO == 2;
    reg clk = 0, halt = 0;
    initial while (!halt) #5 clk = ~clk;        // stops when this configuration is finished
    reg rst_n = 0, scan_en = 0, sleep_en = 1, in_valid = 0, out_ready = 0;
    reg [3:0] op = 0; reg [W-1:0] a = 0, b = 0;
    wire in_ready, out_valid, pwr_en, rail_ok, ack;
    wire [W-1:0] result; wire [3:0] flags;

    lp_alu #(.W(W), .GATE(GATE), .ISO(ISO), .PG(PG), .IDLE(IDLE)) dut (
        .clk(clk), .rst_n(rst_n), .scan_en(scan_en),
        .in_valid(in_valid), .in_ready(in_ready), .op(op), .a(a), .b(b),
        .out_valid(out_valid), .out_ready(out_ready), .result(result), .flags(flags),
        .sleep_en(sleep_en), .mul_pwr_en(pwr_en), .mul_pwr_ack(ack));
    pwr_switch u_sw (.pwr_en(pwr_en), .rail_ok(rail_ok), .ack(ack));

    integer errors = 0, perrors = 0, checks = 0;   // perrors: the power checks among the errors
    task err(input [8*48-1:0] m); begin
        errors = errors + 1;
        if (errors <= 5) $display("  [ERR] W=%0d GATE=%0d ISO=%0d PG=%0d: %0s, t=%0t", W, GATE, ISO, PG, m, $time);
    end endtask
    task perr(input [8*48-1:0] m); begin perrors = perrors + 1; err(m); end endtask

    // ---------------------------------------------------------------- reference model
    // Written bit by bit on purpose, so that it shares nothing with the RTL.
    function [W+3:0] model(input [3:0] o, input [W-1:0] x, input [W-1:0] y);
        reg [W-1:0] r, yy; reg cy, cp, C, V, lt; reg [2*W-1:0] acc, m; integer i, s;
        begin
            r = 0; C = 0; V = 0; s = y % W;
            case (o[3:2])
                0: if (o[1:0] < 2) begin                        // ripple-carry adder
                       cy = o[0]; cp = 0; yy = o[0] ? ~y : y;
                       for (i = 0; i < W; i = i + 1) begin
                           r[i] = x[i] ^ yy[i] ^ cy; cp = cy;
                           cy = (x[i] + yy[i] + cy) > 1;
                       end
                       C = cy; V = cy ^ cp;
                   end else begin                               // compare from the top bit down
                       lt = 0; i = W - 1;
                       while (i > 0 && x[i] == y[i]) i = i - 1;
                       if (x[i] != y[i]) lt = (o[0] || i != W-1) ? y[i] : x[i];
                       r[0] = lt;
                   end
                1: for (i = 0; i < W; i = i + 1)
                       case (o[1:0])
                           0: r[i] = (x[i] + y[i]) == 2;
                           1: r[i] = (x[i] + y[i]) != 0;
                           2: r[i] = (x[i] + y[i]) == 1;
                           3: r[i] = (x[i] + y[i]) == 0;
                       endcase
                2: for (i = 0; i < W; i = i + 1)
                       case (o[1:0])
                           0: r[i] = (i >= s)    ? x[i-s] : 1'b0;
                           1: r[i] = (i + s < W) ? x[i+s] : 1'b0;
                           2: r[i] = (i + s < W) ? x[i+s] : x[W-1];
                           3: r[i] = x[(i + s) % W];
                       endcase
                3: begin                                        // shift and add
                       acc = 0;
                       m = {{W{o[1] & x[W-1]}}, x};             // MULH, MULHSU: x signed
                       for (i = 0; i < W; i = i + 1) begin
                           if (y[i])                            // MULH: top bit of y weighs -2^(W-1)
                               acc = (i == W-1 && o[1:0] == 2) ? acc - m : acc + m;
                           m = m << 1;
                       end
                       r = (o[1:0] == 0) ? acc[W-1:0] : acc[2*W-1:W];
                   end
            endcase
            model = {r[W-1], r == 0, C, V, r};
        end
    endfunction

    // ---------------------------------------------------------------- scoreboard and timing
    reg [W+3:0] q [0:3]; integer qw = 0, qr = 0;
    reg mv1 = 0, mv2 = 0, hold = 0; reg [1:0] mu = 0; reg [W+3:0] held;
    wire acc    = in_valid && in_ready;
    wire m_s2f  = !mv2 || out_ready;
    wire m_s1f  = !mv1 || m_s2f;
    integer wait_c = 0, n_in = 0, n_out = 0, n_stall = 0, n_wakewait = 0;
    integer opcnt [0:15]; integer ii; initial for (ii = 0; ii < 16; ii = ii + 1) opcnt[ii] = 0;
    always @(posedge clk) if (rst_n && !scan_en) begin
        checks = checks + 2;
        // cycle-exact handshake: only a multiply may ever wait longer, and only with PG
        if (out_valid !== mv2) err("out_valid in the wrong cycle");
        if (PGE && op[3:2] == 3 && in_valid) begin
            if (in_ready && !m_s1f) err("in_ready while the pipeline is full");
            if (m_s1f && !in_ready) begin
                wait_c = wait_c + 1; n_wakewait = n_wakewait + 1;
                if (wait_c == 60) err("multiplier never woke up");
            end
            if (in_ready) wait_c = 0;
        end else if ((in_valid || !PGE) && in_ready !== m_s1f) err("in_ready in the wrong cycle");
        if (out_valid) begin
            checks = checks + 1;
            if ({flags, result} !== q[qr % 4]) err("wrong result or flags");
            if (out_ready) begin qr = qr + 1; n_out = n_out + 1; end else n_stall = n_stall + 1;
        end
        if (acc) begin
            q[qw % 4] = model(op, a, b); qw = qw + 1; n_in = n_in + 1; opcnt[op] = opcnt[op] + 1;
        end
    end
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin mv1 <= 0; mv2 <= 0; qw = 0; qr = 0; wait_c = 0; end
        else begin
            if (m_s2f) mv2 <= mv1;
            if (m_s1f) mv1 <= acc;
            if (acc)   mu  <= op[3:2];
        end

    // ---------------------------------------------------------------- driver
    integer feed = 0, p_in = 8, p_out = 8, omode = 0, seq = 0; reg taken;
    function [W-1:0] corner(input integer k);
        case (k)
            0: corner = 0;               1: corner = 1;
            2: corner = {W{1'b1}};       3: corner = {1'b1, {(W-1){1'b0}}};
            4: corner = {1'b0, {(W-1){1'b1}}};
            5: corner = {(W/2){2'b01}};  6: corner = {(W/2){2'b10}};
            7: corner = W - 1;           default: corner = W;
        endcase
    endfunction
    function [W-1:0] rnd(input integer dummy);
        reg [63:0] r; begin
            r = {$urandom, $urandom};
            case ($urandom % 8)
                0: rnd = corner($urandom % 9);
                1: rnd = r[W-1:0] >> ($urandom % W);
                default: rnd = r[W-1:0];
            endcase
        end
    endfunction
    always @(posedge clk) begin
        taken = acc; #1;
        if (!in_valid || taken) begin
            in_valid = feed > 0 && ($urandom % 8 < p_in);
            // with in_valid low the inputs still toggle: nothing may load them
            a = rnd(0); b = rnd(0); op = $urandom;
            if (in_valid) begin
                feed = feed - 1;
                case (omode)
                    0: ;                                                // any op
                    1: op[3:2] = $urandom % 3;                          // no multiply
                    2: if ($urandom % 50) op[3:2] = $urandom % 3;       // rare multiply
                    3: op[3:2] = 3;                                     // only multiplies
                    4: begin op = seq; a = corner(seq/16 % 9); b = corner(seq/144); end
                    5: begin op = seq; b = seq >> 4; a = seq >> (4+W); end      // every input
                endcase
                seq = seq + 1;
            end
        end
        out_ready = ($urandom % 8 < p_out);
    end
    task run(input integer n, input integer pi, input integer po, input integer m);
        begin
            p_in = pi; p_out = po; omode = m; seq = 0; feed = n;
            wait (feed == 0); @(posedge clk); p_out = 8;
            #2 wait (!in_valid); repeat (4) @(posedge clk); #2;
            if (qw != qr || out_valid) err("results lost or left over");
        end
    endtask
    task reset; begin
        @(posedge clk); #3 rst_n = 0; feed = 0; in_valid = 0; #30 rst_n = 1; repeat (2) @(posedge clk); #2;
        if (out_valid) err("out_valid after reset");
    end endtask

    // ---------------------------------------------------------------- power checks
    wire mon = rst_n;
    wire [3:0] want = {4{acc}} & (4'b0001 << op[3:2]);
    generate if (GATE) begin : g_gate
        gclk_mon m_res (.clk(clk), .on(mon), .want(mv1 && m_s2f), .scan(scan_en), .gclk(dut.u_res.g_icg.gclk));
        always @(m_res.errors) if (m_res.errors) perr("result clock: missing, extra or glitch pulse");
        always @(m_res.checks) checks = checks + 1;
        if (ISO == 2) begin : g_b
            wire g3;
            if (PGE) assign g3 = dut.g_pg.gclk; else assign g3 = dut.g_nopg.g_r.u_r3.g_icg.gclk;
            gclk_mon m0 (.clk(clk), .on(mon), .want(want[0]), .scan(scan_en), .gclk(dut.g_bank.u_r0.g_icg.gclk));
            gclk_mon m1 (.clk(clk), .on(mon), .want(want[1]), .scan(scan_en), .gclk(dut.g_bank.u_r1.g_icg.gclk));
            gclk_mon m2 (.clk(clk), .on(mon), .want(want[2]), .scan(scan_en), .gclk(dut.g_bank.u_r2.g_icg.gclk));
            gclk_mon m3 (.clk(clk), .on(mon), .want(want[3]), .scan(scan_en), .gclk(g3));
            always @(m0.errors, m1.errors, m2.errors, m3.errors)
                if (m0.errors + m1.errors + m2.errors + m3.errors) perr("operand clock: missing, extra or glitch pulse");
            always @(m0.checks) checks = checks + 4;
        end else begin : g_s
            gclk_mon m (.clk(clk), .on(mon), .want(acc), .scan(scan_en), .gclk(dut.g_shared.u_r.g_icg.gclk));
            always @(m.errors) if (m.errors) perr("operand clock: missing, extra or glitch pulse");
            always @(m.checks) checks = checks + 1;
        end
    end endgenerate

    // operand isolation: the inputs of a unit that is not in use must be quiet
    generate if (ISO == 1) begin : g_iso1
        always @(negedge clk) if (rst_n && mv1) begin
            checks = checks + 1;
            if ((mu != 0 && dut.x0 !== 0) || (mu != 1 && dut.x1 !== 0) || (mu != 2 && dut.x2 !== 0) ||
                (mu != 3 && dut.g_nopg.x3 !== 0)) perr("unused unit is not isolated");
        end
    end else if (ISO == 2) begin : g_iso2
        reg [3:0] lw = 0;       // bank loaded at the latest clock edge
        always @(posedge clk) lw = want;
        always @(dut.x0) if (rst_n && !scan_en && !lw[0]) perr("adder inputs moved without an add");
        always @(dut.x1) if (rst_n && !scan_en && !lw[1]) perr("logic inputs moved without a logic op");
        always @(dut.x2) if (rst_n && !scan_en && !lw[2]) perr("shifter inputs moved without a shift");
    end endgenerate

    // power gating
    integer sleeps = 0, wakes = 0, idle = 0, turnbacks = 0, on_c = 0, off_c = 0, stale = 0;
    generate if (PGE) begin : g_pg
        // no supply: every flop in the island loses its value
        always @(rail_ok) if (!rail_ok) begin
            force dut.g_pg.u_isl.a = {W{1'bx}}; force dut.g_pg.u_isl.b = {W{1'bx}}; force dut.g_pg.u_isl.op = 2'bxx;
        end else begin
            release dut.g_pg.u_isl.a; release dut.g_pg.u_isl.b; release dut.g_pg.u_isl.op;
        end
        initial if (!rail_ok) begin
            force dut.g_pg.u_isl.a = {W{1'bx}}; force dut.g_pg.u_isl.b = {W{1'bx}}; force dut.g_pg.u_isl.op = 2'bxx;
        end
        wire iso = dut.g_pg.iso;
        realtime t_iso = 0, t_clk = 0; reg need_q, was_on, exp_off = 0;
        always @(posedge clk) t_clk = $realtime;
        always @(iso) if (iso) t_iso = $realtime;
        always @(rail_ok, iso) #0 if (rst_n && !rail_ok && !iso) perr("supply off but outputs not isolated");
        always @(pwr_en) if (rst_n) #0 begin
            if ($realtime != t_clk) perr("pwr_en changed between clock edges");
            if (!pwr_en) begin
                sleeps = sleeps + 1;
                if ($realtime - t_iso < 9) perr("switched off without isolating first");
            end else begin
                wakes = wakes + 1;
                if (ack) perr("switched on before the old supply was gone");
            end
        end
        always @(negedge clk) if (rst_n) begin
            checks = checks + 2;
            if (iso && dut.y3 !== 0) perr("isolated output is not 0");
            if (^dut.y === 1'bx && mv1) perr("X reached the result mux");
            if (iso && dut.g_pg.gclk !== 0 && !scan_en) perr("clock running into the island");
        end
        // sleeps after exactly IDLE idle cycles, not earlier and not later
        always @(posedge clk) if (!rst_n) begin idle = 0; was_on = 0; exp_off = 0; end else begin
            checks = checks + 1;
            if (want[3] && !rail_ok) perr("multiply accepted without supply");
            if (rail_ok) on_c = on_c + 1; else off_c = off_c + 1;
            if (!pwr_en && ack && in_valid && op[3:2] == 3) stale = stale + 1;
            if (was_on && iso && idle != IDLE) perr("sleep after a wrong number of idle cycles");
            if (!was_on && !iso) idle = 0;          // just woke up: start counting again
            if (!iso && idle > IDLE - 1) perr("did not go to sleep");
            need_q = (in_valid && op[3:2] == 3) || (mv1 && mu == 3) || !sleep_en;
            if (!iso) idle = need_q ? 0 : idle + 1;
            if (iso && pwr_en && rail_ok && need_q && !dut.g_pg.u_pwr.state[2]) turnbacks = turnbacks + 1;
            // once isolated and still not needed, the switch must open in the next cycle
            if (exp_off && pwr_en) perr("isolated but not switched off");
            exp_off = iso && pwr_en && was_on && !need_q;
            was_on = !iso;
        end
    end endgenerate
endmodule
