`timescale 1ns/1ps
`include "bp_types.vh"
// Runs all configurations one after the other, checks the instruction classifier,
// and prints the accuracy table. See bp_env.v for the tests.
module tb_branch_predictor;
    localparam NCFG = 8;
    reg  [NCFG-1:0] go = 0;
    wire [NCFG-1:0] done;
    wire [31:0] e [0:NCFG-1], c [0:NCFG-1];

    // same sizes for 0, 1 and 2, so their accuracy can be compared
    bp_env #(.ID(0), .PRED(2)) c0 (go[0], done[0], e[0], c[0]);
    bp_env #(.ID(1), .PRED(0)) c1 (go[1], done[1], e[1], c[1]);
    bp_env #(.ID(2), .PRED(1)) c2 (go[2], done[2], e[2], c[2]);
    // tiny tables: aliasing, false hits, slow resolve with several wrong-path fetches
    bp_env #(.ID(3), .PRED(2), .PCW(20), .BHT_AW(4), .GHR_W(4), .BTB_SET_AW(1), .BTB_WAYS(1), .BTB_TAG_W(3), .RAS_AW(1), .LAT(5)) c3 (go[3], done[3], e[3], c[3]);
    bp_env #(.ID(4), .PRED(1), .PCW(16), .BHT_AW(10), .GHR_W(10), .BTB_SET_AW(3), .BTB_WAYS(4), .RAS_AW(2)) c4 (go[4], done[4], e[4], c[4]);
    bp_env #(.ID(5), .PRED(2), .BHT_AW(7), .GHR_W(3), .BTB_SET_AW(3), .BTB_WAYS(3), .BTB_TAG_W(6), .RAS_AW(2), .LAT(3)) c5 (go[5], done[5], e[5], c[5]);
    bp_env #(.ID(6), .PRED(0), .PCW(24), .BHT_AW(5), .GHR_W(1), .BTB_SET_AW(5), .BTB_WAYS(1), .RAS_AW(1)) c6 (go[6], done[6], e[6], c[6]);
    bp_env #(.ID(7), .PRED(2), .BHT_AW(6), .GHR_W(6), .BTB_SET_AW(2), .BTB_WAYS(2), .BTB_TAG_W(4), .RAS_AW(3), .LAT(8)) c7 (go[7], done[7], e[7], c[7]);

    // ---------------- classifier: every rd, rs1 and opcode ----------------
    reg [31:0] ins; wire [2:0] kind; integer op, rd, rs, want, errs = 0, chks = 0, i;
    bp_classify u_cls (.instr(ins), .kind(kind));
    task classify; begin
        for (op = 0; op < 128; op = op + 1) for (rd = 0; rd < 32; rd = rd + 1) for (rs = 0; rs < 32; rs = rs + 1) begin
            ins = $urandom; ins[6:0] = op; ins[11:7] = rd; ins[19:15] = rs; #1;
            want = `BP_NONE;
            if (op == 'h63) want = `BP_COND;
            if (op == 'h6F) want = (rd == 1 || rd == 5) ? `BP_CALL : `BP_JUMP;
            if (op == 'h67) begin
                // table of return-address-stack hints, RISC-V unprivileged manual
                case ({rd == 1 || rd == 5, rs == 1 || rs == 5})
                    2'b00: want = `BP_IND;
                    2'b01: want = `BP_RET;
                    2'b10: want = `BP_CALL;
                    2'b11: want = (rd == rs) ? `BP_CALL : `BP_RETCALL;
                endcase
            end
            chks = chks + 1; if (kind !== want) begin errs = errs + 1; if (errs < 4) $display("  [ERR] classify %h: %0d, want %0d", ins, kind, want); end
        end
        $display("[classify] all opcodes, rd and rs1: %0d checks, %0d errors", chks, errs);
        if (errs != 0 && $test$plusargs("stop")) begin $display("*** TEST FAILED ***"); $finish; end
    end endtask

    task row(input [8*34-1:0] name, input integer k); begin
        $display("  %-34s %6.1f%% %6.1f%% %8.1f%% %7.1f%% %8.1f%%", name, 100.0 - c0.st_nt[k] / 100.0, 100.0 - c0.st_btfn[k] / 100.0,
            100.0 - c1.acc[k] / 100.0, 100.0 - c2.acc[k] / 100.0, 100.0 - c0.acc[k] / 100.0);
        // identical workloads, or the comparison means nothing
        if (c0.st_nt[k] != c1.st_nt[k] || c0.st_nt[k] != c2.st_nt[k]) begin errs = errs + 1; $display("  [ERR] workloads differ"); end
    end endtask

    integer te, tc;
    initial begin
        for (i = 0; i < NCFG; i = i + 1) begin go[i] = 1; wait (done[i]); end
        classify;
        $display("\nConditional branches predicted correctly, 5000 per workload (configurations 1, 2 and 0)");
        $display("  %-34s  never    BTFN   bimodal   gshare  tournament", "workload");
        row("0 loop with 7 passes", 0); row("1 taken every second time", 1); row("2 if(a) if(b) if(a!=b), random", 2);
        row("3 24 branches, 95% one way", 3); row("4 all of these together", 4);
        te = errs; tc = chks; for (i = 0; i < NCFG; i = i + 1) begin te = te + e[i]; tc = tc + c[i]; end
        if (te == 0) $display("\n*** ALL TESTS PASSED : %0d checks, 0 errors ***", tc);
        else         $display("\n*** TEST FAILED : %0d errors ***", te);
        $finish;
    end
endmodule
