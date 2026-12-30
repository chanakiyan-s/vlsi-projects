// Structural checks inside the core, evaluated on every falling clock edge.
// They find a bug where it happens, not thousands of clocks later in a wrong result.
`timescale 1ns/1ps
module invariants #(parameter ROB_AW = 4, ALU_RS = 4, MD_RS = 2, LSQ_AW = 3, CKPTS = 4, LBUF = 4) (
    input wire clk, input wire on, output integer errors, output integer checks
);
    localparam N = 1 << ROB_AW, L = 1 << LSQ_AW, CN = (CKPTS == 0) ? 1 : CKPTS;
    initial begin errors = 0; checks = 0; end
    `define C tb_ooo_core.dut
    reg [N-1:0] in_rob;
    reg [31:0]  e_busy;
    reg [ROB_AW-1:0] e_tag [0:31];
    reg [ROB_AW-1:0] t;
    integer count, i, k, mems, brs, used;
    task bad(input string what);
        begin
            errors = errors + 1;
            if (errors <= 10) $display("  ERROR  invariant: %0s at %0t", what, $time);
        end
    endtask
    always @(negedge clk) if (on) begin
        checks = checks + 1;
        count = (`C.u_rob.tail - `C.u_rob.head) & (2 * N - 1);
        if (count > N) bad("reorder buffer count");
        in_rob = 0; e_busy = 0; mems = 0; brs = 0;
        // Walk the reorder buffer from old to new and rebuild the rename table from scratch
        for (i = 0; i < count; i = i + 1) begin
            t = `C.u_rob.head + i;
            in_rob[t] = 1;
            if (`C.u_rob.wr[t]) begin
                e_busy[`C.u_rob.rd[t]] = 1; e_tag[`C.u_rob.rd[t]] = t;
                if (`C.u_rob.rd[t] == 0) bad("x0 is renamed");
            end
            if (`C.u_rob.load[t] | `C.u_rob.store[t]) begin
                if (`C.u_lsq.tag[(`C.u_lsq.hd + mems) & (L - 1)] !== t) bad("load/store queue order");
                mems = mems + 1;
            end
            if (`C.u_rob.branch[t] & ~`C.u_rob.done[t]) brs = brs + 1;
        end
        if (`C.u_rat.busy !== e_busy) bad("rename table busy bits");
        for (i = 1; i < 32; i = i + 1)
            if (e_busy[i] && `C.u_rat.tag[i] !== e_tag[i]) bad("rename table tag");
        if (`C.u_lsq.cnt !== mems) bad("load/store queue count");
        used = 0;
        for (k = 0; k < CN; k = k + 1) used = used + `C.u_rat.ck_used[k];
        if (CKPTS != 0 && used != brs) bad("checkpoints in use");
        // Waiting instructions must exist in the reorder buffer and be unfinished
        used = 0;
        for (k = 0; k < ALU_RS; k = k + 1) if (`C.u_rs_int.valid[k]) begin
            used = used + 1; t = `C.u_rs_int.tag[k];
            if (!in_rob[t] | `C.u_rob.done[t]) bad("stale integer station");
            if (!`C.u_rs_int.rdy1[k] & !in_rob[`C.u_rs_int.src1[k]]) bad("integer station waits for nobody");
            if (!`C.u_rs_int.rdy2[k] & !in_rob[`C.u_rs_int.src2[k]]) bad("integer station waits for nobody");
        end
        for (k = 0; k < MD_RS; k = k + 1) if (`C.u_rs_md.valid[k]) begin
            t = `C.u_rs_md.tag[k];
            if (!in_rob[t] | `C.u_rob.done[t]) bad("stale multiply station");
            if (!`C.u_rs_md.rdy1[k] & !in_rob[`C.u_rs_md.src1[k]]) bad("multiply station waits for nobody");
            if (!`C.u_rs_md.rdy2[k] & !in_rob[`C.u_rs_md.src2[k]]) bad("multiply station waits for nobody");
        end
        if (`C.cdb_valid) begin
            if (!in_rob[`C.cdb_tag]) bad("result for an entry that is gone");
            else if (`C.u_rob.done[`C.cdb_tag]) bad("second result for one instruction");
        end
        if (`C.u_mul.v1 & !in_rob[`C.u_mul.t1] | `C.u_mul.v2 & !in_rob[`C.u_mul.t2] |
            `C.u_mul.v3 & !in_rob[`C.u_mul.t3]) bad("dead operation in the multiplier");
        if (`C.u_div.busy & !in_rob[`C.u_div.t]) bad("dead operation in the divider");
        if (`C.jalr_go & `C.ib_valid) bad("fetch did not wait for JALR");
    end
endmodule
