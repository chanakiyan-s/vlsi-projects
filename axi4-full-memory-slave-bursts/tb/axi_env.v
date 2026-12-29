// Test environment for one configuration: bus driver, reference model, checks.
//
// The reference model knows only the AXI specification and plain bytes:
//  * beat_addr() uses the closed formula of the specification (start + n * size),
//    not "previous address + size" as in the RTL.
//  * Each memory byte has a history of the values written to it, with times. A read
//    may return a value only if it can have been in the memory between the AR
//    handshake and the R handshake. So reads and writes may race, as on a real bus.
`timescale 1ns/1ps
module axi_env #(
    parameter DATA_W = 64, parameter ID_W = 4, parameter MEM_AW = 14, parameter Q_AW = 2,
    parameter OUT_REG = 0, parameter EX_N = 2, parameter ADDR_W = 32, parameter CFG = 0
)();
    localparam B    = DATA_W / 8;
    localparam SM   = $clog2(B);
    localparam IDS  = (1 << ID_W) > 16 ? 16 : (1 << ID_W);    // IDs in use
    localparam NT   = 1 << 16;          // most bursts in one run, for each direction
    localparam NB   = 1 << 13;          // write beats that may wait
    localparam H    = 64;               // history of each byte
    localparam MEM  = 1 << MEM_AW;
    localparam [1:0] FIXED = 0, INCR = 1, WRAP = 2, RSVD = 3;
    localparam [1:0] OKAY = 0, EXOKAY = 1, SLVERR = 2;

    reg clk = 0, rst_n = 0, on = 0;
    always #5 if (on) clk = ~clk;

    reg  [ID_W-1:0] awid = 0, arid = 0;     wire [ID_W-1:0] bid, rid;
    reg  [ADDR_W-1:0] awaddr = 0, araddr = 0;
    reg  [7:0] awlen = 0, arlen = 0;
    reg  [2:0] awsize = 0, arsize = 0;
    reg  [1:0] awburst = 0, arburst = 0;    wire [1:0] bresp, rresp;
    reg  awlock = 0, arlock = 0, awvalid = 0, arvalid = 0, wvalid = 0, wlast = 0, bready = 0, rready = 0;
    wire awready, arready, wready, bvalid, rvalid, rlast;
    reg  [DATA_W-1:0] wdata = 0;            wire [DATA_W-1:0] rdata;
    reg  [B-1:0] wstrb = 0;

    axi4_mem_slave #(.DATA_W(DATA_W), .ADDR_W(ADDR_W), .ID_W(ID_W), .MEM_AW(MEM_AW), .Q_AW(Q_AW),
                     .OUT_REG(OUT_REG), .EX_N(EX_N)) dut (.aclk(clk), .aresetn(rst_n),
        .s_axi_awid(awid), .s_axi_awaddr(awaddr), .s_axi_awlen(awlen), .s_axi_awsize(awsize), .s_axi_awburst(awburst),
        .s_axi_awlock(awlock), .s_axi_awvalid(awvalid), .s_axi_awready(awready),
        .s_axi_wdata(wdata), .s_axi_wstrb(wstrb), .s_axi_wlast(wlast), .s_axi_wvalid(wvalid), .s_axi_wready(wready),
        .s_axi_bid(bid), .s_axi_bresp(bresp), .s_axi_bvalid(bvalid), .s_axi_bready(bready),
        .s_axi_arid(arid), .s_axi_araddr(araddr), .s_axi_arlen(arlen), .s_axi_arsize(arsize), .s_axi_arburst(arburst),
        .s_axi_arlock(arlock), .s_axi_arvalid(arvalid), .s_axi_arready(arready),
        .s_axi_rid(rid), .s_axi_rdata(rdata), .s_axi_rresp(rresp), .s_axi_rlast(rlast), .s_axi_rvalid(rvalid), .s_axi_rready(rready));

    // ------------------------------------------------------------------ bookkeeping
    integer errors = 0, checks = 0, cyc = 0, seed = 32'h1234 + CFG * 77;
    integer c_type [0:2], c_size [0:7], c_len1 = 0, c_len256 = 0, c_narrow = 0, c_unal = 0;
    integer c_race = 0, c_raced_new = 0, c_exok = 0, c_exfail = 0, c_exbroken = 0, c_evict = 0, c_err = 0, c_wfirst = 0, c_bfull = 0, c_glitch = 0;
    integer nbeats = 0;
    task err(input [60*8-1:0] what);
        begin
            errors = errors + 1;
            if (errors <= 10) $display("  ERROR config %0d: %0s (clock %0d)", CFG, what, cyc);
            if (errors >= 50 || $test$plusargs("stop")) begin $display("STOPPED"); $finish(0); end
        end
    endtask
    task chk(input ok, input [60*8-1:0] what);
        begin checks = checks + 1; if (ok !== 1'b1) err(what); end
    endtask
    function integer rnd(input integer n);      // 0 .. n-1
        rnd = (n <= 1) ? 0 : $unsigned($random(seed)) % n;
    endfunction
    function pct(input integer p);
        pct = (rnd(100) < p);
    endfunction
    function [DATA_W-1:0] rnd_data(input integer dummy);
        integer i;
        for (i = 0; i < B; i = i + 1) rnd_data[8*i +: 8] = $random(seed);
    endfunction

    // ------------------------------------------------------------------ AXI rules, closed form
    function [ADDR_W-1:0] beat_addr(input [ADDR_W-1:0] a, input [7:0] len, input [2:0] size, input [1:0] bt, input integer n);
        reg [ADDR_W-1:0] nb, al, tot, low;
        begin
            nb = 1 << size; al = a / nb * nb; tot = nb * (len + 1); low = a / tot * tot;
            beat_addr = a;
            if (bt != FIXED && n > 0) beat_addr = al + n * nb;
            if (bt == WRAP && beat_addr >= low + tot) beat_addr = beat_addr - tot;
        end
    endfunction
    function legal(input [ADDR_W-1:0] a, input [7:0] len, input [2:0] size, input [1:0] bt);
        integer nb, al;
        begin
            nb = 1 << size; al = a % 4096; al = al / nb * nb;
            legal = (a < MEM) && (nb <= B);
            case (bt)
                FIXED: if (len > 15) legal = 0;
                INCR:  if (al + nb * (len + 1) > 4096) legal = 0;
                WRAP:  if (!(len == 1 || len == 3 || len == 7 || len == 15) || a % nb != 0) legal = 0;
                default: legal = 0;
            endcase
        end
    endfunction
    function legal_ex(input [ADDR_W-1:0] a, input [7:0] len, input [2:0] size, input [1:0] bt);
        integer tot;
        begin
            tot = (len + 1) << size;
            legal_ex = legal(a, len, size, bt) && bt != FIXED && len <= 15 && tot <= 128 &&
                       (tot & (tot - 1)) == 0 && a % tot == 0;
        end
    endfunction

    // ------------------------------------------------------------------ posted bursts
    reg [ID_W-1:0] w_id [0:NT-1], r_id [0:NT-1];     reg [ADDR_W-1:0] w_addr [0:NT-1], r_addr [0:NT-1];
    reg [7:0] w_len [0:NT-1], r_len [0:NT-1];        reg [2:0] w_size [0:NT-1], r_size [0:NT-1];
    reg [1:0] w_bt [0:NT-1], r_bt [0:NT-1];          reg w_lock [0:NT-1], r_lock [0:NT-1];
    reg w_badlast [0:NT-1];                          reg [1:0] w_resp [0:NT-1];
    integer w_first [0:NT-1];                        // number of its first beat
    integer w_done [0:NT-1];                         // clock of the B handshake, -1 = not yet
    reg     w_none [0:NT-1];                         // finished without writing
    integer r_tar [0:NT-1], r_tend [0:NT-1];         // clock of AR handshake, last R handshake
    reg [DATA_W-1:0] r_d0 [0:NT-1];                  // first beat, for the exclusive agents
    reg [DATA_W-1:0] bd [0:NB-1];  reg [B-1:0] bs [0:NB-1];  reg bl [0:NB-1];  integer bt_ [0:NB-1];
    integer w_n = 0, aw_p = 0, aw_h = 0, wt_p = 0, wt_n = 0, b_p = 0;       // posted, driven, taken, answered
    integer bt_n = 0, bt_p = 0, bt_h = 0;                                   // beats: posted, driven, taken
    integer r_n = 0, ar_p = 0, ar_h = 0, rt_p = 0, rt_n = 0;

    // Strobe style: 0 random, 1 all legal lanes, 2 none
    // badlast: 1 WLAST missing, 2 WLAST missing and an extra one early, 3 only an extra one early
    task post_w(input integer id, input [ADDR_W-1:0] a, input integer len, input integer size, input [1:0] bt,
                input lock, input integer sty, input integer badlast);
        integer n, i, nb, k; reg [ADDR_W-1:0] x;
        begin
            k = w_n; nb = 1 << size;
            if (k >= NT - 1) begin $display("  ERROR testbench: too many bursts"); errors = errors + 1; $finish(0); end
            w_id[k] = id; w_addr[k] = a; w_len[k] = len; w_size[k] = size; w_bt[k] = bt; w_lock[k] = lock;
            w_badlast[k] = (badlast != 0); w_first[k] = bt_n; w_done[k] = -1; w_none[k] = 0;
            for (n = 0; n <= len; n = n + 1) begin
                x = beat_addr(a, len, size, bt, n);
                bd[bt_n % NB] = rnd_data(0); bs[bt_n % NB] = 0;
                // Lanes from the byte address up to the end of its aligned container
                for (i = x % B; i <= (x / nb * nb + nb - 1) % B || (nb > B && i < B); i = i + 1)
                    bs[bt_n % NB][i] = (sty == 1) || (sty == 0 && pct(70));
                bl[bt_n % NB] = (n == len) ? (badlast == 0 || badlast == 3) : (n == len / 2 && badlast >= 2);
                bt_n = bt_n + 1;
            end
            w_n = w_n + 1;
        end
    endtask
    task post_r(input integer id, input [ADDR_W-1:0] a, input integer len, input integer size, input [1:0] bt, input lock);
        begin
            if (r_n >= NT - 1) begin $display("  ERROR testbench: too many bursts"); errors = errors + 1; $finish(0); end
            r_id[r_n] = id; r_addr[r_n] = a; r_len[r_n] = len; r_size[r_n] = size; r_bt[r_n] = bt; r_lock[r_n] = lock;
            r_tar[r_n] = -1; r_tend[r_n] = -1;
            r_n = r_n + 1;
        end
    endtask

    // ------------------------------------------------------------------ byte history
    reg [7:0] h_val [0:MEM*H-1];  integer h_txn [0:MEM*H-1];  integer h_t [0:MEM*H-1];
    integer h_n [0:MEM-1];
    task hist_add(input integer a, input [7:0] v, input integer txn);
        integer s;
        begin s = a * H + h_n[a] % H; h_val[s] = v; h_txn[s] = txn; h_t[s] = cyc; h_n[a] = h_n[a] + 1; end
    endtask
    // May a read that was requested at clock t0 return v now?
    reg any_race, any_new;
    function hist_ok(input integer a, input [7:0] v, input integer t0);
        integer k, s, t; reg stop, first;
        begin
            hist_ok = 0; stop = 0; first = 1;
            for (k = h_n[a] - 1; k >= 0 && k >= h_n[a] - H && !stop; k = k - 1) begin
                s = a * H + k % H; t = h_txn[s];
                if (h_t[s] < cyc && !w_none[t]) begin
                    if (h_val[s] === v) begin
                        hist_ok = 1; stop = 1;
                        if (first && !(w_done[t] >= 0 && w_done[t] < t0)) any_new = 1;
                    end
                    // The master already had the response before it asked: nothing older is allowed
                    if (w_done[t] >= 0 && w_done[t] < t0) stop = 1; else any_race = 1;
                    first = 0;
                end
            end
        end
    endfunction
    // Compare the whole memory, to find writes that went to a wrong place
    task check_mem;
        integer a, k, bad; reg found; reg [DATA_W-1:0] word;
        begin
            bad = 0;
            for (a = 0; a < MEM; a = a + 1) begin
                found = 0; word = dut.u_ram.mem[a / B];
                for (k = h_n[a] - 1; k >= 0 && k >= h_n[a] - H && !found; k = k - 1)
                    if (!w_none[h_txn[a * H + k % H]]) begin
                        found = 1;
                        if (word[8*(a % B) +: 8] !== h_val[a * H + k % H]) bad = bad + 1;
                    end
            end
            chk(bad == 0, "memory content differs from the model");
        end
    endtask

    // ------------------------------------------------------------------ exclusive model
    // ev: this ID has read exclusively. e_def: somebody surely wrote there since then.
    // e_may: somebody wrote at about the same time, or into the same bus word.
    reg ev [0:15], e_def [0:15], e_may [0:15], e_risk [0:15];
    integer e_tar [0:15], e_txn [0:15];
    task ex_arm(input integer id, input integer txn);
        integer j, n;
        begin
            ev[id] = 1; e_def[id] = 0; e_may[id] = 0; e_risk[id] = 0; e_tar[id] = cyc; e_txn[id] = txn;
            n = 0; for (j = 0; j < IDS; j = j + 1) if (ev[j]) n = n + 1;
            if (n > EX_N) for (j = 0; j < IDS; j = j + 1) if (j != id && ev[j]) e_risk[j] = 1;
        end
    endtask
    task ex_conflicts(input integer k);          // burst k has been written
        integer j, n, i, tot, g, bn; reg [ADDR_W-1:0] x, e;
        for (j = 0; j < IDS; j = j + 1) if (ev[j]) begin
            e = r_addr[e_txn[j]]; tot = (r_len[e_txn[j]] + 1) << r_size[e_txn[j]]; g = tot > B ? tot : B;
            for (n = 0; n <= w_len[k]; n = n + 1) begin
                bn = (w_first[k] + n) % NB; x = beat_addr(w_addr[k], w_len[k], w_size[k], w_bt[k], n);
                if (bs[bn] != 0 && x / g == e / g) begin
                    if (bt_[bn] >= e_tar[j]) e_may[j] = 1;
                    if (r_tend[e_txn[j]] >= 0 && bt_[bn] > r_tend[e_txn[j]])
                        for (i = 0; i < B; i = i + 1)
                            if (bs[bn][i] && (x / B * B + i) / tot == e / tot) e_def[j] = 1;
                end
            end
        end
    endtask

    // ------------------------------------------------------------------ monitors and drivers
    integer p_aw = 100, p_w = 100, p_ar = 100, p_b = 100, p_r = 100;   // percent of clocks active
    reg prv_b = 0, prv_r = 0;  reg [ID_W+1:0] prv_bp;  reg [ID_W+DATA_W+2:0] prv_rp;
    integer i, j, t, nn, hold;  reg [ADDR_W-1:0] x;  reg ok, must, mustnot, same;  reg [1:0] want;
    integer t_r_first = 0, t_r_last = 0, t_b_first = 0, t_b_last = 0, n_r = 0, n_b = 0, t_w_last = 0;

    always @(posedge clk) begin
        cyc = cyc + 1;
        if (!rst_n) begin
            awvalid <= 0; wvalid <= 0; arvalid <= 0; bready <= 0; rready <= 0; prv_b = 0; prv_r = 0;
        end else begin
            // ---- outputs are never X, VALID holds with a stable payload ----
            if ((^{awready, wready, arready, bvalid, rvalid}) === 1'bx) err("ready or valid is X");
            if (prv_b) chk(bvalid && {bid, bresp} === prv_bp, "B changed while waiting for BREADY");
            if (prv_r) chk(rvalid && {rid, rdata, rresp, rlast} === prv_rp, "R changed while waiting for RREADY");
            prv_b = bvalid && !bready; prv_bp = {bid, bresp};
            prv_r = rvalid && !rready; prv_rp = {rid, rdata, rresp, rlast};
            if (bvalid && !bready && !awready) c_bfull = c_bfull + 1;

            // ---- R before AR and W, so that nothing from this clock counts as older ----
            if (rvalid && rready) begin
                t = rt_p;
                chk(t < ar_h, "R beat without a request");
                if (t < ar_h) begin
                    chk(rid === r_id[t], "RID");
                    chk(rlast === (rt_n == r_len[t]), "RLAST position");
                    ok = legal(r_addr[t], r_len[t], r_size[t], r_bt[t]);
                    want = !ok ? SLVERR : (r_lock[t] && EX_N > 0 && legal_ex(r_addr[t], r_len[t], r_size[t], r_bt[t])) ? EXOKAY : OKAY;
                    chk(rresp === want, "RRESP");
                    if (rt_n == 0) r_d0[t] = rdata;
                    if (!ok) begin chk(rdata === 0, "data of a refused read"); c_err = c_err + 1; end
                    else begin
                        x = beat_addr(r_addr[t], r_len[t], r_size[t], r_bt[t], rt_n);
                        nn = 1 << r_size[t]; ok = 1; any_race = 0; any_new = 0;
                        for (i = x; i < x / nn * nn + nn; i = i + 1)
                            if (!hist_ok(i, rdata[8*(i % B) +: 8], r_tar[t])) ok = 0;
                        chk(ok, "read data");
                        if (any_race) c_race = c_race + 1;
                        if (any_new)  c_raced_new = c_raced_new + 1;
                    end
                    nbeats = nbeats + 1;
                    if (n_r == 0) t_r_first = cyc;
                    n_r = n_r + 1; t_r_last = cyc;
                    if (rt_n == r_len[t]) begin rt_n = 0; rt_p = rt_p + 1; r_tend[t] = cyc; end
                    else rt_n = rt_n + 1;
                end
            end

            // ---- B ----
            if (bvalid && bready) begin
                t = b_p;
                chk(t < aw_h && t < wt_p, "B before the address and all data were taken");
                if (t < aw_h && t < wt_p) begin
                    chk(bid === w_id[t], "BID");
                    ok = legal(w_addr[t], w_len[t], w_size[t], w_bt[t]);
                    if (!ok || w_badlast[t]) begin
                        chk(bresp === SLVERR, "BRESP of a refused write"); c_err = c_err + 1;
                        w_none[t] = !ok;
                    end else if (w_lock[t] && EX_N > 0) begin
                        j = w_id[t];
                        same = ev[j] && r_addr[e_txn[j]] == w_addr[t] && r_len[e_txn[j]] == w_len[t] && r_size[e_txn[j]] == w_size[t]
                               && legal_ex(w_addr[t], w_len[t], w_size[t], w_bt[t]);
                        mustnot = !same || e_def[j];
                        must    = same && !e_def[j] && !e_may[j] && !e_risk[j];
                        chk(bresp === EXOKAY || bresp === OKAY, "BRESP of an exclusive write");
                        if (mustnot) chk(bresp === OKAY, "exclusive write must fail but did not");
                        if (must)    chk(bresp === EXOKAY, "exclusive write must succeed but did not");
                        if (bresp === EXOKAY) c_exok = c_exok + 1; else c_exfail = c_exfail + 1;
                        if (same && e_def[j]) c_exbroken = c_exbroken + 1;
                        if (same && !e_def[j] && !e_may[j] && e_risk[j] && bresp === OKAY) c_evict = c_evict + 1;
                        w_none[t] = (bresp !== EXOKAY);
                    end else chk(bresp === OKAY, "BRESP");
                    w_resp[t] = bresp; w_done[t] = cyc;
                    if (w_lock[t] && EX_N > 0) ev[w_id[t]] = 0;
                    if (!w_none[t]) ex_conflicts(t);
                    if (n_b == 0) t_b_first = cyc;
                    n_b = n_b + 1; t_b_last = cyc;
                    b_p = b_p + 1;
                end
            end

            // ---- AR ----
            if (arvalid && arready) begin
                t = ar_h; r_tar[t] = cyc; ar_h = ar_h + 1;
                if (EX_N > 0 && r_lock[t] && legal_ex(r_addr[t], r_len[t], r_size[t], r_bt[t])) ex_arm(r_id[t], t);
                if (legal(r_addr[t], r_len[t], r_size[t], r_bt[t])) begin
                    c_type[r_bt[t]] = c_type[r_bt[t]] + 1; c_size[r_size[t]] = c_size[r_size[t]] + 1;
                    if (r_len[t] == 0) c_len1 = c_len1 + 1;
                    if (r_len[t] == 255) c_len256 = c_len256 + 1;
                    if (r_size[t] < SM) c_narrow = c_narrow + 1;
                    if (r_addr[t] % (1 << r_size[t]) != 0) c_unal = c_unal + 1;
                end
            end

            // ---- AW and W ----
            if (awvalid && awready) aw_h = aw_h + 1;
            if (wvalid && !(wt_p < aw_h)) c_wfirst = c_wfirst + 1;
            if (wvalid && wready) begin
                t = wt_p; bt_[bt_h % NB] = cyc; t_w_last = cyc;
                if (legal(w_addr[t], w_len[t], w_size[t], w_bt[t])) begin
                    x = beat_addr(w_addr[t], w_len[t], w_size[t], w_bt[t], wt_n);
                    for (i = 0; i < B; i = i + 1)
                        if (wstrb[i]) hist_add(x / B * B + i, wdata[8*i +: 8], t);
                end
                nbeats = nbeats + 1;
                bt_h = bt_h + 1;
                if (wt_n == w_len[t]) begin wt_n = 0; wt_p = wt_p + 1; end else wt_n = wt_n + 1;
            end

            // ---- drive: a new item only if the old one was taken ----
            if (!awvalid || awready) begin
                awvalid <= 0;
                if (aw_p < w_n && pct(p_aw)) begin
                    awvalid <= 1; awid <= w_id[aw_p]; awaddr <= w_addr[aw_p]; awlen <= w_len[aw_p]; awsize <= w_size[aw_p];
                    awburst <= w_bt[aw_p]; awlock <= w_lock[aw_p]; aw_p = aw_p + 1;
                end
            end
            if (!wvalid || wready) begin
                wvalid <= 0;
                if (bt_p < bt_n && pct(p_w)) begin
                    wvalid <= 1; wdata <= bd[bt_p % NB]; wstrb <= bs[bt_p % NB]; wlast <= bl[bt_p % NB]; bt_p = bt_p + 1;
                end
            end
            if (!arvalid || arready) begin
                arvalid <= 0;
                if (ar_p < r_n && pct(p_ar)) begin
                    arvalid <= 1; arid <= r_id[ar_p]; araddr <= r_addr[ar_p]; arlen <= r_len[ar_p]; arsize <= r_size[ar_p];
                    arburst <= r_bt[ar_p]; arlock <= r_lock[ar_p]; ar_p = ar_p + 1;
                end
            end
            bready <= pct(p_b);
            rready <= pct(p_r);
        end
    end

    // AXI allows no combinational path from an input to an output. Shake all inputs in
    // the middle of a clock: no output may move.
    wire [ID_W*2+DATA_W+9:0] outs = {awready, wready, arready, bvalid, rvalid, rlast, bresp, rresp, bid, rid, rdata};
    reg  [ID_W*2+DATA_W+9:0] outs0;
    reg  [7:0] sv;
    always @(negedge clk) if (rst_n && c_glitch < 2000 && cyc % 8 == 3) begin
        #1 outs0 = outs; sv = {awvalid, wvalid, arvalid, bready, rready, wlast, awlock, arlock};
        for (hold = 0; hold < 8; hold = hold + 1) begin
            {awvalid, wvalid, arvalid, bready, rready, wlast, awlock, arlock} = sv ^ (8'd1 << hold);
            awaddr = ~awaddr; araddr = ~araddr; wdata = ~wdata; wstrb = ~wstrb; awid = ~awid; arid = ~arid;
            awlen = ~awlen; arlen = ~arlen;
            #0.1 if (outs !== outs0) err("an output follows an input without a clock");
        end
        {awvalid, wvalid, arvalid, bready, rready, wlast, awlock, arlock} = sv;      // even number of flips
        c_glitch = c_glitch + 1; checks = checks + 1;
    end

    // ------------------------------------------------------------------ helpers for the tests
    task tick; @(negedge clk); endtask
    task speed(input integer aw, input integer w, input integer b, input integer ar, input integer r);
        begin p_aw = aw; p_w = w; p_b = b; p_ar = ar; p_r = r; end
    endtask
    task idle;                                   // wait until everything is answered
        integer n, last;
        begin
            n = 0; last = 0;
            while ((b_p < w_n || rt_p < r_n) && n < 20000) begin
                tick; n = n + 1;
                if (last != b_p + rt_p + bt_h + n_r) begin last = b_p + rt_p + bt_h + n_r; n = 0; end
            end
            if (n >= 20000) begin err("the bus is stuck"); $display("STOPPED"); $finish(0); end
            tick; tick;
        end
    endtask
    task reset;
        integer k;
        begin
            #1 rst_n = 0;
            w_n = b_p; r_n = rt_p;               // forget open bursts
            repeat (3) tick;
            chk(bvalid === 0 && rvalid === 0, "VALID must be low in reset");
            aw_p = w_n; aw_h = w_n; wt_p = w_n; wt_n = 0; bt_n = 0; bt_p = 0; bt_h = 0;
            ar_p = r_n; ar_h = r_n; rt_n = 0; n_r = 0; n_b = 0;
            for (k = 0; k < 16; k = k + 1) ev[k] = 0;
            #1 rst_n = 1;
            tick;
            chk(awready === 1 && arready === 1 && bvalid === 0 && rvalid === 0, "state after reset");
        end
    endtask
    task fill;                                   // known data everywhere
        integer a, n, k;
        begin
            speed(100, 100, 100, 100, 100);
            for (k = 0; k < MEM; k = k + 1) h_n[k] = 0;
            n = 4096 / B > 256 ? 256 : 4096 / B;
            for (a = 0; a < MEM; a = a + n * B) begin
                post_w(0, a, n - 1, SM, INCR, 0, 1, 0);
                while (bt_n - bt_h > NB / 2) tick;
            end
            idle;
        end
    endtask

    // ------------------------------------------------------------------ directed tests
    // Every size and type, every start offset, several lengths: write, then read back
    task t_shapes;
        integer s, ty, o, l, len, step, nb, room;
        begin
            speed(100, 100, 100, 100, 100);
            for (s = 0; s <= SM; s = s + 1) for (ty = 0; ty < 3; ty = ty + 1) begin
                nb = 1 << s; step = B > 32 ? B / 32 : 1;
                for (o = 0; o < 2 * B; o = o + ((ty == WRAP) ? nb : step))
                    for (l = 0; l < 7; l = l + 1) begin
                        case (l) 0: len = 0; 1: len = 1; 2: len = 2; 3: len = 3; 4: len = 7; 5: len = 15; default: len = 16 + rnd(20); endcase
                        if (legal(1024 + o, len, s, ty)) begin
                            post_w(rnd(IDS), 1024 + o, len, s, ty, 0, 1, 0);
                            post_w(rnd(IDS), 1024 + o, len, s, ty, 0, 0, 0);
                            idle;
                            post_r(rnd(IDS), 1024 + o, len, s, ty, 0);
                        end
                    end
            end
            // Every wrap start in the burst
            for (s = 0; s <= SM; s = s + 1) for (len = 1; len < 16; len = 2 * len + 1)
                for (o = 0; o <= len; o = o + 1) begin
                    post_w(rnd(IDS), 2048 + (o << s), len, s, WRAP, 0, 1, 0); idle;
                    post_r(rnd(IDS), 2048 + (o << s), len, s, WRAP, 0);
                    post_r(rnd(IDS), 2048, len, s, INCR, 0);
                end
            // Up to the last byte of a 4 KB block and of the memory, with the longest burst that fits
            for (s = 0; s <= SM; s = s + 1) for (o = 1; o <= 4; o = o + 1) for (l = 0; l < 2; l = l + 1) begin
                nb = 1 << s; room = (o == 4) ? 256 : o;
                if (room * nb > 4096) room = 4096 / nb;
                len = (l ? MEM : 4096) - room * nb;
                post_w(rnd(IDS), len, room - 1, s, INCR, 0, 1, 0); idle;
                post_r(rnd(IDS), len, room - 1, s, INCR, 0);
            end
            idle; check_mem;
        end
    endtask

    task t_refused;
        integer k, d;
        begin
            speed(100, 100, 100, 100, 100);
            for (k = 0; k < 14; k = k + 1) for (d = 0; d < 2; d = d + 1) begin : one
                reg [ADDR_W-1:0] a; integer len, s; reg [1:0] ty;
                a = 0; len = 3; s = SM; ty = INCR;
                case (k)
                    0:  a = MEM;                                      // first byte after the memory
                    1:  a = {1'b1, {(ADDR_W-1){1'b0}}};               // only the top address bit
                    2:  a = {ADDR_W{1'b1}} << 7;
                    3:  ty = RSVD;
                    4:  begin ty = FIXED; len = 16; end
                    5:  begin ty = WRAP; len = 0; end
                    6:  begin ty = WRAP; len = 2; end
                    7:  begin ty = WRAP; len = 31; end
                    8:  begin ty = WRAP; len = 17; end
                    9:  begin a = 4096 - B; len = 1; end              // crosses 4 KB by one beat
                    10: begin s = (SM < 7) ? SM + 1 : SM; if (SM == 7) ty = RSVD; end   // wider than the bus
                    11: begin a = 4096 - 255 * B; len = 255; if (B > 16) begin a = 0; end if (256 * B <= 4096 && a != 4096 - 255 * B) ty = RSVD; end
                    12: begin s = 1; a = 1; ty = WRAP; if (SM == 0) len = 5; end        // WRAP with an odd start
                    13: begin ty = FIXED; len = 255; end
                endcase
                if (legal(a, len, s, ty)) begin err("testbench: this burst was meant to be illegal"); end
                if (d == 0) begin post_w(k, a, len, s > SM ? SM : s, ty, 0, 1, 0); w_size[w_n-1] = s; end
                else post_r(k, a, len, s, ty, 0);
                post_w(1, 256, 0, SM, INCR, 0, 1, 0);                 // the next burst is served normally
                post_r(1, 256, 0, SM, INCR, 0);
            end
            // WLAST in the wrong place: reported, burst ends after AWLEN + 1 beats
            for (k = 0; k < 6; k = k + 1) for (d = 1; d <= 3; d = d + 1) begin
                post_w(2, 512, k + (d == 3), SM, INCR, 0, 1, d); post_w(3, 512, k, SM, INCR, 0, 1, 0);
            end
            // No strobes at all: OKAY and nothing changes
            post_w(3, 512, 7, SM, INCR, 0, 2, 0);
            idle;
            post_r(3, 512, 7, SM, INCR, 0);
            idle; check_mem;
        end
    endtask

    task ex_read(input integer id, input [ADDR_W-1:0] a, input integer len, input integer s);
        begin post_r(id, a, len, s, INCR, 1); idle; end
    endtask
    task ex_write(input integer id, input [ADDR_W-1:0] a, input integer len, input integer s, input [1:0] want_, input [60*8-1:0] what);
        begin
            post_w(id, a, len, s, INCR, 1, 1, 0); idle;
            chk(w_resp[w_n-1] === ((EX_N > 0) ? want_ : OKAY), what);
        end
    endtask
    task t_exclusive;
        integer k, s, len, m, other;
        begin
            speed(100, 100, 100, 100, 100);
            other = 1;
            // every legal shape
            for (s = 0; s <= SM; s = s + 1) for (len = 0; len < 16; len = 2 * len + 1) if (((len + 1) << s) <= 128) begin
                m = (len + 1) << s;
                ex_read(0, 1024 + 5 * m, len, s);  ex_write(0, 1024 + 5 * m, len, s, EXOKAY, "exclusive pair");
                ex_write(0, 1024 + 5 * m, len, s, OKAY, "a reservation counts only once");
                // a neighbour outside of the watched bytes does not disturb
                k = m > B ? m : B;
                ex_read(0, 1024 + 6 * k, len, s);
                post_w(other, 1024 + 5 * k, k / B - 1, SM, INCR, 0, 1, 0); post_w(other, 1024 + 7 * k, k / B - 1, SM, INCR, 0, 1, 0); idle;
                ex_write(0, 1024 + 6 * k, len, s, EXOKAY, "writes next to the reservation");
                // every single byte of it does
                for (k = 0; k < m; k = k + (m > 16 ? 5 : 1)) begin
                    ex_read(0, 1024 + 5 * m, len, s);
                    post_w((k & 1) ? 0 : other, 1024 + 5 * m + k, 0, 0, INCR, 0, 1, 0); idle;
                    ex_write(0, 1024 + 5 * m, len, s, OKAY, "write into the reservation");
                end
            end
            // same bus word but other byte: also broken, the monitor watches whole words
            if (B > 1) begin
                ex_read(0, 1024, 0, 0); post_w(other, 1024 + B - 1, 0, 0, INCR, 0, 1, 0); idle;
                ex_write(0, 1024, 0, 0, OKAY, "write into the same word");
            end
            // a write without strobes, a refused write and a failed exclusive write change nothing
            ex_read(0, 1024, 0, SM);
            post_w(other, 1024, 0, SM, INCR, 0, 2, 0); post_w(other, 1024 + MEM, 0, SM, INCR, 0, 1, 0);
            idle; ex_write(other, 1024, 0, SM, OKAY, "exclusive write without a read");
            ex_write(0, 1024, 0, SM, EXOKAY, "only real writes break a reservation");
            // different address, length or size
            ex_read(0, 1024, 1, SM);  ex_write(0, 1024 + 2 * B, 1, SM, OKAY, "other address");
            if (B < 128) begin
                ex_read(0, 1024, 1, SM);  ex_write(0, 1024, 0, SM, OKAY, "other length");
            end
            if (B > 1) begin ex_read(0, 1024, 0, SM);  ex_write(0, 1024, 1, SM - 1, OKAY, "same bytes, other size"); end
            // broken by a burst that touches it only with its last beat, and by an exclusive write
            ex_read(0, 1024, 0, SM); post_w(other, 1024 - 3 * B, 3, SM, INCR, 0, 1, 0); idle; ex_write(0, 1024, 0, SM, OKAY, "last beat of a burst");
            if (EX_N > 1) begin
                ex_read(0, 1024, 0, SM); ex_read(1, 1024, 0, SM);
                ex_write(1, 1024, 0, SM, EXOKAY, "two readers, first writer wins"); ex_write(0, 1024, 0, SM, OKAY, "two readers, second writer loses");
            end
            // a new exclusive read of the same ID replaces the old one
            ex_read(0, 1024, 0, SM); ex_read(0, 2048, 0, SM); ex_write(0, 2048, 0, SM, EXOKAY, "second reservation of an ID");
            ex_read(0, 1024, 0, SM); ex_read(0, 2048, 0, SM); ex_write(0, 1024, 0, SM, OKAY, "first reservation was replaced");
            // more readers than places: the first ones are given up, in turn
            m = (EX_N + 2 <= IDS) ? EX_N + 2 : IDS;
            if (EX_N > 0) begin
                for (k = 0; k < m; k = k + 1) ex_read(k, 1024 + 128 * k, 0, SM);
                for (k = m - 1; k >= 0; k = k - 1) begin
                    post_w(k, 1024 + 128 * k, 0, SM, INCR, 1, 1, 0); idle;
                    chk(w_resp[w_n-1] === (k >= m - EX_N ? EXOKAY : OKAY), "which reservation was given up");
                end
            end
            // not allowed as exclusive: normal read answer, the write fails
            post_r(0, 1024, 2, SM, INCR, 1); post_r(0, 1024, 0, SM, FIXED, 1); post_r(0, 1024 + B, 1, SM, INCR, 1);
            post_r(0, 0, 31, 0, INCR, 1); if (B >= 16) post_r(0, 0, 15, SM, INCR, 1);
            idle; ex_write(0, 1024, 2, SM, OKAY, "exclusive write of 3 beats");
            // exclusive read of a place outside: error, and the write too
            post_r(0, MEM, 0, SM, INCR, 1); idle; post_w(0, MEM, 0, SM, INCR, 1, 1, 0); idle;
            chk(w_resp[w_n-1] === SLVERR, "exclusive write outside of the memory");
            // no strobes: succeeds, and the reservation is still used up
            ex_read(0, 1024, 0, SM); post_w(0, 1024, 0, SM, INCR, 1, 2, 0); idle;
            chk(w_resp[w_n-1] === (EX_N > 0 ? EXOKAY : OKAY), "exclusive write without strobes");
            ex_write(0, 1024, 0, SM, OKAY, "used up by a write without strobes");
            idle; check_mem;
        end
    endtask

    // Exact number of clocks
    integer lat_r, lat_b;
    task t_speed;
        integer len, k, n, t0;
        begin
            speed(100, 100, 100, 100, 100); idle; repeat (4) tick;
            post_r(0, 0, 0, SM, INCR, 0); n_r = 0; idle; lat_r = t_r_first - r_tar[r_n-1];
            chk(lat_r == 4 + OUT_REG, "read latency");
            post_w(0, 0, 0, SM, INCR, 0, 1, 0); n_b = 0; idle; lat_b = t_b_first - t_w_last;
            chk(lat_b == 1, "write response latency");
            for (len = 0; len < 32; len = len * 2 + 1) begin
                n = 40; repeat (4) tick; n_r = 0; n_b = 0;
                for (k = 0; k < n; k = k + 1) begin
                    post_r(k, 0, len, SM, INCR, 0); post_w(k, 2048, len, SM, (len < 16) ? FIXED : INCR, 0, 1, 0);
                end
                t0 = bt_h; idle;
                chk(t_r_last - t_r_first == n * (len + 1) - 1, "reads must have no gap, also between bursts");
                chk(t_b_last - t_b_first == (n - 1) * (len + 1), "writes must have no gap, also between bursts");
            end
        end
    endtask

    // One channel stops completely: the other direction must go on, nothing gets lost
    task t_stuck;
        integer k, c, w0, r0;
        for (c = 0; c < 5; c = c + 1) begin
            speed(c == 0 ? 0 : 100, c == 1 ? 0 : 100, c == 2 ? 0 : 100, c == 3 ? 0 : 100, c == 4 ? 0 : 100);
            tick; tick; w0 = b_p; r0 = rt_p;
            for (k = 0; k < 30; k = k + 1) begin
                post_w(k, 1024, 3, SM, INCR, 0, 0, 0); post_r(k, 1024, 3, SM, INCR, 0);
            end
            repeat (400) tick;
            chk((c < 3) ? (b_p == w0 && rt_p == r_n) : (b_p == w_n && rt_p == r0), "reads and writes must not block each other");
            speed(100, 100, 100, 100, 100); idle;
        end
    endtask

    // ------------------------------------------------------------------ random traffic
    integer ag_st [0:15], ag_txn [0:15], ag_wait [0:15], ag_len [0:15], ag_size [0:15], ag_ok [0:15];
    reg [ADDR_W-1:0] ag_addr [0:15];
    integer ag_ids = 0;                          // IDs 0 .. ag_ids-1 belong to exclusive agents
    reg     ag_count = 0;                        // agents increment one counter
    task agents(input stop);                     // read exclusive, wait, write exclusive
        integer g, m; reg [31:0] v;
        for (g = 0; g < ag_ids; g = g + 1) case (ag_st[g])
            0: if (!stop && pct(20)) begin
                   ag_size[g] = ag_count ? (SM > 2 ? 2 : SM) : rnd(SM + 1);
                   ag_len[g] = ag_count ? 0 : (1 << rnd(5)) - 1;
                   while (((ag_len[g] + 1) << ag_size[g]) > 128) ag_len[g] = ag_len[g] / 2;
                   m = (ag_len[g] + 1) << ag_size[g];
                   ag_addr[g] = ag_count ? 512 : 512 + (rnd(256) / m) * m;
                   ag_txn[g] = r_n; ag_st[g] = 1;
                   post_r(g, ag_addr[g], ag_len[g], ag_size[g], INCR, 1);
               end
            1: if (r_tend[ag_txn[g]] >= 0) begin ag_wait[g] = pct(50) ? 0 : rnd(40); ag_st[g] = 2; end
            2: if (ag_wait[g] > 0) ag_wait[g] = ag_wait[g] - 1;
               else begin
                   if (!ag_count && pct(5)) ag_addr[g] = 512;          // sometimes another address
                   ag_txn[g] = w_n; ag_st[g] = 3;
                   m = bt_n % NB;
                   post_w(g, ag_addr[g], ag_len[g], ag_size[g], pct(50) && ag_len[g] > 0 ? WRAP : INCR, 1, ag_count ? 1 : 0, 0);
                   if (ag_count) begin
                       v = r_d0[r_n_of(g)] ; v = v + 1;
                       bd[m] = v;                                      // counter at 512, lane 0
                   end
               end
            3: if (w_done[ag_txn[g]] >= 0) begin
                   if (w_resp[ag_txn[g]] == EXOKAY) ag_ok[g] = ag_ok[g] + 1;
                   ag_st[g] = 0;
               end
        endcase
    endtask
    function integer r_n_of(input integer g);    // the exclusive read that belongs to agent g
        integer k;
        begin
            k = r_n - 1;
            while (!(r_lock[k] && r_id[k] == g)) k = k - 1;
            r_n_of = k;
        end
    endfunction

    task rnd_burst(input integer hot, output [ADDR_W-1:0] a, output integer len, output integer s, output [1:0] ty);
        integer n;
        begin
            n = 0; a = 0; len = 0; s = 0; ty = INCR;
            while (n == 0 || (!legal(a, len, s, ty) && !pct(3))) begin
                n = 1; ty = pct(3) ? RSVD : rnd(3);
                s = pct(50) ? SM : rnd(SM < 7 && pct(4) ? SM + 2 : SM + 1);
                case (rnd(6))
                    0: len = 0;  1: len = rnd(4);  2: len = (2 << rnd(4)) - 1;  3: len = rnd(16);
                    4: len = hot ? rnd(8) : rnd(256);  default: len = rnd(8);
                endcase
                case (hot)
                    1: a = 512 + rnd(256);
                    2: a = 4096 * (1 + rnd(MEM / 4096)) - 1 - rnd(300);
                    default: a = rnd(MEM);
                endcase
                if (pct(2)) a = a + MEM * (1 + rnd(1000));
                if (ty == WRAP) a = a >> s << s;
            end
        end
    endtask
    task random_run(input integer n, input integer hot, input integer d_w, input integer d_r);   // d: at most this many open bursts
        integer k, w0, len, s; reg [ADDR_W-1:0] a; reg [1:0] ty;
        begin
            k = 0;
            while (k < n) begin
                tick;
                if (w_n - b_p < d_w && bt_n - bt_h < 2000 && pct(60)) begin
                    rnd_burst(hot, a, len, s, ty);
                    post_w(ag_ids + rnd(IDS - ag_ids), a, len, s > SM ? SM : s, ty, pct(2), pct(50) ? 1 : 0, 0); w_size[w_n-1] = s; k = k + 1;
                end
                if (r_n - rt_p < d_r && pct(60)) begin
                    rnd_burst(hot, a, len, s, ty);
                    post_r(ag_ids + rnd(IDS - ag_ids), a, len, s, ty, 0); k = k + 1;
                end
                agents(0);
            end
            w0 = 0;
            while (w0 < 3000 && !(b_p == w_n && rt_p == r_n && agents_idle(0))) begin tick; agents(1); w0 = w0 + 1; end
            idle;
        end
    endtask
    function agents_idle(input integer dummy);
        integer g;
        begin agents_idle = 1; for (g = 0; g < ag_ids; g = g + 1) if (ag_st[g] != 0) agents_idle = 0; end
    endfunction

    // Several masters increment one counter with exclusive access. No increment may get lost.
    integer count_ok = 0, count_try = 0;
    task t_counter;
        integer k, sum, t0; reg [31:0] v0, v1, m;
        if (EX_N > 0) begin
            ag_ids = IDS > 4 ? 4 : IDS; ag_count = 1; speed(70, 70, 80, 70, 80);
            m = (SM == 0) ? 32'hFF : (SM == 1) ? 32'hFFFF : 32'hFFFFFFFF;
            post_w(0, 512, 0, SM, INCR, 0, 1, 0); idle; v0 = dut.u_ram.mem[512 / B];
            for (k = 0; k < 16; k = k + 1) begin ag_ok[k] = 0; ag_st[k] = 0; end
            t0 = w_n;
            for (k = 0; k < 4000; k = k + 1) begin tick; agents(0); end
            k = 0; while (!agents_idle(0) && k < 2000) begin tick; agents(1); k = k + 1; end
            idle; sum = 0; for (k = 0; k < 16; k = k + 1) sum = sum + ag_ok[k];
            v1 = dut.u_ram.mem[512 / B];
            count_ok = sum; count_try = w_n - t0;
            chk(((v1 - v0 - sum) & m) == 0, "atomic counter lost an increment");
            chk(sum > 100 && count_try > sum, "counter test: both success and failure wanted");
            ag_count = 0; ag_ids = 0;
        end
    endtask

    // ------------------------------------------------------------------ all tests
    integer z, z2, scale;
    task run;
        begin
            on = 1; scale = 4;
            if ($value$plusargs("scale=%d", scale)) ;
            for (z = 0; z < 8; z = z + 1) c_size[z] = 0;
            for (z = 0; z < 3; z = z + 1) c_type[z] = 0;
            for (z = 0; z < 16; z = z + 1) begin ag_st[z] = 0; ag_ok[z] = 0; end
            reset; fill;
            t_shapes; t_refused; t_exclusive; t_speed; t_stuck;
            for (z = 0; z < scale * 5; z = z + 1) begin
                case (z % 5)
                    0: speed(50, 70, 80, 50, 80);
                    1: speed(100, 100, 100, 100, 100);
                    2: speed(20, 100, 90, 80, 60);              // data far ahead of the address
                    3: speed(100, 60, 25, 100, 30);             // slow master, queues fill up
                    default: speed(1 + rnd(100), 20 + rnd(80), 5 + rnd(95), 1 + rnd(100), 20 + rnd(80));
                endcase
                ag_ids = (EX_N == 0) ? 0 : (z % 3 == 0) ? 0 : (z % 3 == 1) ? EX_N : EX_N + 2;
                if (ag_ids >= IDS) ag_ids = IDS - 1;
                random_run(300, (z % 7 == 6) ? 0 : (z % 4 == 3) ? 2 : 1, 1 + rnd(12), 1 + rnd(12));
                check_mem;
            end
            ag_ids = 0;
            t_counter;
            // reset at a random moment in traffic
            for (z2 = 0; z2 < 6; z2 = z2 + 1) begin
                speed(60, 80, 40, 80, 60);
                for (z = 0; z < 12; z = z + 1) begin
                    post_w(z, 1024 + 64 * z, rnd(16), SM, INCR, 0, 1, 0); post_r(z, 1024 + 64 * z, rnd(16), SM, INCR, z == 5);
                end
                repeat (3 + rnd(60)) tick;
                reset; fill;                    // the last writes were cut off, so start with new data
                ex_read(0, 1024, 0, SM); reset;
                ex_write(0, 1024, 0, SM, OKAY, "no reservation survives a reset");
                random_run(40, 1, 6, 6);
            end
            check_mem;
            // hard cases that must have happened
            chk(c_type[0] > 20 && c_type[1] > 20 && c_type[2] > 20, "coverage: burst types");
            for (z = 0; z <= SM; z = z + 1) chk(c_size[z] > 20, "coverage: sizes");
            chk(c_len1 > 20 && c_len256 > 0 | (B > 16), "coverage: lengths");
            chk((c_narrow > 20 && c_unal > 20) || SM == 0, "coverage: narrow and unaligned");
            chk(c_race > 20 && c_raced_new > 5, "coverage: reads that race with writes");
            chk(EX_N == 0 || (c_exok > 50 && c_exfail > 50 && c_exbroken > 5), "coverage: exclusive results");
            chk(EX_N == 0 || IDS <= EX_N + 1 || c_evict > 0, "coverage: lost places in the monitor");
            chk(c_err > 20 && c_wfirst > 20 && c_bfull > 20 && c_glitch > 500, "coverage: errors, data first, full queues");
            $display("  config %0d: %4d bit, %2d KB, %0d ID bits, %0d reservations, latency %0d | %0d writes, %0d reads, %0d beats | %0d racing reads | exclusive %0d ok %0d failed | counter %0d of %0d | %0d checks, %0d errors",
                     CFG, DATA_W, MEM / 1024, ID_W, EX_N, lat_r, b_p, rt_p, nbeats, c_race, c_exok, c_exfail, count_ok, count_try, checks, errors);
            on = 0;
        end
    endtask
endmodule
