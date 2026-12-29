`timescale 1ns/1ps
// =============================================================================
// Test environment for one format and one architecture
//   ALL = 1 : every pair of numbers, both operations, all 5 rounding modes
//   ALL = 0 : OPS random operations, chosen to hit the difficult cases
// Then a phase with input gaps, refused results and random resets.
// Every clock: handshake against a cycle model, result and flags against fp_ref.
// =============================================================================
module fp_env #(
    parameter EW = 8, parameter FW = 23, parameter DUAL = 1,
    parameter ALL = 0, parameter OPS = 10000,
    parameter SEED = 1, parameter FILE = ""
)(input wire go, output reg done);
    localparam W   = EW + FW + 1;
    localparam LAT = DUAL ? 4 : 5;

    reg clk = 0;
    always #5 clk = go && !done && !clk;
    reg          rst_n = 1, in_valid = 0, out_ready = 1, sub = 0;
    reg  [W-1:0] a = 0, b = 0;
    reg  [2:0]   rm = 0;
    wire         in_ready, out_valid;
    wire [W-1:0] result;
    wire [4:0]   flags;
    fp_adder #(.EW(EW), .FW(FW), .DUAL(DUAL)) dut (.clk(clk), .rst_n(rst_n),
        .in_valid(in_valid), .in_ready(in_ready), .a(a), .b(b), .sub(sub), .rm(rm),
        .out_valid(out_valid), .out_ready(out_ready), .result(result), .flags(flags));
    fp_ref #(.EW(EW), .FW(FW)) model ();

    integer checks = 0, errors = 0, ops = 0, seed = SEED, fd = 0;
    integer n_tie = 0, n_sub = 0, n_cancel = 0, n_ovf = 0, n_nan = 0, n_nx = 0, n_zero = 0, n_refuse = 0, n_cexp = 0, n_drop = 0;

    // ---------------------------------------------------------------- scoreboard
    // slot i holds the operation that is i clocks away from the start
    reg              mv [1:LAT];
    reg [3*W+8:0]    mq [1:LAT];               // a, b, sub, rm, expected result, flags
    integer i;
    reg [W-1:0] er, xa, xb; reg [4:0] ef; reg xs; reg [2:0] xr;
    initial for (i = 1; i <= LAT; i = i + 1) mv[i] = 0;

    task fail(input [8*24-1:0] what);
        begin
            errors = errors + 1;
            if (errors <= 5) $display("  ERROR EW=%0d FW=%0d DUAL=%0d %0s: %h %s %h rm=%0d gives %h flags %b, expected %h flags %b",
                EW, FW, DUAL, what, xa, xs ? "-" : "+", xb, xr, result, flags, er, ef);
            if ($test$plusargs("stop")) begin $display("*** TEST FAILED ***"); $finish; end
        end
    endtask

    // The reset is asynchronous: even a pulse between two clock edges empties the pipeline
    integer j;
    always @(negedge rst_n)
        for (j = 1; j <= LAT; j = j + 1) begin if (mv[j]) n_drop = n_drop + 1; mv[j] = 0; end

    always @(negedge clk) if (go) begin       // inputs change after posedge, all settled here
        {xa, xb, xs, xr, er, ef} = mq[LAT];
        checks = checks + 2;
        if (out_valid !== mv[LAT])                fail("out_valid");
        if (in_ready  !== (out_ready || !mv[LAT])) fail("in_ready");
        if (mv[LAT]) begin
            checks = checks + 2;
            if (result !== er) fail("result");
            if (flags  !== ef) fail("flags");
            if (!out_ready) n_refuse = n_refuse + 1;
            else if (fd != 0 && rst_n) $fdisplay(fd, "%h %h %0d %0d %h %h", xa, xb, xs, xr, result, flags);
        end
        if (rst_n && (out_ready || !mv[LAT])) begin      // what the next clock edge will do
            for (i = LAT; i > 1; i = i - 1) begin mv[i] = mv[i-1]; mq[i] = mq[i-1]; end
            mv[1] = in_valid;
            if (in_valid) begin
                model.calc(a, b, sub, rm, er, ef);
                mq[1] = {a, b, sub, rm, er, ef};
                ops = ops + 1;
                n_tie  = n_tie  + model.c_tie;   n_sub  = n_sub  + model.c_sub;
                n_ovf  = n_ovf  + model.c_ovf;   n_zero = n_zero + model.c_zero;
                n_cexp = n_cexp + model.c_carry_exp;
                n_nan  = n_nan  + model.is_nan(er); n_nx = n_nx + ef[0];
                // at least 3 leading bits cancelled
                if (model.c_msb >= 0 && model.c_msb + 3 < a[W-2:FW] + FW) n_cancel = n_cancel + 1;
            end
        end
    end

    // ------------------------------------------------------------------ stimulus
    function [W-1:0] rnd(input integer dummy); rnd = {$random(seed), $random(seed)}; endfunction
    function integer range(input integer lo, input integer hi);
        range = lo + $unsigned($random(seed)) % (hi - lo + 1);
    endfunction

    function [FW-1:0] rnd_frac(input integer dummy);
        case (range(0, 7))
            0: rnd_frac = 0;
            1: rnd_frac = ~0;
            2: rnd_frac = 1 << range(0, FW-1);
            3: rnd_frac = ~(1 << range(0, FW-1));
            4: rnd_frac = {FW{1'b1}} << range(0, FW-1);     // 1..10..0
            5: rnd_frac = {FW{1'b1}} >> range(0, FW-1);     // 0..01..1
            default: rnd_frac = rnd(0);
        endcase
    endfunction

    task pick;
        integer ea, eb;
        begin
            sub = $random(seed); rm = range(0, 9) == 0 ? range(5, 7) : range(0, 4);
            case (range(0, 7))
                0: ea = 0;
                1: ea = range(0, 2);
                2: ea = (1 << EW) - 1;
                3: ea = (1 << EW) - 2;
                default: ea = range(0, (1 << EW) - 1);
            endcase
            case (range(0, 3))
                0: eb = ea + range(-2, 2);
                1, 2: eb = ea + range(-FW-4, FW+4);         // every alignment distance
                default: eb = range(0, (1 << EW) - 1);
            endcase
            if (eb < 0) eb = 0;
            if (eb > (1 << EW) - 1) eb = (1 << EW) - 1;
            a[W-1] = $random(seed); a[W-2:FW] = ea; a[FW-1:0] = rnd_frac(0);
            b[W-1] = $random(seed); b[W-2:FW] = eb; b[FW-1:0] = rnd_frac(0);
            case (range(0, 15))
                0: b[W-2:0] = a[W-2:0];                     // x - x
                1: b[W-2:0] = a[W-2:0] + range(-4, 4);      // neighbours
                2: b[W-2:0] = a[W-2:0] ^ (1 << range(0, FW-1));
                3: b = rnd(0);
                default: ;
            endcase
            if ($random(seed) & 1) {a, b} = {b, a};
        end
    endtask

    task next_all;                                          // count through everything
        if (rm == 4) begin rm = 0; {sub, a, b} = {sub, a, b} + 1'b1; end else rm = rm + 1'b1;
    endtask

    integer n, total;
    initial begin
        done = 0;
        wait (go);
        if (FILE != "" && $test$plusargs("vec")) fd = $fopen(FILE, "w");
        #1 rst_n = 0; #20 @(posedge clk) #1 rst_n = 1;
        // T1: full speed, one operation per clock
        total = ALL ? 10 << (2 * W) : OPS;
        in_valid = 1;
        if (!ALL) pick;
        for (n = 0; n < total; n = n + 1) begin
            @(posedge clk) #1;
            if (ALL) next_all; else pick;
        end
        // T2: four mixtures of gaps and refusals. T3: random resets in the last one
        for (n = 0; n < 4000; n = n + 1) begin
            @(posedge clk) #1;
            if (n % 100 == 99 && n >= 3000) begin           // reset, not aligned to the clock
                #(range(0, 2)) rst_n = 0;
                repeat (range(0, 2)) @(posedge clk);
                #1 rst_n = 1;
            end
            pick;
            in_valid  = (n / 1000) % 2 ? range(0, 3) == 0 : range(0, 3) != 0;
            out_ready = (n / 1000) < 2 ? range(0, 3) != 0 : range(0, 3) == 0;
        end
        in_valid = 0; out_ready = 1;
        repeat (LAT + 2) @(posedge clk);
        #1;
        // a test that never reaches the difficult cases proves nothing
        checks = checks + 1;
        if (n_tie == 0 || n_sub == 0 || n_ovf == 0 || n_zero == 0 || n_nan == 0 || n_cexp == 0 ||
            n_refuse == 0 || n_drop == 0 || (FW > 2 && n_cancel == 0)) fail("coverage hole");
        if (ALL) begin checks = checks + 1; if (ops < total) fail("not exhaustive"); end
        $display("  %s EW=%2d FW=%2d %s | %8d operations | %7d rounded, %6d ties, %6d subnormal, %6d big cancellations, %6d overflows, %6d NaN | %8d checks, %0d errors",
            DUAL ? "dual  " : "single", EW, FW, ALL ? "all pairs" : "random   ", ops, n_nx, n_tie, n_sub, n_cancel, n_ovf, n_nan, checks, errors);
        if (fd != 0) $fclose(fd);
        done = 1;
    end
endmodule
