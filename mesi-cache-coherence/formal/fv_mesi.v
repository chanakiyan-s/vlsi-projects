// Proof harness. One line address is chosen freely (f_look) and followed.
// What is proved for this line is therefore proved for every line.
//   `ref_line` is the specification: a line in a memory without any cache.
// Main memory is a model that may wait as long as it likes.
module fv_mesi #(parameter N = 3, SETS = 1, LINE_WORDS = 1, DW = 8, AW = 2, PROTO = 1) (
    input clk,
    input [N-1:0] cpu_valid, input [2*N-1:0] cpu_op, input [AW*N-1:0] cpu_addr,
    input [DW*N-1:0] cpu_wdata, input [DW/8*N-1:0] cpu_wstrb,
    input mem_ready, input mem_rvalid, input [LB-1:0] mem_rline
);
    localparam LB = LINE_WORDS*DW, LA = AW - $clog2(LINE_WORDS*DW/8), CW = (N < 2) ? 1 : $clog2(N);
    localparam FW = (LINE_WORDS < 2) ? 1 : $clog2(LINE_WORDS);
    localparam [2:0] I = 0, S = 1, E = 2, M = 3, O = 4;
    localparam [1:0] RD = 0, RDX = 1, UPGR = 2, WB = 3;
    localparam [2:0] IDLE = 0, SNOOP = 1, MEMR = 2, WAIT = 3, FILL = 4, MEMW = 5;

    (* anyconst *) reg [LA-1:0] f_look;
    (* anyconst *) reg [LB-1:0] f_init;
    reg rst_n = 0, up = 0;
    always @(posedge clk) begin rst_n <= 1; up <= rst_n; end

    wire [N-1:0] cpu_ready, cpu_rvalid, f_busy, f_req, f_done;
    wire [DW*N-1:0] cpu_rdata, f_wdata;
    wire [DW/8*N-1:0] f_wstrb;
    wire mem_valid, mem_we, ev_valid, f_shared, f_dirty;
    wire [LA-1:0] mem_addr, ev_addr;
    wire [LB-1:0] mem_wline, f_busline;
    wire [CW-1:0] ev_core, f_last;
    wire [1:0] ev_cmd;
    wire [3*SETS*N-1:0] f_state;
    wire [3*N-1:0] f_st, f_own;
    wire [LB*N-1:0] f_data;
    wire [2*N-1:0] f_op, f_cmd;
    wire [LA*N-1:0] f_line, f_reqaddr;
    wire [FW*N-1:0] f_word;
    wire [2:0] f_bus;
    mesi_system #(.N(N), .AW(AW), .DW(DW), .SETS(SETS), .LINE_WORDS(LINE_WORDS), .PROTO(PROTO)) dut (.*);

    // ---- specification
    reg [LB-1:0] ref_line, mem_line, next_ref;
    reg [N-1:0]  busy_s;                       // own copy of what the cores asked for
    reg [1:0]    op_s [0:N-1];
    reg [AW-1:0] a_s  [0:N-1];
    reg [DW-1:0] w_s  [0:N-1];
    reg [DW/8-1:0] s_s [0:N-1];
    integer i, b;
    reg [31:0] pos;
    always @* begin
        next_ref = ref_line; pos = 0;
        for (i = 0; i < N; i = i + 1)
            if (cpu_rvalid[i] && a_s[i][AW-1 -: LA] == f_look && op_s[i] != 0) begin
                pos = (LINE_WORDS < 2) ? 0 : (a_s[i] >> $clog2(DW/8)) & (LINE_WORDS-1);
                if (op_s[i] == 2) next_ref[DW*pos +: DW] = ref_line[DW*pos +: DW] + w_s[i];
                else for (b = 0; b < DW/8; b = b + 1)
                    if (op_s[i] == 3 || s_s[i][b]) next_ref[DW*pos + 8*b +: 8] = w_s[i][8*b +: 8];
            end
    end
    integer q;
    always @(posedge clk)
        if (!rst_n) begin ref_line <= f_init; mem_line <= f_init; busy_s <= 0; end
        else begin
            ref_line <= next_ref;
            if (mem_valid && mem_ready && mem_we && mem_addr == f_look) mem_line <= mem_wline;
            for (q = 0; q < N; q = q + 1)
                if (cpu_ready[q]) begin
                    busy_s[q] <= cpu_valid[q];
                    if (cpu_valid[q]) begin
                        op_s[q] <= cpu_op[2*q +: 2]; a_s[q] <= cpu_addr[AW*q +: AW];
                        w_s[q] <= cpu_wdata[DW*q +: DW]; s_s[q] <= cpu_wstrb[DW/8*q +: DW/8];
                    end
                end
        end
    always @* if (f_bus == WAIT && mem_rvalid && mem_addr == f_look) assume (mem_rline == mem_line);

    // ---- state of the followed line
    wire on    = (mem_addr == f_look);         // the present transaction is about this line
    wire snoop = f_bus == SNOOP;
    wire bus   = f_bus != IDLE;
    // the bus holds the line between the snoop and the fill
    wire fly   = on && (f_bus == MEMR || f_bus == WAIT || f_bus == FILL);
    wire after = on && f_bus == MEMW && ev_cmd == RD;
    reg [N-1:0] vld, excl, drt, dirt_only;
    integer k;
    always @* for (k = 0; k < N; k = k + 1) begin
        vld[k]  = f_st[3*k +: 3] != I;
        excl[k] = f_st[3*k +: 3] == M || f_st[3*k +: 3] == E;
        drt[k]  = f_st[3*k +: 3] == M || f_st[3*k +: 3] == O;
    end

    // ---- progress bookkeeping
    reg [N-1:0] filled, wbd;                   // got its line last clock; has written its victim back
    reg [3:0]   passed [0:N-1];                // transactions of others since we ask
    wire grant = (f_bus == IDLE) && |f_req;
    reg  grant_q; always @(posedge clk) grant_q <= rst_n && grant;
    always @(posedge clk) for (q = 0; q < N; q = q + 1)
        if (!rst_n) begin filled[q] <= 0; wbd[q] <= 0; end
        else begin
            filled[q] <= f_done[q] && ev_cmd != WB;
            wbd[q]    <= !cpu_ready[q] && (wbd[q] || (f_done[q] && ev_cmd == WB));
        end
    function [31:0] dist(input [31:0] c, input [31:0] l); dist = (c > l) ? c - l - 1 : c + N - l - 1; endfunction

    reg legal_all;                             // every set of every cache
    integer m;
    always @* begin
        legal_all = 1;
        for (m = 0; m < SETS*N; m = m + 1)
            if (f_state[3*m +: 3] > O || (PROTO != 2 && f_state[3*m +: 3] == O)) legal_all = 0;
    end

    // Yosys wants one label per assertion, so each core sets one bit of a vector
    wire [N-1:0] ok_a_legal, ok_a_single, ok_a_owner, ok_a_value, ok_a_read, ok_a_answer, ok_a_finish, ok_a_two, ok_a_fair, ok_h_busy, ok_h_req, ok_h_word, ok_h_wbd, ok_h_pass, ok_h_pass0, ok_h_stable, ok_h_wb, ok_h_fly1, ok_h_fly2, ok_h_fly3, ok_h_after;
    genvar g;
    generate for (g = 0; g < N; g = g + 1) begin : p
        wire [2:0] st = f_st[3*g +: 3];
        always @(posedge clk) begin
            // transactions of others while this core is asking; reset when it is served
            if (!rst_n || !f_req[g]) passed[g] <= 0;
            else if (grant_q && ev_core == g) passed[g] <= 0;
            else if (grant_q) passed[g] <= passed[g] + 1;
        end
        wire [31:0] wd = (LINE_WORDS < 2) ? 0 : (a_s[g] >> $clog2(DW/8)) & (LINE_WORDS-1);
        wire hold = bus && ev_core == g && !(f_bus == MEMW && ev_cmd == RD);     // the bus works for this core
        // ===== what we want to know =====
        assign ok_a_legal[g] = st <= O && !(PROTO != 2 && st == O) && !(PROTO == 0 && st == E);
        assign ok_a_single[g] = !(excl[g] && |(vld & ~(1 << g)));   // one writer, or many readers
        assign ok_a_owner[g] = !(drt[g] && |(drt & ~(1 << g)));
        assign ok_a_value[g] = !vld[g] || f_data[LB*g +: LB] == ref_line;   // no old copies
        assign ok_a_read[g] = !(cpu_rvalid[g] && a_s[g][AW-1 -: LA] == f_look) || cpu_rdata[DW*g +: DW] == ref_line[DW*wd +: DW];
        assign ok_a_answer[g] = !cpu_rvalid[g] || busy_s[g];
        assign ok_a_finish[g] = !filled[g] || cpu_rvalid[g];   // no livelock: a line that arrives is used at once
        assign ok_a_two[g] = !(wbd[g] && f_req[g]) || f_cmd[2*g +: 2] == RD || f_cmd[2*g +: 2] == RDX;   // at most two own transactions per request
        assign ok_a_fair[g] = passed[g] <= N-1;   // round robin
        // ===== helpers for the induction =====
        assign ok_h_busy[g] = f_busy[g] == busy_s[g];
        assign ok_h_req[g] = !f_busy[g] || (f_op[2*g +: 2] == op_s[g] && f_line[LA*g +: LA] == a_s[g][AW-1 -: LA] && f_wdata[DW*g +: DW] == w_s[g] && f_wstrb[DW/8*g +: DW/8] == s_s[g]);
        assign ok_h_word[g] = !f_busy[g] || f_word[FW*g +: FW] == wd;
        assign ok_h_wbd[g] = !wbd[g] || (f_busy[g] && (filled[g] || f_own[3*g +: 3] == I));
        assign ok_h_pass[g] = !f_req[g] || (bus && ev_core == g) || passed[g] + ((grant_q && ev_core != g) ? 1 : 0) + dist(g, f_last) <= N-1;
        assign ok_h_pass0[g] = !(bus && ev_core == g && !grant_q) || passed[g] == 0;
        assign ok_h_stable[g] = !hold || (f_req[g] && f_cmd[2*g +: 2] == ev_cmd && f_reqaddr[LA*g +: LA] == mem_addr);
        assign ok_h_wb[g] = !(hold && on && f_bus == MEMW) || (drt[g] && f_busline == ref_line);
        assign ok_h_fly1[g] = !fly || !excl[g];
        assign ok_h_fly2[g] = !fly || !vld[g] || (ev_cmd == RD && ev_core != g && f_shared);
        assign ok_h_fly3[g] = !fly || st != O || f_dirty;
        assign ok_h_after[g] = !after || st == S || st == I;
    end endgenerate
    always @(posedge clk) if (up) begin
        a_legal: assert (&ok_a_legal);
        a_single: assert (&ok_a_single);
        a_owner: assert (&ok_a_owner);
        a_value: assert (&ok_a_value);
        a_read: assert (&ok_a_read);
        a_answer: assert (&ok_a_answer);
        a_finish: assert (&ok_a_finish);
        a_two: assert (&ok_a_two);
        a_fair: assert (&ok_a_fair);
