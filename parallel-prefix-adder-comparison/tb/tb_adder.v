// Self-checking testbench. Thirteen adders (all nine architectures, some with other options)
// get the same inputs and are checked on every clock against a reference that uses the
// simulator's own + and -.
`timescale 1ns/1ps
module tb_adder;
    parameter W    = 32;
    parameter PIPE = 1;
    parameter NRND = 20000;
    localparam ND = 13;

    reg          clk = 0, rst_n = 0, in_valid = 0, cin = 0, sub = 0;
    reg  [W-1:0] a = 0, b = 0;
    wire [W+3:0] got   [0:ND-1];            // {out_valid, zero, ovf, cout, sum}

    genvar d;
    generate
        for (d = 0; d < ND; d = d + 1) begin : dut
            // 0-8: the nine architectures. 9-12: other block sizes and Knowles variants
            localparam ARCH = (d < 9) ? d : (d == 9) ? 1 : (d == 10) ? 2 : 8;
            localparam KF   = (d == 11) ? 0 : (d == 12) ? 3 : 1;
            localparam B    = (d == 9) ? 3 : (d == 10) ? 7 : 4;
            prefix_adder #(.W(W), .ARCH(ARCH), .PIPE(PIPE), .KF(KF), .B(B)) u (
                .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .a(a), .b(b), .cin(cin), .sub(sub),
                .out_valid(got[d][W+3]), .zero(got[d][W+2]), .ovf(got[d][W+1]),
                .cout(got[d][W]), .sum(got[d][W-1:0]));
        end
    endgenerate

    // ---------------- reference model ----------------
    // Subtraction uses a real minus sign, not "invert and add 1".
    // Overflow is found by doing the signed sum two bits wider and looking if it still fits.
    function [W+2:0] ref_model(input [W-1:0] x, y, input ci, s);
        reg        [W:0]   u;
        reg signed [W+1:0] w;
        reg                fits;
        begin
            if (s) begin
                u    = {1'b0, x} - {1'b0, y} - {{W{1'b0}}, !ci};
                u[W] = !u[W];                               // cout is "no borrow"
                w    = $signed({{2{x[W-1]}}, x}) - $signed({{2{y[W-1]}}, y}) - $signed({{(W+1){1'b0}}, !ci});
            end else begin
                u = {1'b0, x} + {1'b0, y} + {{W{1'b0}}, ci};
                w = $signed({{2{x[W-1]}}, x}) + $signed({{2{y[W-1]}}, y}) + $signed({{(W+1){1'b0}}, ci});
            end
            fits = (w[W+1:W-1] == 3'b000) || (w[W+1:W-1] == 3'b111);
            ref_model = {u[W-1:0] == {W{1'b0}}, !fits, u};
        end
    endfunction

    reg [W+3:0] pipe [0:3];                 // expected values on their way, [W+3] = valid
    integer checks = 0, errors = 0, ops = 0, k, n;

    // ---------------- coverage ----------------
    reg [5:0]  cov_bit [0:W-1];             // {generate, propagate, kill} x carry-in 0/1
    reg        cov_len [0:W];               // longest distance one carry travelled
    reg [7:0]  cov_flag;                    // cout, ovf, zero, sub seen as 0 and as 1
    task cover_op(input [W+2:0] r);
        integer i, len;
        reg     cy;
        reg [W-1:0] y;
        begin
            y = b ^ {W{sub}};  cy = cin;  len = 0;
            for (i = 0; i < W; i = i + 1) begin
                cov_bit[i] = cov_bit[i] | (6'd1 << (2*((a[i] & y[i]) ? 2 : (a[i] ^ y[i]) ? 1 : 0) + cy));
                if ((a[i] ^ y[i]) && cy) begin len = len + 1; cov_len[len] = 1'b1; end
                else len = 0;
                cy = (a[i] & y[i]) | (a[i] & cy) | (y[i] & cy);
            end
            cov_flag = cov_flag | {r[W], !r[W], r[W+1], !r[W+1], r[W+2], !r[W+2], sub, !sub};
        end
    endtask

    // ---------------- one clock ----------------
    task step;
        begin
            #4 pipe[0] = {in_valid, ref_model(a, b, cin, sub)};
            if (in_valid) begin ops = ops + 1; cover_op(pipe[0][W+2:0]); end
            #1 clk = 1;
            if (PIPE > 0) for (k = PIPE; k > 0; k = k - 1) pipe[k] = pipe[k-1];
            if (!rst_n)   for (k = 1; k <= 3; k = k + 1) pipe[k][W+3] = 1'b0;
            #1 for (k = 0; k < ND; k = k + 1) begin
                // the valid bit is checked on every clock, the rest when valid
                checks = checks + 1;
                if (got[k][W+3] !== pipe[PIPE][W+3] ||
                    (pipe[PIPE][W+3] && got[k] !== pipe[PIPE])) begin
                    errors = errors + 1;
                    if (errors <= 5) $display("  ERROR %s: adder %0d gives %h, expected %h", phase, k, got[k], pipe[PIPE]);
                end
            end
            #4 clk = 0;
        end
    endtask
    reg [8*12:1] phase = "reset";
    task op(input [W-1:0] x, y, input ci, s);
        begin a = x; b = y; cin = ci; sub = s; in_valid = 1; step; end
    endtask
    task known(input [W-1:0] x, y, input ci, s, input [W+2:0] r);   // {zero, ovf, cout, sum}
        begin
            if (ref_model(x, y, ci, s) !== r) begin
                errors = errors + 1; $display("  ERROR the reference model itself is wrong: %h %h", x, y);
            end
            op(x, y, ci, s);
        end
    endtask

    // ---------------- stimulus ----------------
    function [W-1:0] rnd(input dummy);
        integer i;
        begin for (i = 0; i < W; i = i + 32) rnd = (rnd << 16 << 16) | $urandom; end
    endfunction
    // Send "effective" operands: y is what the carry logic sees, also when subtracting
    task op_eff(input [W-1:0] x, y, input ci, s);
        op(x, s ? ~y : y, ci, s);
    endtask

    integer i, j, m, bad;
    reg [W-1:0] x, y, mask, r1, r2;
    initial begin
        for (i = 0; i < W; i = i + 1)  cov_bit[i] = 0;
        for (i = 0; i <= W; i = i + 1) cov_len[i] = 0;
        for (i = 0; i < 4; i = i + 1)  pipe[i] = 0;
        cov_flag = 0;
        in_valid = 1; repeat (3) if (PIPE > 0) step; else #10;      // valid during reset is ignored
        in_valid = 0; rst_n = 1; repeat (4) step;

        phase = "known";
        if (W == 32) begin
            known(32'hFFFFFFFF, 32'h00000001, 0, 0, {3'b101, 32'h00000000});
            known(32'h7FFFFFFF, 32'h00000001, 0, 0, {3'b010, 32'h80000000});
            known(32'h80000000, 32'h80000000, 0, 0, {3'b111, 32'h00000000});
            known(32'h12345678, 32'h9ABCDEF0, 1, 0, {3'b000, 32'hACF13569});
            known(32'h00000005, 32'h00000007, 1, 1, {3'b000, 32'hFFFFFFFE});
            known(32'h80000000, 32'h00000001, 1, 1, {3'b011, 32'h7FFFFFFF});
            known(32'hDEADBEEF, 32'hDEADBEEF, 1, 1, {3'b101, 32'h00000000});
            known(32'h00000000, 32'h00000000, 0, 1, {3'b000, 32'hFFFFFFFF});
        end

        if (W <= 5 || (W == 8 && PIPE == 0)) begin
            phase = "every input";
            for (i = 0; i < (1 << (2*W + 2)); i = i + 1) op(i >> (W + 2), i >> 2, i >> 1, i);
        end

        // A carry born at bit i (i = -1: the carry-in) travels up and is stopped at bit j.
        // The other bits: 0 = quiet, 1 = would pass a carry on, 2 = random
        phase = "carry chain";
        for (i = -1; i < W; i = i + 1)
            for (j = i + 1; j <= W; j = j + 1)
                for (m = 0; m < 3; m = m + 1) begin
                    r1   = rnd(0);
                    r2   = (m == 0) ? {W{1'b0}} : (m == 1) ? {W{1'b1}} : rnd(0);
                    mask = 0;                                   // the bits that pass it on
                    for (n = i + 1; n < j; n = n + 1) mask[n] = 1'b1;
                    // background: x and y differ where r2 = 1
                    x = (m == 2) ? r1 : (r1 & r2);
                    y = (m == 2) ? r2 : (~r1 & r2);
                    x = (x & ~mask) | (r1 & mask);
                    y = (y & ~mask) | (~r1 & mask);
                    if (i >= 0) begin x[i] = 1'b1; y[i] = 1'b1; end
                    if (j < W)  begin x[j] = 1'b0; y[j] = 1'b0; end
                    op_eff(x, y, (i < 0) ? 1'b1 : (m == 2) ? r1[0] : 1'b0, m[0] ^ i[0]);
                end

        // The opposite: carries everywhere below bit i, one single bit i that stops them, and
        // everything above would pass a carry on. A missing "propagate" shows up here.
        phase = "carry wall";
        for (i = 0; i < W; i = i + 1)
            for (m = 0; m < 4; m = m + 1) begin
                r1 = rnd(0); mask = {W{1'b1}} << i; mask[i] = 1'b0;     // mask = above i
                x = (r1 & mask) | ~mask;  y = (~r1 & mask) | ~mask;     // below i: all generate
                x[i] = 1'b0; y[i] = 1'b0;
                op_eff(x, y, m[0], m[1]);
            end

        phase = "single bits";
        for (i = 0; i < W; i = i + 1)
            for (m = 0; m < 8; m = m + 1) begin
                x = {{(W-1){1'b0}}, 1'b1} << i;
                op(m[2] ? ~x : x, m[2] ? x : {W{1'b0}}, m[1], m[0]);
                op({W{1'b0}}, m[2] ? ~x : x, m[1], m[0]);
                op(x, x, m[1], m[0]);
            end

        phase = "random";
        for (i = 0; i < NRND; i = i + 1) begin
            x = rnd(0); y = rnd(0);
            case ($urandom % 6)
                1: y = ~x ^ (rnd(0) & rnd(0) & rnd(0));                 // long chains, a few stops
                2: y = ~x ^ ({{(W-1){1'b0}}, 1'b1} << ($urandom % W));  // exactly one stop
                3: begin x = x >> ($urandom % W); y = y >> ($urandom % W); end
                4: y = x;
                5: begin x = {W{x[0]}} << ($urandom % W); y = {W{y[0]}} >> ($urandom % W); end
                default: ;
            endcase
            a = x; b = y; {cin, sub} = $urandom; in_valid = ($urandom % 8 != 0);
            if (PIPE > 0 && $urandom % 500 == 0) begin          // reset shorter than a clock
                rst_n = 0; #1 rst_n = 1;
                for (k = 1; k <= 3; k = k + 1) pipe[k][W+3] = 1'b0;
            end
            step;
        end
        in_valid = 0; repeat (5) step;

        // ---------------- coverage must be complete ----------------
        bad = 0;
        for (i = 0; i < W; i = i + 1) if (cov_bit[i] !== 6'h3F) bad = bad + 1;
        for (i = 1; i <= W; i = i + 1) if (cov_len[i] !== 1'b1) bad = bad + 1;
        if (cov_flag !== 8'hFF) bad = bad + 1;
        if (bad != 0) begin errors = errors + 1; $display("  ERROR coverage: %0d holes", bad); end
        $display("W=%0d PIPE=%0d: %0d operations, %0d checks, %0d errors, coverage %s  %s", W, PIPE, ops, checks,
                 errors, bad == 0 ? "complete" : "INCOMPLETE", errors == 0 ? "PASS" : "TEST FAILED");
        $finish(0);
    end
endmodule
