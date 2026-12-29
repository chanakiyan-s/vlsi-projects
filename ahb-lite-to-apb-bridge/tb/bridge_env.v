`timescale 1ns/1ps
// =============================================================================
// Test environment for one configuration of the bridge.
//
//   * AHB master model: pipelined, takes commands from a queue, can cancel its
//     next transfer after an ERROR
//   * a second AHB slave, so that HREADY and HREADYOUT are not the same signal
//   * APB slave models with random waits, errors, and garbage whenever they
//     are not selected or not ready
//   * a reference model that predicts EVERY output on EVERY clock
//
// How the reference model stays independent: the RTL is a state machine. The
// model has none. When a transfer is accepted, it works out the PCLK edge numbers
// at which the transfer must start and finish:
//      start  = the first PCLK edge that is late enough, but not before the
//               previous transfer has finished
//      finish = start + 2 + wait states
// All bus outputs then follow by comparing edge numbers with the current one.
// =============================================================================
module bridge_env #(
    parameter ID = 0, NSLV = 4, SLV_AW = 12, LL = 0, POSTED = 1, TIMEOUT = 0
) ();
    localparam MW = SLV_AW + 2;                 // words in 16 windows, log2
    // ------------------------------------------------------------ clock and DUT
    reg run = 0, hclk = 0, hresetn = 0, pclken = 1;
    always #5 if (run) hclk = ~hclk;

    reg         hsel = 0, hwrite = 0, bwerr_clr = 0;
    reg  [31:0] haddr = 0, hwdata = 0, a_wd = 0;
    reg  [1:0]  htrans = 0;
    reg  [2:0]  hsize = 0;
    reg  [3:0]  hprot = 0;
    wire        hreadyout, hresp, penable, pwrite, bwerr;
    wire [31:0] hrdata, paddr, pwdata, bwerr_addr;
    wire [NSLV-1:0] psel;
    wire [3:0]  pstrb;
    wire [2:0]  pprot;
    reg  [NSLV-1:0] pready = 0, pslverr = 0;
    reg  [32*NSLV-1:0] prdata = 0;

    // the other slave on the AHB bus
    reg dsel = 0; integer ow = 0;
    wire hready = dsel ? hreadyout : (ow == 0);

    ahb_apb_bridge #(.NSLV(NSLV), .SLV_AW(SLV_AW), .LOW_LATENCY(LL), .POSTED(POSTED), .TIMEOUT(TIMEOUT)) dut (
        .hclk(hclk), .hresetn(hresetn), .pclken(pclken), .hsel(hsel), .haddr(haddr), .htrans(htrans),
        .hwrite(hwrite), .hsize(hsize), .hprot(hprot), .hwdata(hwdata), .hready(hready),
        .hreadyout(hreadyout), .hresp(hresp), .hrdata(hrdata),
        .psel(psel), .penable(penable), .paddr(paddr), .pwrite(pwrite), .pwdata(pwdata), .pstrb(pstrb),
        .pprot(pprot), .pready(pready), .prdata(prdata), .pslverr(pslverr),
        .bwerr(bwerr), .bwerr_addr(bwerr_addr), .bwerr_clr(bwerr_clr));

    ahb_lite_checker u_ahbchk (.hclk(hclk), .hresetn(hresetn), .hsel(hsel), .hready(hready), .hreadyout(hreadyout),
        .hresp(hresp), .hwrite(hwrite), .htrans(htrans), .hsize(hsize), .haddr(haddr), .hwdata(hwdata), .hrdata(hrdata));
    apb_checker #(.N(NSLV), .MAX_ACC(TIMEOUT)) u_apbchk (.hclk(hclk), .pclken(pclken), .presetn(hresetn), .psel(psel),
        .pready(pready), .penable(penable), .pwrite(pwrite), .paddr(paddr), .pwdata(pwdata), .pstrb(pstrb), .pprot(pprot));

    // ------------------------------------------------------------ knobs
    integer ratio = 1;          // HCLK per PCLK, 0 = random pclken
    integer max_w = 0;          // largest number of APB wait states
    integer p_err = 0;          // percent of APB transfers that fail
    integer p_hang = 0;         // percent of APB transfers that never get PREADY
    integer p_clr = 0;          // percent of clocks with bwerr_clr
    integer p_cancel = 50;      // percent of ERRORs after which the master cancels
    integer max_ow = 3;
    integer errors = 0, checks = 0, n_xfer = 0, n_apb = 0;
    reg quiet = 0;              // no garbage on unused signals, only for the waveform picture
    function [31:0] junk(input integer d); junk = quiet ? 32'd0 : $urandom; endfunction
    function integer pct(input integer p); pct = ($urandom % 100) < p; endfunction

    // ------------------------------------------------------------ PCLK enable
    integer phase = 0;
    always @(posedge hclk) begin
        phase <= (phase + 1 >= ratio) ? 0 : phase + 1;
        pclken <= (ratio == 0) ? ($urandom % 3 == 0) : (phase + 1 >= ratio);
        bwerr_clr <= pct(p_clr);
    end

    // ------------------------------------------------------------ AHB master
    // command = {hsel, htrans, hwrite, hsize, hprot, haddr, wdata}
    reg [74:0] cq [$];
    reg [74:0] c;
    reg drop = 0;               // the rest of a cancelled burst must not be sent
    always @(posedge hclk or negedge hresetn)
        if (!hresetn) begin htrans <= 0; hsel <= 0; dsel <= 0; ow <= 0; drop = 0; end
        else begin
            if (hready) begin
                dsel   <= hsel;
                ow     <= (!hsel && htrans[1]) ? $urandom % (max_ow + 1) : 0;
                hwdata <= (htrans[1] && hwrite) ? a_wd : junk(0);
            end else if (ow != 0) ow <= ow - 1;
            if (!hready && hresp && htrans != 0 && pct(p_cancel)) begin
                htrans <= 2'b00; drop = 1; cov[12] = cov[12] + 1;
            end else if (hready || (htrans == 2'b00 && !hresp && pct(50))) begin
                while (drop && cq.size() != 0) begin           // skip SEQ and BUSY
                    c = cq[0]; if (c[72]) c = cq.pop_front(); else drop = 0;
                end
                if (cq.size() != 0) begin
                    c = cq.pop_front(); drop = 0;
                    {hsel, htrans, hwrite, hsize, hprot, haddr, a_wd} <= c;
                end else begin
                    htrans <= 2'b00; haddr <= junk(0); hsel <= junk(0); hwrite <= junk(0); hsize <= junk(0) % 3;
                end
            end
        end

    // ------------------------------------------------------------ reference model
    reg [31:0] mem [0:(1<<MW)-1], shadow [0:(1<<MW)-1];
    // expected APB transfers, in order
    reg [31:0] q_addr [0:7], q_wd [0:7]; reg [3:0] q_strb [0:7]; reg [2:0] q_prot [0:7]; reg [3:0] q_idx [0:7];
    reg q_write [0:7], q_post [0:7], q_fail [0:7], q_slverr [0:7];
    integer q_wait [0:7], q_kl [0:7], q_kf [0:7], q_lcyc [0:7], q_fcyc [0:7];
    integer wp = 0, rp = 0, K = 0, cyc = 0, kf_prev = 0, h, w, i, j;
    // the transfer in its AHB data phase
    reg d_valid = 0, d_bad = 0, d_first = 0; integer d_q = 0, d_t = 0, d_n = 0;
    reg act, en, load_now, fin_now, e_rdy, e_resp, e_bw = 0; reg [31:0] e_rd, r_hold, e_bwa = 0, wm;
    reg [NSLV-1:0] e_sel; reg [106:0] hold; reg [72:0] pins;
    reg abad, awr; reg [3:0] ai; integer s_cnt = 0; reg s_rdy; integer si;
    integer last_wr = -1;
    // coverage
    localparam NCOV = 28;
    integer cov [0:NCOV-1];
    reg [8*34-1:0] cname [0:NCOV-1];

    task cmp(input [63:0] got, input [63:0] exp, input [8*20-1:0] what); begin
        checks = checks + 1;
        if (got !== exp) begin
            errors = errors + 1;
            if (errors < 6) $display("  ERROR %0s: got %0h, expected %0h (config %0d, t = %0t)", what, got, exp, ID, $time);
            if ($test$plusargs("stop")) $finish;
        end
    end endtask

    always @(posedge hclk or negedge hresetn)
        if (!hresetn) begin
            wp = 0; rp = 0; K = 0; kf_prev = 0; d_valid = 0; e_bw = 0; e_bwa = 0; pready <= 0; hold = 0; last_wr = -1;
        end else begin
            cyc = cyc + 1; h = rp % 8;
            if (d_valid && d_first && !d_bad) q_wd[d_q] = hwdata;
            d_first = 0;
            // ---- APB pins
            act = (rp != wp) && q_kl[h] <= K && K < q_kf[h];
            en  = act && q_kl[h] + 1 <= K;
            e_sel = act ? ({{(NSLV-1){1'b0}}, 1'b1} << q_idx[h]) : 0;
            cmp(psel, e_sel, "PSEL"); cmp(penable, en, "PENABLE");
            if (act) begin
                cmp(paddr, q_addr[h], "PADDR"); cmp({pwrite, pstrb, pprot}, {q_write[h], q_strb[h], q_prot[h]}, "PWRITE/PSTRB/PPROT");
                if (q_write[h]) cmp(pwdata, q_wd[h], "PWDATA");
            end else cmp({pwrite, pstrb, pprot, paddr[23:0], pwdata}, hold[63:0], "idle APB bus moved");
            hold = {pwrite, pstrb, pprot, paddr[23:0], pwdata};
            // ---- what happens at the end of this clock
            load_now = pclken && d_valid && !d_bad && q_kl[d_q] == K + 1;
            if (load_now) q_lcyc[d_q] = cyc;
            fin_now = act && pclken && q_kf[h] == K + 1;
            r_hold = 0;
            i = {q_idx[h], q_addr[h][SLV_AW-1:2]};
            if (fin_now) begin
                q_fcyc[h] = cyc;
                if (!q_fail[h]) begin
                    if (q_write[h]) begin
                        wm = {{8{q_strb[h][3]}}, {8{q_strb[h][2]}}, {8{q_strb[h][1]}}, {8{q_strb[h][0]}}};
                        shadow[i] = (shadow[i] & ~wm) | (q_wd[h] & wm);
                    end else begin r_hold = shadow[i]; if (LL == 0) q_wd[h] = shadow[i]; end
                end
            end
            // ---- AHB answer
            e_rdy = !d_valid; e_resp = 0; e_rd = 0;
            if (d_valid) begin
                if (d_bad) begin
                    e_resp = 1; e_rdy = (cyc == d_t + 2);
                end else if (q_post[d_q]) e_rdy = (LL != 0) ? load_now : (cyc == q_lcyc[d_q] + 1);
                else if (q_fail[d_q]) begin
                    e_resp = cyc == q_fcyc[d_q] + 1 || cyc == q_fcyc[d_q] + 2; e_rdy = (cyc == q_fcyc[d_q] + 2);
                end else begin
                    e_rdy = (LL != 0) ? (fin_now && h == d_q) : (cyc == q_fcyc[d_q] + 1);
                    if (e_rdy && !q_write[d_q]) e_rd = (LL != 0) ? r_hold : q_wd[d_q];
                end
            end
            cmp(hreadyout, e_rdy, "HREADYOUT"); cmp(hresp, e_resp, "HRESP"); cmp(hrdata, e_rd, "HRDATA");
            cmp(bwerr, e_bw, "bwerr"); if (e_bw) cmp(bwerr_addr, e_bwa, "bwerr_addr");
            if (e_rdy) d_valid = 0;
            // ---- posted write errors
            if (fin_now && q_fail[h] && q_post[h]) begin
                if (!e_bw || bwerr_clr) e_bwa = q_addr[h];
                cov[13] = cov[13] + 1; if (e_bw && !bwerr_clr) cov[14] = cov[14] + 1; if (bwerr_clr) cov[15] = cov[15] + 1;
                e_bw = 1;
            end else if (bwerr_clr) e_bw = 0;

            // ---- APB slaves (they use only the bus pins and the planned waits)
            if (psel != 0) begin
                si = 0; for (j = 0; j < NSLV; j = j + 1) if (psel[j]) si = j;
                if (pclken) begin
                    if (penable && (psel & pready) != 0) begin
                        n_apb = n_apb + 1;
                        if (pwrite && !pslverr[si]) for (j = 0; j < 4; j = j + 1)
                            if (pstrb[j]) mem[{si[3:0], paddr[SLV_AW-1:2]}][8*j +: 8] = pwdata[8*j +: 8];
                        s_rdy = 0;
                    end else begin
                        s_cnt = penable ? s_cnt - 1 : q_wait[h];
                        s_rdy = (s_cnt == 0);
                    end
                    // everything that is not valid is garbage
                    pready  <= (junk(0) & ~({{(NSLV-1){1'b0}}, 1'b1} << si)) | (s_rdy ? ({{(NSLV-1){1'b0}}, 1'b1} << si) : 0);
                    for (j = 0; j < NSLV; j = j + 1) begin
                        prdata[32*j +: 32] <= (j == si && s_rdy && !q_slverr[h] && !pwrite) ? mem[{si[3:0], paddr[SLV_AW-1:2]}] : junk(0);
                        pslverr[j] <= (j == si && s_rdy) ? q_slverr[h] : junk(0);
                    end
                end
            end else begin
                pready <= junk(0); pslverr <= junk(0); s_rdy = 0;
                for (j = 0; j < NSLV; j = j + 1) prdata[32*j +: 32] <= junk(0);
            end
            if (fin_now) begin
                cov[16 + (q_wait[h] > 2 ? 3 : q_wait[h])] = cov[16 + (q_wait[h] > 2 ? 3 : q_wait[h])] + 1;
                if (q_fail[h] && !q_slverr[h]) cov[20] = cov[20] + 1;
                rp = rp + 1;
            end

            // ---- a new AHB transfer: work out when it must run
            if (hready && hsel && htrans == 2'b01) cov[11] = cov[11] + 1;
            if (hready && hsel && htrans[1]) begin
                n_xfer = n_xfer + 1;
                ai   = haddr >> SLV_AW;
                abad = (ai >= NSLV) || (hsize >= 3) || ((haddr % (1 << hsize)) != 0);
                d_valid = 1; d_first = 1; d_bad = abad; d_t = cyc;
                if (ai >= NSLV) cov[8] = cov[8] + 1; else if (hsize >= 3) cov[9] = cov[9] + 1; else if (abad) cov[10] = cov[10] + 1;
                else begin
                    w = wp % 8; d_q = w; wp = wp + 1;
                    q_addr[w] = haddr - haddr % 4; q_write[w] = hwrite; q_idx[w] = ai;
                    q_strb[w] = 0;
                    if (hwrite) for (j = 0; j < (1 << hsize); j = j + 1) q_strb[w][haddr[1:0] + j] = 1;
                    q_prot[w] = {!hprot[0], 1'b0, hprot[1]};
                    q_post[w] = (POSTED != 0) && hwrite && hprot[2];
                    q_slverr[w] = pct(p_err);
                    q_wait[w] = (TIMEOUT > 0 && pct(p_hang)) ? 100000 : $urandom % (max_w + 1);
                    q_fail[w] = q_slverr[w] || (TIMEOUT > 0 && q_wait[w] >= TIMEOUT);
                    if (TIMEOUT > 0 && q_wait[w] >= TIMEOUT) q_slverr[w] = 0;
                    // first usable PCLK edge: this clock for a fast read, else the next clock
                    q_kl[w] = K + 1 + ((LL != 0 && !hwrite) ? 0 : pclken);
                    if (q_kl[w] < kf_prev) begin q_kl[w] = kf_prev; cov[21] = cov[21] + 1; end
                    q_kf[w] = q_kl[w] + ((TIMEOUT > 0 && q_wait[w] >= TIMEOUT) ? 1 + TIMEOUT : 2 + q_wait[w]);
                    if (q_kl[w] == kf_prev) cov[22] = cov[22] + 1;
                    kf_prev = q_kf[w];
                    q_lcyc[w] = -9; q_fcyc[w] = -9;
                    // coverage
                    cov[hwrite ? (q_post[w] ? 7 : 6) : 5] = cov[hwrite ? (q_post[w] ? 7 : 6) : 5] + 1;
                    cov[hsize == 0 ? haddr[1:0] : 4] = cov[hsize == 0 ? haddr[1:0] : 4] + 1;
                    if (hsize == 1) cov[haddr[1] ? 24 : 23] = cov[haddr[1] ? 24 : 23] + 1;
                    if (!hwrite && last_wr == haddr[31:2] && rp != wp - 1) cov[25] = cov[25] + 1;
                    last_wr = q_post[w] ? haddr[31:2] : -1;
                    if (ai == NSLV - 1) cov[26] = cov[26] + 1;
                    if (htrans == 2'b11) cov[27] = cov[27] + 1;
                end
            end
            if (pclken) K = K + 1;
        end

    // ------------------------------------------------------------ commands
    task cmd(input sel, input [1:0] tr, input wr, input [2:0] sz, input [3:0] pr, input [31:0] a, input [31:0] d);
        cq.push_back({sel, tr, wr, sz, pr, a, d});
    endtask
    localparam [31:0] BASE = 32'h4000_0000;
    function [31:0] sa(input integer s, input integer off); sa = BASE + (s << SLV_AW) + off; endfunction
    task write(input [31:0] a, input [2:0] sz, input [31:0] d, input buf_ok); cmd(1, 2, 1, sz, {1'b0, buf_ok, 2'b11}, a, d); endtask
    task read (input [31:0] a, input [2:0] sz); cmd(1, 2, 0, sz, 4'b0011, a, 0); endtask
    task drain; begin
        @(negedge hclk);
        while (cq.size() != 0 || htrans != 0 || d_valid || rp != wp || !hready) @(negedge hclk);
        repeat (3) @(negedge hclk);
    end endtask
    task reset; begin
        hresetn = 0; cq.delete(); repeat (3) @(negedge hclk); hresetn = 1; repeat (2) @(negedge hclk);
    end endtask

    // random traffic: single transfers and INCR bursts with BUSY, idles, the other slave
    task random_traffic(input integer n, input integer p_idle, input integer p_other, input integer p_bad, input integer p_buf);
        integer k, b, len, s; reg [31:0] a; reg [2:0] sz; reg wr, sl; reg [3:0] pr;
        for (k = 0; k < n; k = k + len) begin
            while (cq.size() > 12) @(negedge hclk);
            len = pct(30) ? 2 + $urandom % 7 : 1;
            s = pct(p_bad) ? $urandom % 16 : $urandom % NSLV;
            sz = pct(p_bad) ? $urandom % 8 : $urandom % 3;
            a = {$urandom} << (SLV_AW + 4);
            a = a + (s << SLV_AW) + (pct(60) ? $urandom % 16 : $urandom % ((1 << SLV_AW) - 64));
            if (!pct(p_bad)) a = a & ~((32'd1 << sz) - 1);
            wr = $urandom; sl = !pct(p_other); pr = $urandom; pr[2] = pct(p_buf);
            for (b = 0; b < len; b = b + 1) begin
                if (b != 0 && pct(15)) cmd(sl, 1, wr, sz, pr, a, 0);
                cmd(sl, b == 0 ? 2 : 3, wr, sz, pr, a, $urandom);
                a = a + (32'd1 << sz);
            end
            if (pct(p_idle)) repeat ($urandom % 6) cmd($urandom, 0, $urandom, $urandom % 3, $urandom, $urandom, 0);
        end
    endtask

    // clocks per transfer in a long back-to-back stream, and wait states of one alone
    integer m_t0, m_n; integer waits;
    task measure(input wr, input buf_ok, output integer single, output integer x100); integer k; begin
        drain; while (phase != 0) @(negedge hclk);     // start in a fixed PCLK phase
        if (wr) write(sa(0, 0), 2, 5, buf_ok); else read(sa(0, 0), 2);
        @(posedge hclk); while (!(htrans[1] && hready)) @(posedge hclk);
        single = 0; @(posedge hclk); while (!hready) begin single = single + 1; @(posedge hclk); end
        drain;
        for (k = 0; k < 120; k = k + 1) if (wr) write(sa(0, 4*(k%16)), 2, k, buf_ok); else read(sa(0, 4*(k%16)), 2);
        m_n = 0;
        while (m_n < 20) begin @(posedge hclk); if (hready && htrans[1]) m_n = m_n + 1; end
        m_t0 = cyc;
        while (m_n < 120) begin @(posedge hclk); if (hready && htrans[1]) m_n = m_n + 1; end
        x100 = cyc - m_t0;                              // 100 transfers
        drain;
    end endtask

    integer k0;
    initial begin
        for (k0 = 0; k0 < NCOV; k0 = k0 + 1) cov[k0] = 0;
        for (k0 = 0; k0 < (1 << MW); k0 = k0 + 1) begin mem[k0] = $urandom; shadow[k0] = mem[k0]; end
        cname[0] = "byte lane 0"; cname[1] = "byte lane 1"; cname[2] = "byte lane 2"; cname[3] = "byte lane 3"; cname[4] = "halfword or word";
        cname[5] = "read"; cname[6] = "non-posted write"; cname[7] = "posted write"; cname[8] = "no slave at address"; cname[9] = "HSIZE too large";
        cname[10] = "misaligned"; cname[11] = "BUSY"; cname[12] = "cancel after ERROR"; cname[13] = "posted write error";
        cname[14] = "second error while bwerr is set"; cname[15] = "error and clear in one clock"; cname[16] = "0 APB waits"; cname[17] = "1 APB wait";
        cname[18] = "2 APB waits"; cname[19] = "3 or more APB waits"; cname[20] = "timeout"; cname[21] = "transfer queued behind another";
        cname[22] = "back-to-back on APB"; cname[23] = "lower halfword"; cname[24] = "upper halfword"; cname[25] = "read right behind a posted write";
        cname[26] = "highest slave"; cname[27] = "SEQ";
    end
endmodule