`ifndef VISIBLE     // with VISIBLE, only what a core can notice is checked
        h_all: assert (legal_all);
        h_busy: assert (&ok_h_busy);
        h_req: assert (&ok_h_req);
        h_word: assert (&ok_h_word);
        h_wbd: assert (&ok_h_wbd);
        h_pass: assert (&ok_h_pass);
        h_pass0: assert (&ok_h_pass0);
        h_stable: assert (&ok_h_stable);
        h_wb: assert (&ok_h_wb);
        h_fly1: assert (&ok_h_fly1);
        h_fly2: assert (&ok_h_fly2);
        h_fly3: assert (&ok_h_fly3);
        h_after: assert (&ok_h_after);
        h_cmd:  assert (f_bus <= MEMW && f_last == ev_core || !bus);
        h_core: assert (ev_core < N || !bus);
        h_last: assert (f_last < N);
        h_kind: assert (!bus || (ev_cmd == WB) == (f_bus == MEMW && !(ev_cmd == RD)));
        h_kind2: assert (!(f_bus != SNOOP && bus) || ev_cmd != UPGR);
        h_kind3: assert (!(f_bus == MEMW && ev_cmd == RD) || PROTO != 2);
        h_gq:   assert (!grant_q || f_bus == SNOOP || (f_bus == MEMW && ev_cmd == WB));
        h_line: assert (!((on && f_bus == FILL) || after) || f_busline == ref_line);
        h_clean: assert (!(fly && f_bus != FILL) || mem_line == ref_line);
        h_fill: assert (!(on && f_bus == FILL && !f_dirty) || mem_line == ref_line);
        h_own1: assert (!(on && f_bus == FILL && ev_cmd == RD && f_dirty) || PROTO != 2 || |drt);
        h_shr:  assert (!(f_bus == FILL && f_dirty) || f_shared);
        h_dir:  assert (!(f_bus == MEMR || f_bus == WAIT) || !f_dirty);
        // a clean line is in memory, unless the bus is just taking care of it
        a_memory: assert (|drt || mem_line == ref_line || (on && f_bus == FILL && f_dirty) || after);
`endif
    end
`ifdef COVER
    reg [N-1:0] was_upgr; always @(posedge clk) for (q = 0; q < N; q = q + 1) was_upgr[q] <= rst_n && f_req[q] && f_cmd[2*q +: 2] == UPGR;
    always @(posedge clk) if (up) begin
        c_lost_upgrade: cover (was_upgr[0] && f_req[0] && f_cmd[1:0] == RDX);
        c_dirty_share:  cover (on && f_bus == FILL && ev_cmd == RD && f_dirty);
        c_all_share:    cover (&vld);
        c_silent:       cover (cpu_rvalid[0] && op_s[0] == 1 && f_st[2:0] == E && a_s[0][AW-1 -: LA] == f_look);
        c_writeback:    cover (on && f_bus == MEMW && ev_cmd == WB);
    end
`endif
endmodule
