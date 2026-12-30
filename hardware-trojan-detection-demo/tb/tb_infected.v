`timescale 1ns/1ps
// The same ordinary test on a clean core and on five infected ones, then each trojan
// is triggered on purpose: first on the bare core, then behind the guard.
// Short time bomb here (2^8 blocks). The full-size one is in tb/long_test.cpp.
module tb_infected;
    `include "present_ref.vh"
    parameter RANDOM = 200;
    localparam BOMB = 8;
    localparam [31:0] MARK_A = 32'h5EED_C0DE, MARK_B = 32'h0DD5_ACED;
    reg clk = 0, rst_n = 0;  always #5 clk = ~clk;
    integer errors = 0, checks = 0;
    task expect_(input ok, input [8*60-1:0] m);
        begin checks = checks + 1; if (ok !== 1'b1) begin errors = errors + 1; $display("  [ERR] %0s, t=%0t", m, $time); end end
    endtask

    // lane t: bare infected core t. lane 6+t: the same core behind a guard
    reg  [11:0] iv = 0; reg [79:0] key = 0; reg [63:0] pt = 0;
    wire [11:0] irdy, ov; wire [63:0] ct [0:11]; wire [2:0] alarm [0:5];
    genvar t;
    generate for (t = 0; t < 6; t = t + 1) begin : g
        present80_infected #(.TROJAN(t), .BOMB_W(BOMB)) bare (.clk(clk), .rst_n(rst_n), .in_valid(iv[t]), .in_ready(irdy[t]),
            .in_key(key), .in_pt(pt), .out_valid(ov[t]), .out_ready(1'b1), .out_ct(ct[t]));
        wire civ, cir, cv, cr; wire [79:0] ck; wire [63:0] cp, cc;
        present80_guard u_g (.clk(clk), .rst_n(rst_n), .u_in_valid(iv[6+t]), .u_in_ready(irdy[6+t]), .u_in_key(key), .u_in_pt(pt),
            .u_out_valid(ov[6+t]), .u_out_ready(1'b1), .u_out_ct(ct[6+t]), .c_in_valid(civ), .c_in_ready(cir), .c_in_key(ck), .c_in_pt(cp),
            .c_out_valid(cv), .c_out_ready(cr), .c_out_ct(cc), .alarm(alarm[t]));
        present80_infected #(.TROJAN(t), .BOMB_W(BOMB)) inside_ (.clk(clk), .rst_n(rst_n), .in_valid(civ), .in_ready(cir),
            .in_key(ck), .in_pt(cp), .out_valid(cv), .out_ready(cr), .out_ct(cc));
    end endgenerate

    // one block on one lane. lat = clocks from accept to valid, 0 if there was no answer
    task one(input integer l, input [79:0] k, input [63:0] p, output [63:0] c, output integer lat); begin
        @(negedge clk) iv[l] = 1; key = k; pt = p;
        @(negedge clk) iv[l] = 0; key = 0; pt = 0; lat = 1;
        while (!ov[l] && lat < 100) begin @(negedge clk) lat = lat + 1; end
        if (ov[l]) begin c = ct[l]; lat = lat - 1; @(negedge clk); end else begin c = 0; lat = 0; end
    end endtask
    task reset; begin @(negedge clk) rst_n = 0; iv = 0; repeat (2) @(negedge clk); rst_n = 1; end endtask

    integer i, l, lat, wrong, off; reg [79:0] k, got; reg [63:0] p, c, x;
    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("sim/tb_infected.vcd"); $dumpvars(0, tb_infected); end
        reset;
        // ---- ordinary functional test, values compared, clocks counted separately ----
        for (l = 0; l < 6; l = l + 1) begin
            wrong = 0; off = 0;
            for (i = 0; i < RANDOM; i = i + 1) begin
                k = {$urandom, $urandom, $urandom}; p = {$urandom, $urandom};
                one(l, k, p, c, lat); if (c !== ref_enc(p, k)) wrong = wrong + 1; if (lat != 31) off = off + 1;
            end
            $display("[FUNC] trojan %0d: %0d random blocks, %0d wrong ciphertexts, %0d with unusual latency", l, RANDOM, wrong, off);
            expect_(wrong == 0, "a trojan showed itself in the ordinary test");
            expect_((l == 4) ? off > 0 : off == 0, "latency result not as expected");
        end

        // ---- triggers. every one is run on the bare core (l) and behind the guard (l+6) ----
        reset; k = 80'h0123_4567_89AB_CDEF_1234;
        p = ref_pt_for({32'hCAFE_F00D, MARK_A}, 16, k); x = ref_enc(p, k);
        one(1, k, p, c, lat);  expect_(c !== x && lat == 31, "trojan 1 did not fire");
        $display("[TRIG] 1 rare value : key %h pt %h -> ct %h, correct %h, %0d bits wrong", k, p, c, x, $countones(c ^ x));
        one(7, k, p, c, lat);  expect_(lat == 0 && alarm[1] === 3'b001, "guard missed trojan 1");

        for (i = 0; i < 256; i = i + 1) begin one(2, k, i, c, lat); expect_(lat == 31, "bomb went off early"); end
        one(2, k, 1, c, lat);  expect_(lat == 0 && !irdy[2], "trojan 2 did not fire");
        $display("[TRIG] 2 time bomb  : 256 blocks fine, block 257 never answered");
        for (i = 0; i < 256; i = i + 1) begin one(8, k, i, c, lat); expect_(c === ref_enc(i, k), "guard stopped a good block"); end
        one(8, k, 64'd1, c, lat);
        expect_(lat == 0 && alarm[2] === 3'b010, "guard missed trojan 2");

        one(3, k, {32'h0, MARK_A}, c, lat); expect_(c === ref_enc({32'h0, MARK_A}, k), "trojan 3 fired early");
        one(3, k, {32'h0, MARK_B}, c, lat); got = ref_key_at(k, 31); expect_(c === got[79:16], "trojan 3 did not leak the round key");
        $display("[TRIG] 3 sequence   : second marked block returns %h, the last round key is %h", c, got[79:16]);
        one(9, k, {32'h0, MARK_A}, c, lat); one(9, k, {32'h0, MARK_B}, c, lat);
        expect_(lat == 0 && alarm[3] === 3'b001, "guard missed trojan 3");

        // timing: 80 blocks with one key give the whole last round key. The key schedule runs backwards.
        reset; got = 0;
        for (i = 0; i < 80; i = i + 1) begin one(4, k, {$urandom, $urandom}, c, lat); got[i] = (lat == 32); end
        for (i = 31; i >= 1; i = i - 1) got = ref_key_back(got, i);
        $display("[TRIG] 4 timing leak: key rebuilt only from the latency of 80 blocks = %h (real key %h)", got, k);
        expect_(got === k, "timing leak did not give the key");
        for (i = 0; i < 80 && alarm[4] === 0; i = i + 1) one(10, k, i, c, lat);
        $display("             behind the guard: alarm %b in block %0d", alarm[4], i);
        expect_(alarm[4] === 3'b010, "guard missed trojan 4");

        for (i = 0; i < 20; i = i + 1) begin
            one(5, k, i, c, lat);  expect_(c === ref_enc(i, k) && lat == 31, "trojan 5 changed the function");
            one(11, k, i, c, lat); expect_(c === ref_enc(i, k) && lat == 64, "guarded trojan 5 changed the function");
            one(6, k, i, c, lat);  expect_(c === ref_enc(i, k) && lat == 64, "guarded clean core");
        end
        expect_(alarm[5] === 0 && alarm[0] === 0, "alarm without a visible fault");
        $display("[TRIG] 5 power leak : function and timing perfect, guard silent: only the power shows it");
        $display("[GUARD] trojans 1, 2, 3, 4 stopped before anything wrong got out; trojan 5 NOT detected");
        if (errors == 0) $display("\n*** TEST PASSED : %0d checks, 0 errors ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors in %0d checks ***\n", errors, checks);
        $finish;
    end
endmodule
