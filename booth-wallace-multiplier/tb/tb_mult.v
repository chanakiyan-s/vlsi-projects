// Runs every architecture in many sizes, one after another. Icarus gets slow with very
// large designs, so tools/run_sim.sh builds several simulations of a few configurations.
// Plusargs: +wave writes sim/mult.vcd, +stop ends at the first failing configuration
`timescale 1ns/1ps
module tb_mult;
    parameter FIRST = 0, LAST = 71;     // configurations to run in this simulation
    // ---------------- known answers, also used for the waveform ----------------
    reg         clk = 0, rst_n = 0, in_valid = 0, as = 0, bs = 0, kdone = 0;
    reg  [15:0] a = 0, b = 0;
    reg  [31:0] c = 0;
    wire        out_valid;
    wire [31:0] p;
    booth_wallace_mult #(.W(16), .BOOTH(1), .TREE(1), .MAC(1), .PIPE(3)) demo (
        .clk(clk), .rst_n(rst_n), .en(1'b1), .in_valid(in_valid), .a(a), .b(b),
        .a_signed(as), .b_signed(bs), .c(c), .out_valid(out_valid), .p(p));

    reg  [31:0] ka = 0, kb = 0;
    reg         kas = 0, kbs = 0;
    wire [63:0] kp [0:5];
    genvar g;
    generate for (g = 0; g < 6; g = g + 1) begin : g_known
        booth_wallace_mult #(.W(32), .BOOTH(g / 3), .TREE(g % 3), .MAC(0), .PIPE(0)) dut (
            .clk(1'b0), .rst_n(1'b1), .en(1'b1), .in_valid(1'b1), .a(ka), .b(kb),
            .a_signed(kas), .b_signed(kbs), .c(64'd0), .out_valid(), .p(kp[g]));
    end endgenerate

    integer kerr = 0, kchecks = 0, q, wr = 0, rd = 0;
    reg [31:0] want [0:15];

    task known(input [31:0] x, input [31:0] y, input [1:0] signs, input [63:0] r);
        begin
            ka = x; kb = y; {kas, kbs} = signs; #1;
            for (q = 0; q < 6; q = q + 1) begin
                kchecks = kchecks + 1;
                if (kp[q] !== r) begin
                    kerr = kerr + 1;
                    $display("  ERROR known answer: core %0d %h x %h signs %b = %h, want %h", q, x, y, signs, kp[q], r);
                end
            end
        end
    endtask

    task send(input [15:0] x, input [15:0] y, input [1:0] signs, input [31:0] z, input [31:0] r);
        begin
            @(negedge clk); in_valid = 1; a = x; b = y; {as, bs} = signs; c = z;
            want[wr] = r; wr = wr + 1;
        end
    endtask

    always #5 if (!kdone) clk = ~clk;
    always @(negedge clk) if (out_valid) begin
        kchecks = kchecks + 1;
        if (p !== want[rd]) begin
            kerr = kerr + 1;
            $display("  ERROR known answer: result %0d is %h, want %h", rd, p, want[rd]);
        end
        rd = rd + 1;
    end

    initial begin
        if ($test$plusargs("wave")) begin
            $dumpfile("sim/mult.vcd");
            $dumpvars(1, tb_mult);
            $dumpvars(1, demo);
        end
        #12 rst_n = 1;
        send(16'd25,    16'd7,    2'b11, 32'd0,    32'h000000AF);  // 175
        send(-16'sd3,   16'd5,    2'b11, 32'd0,    32'hFFFFFFF1);  // -15
        send(16'hFFFF,  16'hFFFF, 2'b00, 32'd0,    32'hFFFE0001);  // 65535 * 65535
        send(16'hFFFF,  16'hFFFF, 2'b11, 32'd0,    32'h00000001);  // -1 * -1
        send(16'hFFFF,  16'hFFFF, 2'b10, 32'd0,    32'hFFFF0001);  // -1 * 65535
        send(16'd25,    16'd7,    2'b11, 32'd1000, 32'h00000497);  // 175 + 1000
        @(negedge clk) in_valid = 0;
        repeat (5) @(negedge clk);
        if (rd != 6) begin kerr = kerr + 1; $display("  ERROR known answer: %0d of 6 results", rd); end
        // 32-bit cases, worked out with Python integers. Signs: {a, b}
        known(32'd1234567,  32'd7654321,  2'b11, 64'h00000898_324F6057);
        known(32'h80000000, 32'h80000000, 2'b11, 64'h40000000_00000000);   // most negative squared
        known(32'h80000000, 32'h80000000, 2'b10, 64'hC0000000_00000000);
        known(32'hFFFFFFFF, 32'hFFFFFFFF, 2'b00, 64'hFFFFFFFE_00000001);
        known(32'hFFFFFFFF, 32'hFFFFFFFF, 2'b10, 64'hFFFFFFFF_00000001);
        known(32'hFFFFFFFF, 32'hFFFFFFFF, 2'b11, 64'h00000000_00000001);
        known(32'h7FFFFFFF, 32'h80000000, 2'b11, 64'hC0000000_80000000);
        known(32'hAAAAAAAB, 32'h0002FE7D, 2'b00, 64'h0001FEFE_0000FF7F);
        known(32'hAAAAAAAB, 32'h0002FE7D, 2'b11, 64'hFFFF0081_0000FF7F);
        known(32'hDEADBEEF, 32'hCAFEBABE, 2'b00, 64'hB092AB7B_88CF5B62);
        if (FIRST == 0) $display("Known answers: %0d checks, %0d errors", kchecks, kerr);
        kdone = 1;
    end

    // ---------------- all configurations ----------------
    // Each entry: {W, BOOTH, TREE, MAC, PIPE, ALL}
    //   0-23  W = 4 and 5, all 12 architectures, every input
    //  24-29  W = 8, six architectures, every input
    //  30-53  W = 16 and 32, all 12 architectures, random
    //  54-71  other widths, odd ones included
    function integer cfg(input integer k, input integer field);
        integer w, bo, tr, ma, pi, al, n;
        begin
            n = k; al = 0;
            if (k < 24)      begin w = (k < 12) ? 4 : 5;    al = 1; ma = (n / 6) % 2; pi = (n + n/12) % 4; end
            else if (k < 30) begin w = 8;                   al = 1; ma = 1;           pi = (n + 1) % 4;    end
            else if (k < 54) begin w = (k < 42) ? 16 : 32;          ma = (n / 6) % 2; pi = (n + n/12) % 4; end
            else begin
                case ((k - 54) / 6)
                    0:       w = (k % 2 == 0) ? 7 : 11;
                    1:       w = (k % 2 == 0) ? 24 : 33;    // 24: float32 significand
                    default: w = (k % 2 == 0) ? 64 : 53;    // 53: float64 significand
                endcase
                ma = (n / 2) % 2; pi = 3 - n % 4;
            end
            tr = n % 3; bo = 1 - (n / 3) % 2;
            case (field)
                0: cfg = w; 1: cfg = bo; 2: cfg = tr; 3: cfg = ma; 4: cfg = pi; default: cfg = al;
            endcase
        end
    endfunction

    wire [LAST+1:FIRST] done;
    assign done[FIRST] = kdone;
    integer err [FIRST:LAST], chk [FIRST:LAST];
    generate for (g = FIRST; g <= LAST; g = g + 1) begin : g_env
        mult_env #(.W(cfg(g, 0)), .BOOTH(cfg(g, 1)), .TREE(cfg(g, 2)), .MAC(cfg(g, 3)), .PIPE(cfg(g, 4)),
                   .ALL(cfg(g, 5)), .RAND(cfg(g, 5) ? 3000 : cfg(g, 0) > 32 ? 1500 : cfg(g, 0) == 32 ? 3000 : 8000), .SEED(g + 1)) env (.start(done[g]), .done(done[g+1]));
        always @(posedge done[g+1]) begin
            err[g] = env.errors; chk[g] = env.checks;
            if (env.errors != 0 && $test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end
        end
    end endgenerate

    integer k, errors, checks;
    initial begin
        wait (kdone);
        if (kerr != 0 && $test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end
        wait (done[LAST+1]); #1;
        errors = kerr; checks = (FIRST == 0) ? kchecks : 0;     // counted once, not in every part
        for (k = FIRST; k <= LAST; k = k + 1) begin errors = errors + err[k]; checks = checks + chk[k]; end
        $display("%0d configurations, %0d checks, %0d errors", LAST - FIRST + 1, checks, errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
