`timescale 1ns/1ps
// =============================================================================
// Who checks the checker?
// Drives the chip model by hand. For each rule: the command at the first legal
// clock must be accepted, one clock earlier must be reported, under the right name.
// Runs at 100 MHz with the -75 grade and CAS latency 2.
// =============================================================================
module tb_model_check (input wire start, output reg done);
    integer checks = 0, errors = 0;
    reg clk = 0, on = 0, cs_n = 1;  reg run = 0;
    real half = 5.0;
    always begin wait (run);  #(half) clk = ~clk; end
    reg [2:0] cmd = 7;  reg [1:0] ba = 0;  reg [12:0] a = 0;  reg [15:0] dq = 0;  reg oe = 0;
    reg [1:0] dqm = 0;  reg cke = 1;
    wire [15:0] q;  wire qoe;
    sdram_model #(.QUIET(1), .REF_MAX(4)) m (.clk(clk), .cke(cke), .cs_n(cs_n), .ras_n(cmd[2]), .cas_n(cmd[1]),
        .we_n(cmd[0]), .ba(ba), .a(a), .dqm(dqm), .dq_i(dq), .dq_i_oe(oe), .dq_o(q), .dq_o_oe(qoe), .power_on(on), .restart(1'b0));
    localparam ACT = 3, RD = 5, WR = 4, PRE = 2, REF = 1, LMR = 0, NOP = 7, BST = 6;

    // send a command, then n-1 empty clocks: the next command comes n clocks later
    task c(input [2:0] k, input [1:0] b, input [12:0] ad, input integer n); begin
        cs_n = 0;  cmd = k;  ba = b;  a = ad;  @(posedge clk) #1.5 cmd = NOP;
        repeat (n - 1) @(posedge clk) #1.5;
    end endtask
    // a write burst of 4 whose data is really driven, returns n clocks after the command
    task w(input [1:0] b, input [12:0] ad, input integer n); integer z; begin
        cs_n = 0;  cmd = WR;  ba = b;  a = ad;  oe = 1;
        for (z = 1; z <= n; z = z + 1) begin
            dq = 16'hA000 + ad[8:0] + z - 1;  @(posedge clk) #1.5 cmd = NOP;
            if (z == 4) oe = 0;
        end
    end endtask
    task power(input integer wait_clocks, input integer refs, input [12:0] mode); integer r; begin
        run = 0;  #100 on = 0;  cmd = NOP;  cs_n = 1;  oe = 0;  dqm = 0;  cke = 1;  half = 5.0;
        #10 on = 1;  run = 1;  @(posedge clk) #1.5;
        repeat (wait_clocks) @(posedge clk) #1.5;
        c(PRE, 0, 13'h400, 2);
        for (r = 0; r < refs; r = r + 1) c(REF, 0, 0, 7);
        c(LMR, 0, mode, 2);
    end endtask

    integer prev [0:19];  integer total, r;
    task expect_(input integer rule, input [8*40-1:0] what); integer others; begin   // rule -1: no error
        checks = checks + 1;  others = 0;
        for (r = 0; r < 20; r = r + 1) if (r != rule && m.count[r] != prev[r]) others = others + 1;
        if (others != 0 || (rule >= 0 && m.count[rule] == prev[rule])) begin
            errors = errors + 1;
            $display("  ERROR model check: %0s, rule %0d %0s", what, rule, others ? "raised a different rule" : "not reported");
            for (r = 0; r < 20; r = r + 1) if (m.count[r] != prev[r]) $display("      saw rule %0d", r);
        end
        for (r = 0; r < 20; r = r + 1) prev[r] = m.count[r];
        // back to a quiet chip with all banks closed
        cmd = NOP;  repeat (12) @(posedge clk) #1.5;
        oe = 0;  c(PRE, 0, 13'h400, 3);
        for (r = 0; r < 20; r = r + 1) prev[r] = m.count[r];
    end endtask

    localparam M = 13'h022;      // CL 2, burst 4
    integer e;
    reg [15:0] got;
    initial begin
        done = 0;  for (r = 0; r < 20; r = r + 1) prev[r] = 0;
        wait (start);
        power(10000, 2, M);  expect_(-1, "correct power-up");
        for (e = 0; e < 2; e = e + 1) begin      // e = 0: legal, e = 1: one clock too early
            c(ACT, 1, 5, 2 - e);  c(RD, 1, 0, 9);                               expect_(e ? 0 : -1, "ACT to RD");
            c(ACT, 1, 5, 5);  c(PRE, 1, 0, 2 - e);  c(ACT, 2, 5, 1);            expect_(-1, "PRE does not block other banks");
            c(ACT, 1, 5, 9);  c(PRE, 1, 0, 2 - e);  c(ACT, 1, 6, 9);            expect_(e ? 1 : -1, "PRE to ACT");
            c(ACT, 1, 5, 9);  c(PRE, 1, 0, 2 - e);  c(REF, 0, 0, 9);            expect_(e ? 1 : -1, "PRE to REF");
            c(ACT, 1, 5, 5 - e);  c(PRE, 1, 0, 9);                              expect_(e ? 2 : -1, "ACT to PRE");
            c(ACT, 1, 5, 5);  c(PRE, 1, 0, 2);  c(ACT, 1, 6, 9);                expect_(-1, "tRC is met at 7 clocks");
            c(REF, 0, 0, 7 - e);  c(ACT, 0, 1, 9);                              expect_(e ? 4 : -1, "REF to ACT");
            c(ACT, 1, 5, 2 - e);  c(ACT, 2, 5, 9);                              expect_(e ? 5 : -1, "ACT to ACT");
            c(ACT, 1, 5, 4);  w(1, 0, 5 - e);  c(PRE, 1, 0, 9);                 expect_(e ? 6 : -1, "WR to PRE");
            c(LMR, 0, M, 2 - e);  c(ACT, 1, 5, 9);                              expect_(e ? 7 : -1, "LMR to ACT");
            c(ACT, 1, 5, 9);  c(RD, 1, 0, 4 - e);  c(PRE, 1, 0, 9);             expect_(e ? 11 : -1, "RD to PRE");
            c(ACT, 1, 5, 9);  c(RD, 1, 0, 4 - e);  c(RD, 1, 8, 9);              expect_(e ? 11 : -1, "RD to RD");
            c(ACT, 1, 5, 3 - e);  c(RD, 1, 13'h400, 9);                         expect_(-1, "RD with auto precharge");
            c(ACT, 1, 5, 3);  c(RD, 1, 13'h400, 6 - e);  c(ACT, 1, 6, 9);       expect_(e ? 1 : -1, "RDA to ACT");
        end
        // bus turn-around, burst 4 and CAS latency 2
        c(ACT, 1, 5, 9);  c(RD, 1, 0, 7);  w(1, 0, 9);                          expect_(-1, "RD to WR with one empty clock");
        c(ACT, 1, 5, 9);  c(RD, 1, 0, 6);  w(1, 0, 9);                          expect_(15, "RD to WR without it");
        c(ACT, 1, 5, 9);  w(1, 0, 4);  c(RD, 1, 0, 9);                          expect_(-1, "WR to RD");
        // write with auto precharge: burst 4, 1 clock + 7.5 ns, then tRP = 67.5 ns
        c(ACT, 1, 5, 2);  w(1, 13'h400, 7);  c(ACT, 1, 6, 9);                   expect_(-1, "WRA to ACT");
        c(ACT, 1, 5, 2);  w(1, 13'h400, 6);  c(ACT, 1, 6, 9);                   expect_(1, "WRA to ACT too early");
        // tRC on its own: PRE at tRAS is legal, PRE + tRP is not enough at 6 clocks
        c(ACT, 1, 5, 4);  c(PRE, 1, 0, 2);  c(ACT, 1, 6, 9);
        checks = checks + 1;
        if (m.count[3] == prev[3]) begin errors = errors + 1;  $display("  ERROR model check: tRC not reported"); end
        for (r = 0; r < 20; r = r + 1) prev[r] = m.count[r];
        expect_(-1, "recovery");
        // illegal states
        c(RD, 3, 0, 9);                                                         expect_(9, "RD to a closed bank");
        c(ACT, 1, 5, 9);  c(ACT, 1, 6, 9);                                      expect_(10, "ACT of an open bank");
        c(ACT, 1, 5, 9);  c(REF, 0, 0, 9);                                      expect_(12, "REF with an open bank");
        c(ACT, 1, 5, 9);  c(BST, 0, 0, 9);                                      expect_(18, "burst terminate");
        cke = 0;  @(posedge clk) #1.5 cke = 1;                                  expect_(18, "CKE low");
        c(ACT, 1, 13'hx, 9);                                                    expect_(18, "unknown address");
        c(LMR, 0, 13'h027, 9);                                                  expect_(16, "full-page burst");
        c(LMR, 0, M, 9);                                                        expect_(-1, "mode restored");
        c(ACT, 1, 5, 9);  c(WR, 1, 0, 9);                                       expect_(19, "WR without data");
        // data: a burst that starts in the middle wraps, DQM masks reads 2 clocks later
        c(ACT, 1, 5, 9);  w(1, 0, 9);  c(RD, 1, 2, 2);                          // first word at the next edge
        for (e = 0; e < 4; e = e + 1) begin
            #8.4 got = q;  checks = checks + 1;
            if (got !== 16'hA000 + ((2 + e) & 3)) begin errors = errors + 1;  $display("  ERROR model check: wrap, word %0d = %h", e, got); end
            @(posedge clk) #1.5;
        end
        expect_(-1, "wrapped burst");
        c(ACT, 1, 5, 9);  dqm = 2'b01;  c(RD, 1, 0, 1);  dqm = 0;  @(posedge clk) #1.5;
        #8.4 got = q;  checks = checks + 1;
        if (got !== {8'hA0, 8'hzz}) begin errors = errors + 1;  $display("  ERROR model check: DQM on a read, got %h", got); end
        @(posedge clk) #1.5;  expect_(-1, "masked read");
        // clock too fast for CL 2
        half = 4.0;  c(ACT, 1, 5, 9);  c(RD, 1, 0, 9);                          expect_(17, "CL 2 at 125 MHz");
        half = 5.0;  repeat (3) @(posedge clk) #1.5;
        // refresh: 4 may be postponed, so nothing for 5 intervals is legal and 6 are not
        power(10000, 2, M);  for (r = 0; r < 20; r = r + 1) prev[r] = m.count[r];
        repeat (3850) @(posedge clk) #1.5;                                      expect_(-1, "4 refreshes postponed");
        repeat (100)  @(posedge clk) #1.5;                                      expect_(13, "refresh too late");
        power(10000, 2, M);  for (r = 0; r < 20; r = r + 1) prev[r] = m.count[r];
        c(ACT, 1, 5, 1);
        for (e = 0; e < 12100; e = e + 1) begin @(posedge clk) #1.5; end        // refresh is late as well
        c(PRE, 1, 0, 3);  checks = checks + 1;
        if (m.count[14] == prev[14]) begin errors = errors + 1;  $display("  ERROR model check: tRAS max"); end
        // power-up
        for (r = 0; r < 20; r = r + 1) prev[r] = m.count[r];
        power(9900, 2, M);                                                      expect_(8, "power-up wait too short");
        power(10000, 1, M);                                                     expect_(8, "only one refresh");
        run = 0;  #20 done = 1;
    end
endmodule
