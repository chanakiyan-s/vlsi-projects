`timescale 1ns/1ps
// =============================================================================
// Test environment for one filter configuration
//  T1 single full-scale sample: the coefficients come out one after another
//  T2 constant, alternating, and worst-case input that drives the sum to its limits
//  T3 random data at full speed
//  T4 random gaps in the input and random refusals at the output
//  T5 reset after 1, 2, 3 ... clocks of traffic: no old sample may survive
//  T6 (TONES) sine waves for the frequency response, written to FILE for Python
// Every clock, in_ready and out_valid are compared with a cycle model, and a
// refused result must not change.
// =============================================================================
module fir_env #(
    parameter ARCH = 2, parameter N = 32, parameter DW = 16, parameter CW = 16,
    parameter [N*CW-1:0] COEFS = 0,
    parameter SAMPLES = 3000, parameter TONES = 0, parameter FILE = ""
)(input wire go, output reg done);
    initial done = 0;
    integer checks = 0, errors = 0;

    reg clk = 0;
    always #5 if (go && !done) clk = ~clk;
    reg rst_n = 1, in_valid = 0, out_ready = 1;
    reg signed [DW-1:0] in_data = 0;
    wire in_ready, out_valid, out_sat;
    wire signed [DW-1:0] out_data;
    fir_filter #(.ARCH(ARCH), .N(N), .DW(DW), .CW(CW), .COEFS(COEFS)) dut (
        .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data), .out_sat(out_sat));
    fir_ref #(.N(N), .DW(DW), .CW(CW), .COEFS(COEFS)) ref_m ();

    task chk(input ok, input [8*40-1:0] what);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                if (errors <= 3) $display("  ERROR arch=%0d N=%0d: %0s, got %0d, sample %0d, t=%0t", ARCH, N, what, out_data, got, $time);
                if ($test$plusargs("stop")) begin $display("*** TEST FAILED"); $finish; end
            end
        end
    endtask

    // ---------------- scoreboard ----------------
    localparam QN = 1 << 18;
    reg signed [DW-1:0] exp_y [0:QN-1];
    reg                 exp_s [0:QN-1];
    integer sent = 0, got = 0, total = 0, fd = 0;
    reg signed [63:0] y; reg c;
    integer refused = 0, gaps = 0;

    // ---------------- cycle model ----------------
    // LAT = number of registers from input to output, for the serial core memory, read,
    // multiply, accumulate, round, plus N-1 more reads.
    // Each sample is a token that moves one position per clock. tok[LAT] = waiting
    // at the output. Pipelines stop whenever the output is blocked. The serial core
    // stops only if a second result is ready behind the blocked one.
    function integer clog2(input integer v); begin clog2 = 0; while ((1 << clog2) < v) clog2 = clog2 + 1; end endfunction
    localparam LAT = (ARCH == 0) ? 2 : (ARCH == 1) ? 4 : (ARCH == 2) ? 4 + clog2((N+1)/2) : N + 4;
    reg [LAT:1] tok = 0;
    // Continuous assignments on purpose. An always @(*) block does not run until
    // one of its inputs changes, so at time 0 its outputs would still be x.
    wire blocked = tok[LAT] && !out_ready;
    wire moving  = (ARCH == 3) ? !(blocked && tok[LAT-1]) : !blocked;
    wire busy    = (ARCH == 3) && |(tok & ((1 << (N-1)) - 1));
    wire rdy_m   = moving && !busy;

    reg hold = 0; reg signed [DW-1:0] hold_d; reg hold_s;
    always @(posedge clk) if (rst_n) begin
        chk(in_ready  === rdy_m,    "in_ready differs from the cycle model");
        chk(out_valid === tok[LAT], "out_valid differs from the cycle model");
        if (hold) chk(out_data === hold_d && out_sat === hold_s, "refused result changed");
        hold = out_valid && !out_ready; hold_d = out_data; hold_s = out_sat;
        if (hold) refused = refused + 1;
        if (in_ready && !in_valid) gaps = gaps + 1;

        if (in_valid && in_ready) begin
            ref_m.push(in_data, y, c);
            exp_y[sent] = y; exp_s[sent] = c; sent = sent + 1;
            if (fd != 0) $fwrite(fd, "i %0d\n", in_data);
        end
        if (out_valid && out_ready) begin
            if (got >= sent) chk(0, "result without a sample");
            else begin
                chk(out_data === exp_y[got], "wrong value");
                chk(out_sat  === exp_s[got], "wrong clamp flag");
                if (fd != 0) $fwrite(fd, "o %0d\n", out_data);
            end
            got = got + 1; total = total + 1;
        end

        // advance the cycle model
        if (moving) begin
            if (ARCH == 3 && !out_ready && tok[LAT]) tok = {1'b1, tok[LAT-2:1], in_valid && rdy_m};
            else                                     tok = {tok[LAT-1:1], in_valid && rdy_m};
        end
    end

    // ---------------- stimulus ----------------
    integer p_in = 8, p_out = 8;                    // chance out of 8 per clock
    always @(posedge clk) #1 out_ready = ($urandom % 8) < p_out;

    task send(input signed [DW-1:0] x);
        reg taken;
        begin
            while (($urandom % 8) >= p_in) @(posedge clk) #1;
            in_valid = 1; in_data = x; taken = 0;
            while (!taken) begin @(posedge clk) taken = in_ready; #1; end
            in_valid = 0; in_data = $urandom;       // garbage while not valid
        end
    endtask
    task drain;
        integer w;
        begin
            w = 0;
            while (got != sent && w < 2000) begin @(posedge clk) #1; w = w + 1; end
            chk(got == sent, "results are missing");
            repeat (LAT + 2) @(posedge clk); #1;
            chk(got == sent, "too many results");
        end
    endtask
    task reset;
        begin
            #1 rst_n = 0; in_valid = 0;
            #1 chk(out_valid === 0, "out_valid high in reset");
            tok = 0; hold = 0; sent = 0; got = 0; ref_m.n = 0;
            if (fd != 0) $fwrite(fd, "r 0\n");
            repeat (2) @(posedge clk); #2 rst_n = 1;
            @(posedge clk) #1;
        end
    endtask
    localparam signed [DW-1:0] MAX = {1'b0, {(DW-1){1'b1}}}, MIN = {1'b1, {(DW-1){1'b0}}};
    function signed [DW-1:0] rnd(input integer dummy);
        case ($urandom % 8)
            0: rnd = MAX; 1: rnd = MIN; 2: rnd = ($urandom % 5) - 2;
            default: rnd = {$urandom, $urandom};
        endcase
    endfunction

    integer i, k, t;
    real amp;
    initial begin
        wait (go);
        if (FILE != "" && $test$plusargs("vec")) fd = $fopen(FILE, "w");
        reset;
        // T1: the sample -1.0 gives -h[k]. Checked directly against COEFS when nothing is rounded.
        send(MIN); for (i = 0; i < N + 3; i = i + 1) send(0);
        drain;
        if (DW == CW) for (i = 0; i < N; i = i + 1)
            if (ref_m.h[i] != -(64'sd1 <<< (CW-1))) chk(exp_y[i] === -ref_m.h[i], "impulse response");
        // T2
        for (i = 0; i < 2*N + 4; i = i + 1) send(MAX);
        for (i = 0; i < 2*N + 4; i = i + 1) send(MIN);
        for (i = 0; i < 2*N + 4; i = i + 1) send(i % 2 ? MAX : MIN);
        for (t = 0; t < 2; t = t + 1)               // signs matched to the coefficients: largest possible sum
            for (i = N-1; i >= 0; i = i - 1) send(((ref_m.h[i] < 0) ^ (t == 1)) ? MIN : MAX);
        drain;
        // T3
        for (i = 0; i < SAMPLES; i = i + 1) send(rnd(0));
        drain;
        // T4
        for (k = 0; k < 4; k = k + 1) begin
            case (k)
                0: begin p_in = 4; p_out = 8; end
                1: begin p_in = 8; p_out = 3; end
                2: begin p_in = 3; p_out = 3; end
                3: begin p_in = 7; p_out = 1; end
            endcase
            if (ARCH == 3 && k == 3) p_out = 0;     // long blocks, see below
            fork
                for (i = 0; i < SAMPLES / 4; i = i + 1) send(rnd(0));
                if (ARCH == 3 && k == 3) begin      // the serial core needs long blocks to fill up
                    while (sent < got + 2) @(posedge clk);
                    while (i < SAMPLES / 4 - 4) begin
                        repeat (3*N + 8) @(posedge clk); p_out = 8;
                        repeat (2) @(posedge clk); p_out = 0;
                    end
                    p_out = 4;
                end
            join
            p_out = 8; drain; p_in = 8;
        end
        // T5
        for (k = 1; k < 3*LAT + 4; k = k + 1) begin
            fork : traffic
                forever send(rnd(0));
                begin repeat (k) @(posedge clk); #3; disable traffic; end
            join
            p_out = (k % 2) ? 8 : 5; reset;
            for (i = 0; i < N + 2; i = i + 1) send(rnd(0));
            p_out = 8; drain;
        end
        // T6: 25 frequencies, 0.00 to 0.48 fs, amplitude 0.6
        if (TONES) begin
            reset;
            if (fd != 0) $fwrite(fd, "t 0\n");
            amp = 0.6 * (2.0 ** (DW-1));
            for (k = 0; k < 25; k = k + 1)
                for (i = 0; i < 300; i = i + 1)
                    send($rtoi($floor(amp * $cos(6.283185307179586 * k * i / 50.0) + 0.5)));
            drain;
        end
        chk(refused > 0 && gaps > 0, "coverage: no refused results or no gaps");
        // coefficients that are all -1.0 give whole numbers, where a tie cannot exist
        if (CW <= 10 && COEFS != {N{1'b1, {(CW-1){1'b0}}}}) chk(ref_m.ties > 0, "coverage: no rounding tie");
        if (fd != 0) $fclose(fd);
        $display("  %0s N=%2d data=%2d coef=%2d latency=%2d | %6d samples | %5d ties, %5d/%5d clamped high/low, %6d refusals | %7d checks, %0d errors",
            ARCH == 0 ? "direct    " : ARCH == 1 ? "transposed" : ARCH == 2 ? "symmetric " : "serial    ",
            N, DW, CW, LAT, total, ref_m.ties, ref_m.sat_hi, ref_m.sat_lo, refused, checks, errors);
        done = 1;
    end
endmodule
