// Self-checking testbench for the scan core and its logic BIST.
`timescale 1ns/1ps
module tb_lbist;
    `include "netlist/core_scan_map.vh"
    `include "netlist/golden.vh"
    `include "tb/core_model.vh"
    localparam L = SCAN_LEN, C = SCAN_CHAINS;

    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;

    reg cmd_valid = 0, tmr_en = 0; reg [2:0] cmd_op = 0; reg [7:0] cmd_data = 0;
    wire [7:0] acc; wire carry, zero, ovf, parity, irq; wire [13:0] tmr;
    reg test_mode = 0, scan_en = 0; reg [C-1:0] scan_in = 0; wire [C-1:0] scan_out;
    reg bist_start = 0; reg [15:0] bist_npat = 0, bist_golden = 0;
    wire bist_busy, bist_done, bist_pass; wire [15:0] bist_sig;

    lbist_top dut (.*);

    integer errs = 0, checks = 0, i, j, k, n, tcs = 0;
    task check(input ok, input [8*40-1:0] what);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errs = errs + 1;
                if (errs < 20) $display("ERROR %0t: %0s", $time, what);
                if ($test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end   // for bug injection
            end
        end
    endtask

    // ---------------------------------------------------------------- functional
    task func_check;
        begin
            check(acc === m_acc, "acc");
            check({carry, zero, ovf} === {m_carry, m_zero, m_ovf}, "flags");
            check(tmr === m_tmr[13:0], "tmr");
            check(parity === ^m_acc, "parity");
            check(irq === (m_tc & tmr_en), "irq");
        end
    endtask
    task func_run(input integer cycles);
        reg was;
        for (k = 0; k < cycles; k = k + 1) begin
            cmd_valid = $urandom % 3 != 0;
            cmd_op    = $urandom;
            if (cmd_op == 6 && $urandom % 50 != 0) cmd_op = 1;     // let the timer run
            cmd_data  = $urandom % 4 == 0 ? 8'hFF : $urandom % 6 == 0 ? 8'h00 : $urandom;
            tmr_en    = $urandom % 8 != 0;
            scan_en = $urandom; scan_in = $urandom;                // must have no effect
            was = m_tc;
            #1 func_check;                                         // irq depends on the pin directly
            model_step(cmd_valid, cmd_op, cmd_data, tmr_en, 1'b0);
            if (m_tc && !was) tcs = tcs + 1;
            @(negedge clk);
            func_check;
        end
    endtask

    // ---------------------------------------------------------------- scan
    // bit = chain * L + position. The bit for the last position goes in first.
    task scan_shift(input [SCAN_BITS-1:0] load, output [SCAN_BITS-1:0] unload);
        integer s, c;
        begin
            scan_en = 1;
            for (s = 0; s < L; s = s + 1) begin
                for (c = 0; c < C; c = c + 1) begin
                    scan_in[c] = load[c*L + L-1-s];
                    unload[c*L + L-1-s] = scan_out[c];
                end
                @(negedge clk);
            end
            scan_en = 0; scan_in = 0;
        end
    endtask
    function [12:0] pins(input dummy); pins = {tmr_en, cmd_data, cmd_op, cmd_valid}; endfunction
    task set_pins(input [12:0] p); {tmr_en, cmd_data, cmd_op, cmd_valid} = p; endtask

    // What the chains must hold after one capture, computed by the reference model.
    task expect_capture(input [SCAN_BITS-1:0] s, output [SCAN_BITS-1:0] e);
        begin
            m_v1 = get_v1(s); m_op = get_op1(s); m_d = get_d1(s); m_acc = get_acc(s);
            m_carry = get_carry(s); m_zero = get_zero(s); m_ovf = get_ovf(s);
            m_tmr = get_tmr(s); m_run = get_run(s); m_tc = get_tc(s);
            e = s;                                                   // pad cells hold
            put_po_parity(e, ^get_acc(s));
            put_po_irq(e, get_tc(s) & get_w_tmr_en(s));
            model_step(get_w_cmd_valid(s), get_w_cmd_op(s), get_w_cmd_data(s), get_w_tmr_en(s), get_cp_half(s));
            put_cp_half(e, m_half);
            put_v1(e, m_v1); put_op1(e, m_op); put_d1(e, m_d); put_acc(e, m_acc);
            put_carry(e, m_carry); put_zero(e, m_zero); put_ovf(e, m_ovf);
            put_tmr(e, m_tmr[13:0]); put_run(e, m_run); put_tc(e, m_tc);
            put_w_cmd_valid(e, cmd_valid); put_w_cmd_op(e, cmd_op);  // wrapper cells capture the pins
            put_w_cmd_data(e, cmd_data); put_w_tmr_en(e, tmr_en);
        end
    endtask

    // ---------------------------------------------------------------- BIST
    integer clocks;
    task bist_run(input integer npat, input [15:0] golden, input noisy);
        begin
            bist_npat = npat; bist_golden = golden; bist_start = 1;
            @(negedge clk);
            bist_start = 0; clocks = 0;
            check(bist_busy && !bist_done && !bist_pass, "busy after start");
            while (bist_busy === 1'b1 && clocks < 40000) begin
                if (noisy) begin          // nothing outside may disturb the run
                    set_pins(13'bx); scan_in = 4'bx; scan_en = 1'bx;
                    bist_start = $urandom; bist_npat = $urandom;
                end
                check({acc, tmr, carry, zero, ovf, parity, irq, scan_out} === 31'd0, "outputs quiet in BIST");
                clocks = clocks + 1;
                @(negedge clk);
            end
            bist_start = 0; set_pins(0); scan_in = 0; scan_en = 0;
            check(bist_done, "done");
            // INIT, npat+1 loads, npat captures, CHECK, CLEAN
            check(clocks == 1 + (npat + 1) * L + npat + 2, "BIST length");
        end
    endtask

    reg [SCAN_BITS-1:0] img, prev, exp, got;
    reg [127:0] vec [0:255];
    reg [8*24-1:0] fname;
    integer fd, rc, nv, npats, cpon, e0 = 0;
    reg [15:0] vp; reg [55:0] vs, ve;
    reg [C-1:0] v4;

    initial begin
        if ($test$plusargs("vcd")) begin $dumpfile("sim/lbist.vcd"); $dumpvars(0, tb_lbist); end
        model_reset;
        repeat (3) @(negedge clk);
        rst_n = 1;

        // T1: scan insertion must not change the function
        n = checks;
        func_run(60000);
        $display("T1 functional mode against the reference model: %0d checks, timer expired %0d times", checks - n, tcs);
        check(tcs > 20, "timer expired often enough");

        // T2: chain integrity. A different random stream in each chain comes out
        // 14 clocks later, in order, on its own output.
        n = checks; test_mode = 1; prev = 0;
        for (i = 0; i < 40; i = i + 1) begin
            img = i == 0 ? {14{4'b0011}} : i == 1 ? {SCAN_BITS{1'b1}} : i == 2 ? 0 : i < 7 ? {{42{1'b0}}, {14{1'b1}}} << (14*(i-3))
                                         : {$random, $random};
            scan_shift(img, got);
            if (i > 0) check(got === prev, "chain integrity");
            prev = img;
        end
        $display("T2 scan chains, %0d chains of %0d: %0d loads read back", C, L, checks - n);

        // T3: random state in, one capture, state out, against the reference model
        n = checks; cpon = 0; e0 = errs;
        for (i = 0; i <= 5000; i = i + 1) begin
            img = {$random, $random};
            if (i % 4 == 1) put_tmr(img, $urandom % 2 ? 14'h3FFF : 14'h3F80 | $urandom);
            if (i % 8 == 2) put_tmr(img, 14'h007F | ($urandom << 7));
            if (i % 5 == 0) begin put_acc(img, 8'h80); put_d1(img, $urandom % 2 ? 8'h80 : 8'h00); end
            if (get_cp_half(img)) cpon = cpon + 1;
            scan_shift(img, got);
            if (i > 0) check(got === exp, "capture result");
            set_pins($random);
            expect_capture(img, exp);
            @(negedge clk);
        end
        $display("T3 load, capture, unload with random states: %0d captures, %0d errors, test point active in %0d", checks - n, errs - e0, cpon);

        // T4: the patterns from the SAT-based generator
        for (j = 0; j < 2; j = j + 1) begin
            n = checks; nv = 0; e0 = errs;
            fname = j ? "netlist/full.hex" : "netlist/topup.hex";
            fd = $fopen(fname, "r");
            check(fd != 0, "pattern file");
            rc = $fscanf(fd, "%h %h %h", vp, vs, ve);
            exp = 0;
            while (rc == 3) begin
                set_pins(vp[12:0]);
                scan_shift(vs, got);
                if (nv > 0) check(got === exp, "ATPG pattern response");
                @(negedge clk);
                exp = ve; nv = nv + 1;
                rc = $fscanf(fd, "%h %h %h", vp, vs, ve);
            end
            scan_shift(0, got);
            check(got === exp, "ATPG pattern response");
            $fclose(fd);
            $display("T4 %0s: %0d patterns, %0d errors", fname, nv, errs - e0);
        end

        // T5: BIST signatures against the Python model
        test_mode = 0; n = checks;
        for (i = 0; i < 11; i = i + 1) begin
            case (i) 0: npats = 0; 1: npats = 1; 2: npats = 2; 3: npats = 3; 4: npats = 7; 5: npats = 16;
                     6: npats = 64; 7: npats = 100; 8: npats = 256; 9: npats = 512; default: npats = 1024; endcase
            bist_run(npats, golden_for(npats), 1'b1);
            check(bist_sig === golden_for(npats), "signature");
            check(bist_pass === 1'b1, "pass");
        end
        $display("T5 BIST with unknown (X) pins, 11 lengths: signature %h after 1024 patterns, %0d clocks", bist_sig, clocks);

        // T6: after BIST the core is as after reset, and works
        e0 = errs; model_reset; func_check;
        func_run(5000);
        $display("T6 functional mode directly after BIST: %0d errors", errs - e0);

        // T7: unknown core state before BIST must not reach the signature
        test_mode = 1; scan_en = 1; scan_in = 4'bx;
        repeat (L) @(negedge clk);
        check(^acc === 1'bx, "core state is X");
        test_mode = 0; scan_en = 0; scan_in = 0; set_pins(0);
        bist_run(100, golden_for(100), 1'b0);
        check(bist_pass === 1'b1, "pass from X state");
        $display("T7 BIST from an unknown core state: signature %h, pass", bist_sig);

        // T8: wrong golden value, every single bit
        for (i = 0; i < 16; i = i + 1) begin
            bist_run(3, golden_for(3) ^ (16'd1 << i), 1'b0);
            check(bist_pass === 1'b0, "wrong golden must fail");
        end
        $display("T8 golden value with one wrong bit: BIST fails for all 16 bits");

        // T9: one wrong bit anywhere in the response must change the signature
        n = 0;
        for (i = 0; i < 400; i = i + 1) begin
            bist_npat = 16; bist_golden = golden_for(16); bist_start = 1; @(negedge clk); bist_start = 0;
            // the compacted clocks are INIT + 14 + capture onwards
            j = 1 + L + 1 + ($urandom % 16) * (L + 1) + $urandom % L;
            repeat (j) @(negedge clk);
            v4 = dut.so ^ (4'd1 << ($urandom % 4));
            force dut.so = v4; @(negedge clk); release dut.so;
            while (bist_busy) @(negedge clk);
            check(bist_done && !bist_pass, "single-bit error must be seen");
            if (!bist_pass) n = n + 1;
        end
        $display("T9 single wrong response bits: %0d of 400 change the signature", n);

        // T10: control corner cases
        e0 = errs;
        test_mode = 1; bist_start = 1; repeat (3) @(negedge clk);
        check(!bist_busy, "start ignored in test mode");
        bist_start = 0; test_mode = 0; @(negedge clk);
        for (i = 0; i < 30; i = i + 1) begin                     // reset in the middle of a run
            bist_npat = 16; bist_start = 1; @(negedge clk); bist_start = 0;
            repeat (1 + $urandom % 250) @(negedge clk);
            #2 rst_n = 0; #1;
            check({bist_busy, bist_done, bist_pass} === 3'b000, "reset stops BIST");
            check({acc, tmr, carry, zero, ovf, irq} === 26'd0, "reset clears the core");
            @(negedge clk); rst_n = 1; @(negedge clk);
        end
        bist_run(16, golden_for(16), 1'b0);
        check(bist_pass, "pass after reset");
        repeat (20) @(negedge clk);
        check(bist_done && bist_pass, "result is kept");
        test_mode = 0;
        // a tester that raises test_mode during BIST does not disturb it
        bist_npat = 16; bist_golden = golden_for(16); bist_start = 1; @(negedge clk); bist_start = 0;
        repeat (40) @(negedge clk); test_mode = 1; scan_en = 1; scan_in = 4'hF;
        repeat (100) @(negedge clk); test_mode = 0; scan_en = 0; scan_in = 0;
        while (bist_busy) @(negedge clk);
        check(bist_pass, "test_mode during BIST");
        $display("T10 start in test mode, 30 resets during BIST, test_mode during BIST: %0d errors", errs - e0);

        $display("%0d checks, %0d errors", checks, errs);
        if (errs == 0) $display("ALL TESTS PASSED"); else $display("TEST FAILED");
        $finish;
    end
    initial begin #100_000_000 $display("TIMEOUT"); $finish; end
endmodule
