`timescale 1ns/1ps
// =============================================================================
// Test environment for one cordic_sincos configuration
//  T1 corner angles     T2 every angle (or a random sample) at full speed
//  T3 random gaps and stalls     T4 reset with work inside
// Checks in every clock: both handshake outputs against a cycle model (so latency
// and speed are exact), result held while refused. For every result: all bits
// against the reference model, and the distance from the true sine and cosine.
// =============================================================================
module tb_env #(
    parameter PIPELINED = 1, W = 16, PW = 16, N = 16, G = 6,
    parameter FULL   = 1,           // T2 tries all 2^PW angles
    parameter SAMPLE = 20000,       // number of T2 angles if FULL = 0
    parameter STALLED = 6000,       // number of T3 angles
    parameter FILE = ""             // T2 results are written here if +vec is given
)(input wire start, output reg done);
    reg clk = 0; always #5 if (!done) clk = ~clk;     // stops when this test is finished
    reg rst_n = 1, in_valid = 0, out_ready = 0;
    reg [PW-1:0] phase = 0;
    wire in_ready, out_valid;
    wire signed [W-1:0] sin, cos;

    cordic_sincos #(.PIPELINED(PIPELINED), .W(W), .PW(PW), .N(N), .G(G)) dut (.clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .phase(phase),
        .out_valid(out_valid), .out_ready(out_ready), .sin(sin), .cos(cos));
    cordic_ref #(.W(W), .PW(PW), .N(N), .G(G)) gold ();

    integer checks = 0, errors = 0;
    task err(input [8*48-1:0] m); begin
        errors = errors + 1;
        if (errors <= 5) $display("  ERROR %0s (W=%0d N=%0d pipelined=%0d) phase=%h sin=%0d cos=%0d t=%0t", m, W, N, PIPELINED, got_p, sin, cos, $time);
        if ($test$plusargs("stop")) begin $display("*** TEST FAILED : stopped at the first error ***"); $finish; end
    end endtask

    // ------------------------------------------------------- cycle model
    // Pipeline: a list of N+2 places that moves unless the last one is stuck.
    // Iterative: a countdown, plus an output place that can hold one result.
    reg [N+1:0] line = 0;
    integer     left = 0;
    reg         held = 0;
    wire stuck       = PIPELINED ? (line[N+1] && !out_ready) : (held && !out_ready);
    wire exp_valid   = PIPELINED ? line[N+1] : held;
    wire exp_ready   = PIPELINED ? !stuck : (left == 0 || (left == 1 && !stuck));
    wire accept      = in_valid && exp_ready;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin line <= 0; left <= 0; held <= 0; end
        else begin
            if (!stuck) line <= {line[N:0], accept};
            if (!stuck) held <= (left == 1);
            if (accept) left <= N + 1;
            else if (left > 1 || (left == 1 && !stuck)) left <= left - 1;
        end

    // ------------------------------------------------------- scoreboard
    reg  [PW-1:0] fifo [0:63];
    reg  [PW-1:0] got_p = 0;
    integer wr = 0, rd = 0, es, ec, i;
    reg  prev_stuck = 0; reg signed [W-1:0] ps, pc;
    real e, worst = 0.0, sumsq = 0.0, sum_s = 0.0, sum_c = 0.0;
    integer results = 0, fh = 0, stalls = 0;
    reg store = 0;
    reg signed [W-1:0] tab_s [0:(FULL ? (1 << PW) : 1)-1];
    reg signed [W-1:0] tab_c [0:(FULL ? (1 << PW) : 1)-1];
    task accuracy(input real got, input real want); begin
        e = got - want; if (e < 0.0) e = -e;
        checks = checks + 1;
        if (!(e <= gold.limit)) err("further from the true value than allowed");
        if (e > worst) worst = e;
        sumsq = sumsq + e * e;
    end endtask

    always @(posedge clk) if (rst_n) begin
        checks = checks + 2;
        if (out_valid !== exp_valid) err("out_valid in the wrong clock");
        if (in_ready  !== exp_ready) err("in_ready in the wrong clock");
        if (prev_stuck) begin
            checks = checks + 1; stalls = stalls + 1;
            if (sin !== ps || cos !== pc) err("result changed while refused");
        end
        prev_stuck = out_valid && !out_ready; ps = sin; pc = cos;
        if (out_valid === 1'b1 && out_ready) begin
            if (rd == wr) err("result without an angle");
            else begin
                got_p = fifo[rd % 64]; rd = rd + 1; results = results + 1;
                gold.predict(got_p, es, ec);
                checks = checks + 2;
                if (sin !== es[W-1:0]) err("sin differs from the reference model");
                if (cos !== ec[W-1:0]) err("cos differs from the reference model");
                accuracy(sin, gold.true_sin(got_p));
                accuracy(cos, gold.true_cos(got_p));
                if (store) begin
                    sum_s = sum_s + sin; sum_c = sum_c + cos;
                    if (FULL) begin tab_s[got_p] = sin; tab_c[got_p] = cos; end
                    if (fh != 0) $fdisplay(fh, "%0d %0d %0d", got_p, sin, cos);
                end
            end
        end
        if (in_valid && in_ready === 1'b1) begin fifo[wr % 64] = phase; wr = wr + 1; end
    end else begin wr = 0; rd = 0; prev_stuck = 0; end

    // ------------------------------------------------------- stimulus
    // pin, pout: chance out of 16 of an offer and of a ready in each clock
    integer pin = 16, pout = 16;
    always @(posedge clk) out_ready <= #1 ($urandom % 16 < pout);
    task send(input [PW-1:0] p); begin
        while ($urandom % 16 >= pin) begin in_valid = 0; @(posedge clk); #1; end
        in_valid = 1; phase = p;
        @(posedge clk); while (!exp_ready) @(posedge clk);
        #1 in_valid = 0; phase = {PW{1'bx}};        // nothing may depend on it now
    end endtask
    task drain; integer n; begin
        n = 0;
        while (rd != wr && n < 5000) begin @(posedge clk); #1 n = n + 1; end
        checks = checks + 1; if (rd != wr) err("results missing");
    end endtask
    task reset; begin
        #2 rst_n = 0; #1 checks = checks + 1;
        if (out_valid !== 1'b0) err("out_valid not cleared by reset");
        repeat (2) @(posedge clk); #1 rst_n = 1;
    end endtask

    reg [PW-1:0] a; integer t, d, c0, n2; reg [31:0] r32; time t0;
    initial begin
        done = 0; wait (start);
        if ($test$plusargs("vec") && FILE != "") fh = $fopen(FILE, "w");
        reset; @(posedge clk); #1;

        // T1: every multiple of 45 degrees, plus and minus 2 steps, one at a time
        for (t = 0; t < 8; t = t + 1)
            for (d = -2; d <= 2; d = d + 1) begin
                a = t * (1 << (PW - 3)) + d; send(a); drain;
                if (d == 0 && !t[0] && N >= W - 1) begin   // with enough steps 0, 90, 180, 270 are exact
                    checks = checks + 2;
                    es = (t == 2) ? (1 << (W-2)) : (t == 6) ? -(1 << (W-2)) : 0;
                    ec = (t == 0) ? (1 << (W-2)) : (t == 4) ? -(1 << (W-2)) : 0;
                    if (ps !== es[W-1:0] || pc !== ec[W-1:0]) err("0, 90, 180 or 270 degrees not exact");
                end
            end

        // T2: full speed. The model checks each clock, the count below checks the total
        store = 1; n2 = FULL ? (1 << PW) : SAMPLE; t0 = $time; c0 = results;
        for (i = 0; i < n2; i = i + 1) begin r32 = $random; a = FULL ? i : r32; send(a); end
        checks = checks + 1;
        if (($time - t0) / 10 > (PIPELINED ? n2 : n2 * (N + 1)) + 2) err("slower than specified");
        drain; store = 0;
        if (FULL) begin
            checks = checks + 2;
            if (sum_s != 0.0 || sum_c != 0.0) err("DC offset over one turn");
            for (i = 0; i < (1 << PW); i = i + 1) begin   // sin(a + 90) = cos(a), bit for bit
                a = i + (1 << (PW - 2)); checks = checks + 2;
                if (tab_s[a] !== tab_c[i] || tab_c[a] !== -tab_s[i]) err("quadrants are not mirror images");
            end
        end

        // T3: gaps in the input and refused outputs, four mixtures
        for (t = 0; t < 4; t = t + 1) begin
            case (t) 0: begin pin = 16; pout = 8; end  1: begin pin = 8; pout = 16; end
                     2: begin pin = 9; pout = 9; end   default: begin pin = 16; pout = 2; end endcase
            for (i = 0; i < STALLED / 4; i = i + 1) begin a = $random; send(a); end
            drain;
        end

        // T4: reset at every stage of a calculation, then a clean restart
        for (t = 0; t < 2 * N + 6; t = t + 1) begin
            pin = 16; pout = (t % 2) ? 16 : 6;
            for (i = 0; i < 2; i = i + 1) begin a = $random; send(a); end
            repeat (t % (N + 3)) @(posedge clk);
            reset; pout = 16; @(posedge clk); #1;
            a = $random; send(a); drain;
        end
        checks = checks + 1; if (stalls == 0) err("no stall was ever tested");
        if (fh != 0) $fclose(fh);
        $display("  %s W=%2d angle=%2d N=%2d G=%0d | %6d angles | worst error %5.3f LSB, limit %5.3f | rms %5.3f | %8d checks, %0d errors",
            PIPELINED ? "pipelined" : "iterative", W, PW, N, G, results, worst, gold.limit, $sqrt(sumsq / (2.0 * results)), checks, errors);
        done = 1;
    end
endmodule
