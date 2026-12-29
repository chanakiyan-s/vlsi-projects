`timescale 1ns/1ps
// Real RTL, no bus traffic, random bit flips at a fixed rate. Counts how often a
// second flip reaches a word before the scrubber has repaired the first one.
module scrub_study;
    parameter integer GAP = 0, EN = 1, RATE = 500, CLOCKS = 40000000, SEED = 1;
    localparam AW = 8, N = 39;
    reg clk = 0, rst_n = 0; always #5 clk = ~clk;
    wire init_done, pass;
    ecc_mem #(.DW(32), .AW(AW)) dut (.clk(clk), .rst_n(rst_n), .init_done(init_done), .req_valid(1'b0), .req_ready(),
        .req_we(1'b0), .req_addr(8'd0), .req_wdata(32'd0), .req_wstrb(4'd0), .rsp_valid(), .rsp_we(), .rsp_rdata(),
        .rsp_ce(), .rsp_ue(), .scrub_en(EN != 0), .scrub_gap(GAP[15:0]), .scrub_pass(pass), .inj_load(1'b0),
        .inj_mask(39'd0), .log_clr(1'b0), .ce_limit(16'd0), .ce_count(), .ue_count(), .log_valid(), .log_ue(),
        .log_scrub(), .log_addr(), .log_synd(), .irq_ce(), .irq_ue());
    reg [N-1:0] good [0:255];
    integer i, t, flips = 0, doubles = 0, passes = 0; reg [N-1:0] x; reg [7:0] a; reg [31:0] r;
    real lam, ts, theory;
    always @(posedge clk) if (pass) passes = passes + 1;
    initial begin
        t = $urandom(SEED); #22 rst_n = 1; wait (init_done); @(negedge clk);
        for (i = 0; i < 256; i = i + 1) good[i] = dut.u_ram.mem[i];
        for (t = 0; t < CLOCKS; t = t + 1) begin
            @(negedge clk);
            if ($urandom % RATE == 0) begin
                r = $urandom; a = r[7:0]; r = $urandom % N;
                x = dut.u_ram.mem[a] ^ (39'd1 << r);
                flips = flips + 1;
                if ($countones(x ^ good[a]) >= 2) begin       // data lost: count it, start again
                    doubles = doubles + 1; x = good[a];
                end
                dut.u_ram.mem[a] = x;
            end
        end
        // theory: flips per word per clock = lam, time between two visits = ts
        lam = 1.0 / RATE / 256.0;
        ts  = passes == 0 ? 0.0 : 1.0 * CLOCKS / passes;
        theory = EN != 0 ? 256.0 * CLOCKS * lam * lam * ts / 2.0 : 256.0 * CLOCKS * lam / 2.0;
        if (EN != 0) $write("scrub pass every %6.0f clocks", ts); else $write("no scrubbing                  ");
        $display(" | %6d flips | %5d words lost | theory %6.0f", flips, doubles, theory);
        $finish;
    end
endmodule
