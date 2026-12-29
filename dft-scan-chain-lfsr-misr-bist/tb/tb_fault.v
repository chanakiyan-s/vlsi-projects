// Fault simulation in Verilog: the whole chip, one fault at a time.
// It uses build/core_scan_fault.v, where fault_id selects a stuck-at fault.
//
//  A  every fault: complete BIST run. The signature must be the one that the
//     Python model predicted for this fault, and bist_pass must follow from it.
//  B  every fault: the stand-alone ATPG pattern set, must detect what it claims
//  C  faults that BIST misses: the top-up patterns must detect the testable ones
//  D  faults that need test_mode = 0: a functional test must detect them
//  E  redundant faults: nothing above may ever detect them
`timescale 1ns/1ps
module tb_fault;
    `include "netlist/core_scan_map.vh"
    `include "netlist/golden.vh"
    `include "tb/core_model.vh"
    localparam L = SCAN_LEN, C = SCAN_CHAINS;

    reg clk = 0, rst_n = 0;
    always #5 clk = ~clk;
    reg cmd_valid = 0, tmr_en = 0; reg [2:0] cmd_op = 0; reg [7:0] cmd_data = 0;
    wire [7:0] acc; wire carry, zero, ovf, parity, irq; wire [13:0] tmr;
    reg test_mode = 0, scan_en = 0; reg [C-1:0] scan_in = 0; wire [C-1:0] scan_out;
    reg bist_start = 0; reg [15:0] bist_npat = 1024, bist_golden = GOLDEN;
    wire bist_busy, bist_done, bist_pass; wire [15:0] bist_sig;
    lbist_top dut (.*);

    reg [31:0]  flist [0:8191];
    reg         fdet  [0:8191];
    reg [31:0]  missed [0:255];
    reg [127:0] pat [0:1][0:255];
    integer     npat [0:1];
    integer fd, rc, nf, nm, i, j, k, f, s, c, errs, caught, bistdet, sigok, atedet, topdet, topwant, fundet, funwant, red;
    reg [15:0] vp; reg [55:0] vs, ve, e;
    reg [31:0] x;
    reg bad;

    task reset;
        begin
            test_mode = 0; scan_en = 0; scan_in = 0; bist_start = 0;
            {tmr_en, cmd_data, cmd_op, cmd_valid} = 0;
            rst_n = 0; @(negedge clk); rst_n = 1;
        end
    endtask
    task apply_set(input integer set, output reg fail);
        begin
            reset; test_mode = 1; fail = 0;
            for (j = 0; j <= npat[set]; j = j + 1) begin
                if (j < npat[set]) begin
                    vs = pat[set][j][111:56];
                    {tmr_en, cmd_data, cmd_op, cmd_valid} = pat[set][j][124:112];
                end else begin
                    vs = 0; {tmr_en, cmd_data, cmd_op, cmd_valid} = 0;
                end
                e = j > 0 ? pat[set][j-1][55:0] : 0;
                scan_en = 1;
                for (s = 0; s < L; s = s + 1) begin
                    for (c = 0; c < C; c = c + 1) begin
                        scan_in[c] = vs[c*L + L-1-s];
                        if (j > 0 && scan_out[c] !== e[c*L + L-1-s]) fail = 1;
                    end
                    @(negedge clk);
                end
                scan_en = 0; scan_in = 0;
                @(negedge clk);
            end
        end
    endtask
    task functional(output reg fail);
        begin
            reset; model_reset; fail = 0;
            for (j = 0; j < 1500; j = j + 1) begin
                cmd_valid = $urandom; cmd_op = $urandom; cmd_data = $urandom; tmr_en = $urandom;
                if (cmd_op == 6 && j % 7 != 0) cmd_op = 0;
                #1;
                if (irq !== (m_tc & tmr_en)) fail = 1;
                model_step(cmd_valid, cmd_op, cmd_data, tmr_en, 1'b0);
                @(negedge clk);
                if ({acc, carry, zero, ovf, tmr, parity} !== {m_acc, m_carry, m_zero, m_ovf, m_tmr[13:0], ^m_acc}) fail = 1;
            end
        end
    endtask

    initial begin
        errs = 0; bistdet = 0; sigok = 0; atedet = 0; topdet = 0; topwant = 0; fundet = 0; funwant = 0; red = 0;
        nf = 0; fd = $fopen("build/faults.hex", "r");
        rc = $fscanf(fd, "%h", x);
        while (rc == 1) begin flist[nf] = x; nf = nf + 1; rc = $fscanf(fd, "%h", x); end
        $fclose(fd); fd = $fopen("build/full_det.hex", "r");
        for (i = 0; i < nf; i = i + 1) begin rc = $fscanf(fd, "%h", x); fdet[i] = x[0]; end
        $fclose(fd); nm = 0; fd = $fopen("build/ate_faults.hex", "r");
        rc = $fscanf(fd, "%h", x);
        while (rc == 1) begin missed[nm] = x; nm = nm + 1; rc = $fscanf(fd, "%h", x); end
        $fclose(fd);
        for (i = 0; i < 2; i = i + 1) begin
            npat[i] = 0;
            if (i == 0) fd = $fopen("netlist/topup.hex", "r"); else fd = $fopen("netlist/full.hex", "r");
            rc = $fscanf(fd, "%h %h %h", vp, vs, ve);
            while (rc == 3) begin
                pat[i][npat[i]] = {vp, vs, ve}; npat[i] = npat[i] + 1;
                rc = $fscanf(fd, "%h %h %h", vp, vs, ve);
            end
            $fclose(fd);
        end

        if ($value$plusargs("limit=%d", k)) nf = k;                // quick look at the first k faults
        if ($test$plusargs("plant")) begin flist[3][0] = ~flist[3][0]; fdet[5] = ~fdet[5]; end
        for (i = -1; i < nf; i = i + 1) begin                      // -1 is the good chip
            dut.u_core.fault_id = i < 0 ? 0 : {16'd0, flist[i][31:16]};
            reset;
            bist_start = 1; @(negedge clk); bist_start = 0;
            while (!bist_done) @(negedge clk);
            if (bist_sig === (i < 0 ? GOLDEN : flist[i][15:0])) sigok = sigok + 1;
            else begin
                errs = errs + 1;
                if (errs < 10) $display("fault %0d: signature %h, predicted %h", flist[i][31:16], bist_sig, flist[i][15:0]);
            end
            if (bist_pass !== (bist_sig == GOLDEN)) begin errs = errs + 1; $display("pass flag wrong"); end
            if (!bist_pass) bistdet = bistdet + 1;
            apply_set(1, bad);
            if (bad) atedet = atedet + 1;
            if (bad !== (i < 0 ? 1'b0 : fdet[i])) begin
                errs = errs + 1;
                if (errs < 10) $display("fault %0d: pattern set detects = %b, predicted %b", flist[i][31:16], bad, fdet[i]);
            end
        end
        $display("A  %0d faults and the good chip: %0d of %0d signatures equal the Python prediction", nf, sigok, nf + 1);
        $display("   BIST fails for %0d faults (%0d.%02d %%)", bistdet, bistdet * 100 / nf, (bistdet * 10000 / nf) % 100);
        $display("B  the %0d stand-alone ATPG patterns detect %0d faults", npat[1], atedet);

        for (i = 0; i < nm; i = i + 1) begin
            dut.u_core.fault_id = {16'd0, missed[i][31:16]};
            apply_set(0, bad);
            if (missed[i][15:8] == 0) begin
                topwant = topwant + 1;
                if (bad) topdet = topdet + 1; else begin errs = errs + 1; $display("top-up missed fault %0d", missed[i][31:16]); end
            end else begin
                if (bad) begin errs = errs + 1; $display("fault %0d was called untestable", missed[i][31:16]); end
                functional(bad);
                if (missed[i][0]) begin
                    red = red + 1;
                    if (bad) begin errs = errs + 1; $display("fault %0d was called redundant", missed[i][31:16]); end
                end else begin
                    funwant = funwant + 1;
                    if (bad) fundet = fundet + 1; else begin errs = errs + 1; $display("functional test missed fault %0d", missed[i][31:16]); end
                end
            end
        end
        $display("C  the %0d top-up patterns detect %0d of the %0d testable faults that BIST misses", npat[0], topdet, topwant);
        $display("D  the functional test detects %0d of the %0d faults that need test_mode = 0", fundet, funwant);
        $display("E  %0d redundant faults: never detected by anything, as proved", red);
        $display("%0d mismatches", errs);
        if (errs == 0) $display("FAULT SIMULATION PASSED"); else $display("FAULT SIMULATION FAILED");
        $finish;
    end
endmodule
