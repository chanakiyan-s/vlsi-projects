`timescale 1ns/1ps
`include "bp_types.vh"
// Reference model of the predictor, written as plain sequential software on
// integers: no pointers in hardware widths, no packed fields, no shared code with
// the RTL. The testbench calls predict() before a clock edge and clock_edge() after.
module bp_ref #(
    parameter PCW = 32, PRED = 2, BHT_AW = 8, GHR_W = 8, BTB_SET_AW = 4,
              BTB_WAYS = 2, BTB_TAG_W = 26, RAS_AW = 3
);
    localparam NC = 1 << BHT_AW, NS = 1 << BTB_SET_AW, ND = 1 << RAS_AW;
    localparam [63:0] PCMASK = (64'd1 << PCW) - 1;
    integer bim [0:NC-1], gsh [0:NC-1], cho [0:NC-1];
    integer e_v [0:NS*BTB_WAYS-1], e_k [0:NS*BTB_WAYS-1], turn [0:NS-1];
    reg [63:0] e_tag [0:NS*BTB_WAYS-1], e_tgt [0:NS*BTB_WAYS-1];
    reg [63:0] stk [0:ND-1];
    integer sp, depth, hist;

    // result of predict()
    integer p_hit, p_kind, p_dir, p_taken, p_b, p_g;
    reg [63:0] p_tgt, p_next, p_btb_tgt, p_top;

    // event counters for coverage
    integer c_evict = 0, c_drop = 0, c_overflow = 0, c_empty = 0, c_gwin = 0, c_bwin = 0, c_false = 0;

    integer i, st, w, idx, gidx, free, found, b;

    task reset; begin
        for (i = 0; i < NC; i = i + 1) begin bim[i] = 1; gsh[i] = 1; cho[i] = 1; end
        for (i = 0; i < NS*BTB_WAYS; i = i + 1) e_v[i] = 0;
        for (i = 0; i < NS; i = i + 1) turn[i] = 0;
        sp = 0; depth = 0; hist = 0;
    end endtask

    function integer gindex(input [63:0] pc, input integer h);
        gindex = ((pc / 4) % NC) ^ (h * (1 << (BHT_AW - GHR_W)));
    endfunction
    function [63:0] tagof(input [63:0] pc);
        tagof = ((pc / 4) / NS) % (64'd1 << BTB_TAG_W);
    endfunction

    task predict(input [63:0] pc, input en); begin
        st = (pc / 4) % NS;
        p_hit = 0; p_kind = `BP_NONE; p_btb_tgt = 0;
        for (w = 0; w < BTB_WAYS; w = w + 1)
            if (e_v[st*BTB_WAYS+w] == 1 && e_tag[st*BTB_WAYS+w] == tagof(pc)) begin
                p_hit = 1; p_kind = e_k[st*BTB_WAYS+w]; p_btb_tgt = e_tgt[st*BTB_WAYS+w];
            end
        idx = (pc / 4) % NC;
        p_b = (PRED != 1) && bim[idx] >= 2;
        p_g = (PRED != 0) && gsh[gindex(pc, hist)] >= 2;
        p_dir = (PRED == 0) ? p_b : (PRED == 1) ? p_g : (cho[idx] >= 2) ? p_g : p_b;
        p_taken = en && p_hit && (p_kind != `BP_COND || p_dir);
        p_top = stk[sp];
        p_tgt = ((p_kind == `BP_RET || p_kind == `BP_RETCALL) && depth > 0) ? stk[sp] : p_btb_tgt;
        p_next = p_taken ? p_tgt : ((pc + 4) & PCMASK);
    end endtask

    task stack_op(input integer kind, input [63:0] link); begin
        if (kind == `BP_RETCALL && depth > 0) stk[sp] = link;
        else if (kind == `BP_CALL || kind == `BP_RETCALL) begin
            sp = (sp + 1) % ND; stk[sp] = link;
            if (depth < ND) depth = depth + 1; else c_overflow = c_overflow + 1;
        end else if (kind == `BP_RET) begin
            if (depth > 0) begin sp = (sp + ND - 1) % ND; depth = depth - 1; end
            else c_empty = c_empty + 1;
        end
    end endtask

    // fetch side effects, uses the result of the last predict()
    task fetch(input [63:0] pc); begin
        if (p_hit) begin
            if (p_kind == `BP_COND) hist = (hist * 2 + p_dir) % (1 << GHR_W);
            stack_op(p_kind, (pc + 4) & PCMASK);
        end
    end endtask

    task repair(input [63:0] pc, input integer kind, input integer taken,
                input integer s_hist, input integer s_sp, input integer s_depth, input [63:0] s_top); begin
        hist = (kind == `BP_COND) ? (s_hist * 2 + taken) % (1 << GHR_W) : s_hist;
        sp = s_sp; depth = s_depth; stk[sp] = s_top;
        stack_op(kind, (pc + 4) & PCMASK);
    end endtask

    task train(input [63:0] pc, input integer kind, input integer taken, input [63:0] tgt,
               input integer wrong, input integer s_hist, input integer s_b, input integer s_g); begin
        if (kind == `BP_COND) begin
            idx = (pc / 4) % NC; gidx = gindex(pc, s_hist);
            bim[idx]  = taken ? (bim[idx]  == 3 ? 3 : bim[idx]  + 1) : (bim[idx]  == 0 ? 0 : bim[idx]  - 1);
            gsh[gidx] = taken ? (gsh[gidx] == 3 ? 3 : gsh[gidx] + 1) : (gsh[gidx] == 0 ? 0 : gsh[gidx] - 1);
            if (PRED == 2 && s_b != s_g) begin
                if (s_g == taken) begin c_gwin = c_gwin + 1; if (cho[idx] < 3) cho[idx] = cho[idx] + 1; end
                else              begin c_bwin = c_bwin + 1; if (cho[idx] > 0) cho[idx] = cho[idx] - 1; end
            end
        end
        st = (pc / 4) % NS; found = -1; free = -1;
        for (w = 0; w < BTB_WAYS; w = w + 1) begin
            b = st*BTB_WAYS + w;
            if (e_v[b] == 1 && e_tag[b] == tagof(pc)) found = b;
            if (e_v[b] == 0 && free < 0) free = b;
        end
        if (taken) begin
            if (found < 0 && free >= 0) found = free;
            if (found < 0) begin
                found = st*BTB_WAYS + turn[st]; turn[st] = (turn[st] + 1) % BTB_WAYS; c_evict = c_evict + 1;
            end
            e_v[found] = 1; e_tag[found] = tagof(pc); e_k[found] = kind; e_tgt[found] = tgt;
        end else if (wrong && found >= 0 && !(kind == `BP_COND && e_k[found] == `BP_COND)) begin
            e_v[found] = 0; c_drop = c_drop + 1;
        end
    end endtask
endmodule
