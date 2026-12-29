// One DMA with memory model, bus checker, stream source and sink, and an
// independent byte-by-byte reference model. run_all() does every test.
`timescale 1ns/1ps
module dma_env #(
    parameter DATA_W = 64, parameter MAX_BURST = 16, parameter FIFO_AW = 6,
    parameter MAX_OUT = 4, parameter Q_AW = 2, parameter LEN_W = 24,
    parameter [31:0] BASE = 32'h1000_0000,
    parameter N_RAND = 400
)(input wire clk);
    localparam B = DATA_W / 8, QD = 1 << Q_AW, HALF = 32768, BLK = MAX_BURST * B;
    // register addresses
    localparam CTRL = 0, STAT = 4, ADDR = 8, LEN = 12, CPL = 16, CONFIG = 64, S = 32;

    reg on = 0, rst_n = 0;
    wire ck = clk & on;                         // idle environments cost no time

    // ------------------------------------------------------------------ wires
    reg         lawv = 0, lwv = 0, lbr = 0, larv = 0, lrr = 0;
    reg  [6:0]  lawa = 0, lara = 0;
    reg  [31:0] lwd = 0;
    reg  [3:0]  lws = 0;
    wire        lawr, lwr, lbv, larr, lrv;
    wire [1:0]  lbresp, lrresp;
    wire [31:0] lrd;
    wire arv, arr, rv, rr, rl, awv, awr, wv, wr, wl, bv, br;
    wire [31:0] ara, awa;
    wire [7:0]  arl, awl;
    wire [2:0]  ars, aws;
    wire [1:0]  arb, awb, rresp, bresp;
    wire [DATA_W-1:0] rd, wd;
    wire [B-1:0]      ws;
    wire irq0, irq1;
    // stream out and in
    wire mv, ml, mu, sr;
    wire [DATA_W-1:0] md;
    wire [B-1:0]      mk;
    reg  mr = 0;
    reg  xv = 0, xl = 0, xu = 0;                // stream source
    reg  [DATA_W-1:0] xd = 0;
    reg  [B-1:0]      xk = 0;
    reg  loop = 0;                              // connect the stream output to the input
    wire              sv = loop ? mv : xv;
    wire [DATA_W-1:0] sd = loop ? md : xd;
    wire [B-1:0]      sk = loop ? mk : xk;
    wire              sl = loop ? ml : xl;
    wire              su = loop ? mu : xu;
    wire              mrdy = loop ? sr : mr;

    axi_dma #(.ADDR_W(32), .DATA_W(DATA_W), .LEN_W(LEN_W), .MAX_BURST(MAX_BURST), .FIFO_AW(FIFO_AW),
              .MAX_OUT(MAX_OUT), .Q_AW(Q_AW)) dut (
        .aclk(ck), .aresetn(rst_n), .irq_mm2s(irq0), .irq_s2mm(irq1),
        .s_axil_awvalid(lawv), .s_axil_awready(lawr), .s_axil_awaddr(lawa),
        .s_axil_wvalid(lwv), .s_axil_wready(lwr), .s_axil_wdata(lwd), .s_axil_wstrb(lws),
        .s_axil_bvalid(lbv), .s_axil_bready(lbr), .s_axil_bresp(lbresp),
        .s_axil_arvalid(larv), .s_axil_arready(larr), .s_axil_araddr(lara),
        .s_axil_rvalid(lrv), .s_axil_rready(lrr), .s_axil_rdata(lrd), .s_axil_rresp(lrresp),
        .m_axi_arvalid(arv), .m_axi_arready(arr), .m_axi_araddr(ara), .m_axi_arlen(arl),
        .m_axi_arsize(ars), .m_axi_arburst(arb), .m_axi_arcache(), .m_axi_arprot(),
        .m_axi_rvalid(rv), .m_axi_rready(rr), .m_axi_rdata(rd), .m_axi_rresp(rresp), .m_axi_rlast(rl),
        .m_axi_awvalid(awv), .m_axi_awready(awr), .m_axi_awaddr(awa), .m_axi_awlen(awl),
        .m_axi_awsize(aws), .m_axi_awburst(awb), .m_axi_awcache(), .m_axi_awprot(),
        .m_axi_wvalid(wv), .m_axi_wready(wr), .m_axi_wdata(wd), .m_axi_wstrb(ws), .m_axi_wlast(wl),
        .m_axi_bvalid(bv), .m_axi_bready(br), .m_axi_bresp(bresp),
        .m_axis_tvalid(mv), .m_axis_tready(mrdy), .m_axis_tdata(md), .m_axis_tkeep(mk),
        .m_axis_tlast(ml), .m_axis_tuser(mu),
        .s_axis_tvalid(sv), .s_axis_tready(sr), .s_axis_tdata(sd), .s_axis_tkeep(sk),
        .s_axis_tlast(sl), .s_axis_tuser(su));

    axi_mem #(DATA_W, BASE) m (ck, rst_n, arv, arr, ara, arl, rv, rr, rd, rresp, rl,
        awv, awr, awa, awl, wv, wr, wd, ws, wl, bv, br, bresp);
    axi_checker #(DATA_W, MAX_BURST, MAX_OUT) bus (ck, rst_n, arv, arr, ara, arl, ars, arb, rv, rr, rl,
        awv, awr, awa, awl, aws, awb, wv, wr, wd, ws, wl, bv, br, mv, mrdy, md, mk, ml, mu);

    // ------------------------------------------------------------- bookkeeping
    integer checks = 0, errors = 0, n_mm = 0, n_s2 = 0;
    integer c_unal = 0, c_merge = 0, c_split = 0, c_zero = 0, c_rerr = 0, c_werr = 0, c_kerr = 0,
            c_user = 0, c_qfull = 0, c_short = 0, c_perr = 0;
    longint mm_bytes = 0, s2_bytes = 0;
    task chk(input ok, input [48*8-1:0] what);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                if (errors < 20) $display("  ERROR %0s (t = %0t)", what, $time);
            end
        end
    endtask
    function pct(input integer p);
        pct = ($urandom_range(99) < p);
    endfunction

    // -------------------------------------------------------- reference model
    reg [7:0] gold [0:65535];                   // what the memory must become
    integer   exp_ar = 0, exp_aw = 0, exp_strb = 0;
    // MM2S: commands in order
    integer   ga[$], gl[$], ge[$];
    reg [28:0] xc0[$], xc1[$];                  // expected completions
    integer   xa1[$];                           // address of the buffer of each completion
    integer   gpos = 0, gperr = 0;
    // S2MM: commands in order
    integer   ta[$], tl[$];
    integer   tcur = 0, taddr, tlen, tbeat, tbytes, tker, thi;

    function touches(input integer a0, a1, lo, hi);     // a word in [a0, a1] is in [lo, hi)
        integer w;
        begin
            touches = 0;
            for (w = (a0 / B) * B; w <= a1; w = w + B) if (w >= lo && w < hi) touches = 1;
        end
    endfunction

    integer i0, n0, lst0;
    reg     bad0;
    always @(posedge ck) if (rst_n && mv && mrdy) begin
        if (ga.size() == 0) chk(0, "stream beat without a command");
        else begin
            n0 = gl[0] - gpos; if (n0 > B) n0 = B;
            bad0 = 0;
            for (i0 = 0; i0 < B; i0 = i0 + 1) begin
                if (mk[i0] !== (i0 < n0)) bad0 = 1;
                if (i0 < n0 && md[8*i0 +: 8] !== gold[(ga[0] + gpos + i0) & 65535]) bad0 = 1;
            end
            checks = checks + n0;
            if (bad0) chk(0, "stream data or TKEEP");
            gpos = gpos + n0; mm_bytes = mm_bytes + n0;
            lst0 = (gpos == gl[0]);
            if (lst0) gperr = gperr | touches(ga[0], ga[0] + gl[0] - 1, m.rerr_lo, m.rerr_hi);
            chk(ml === (lst0 && ge[0]), "TLAST");
            if (ml) begin chk(mu === gperr[0], "TUSER"); c_perr = c_perr + gperr; end
            if (lst0) begin
                if (ge[0]) gperr = 0;
                gpos = 0;
                n0 = ga.pop_front(); n0 = gl.pop_front(); n0 = ge.pop_front();
            end
        end
    end

    integer i1, n1;
    reg     fin1;
    always @(posedge ck) if (rst_n && sv && sr) begin
        if (!tcur) begin
            if (ta.size() == 0) chk(0, "stream accepted without a buffer");
            else begin
                taddr = ta.pop_front(); tlen = tl.pop_front();
                tcur = 1; tbeat = 0; tbytes = 0; tker = 0;
            end
        end
        n1 = 0;
        thi = taddr + tbeat * B;                // highest address of this transfer so far
        for (i1 = 0; i1 < B; i1 = i1 + 1) if (sk[i1]) begin
            thi = taddr + tbeat * B + i1;
            gold[thi & 65535] = sd[8*i1 +: 8];
            n1 = n1 + 1;
        end
        // a legal beat has its n1 bytes at the bottom, and only the last one may be short
        if (sk != ((n1 == B) ? {B{1'b1}} : ((1 << n1) - 1)) || (!sl && n1 != B)) tker = 1;
        if (sl && n1 == 0) c_zero = c_zero + 1;
        tbytes = tbytes + n1; s2_bytes = s2_bytes + n1; exp_strb = exp_strb + n1;
        tbeat = tbeat + 1;
        fin1 = sl || (tbeat * B == tlen);
        if (fin1) begin
            tcur = 0;
            exp_aw = exp_aw + thi / BLK - taddr / BLK + 1;
            xa1.push_back(taddr);
            xc1.push_back({sl && su, tker[0], touches(taddr, thi, m.werr_lo, m.werr_hi), sl, 1'b1, 24'(tbytes)});
            if (!sl) c_split = c_split + 1;
            if (sl && tbytes < tlen) c_short = c_short + 1;
        end
    end

    // ---------------------------------------------------------- source and sink
    reg [DATA_W+B+1:0] sq[$];                   // beats to send {user, last, keep, data}
    integer p_src = 0, p_snk = 0;               // stall probabilities
    reg     src_rand = 0, hold_snk = 0;
    integer max_pkt = 100;
    reg     holes = 0;                          // sometimes send an illegal TKEEP
    task send_packet(input integer n, input u); // n bytes
        integer k, q;
        reg [B-1:0] kp;
        reg [DATA_W-1:0] dd;
        begin
            k = n;
            q = 0;
            while (!q) begin
                for (q = 0; q < B; q = q + 4) dd[8*q +: 32] = $urandom;
                kp = (k >= B) ? {B{1'b1}} : ((1 << k) - 1);
                q = (k <= B);
                if (holes && pct(5)) kp = $urandom;
                sq.push_back({u, q[0], kp, dd});
                k = k - B;
            end
        end
    endtask
    always @(posedge ck) begin
        if (!rst_n) begin xv <= 0; mr <= 0; end
        else begin
            mr <= !hold_snk && !pct(p_snk);
            if (src_rand && sq.size() < 4)
                send_packet(pct(5) ? 0 : pct(30) ? $urandom_range(3*B) : $urandom_range(max_pkt), pct(20));
            if (!xv || (sr && !loop)) begin
                xv <= 0; xd <= {DATA_W{1'bx}}; xk <= {B{1'bx}}; xl <= 1'bx; xu <= 1'bx;
                if (sq.size() != 0 && !pct(p_src)) begin
                    {xu, xl, xk, xd} <= sq.pop_front();
                    xv <= 1;
                end
            end
        end
    end

    // -------------------------------------------------------------- the "CPU"
    reg [1:0] resp;
    task wr_strb(input integer a, input [31:0] d, input [3:0] st);
        integer da, dw;
        reg ha, hw;
        begin
            da = $urandom_range(2); dw = $urandom_range(2); ha = 0; hw = 0;
            while (!ha || !hw) begin
                lawv <= !ha && da == 0; lawa <= a;
                lwv  <= !hw && dw == 0; lwd <= d; lws <= st;
                @(posedge ck);
                if (lawv && lawr) ha = 1;
                if (lwv && lwr)   hw = 1;
                if (da > 0) da = da - 1;
                if (dw > 0) dw = dw - 1;
                lawv <= lawv && !lawr; lwv <= lwv && !lwr;
                @(negedge ck);
                if (ha) lawv <= 0;
                if (hw) lwv <= 0;
            end
            lbr <= 1; @(posedge ck);
            while (!lbv) @(posedge ck);
            resp = lbresp; lbr <= 0;
        end
    endtask
    task wr32(input integer a, input [31:0] d);
        begin wr_strb(a, d, 4'hF); chk(resp == 0, "register write response"); end
    endtask
    task rd32(input integer a, output [31:0] d);
        begin
            larv <= 1; lara <= a; @(posedge ck);
            while (!larr) @(posedge ck);
            larv <= 0;
            repeat ($urandom_range(2)) @(posedge ck);
            lrr <= 1; @(posedge ck);
            while (!lrv) @(posedge ck);
            d = lrd; resp = lrresp; lrr <= 0;
        end
    endtask
    reg [31:0] v;
    // a is an offset in the 64 KB memory
    task mm2s(input integer a, input integer n, input eop);
        begin
            ga.push_back(a); gl.push_back(n); ge.push_back(eop);
            xc0.push_back({2'b00, touches(a, a + n - 1, m.rerr_lo, m.rerr_hi), eop, 1'b1, n[23:0]});
            exp_ar = exp_ar + (a + n - 1) / BLK - a / BLK + 1;
            if (a % B) c_unal = c_unal + 1;
            if (!eop) c_merge = c_merge + 1;
            n_mm = n_mm + 1;
            wr32(ADDR, BASE + a);
            wr32(LEN, {eop, n[30:0]});
        end
    endtask
    task s2mm(input integer a, input integer n);
        begin
            ta.push_back(a); tl.push_back(n);
            if (a % B) c_unal = c_unal + 1;
            n_s2 = n_s2 + 1;
            wr32(S + ADDR, BASE + a);
            wr32(S + LEN, n);
        end
    endtask
    // read one completion and compare. For S2MM the data must be in memory by now.
    reg [28:0] xc;
    task completion(input ch);
        integer a, k;
        begin
            rd32(ch ? S + CPL : CPL, v);
            chk(v[24], "completion valid");
            if (ch) begin
                if (xc1.size() == 0) chk(0, "unexpected S2MM completion");
                else begin
                    xc = xc1.pop_front(); a = xa1.pop_front();
                    if (xc[27]) begin xc[23:0] = 0; v[23:0] = 0; end    // length is not reliable then
                    chk(v == {3'd0, xc}, "S2MM completion");
                    checks = checks + xc[23:0];
                    for (k = 0; k < xc[23:0]; k = k + 1)
                        if (m.mem[(a+k) & 65535] !== gold[(a+k) & 65535]) chk(0, "data must be written before the completion");
                    c_werr = c_werr + xc[26]; c_kerr = c_kerr + xc[27]; c_user = c_user + xc[28];
                end
            end else if (xc0.size() == 0) chk(0, "unexpected MM2S completion");
            else begin
                xc = xc0.pop_front();
                chk(v == {3'd0, xc}, "MM2S completion");
                c_rerr = c_rerr + xc[26];
            end
        end
    endtask
    task wait_cpl(input ch, input integer n);       // take n completions
        integer k;
        for (k = 0; k < n; k = k + 1) begin
            rd32(ch ? S + STAT : STAT, v);
            while (!v[2]) rd32(ch ? S + STAT : STAT, v);
            completion(ch);
        end
    endtask
    task compare_memory;
        integer k, bad;
        begin
            bad = 0;
            for (k = 0; k < 65536; k = k + 1) if (m.mem[k] !== gold[k]) bad = bad + 1;
            checks = checks + 65535;
            if (bad) $display("  ERROR %0d wrong bytes in memory", bad);
            chk(bad == 0, "memory image");
        end
    endtask
    task fill_memory;
        integer k;
        for (k = 0; k < 65536; k = k + 1) begin m.mem[k] = $urandom; gold[k] = m.mem[k]; end
    endtask
    // everything finished, nothing left over
    task all_quiet;
        begin
            repeat (20) @(posedge ck);
            chk(ga.size() == 0 && xc0.size() == 0 && xc1.size() == 0 && ta.size() == 0 && !tcur, "model has work left");
            rd32(STAT, v);     chk(v == ((QD << 8) | 32'h3), "MM2S status at rest");
            rd32(S + STAT, v); chk(v == ((QD << 8) | 32'h3), "S2MM status at rest");
            chk(m.n_ar == exp_ar, "number of read bursts");
            chk(m.n_aw == exp_aw, "number of write bursts");
            chk(m.n_strb == exp_strb, "number of written bytes");
            chk(!irq0 && !irq1, "interrupts at rest");
            compare_memory;
        end
    endtask
    task speeds(input integer sar, sr_, saw, sw, sb, lr, lb, src, snk);
        begin
            m.s_ar = sar; m.s_r = sr_; m.s_aw = saw; m.s_w = sw; m.s_b = sb;
            m.lat_r = lr; m.lat_b = lb; p_src = src; p_snk = snk;
        end
    endtask
    task reset;
        begin
            rst_n <= 0;
            lawv <= 0; lwv <= 0; lbr <= 0; larv <= 0; lrr <= 0;
            repeat (3) @(posedge ck);
            #1 chk({arv, awv, wv, mv, lbv, lrv, irq0, irq1} === 8'd0 && sr === 1'b0, "outputs in reset");
            ga.delete(); gl.delete(); ge.delete(); xc0.delete(); xc1.delete(); xa1.delete();
            ta.delete(); tl.delete(); sq.delete(); gpos = 0; gperr = 0; tcur = 0;
            m.n_ar = 0; m.n_aw = 0; m.n_strb = 0; exp_ar = 0; exp_aw = 0; exp_strb = 0;
            @(posedge ck) rst_n <= 1;
            @(posedge ck);
        end
    endtask

    // ================================================================== tests
    integer i, j, k, a, n, t0, t1, done0, done1, sent0, sent1, inq0, inq1, w0, snap;
    reg [31:0] v2;

    task t_registers;
        begin
            rd32(CONFIG, v);   chk(v == ((Q_AW << 20) | (MAX_BURST << 8) | B), "CONFIG");
            rd32(CTRL, v);     chk(v == 0, "CTRL after reset");
            rd32(STAT, v);     chk(v == ((QD << 8) | 3), "STATUS after reset");
            rd32(CPL, v);      chk(v == 0, "empty completion");
            wr32(ADDR, 32'hDEADBEEF);     wr32(S + ADDR, 32'h12345678);
            rd32(ADDR, v);     chk(v == 32'hDEADBEEF, "MM2S address");
            rd32(S + ADDR, v); chk(v == 32'h12345678, "S2MM address");
            wr32(CTRL, 32'hFFFFFFFE);  rd32(CTRL, v); chk(v == 32'hF06, "CTRL bits");
            wr32(CTRL, 0);
            wr_strb(ADDR, 0, 4'b0111); chk(resp == 2, "partial write is refused");
            rd32(ADDR, v);     chk(v == 32'hDEADBEEF, "partial write has no effect");
            for (i = 0; i < 128; i = i + 1) begin
                rd32(i, v);
                chk((resp == 0) == (i == 64 || (i % 4 == 0 && i < 64 && (i % 32) <= 16)), "read response");
                if (i != LEN && i != S + LEN) begin         // see t_illegal for these
                    wr_strb(i, 0, 4'hF);
                    chk((resp == 0) == (i % 4 == 0 && i < 64 && (i % 32) < 16), "write response");
                end
            end
        end
    endtask

    // Every start position with every length around the word size
    task t_alignment;
        begin
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            for (i = 0; i < B; i = i + 1)
                for (n = 1; n <= 3*B + 1; n = n + 1) begin
                    mm2s(1024 + 64*n + i, n, 1); wait_cpl(0, 1);
                end
            for (i = 0; i < B; i = i + 1)
                for (n = 0; n <= 3*B; n = n + 1) begin
                    send_packet(n, 0);
                    s2mm(HALF + 256*n + i, 3*B); wait_cpl(1, 1);
                end
            all_quiet;
        end
    endtask

    // Around the 4 KB boundaries, and the last bytes of the address space
    task t_boundary;
        begin
            for (i = -2*B; i <= B; i = i + 1) begin
                mm2s(4096 + i, 2*B, 1);
                mm2s(8192 - BLK + i, 2*BLK, 1);
                wait_cpl(0, 2);
                send_packet(BLK + 3, 0);
                send_packet(2*B, 0);
                s2mm(HALF + 4096 + i, BLK + B);
                s2mm(HALF + 12288 + i, 2*B);
                wait_cpl(1, 2);
            end
            for (i = 1; i <= 2*B; i = i + 1) begin
                mm2s(65536 - i, i, 1); wait_cpl(0, 1);
            end
            send_packet(4096, 0); s2mm(65536 - 4096, 4096); wait_cpl(1, 1);
            all_quiet;
        end
    endtask

    // Commands that must be refused, without any effect
    task bad_command(input integer ch, input [31:0] ad, input [31:0] ln);
        begin
            wr32(ch*S + ADDR, ad); wr32(ch*S + LEN, ln);
            rd32(ch*S + STAT, v);
            chk(v == ((QD << 8) | 32'hB), "refused command");
            chk((ch ? irq1 : irq0) === 1'b1, "error interrupt");
            wr32(ch*S + STAT, 32'h10); rd32(ch*S + STAT, v); chk(v[3], "clearing another bit keeps the error");
            wr32(ch*S + STAT, 32'h8);  rd32(ch*S + STAT, v); chk(!v[3], "clear the error");
        end
    endtask
    task t_illegal;
        begin
            wr32(CTRL, 5); wr32(S + CTRL, 5);
            for (i = 0; i < 2; i = i + 1) begin
                bad_command(i, BASE, 32'h8000_0000);                    // no bytes
                bad_command(i, BASE, (32'd1 << LEN_W) | B);             // too long
                bad_command(i, 32'hFFFF_FFFF - B + 2, B);               // runs past the last address
                bad_command(i, BASE, B + 1);                            // half words inside a packet
            end
            bad_command(1, BASE, 32'h8000_0000 | (B + 1));              // S2MM: whole words only
            // more commands than places
            wr32(CTRL, 0); wr32(S + CTRL, 0);
            for (i = 0; i < QD; i = i + 1) begin mm2s(64*i, B, 1); s2mm(HALF + 64*i, B); end
            rd32(STAT, v); chk(v == 32'h2, "queue is full, channel is stopped");
            wr32(LEN, B | 32'h8000_0000); wr32(S + LEN, B);
            rd32(STAT, v);     chk(v == 32'hA, "MM2S command without a place");
            rd32(S + STAT, v); chk(v == 32'hA, "S2MM command without a place");
            wr32(STAT, 8); wr32(S + STAT, 8);
            chk(m.n_ar == exp_ar - QD && m.n_aw == exp_aw && !arv && !awv, "a stopped channel does nothing");
            for (i = 0; i < QD; i = i + 1) send_packet(B, 0);
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            // finished, but not read yet: the places stay taken
            repeat (200) @(posedge ck);
            rd32(STAT, v); chk(v == ((QD << 16) | 32'h7), "completions keep their places");
            wr32(LEN, B | 32'h8000_0000);
            rd32(STAT, v); chk(v == ((QD << 16) | 32'hF), "still no free place");
            wr32(STAT, 8);
            wait_cpl(0, QD); wait_cpl(1, QD);
            all_quiet;
        end
    endtask

    // Interrupt only after the wanted number of completions
    task t_interrupt;
        for (k = 0; k <= QD && k < 16; k = k + 1) begin
            wr32(CTRL, (k << 8) | 3); wr32(S + CTRL, (k << 8) | 3);
            n = (k == 0) ? 1 : k;
            for (i = 0; i < n; i = i + 1) begin
                chk(!irq0 && !irq1, "interrupt too early");
                mm2s(100, 20, 1); send_packet(5, 0); s2mm(HALF + 100, 2*B);
                repeat (150) @(posedge ck);
            end
            chk(irq0 && irq1, "interrupt");
            wait_cpl(0, 1); wait_cpl(1, 1);
            repeat (3) @(posedge ck);
            chk(!irq0 && !irq1, "interrupt goes away");
            wait_cpl(0, n - 1); wait_cpl(1, n - 1);
            all_quiet;
        end
    endtask

    // Memory errors mark exactly the transfers that they belong to
    task t_errors;
        begin
            wr32(CTRL, 5); wr32(S + CTRL, 5);
            m.rerr_lo = 2048; m.rerr_hi = 2048 + B;                     // one bad word
            m.werr_lo = HALF + 2048; m.werr_hi = HALF + 2048 + B;
            mm2s(2048 - 4*B, 4*B, 1);  wait_cpl(0, 1);  chk(!irq0, "word before the bad one");
            mm2s(2048 + B, 4*B, 1);    wait_cpl(0, 1);  chk(!irq0, "word after the bad one");
            mm2s(2048 - 5, 6, 1);      wait_cpl(0, 1);  chk(irq0, "first byte of the bad word");
            rd32(STAT, v); chk(v[4], "error bit"); wr32(STAT, 16); rd32(STAT, v); chk(!v[4], "error bit cleared");
            mm2s(2048 + B - 1, 1, 1);  wait_cpl(0, 1);  wr32(STAT, 16);
            // a packet of three pieces, the second one is bad. The next packet is good.
            mm2s(1024, 2*B, 0); wait_cpl(0, 1);
            mm2s(2048, 2*B, 0); wait_cpl(0, 1);
            mm2s(3072 + 1, 2*B + 1, 1); wait_cpl(0, 1);
            mm2s(1024, B, 1);   wait_cpl(0, 1);  wr32(STAT, 16);
            // first, middle and last burst of a transfer
            for (i = 0; i < 3; i = i + 1) begin
                a = HALF + 2048 - i*BLK - ((i == 2) ? 0 : 3);
                send_packet(3*BLK - 1, 0); s2mm(a, 3*BLK); wait_cpl(1, 1);
                chk(irq1, "write error interrupt"); wr32(S + STAT, 16);
                send_packet(B, 1); s2mm(HALF + 2048 + B, B); wait_cpl(1, 1);
                repeat (3) @(posedge ck);
                chk(!irq1, "the next transfer is good");
            end
            m.rerr_hi = 0; m.werr_hi = 0;
            // packet split over buffers: TUSER belongs to the last piece only
            send_packet(5*B, 1);
            s2mm(HALF, 2*B); wait_cpl(1, 1); s2mm(HALF + 256, 2*B); wait_cpl(1, 1); s2mm(HALF + 512, 2*B); wait_cpl(1, 1);
            // packet ends exactly with its buffer
            send_packet(2*B, 0); s2mm(HALF + 1, 2*B); wait_cpl(1, 1);
            all_quiet;
        end
    endtask

    // Stop in the middle, see the bus become quiet, continue
    task t_pause;
        begin
            speeds(20, 20, 20, 20, 20, 10, 10, 0, 0);
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            send_packet(8000, 0);
            mm2s(77, 8000, 1); s2mm(HALF + 99, 8192);
            for (k = 0; k < 4; k = k + 1) begin
                repeat (30 + 40*k) @(posedge ck);
                wr32(CTRL, 0); wr32(S + CTRL, 0);
                v = 0; v2 = 0;
                while (!v[1] || !v2[1]) begin rd32(STAT, v); rd32(S + STAT, v2); end
                if (k == 0) chk(!v[0] && !v2[0], "paused, not finished");
                n = m.n_ar; j = m.n_aw;
                repeat (200) begin @(posedge ck); chk(!arv && !awv && !wv && !rv && !bv, "bus is quiet"); end
                chk(n == m.n_ar && j == m.n_aw, "no new bursts");
                wr32(CTRL, 1); wr32(S + CTRL, 1);
            end
            wait_cpl(0, 1); wait_cpl(1, 1);
            speeds(0, 0, 0, 0, 0, 2, 2, 0, 0);
            all_quiet;
        end
    endtask

    // A stuck partner may stop the data, but never lose any
    task t_stuck;
        begin
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            // stream output stuck: the buffer fills, the bus stays free
            hold_snk = 1;
            mm2s(3, 4*(B << FIFO_AW) > 16000 ? 16000 : 4*(B << FIFO_AW), 1);
            repeat (1000) @(posedge ck);
            chk(m.ra.size() == 0 && !arv && !rv, "no open burst while the stream is stuck");
            hold_snk = 0; wait_cpl(0, 1);
            // each memory channel stuck in turn
            for (k = 0; k < 4; k = k + 1) begin
                m.hold_ar = (k == 0); m.hold_aw = (k == 1); m.hold_w = (k == 2); m.hold_b = (k == 3);
                mm2s(1000 + k, 2000, 1); send_packet(2000, 0); s2mm(HALF + 4096 + k, 2048);
                repeat (600) @(posedge ck);
                rd32(S + STAT, v); chk(!v[0] || k == 0, "S2MM can't be finished");
                rd32(STAT, v);     chk(!v[0] || k != 0, "MM2S can't be finished");
                m.hold_ar = 0; m.hold_aw = 0; m.hold_w = 0; m.hold_b = 0;
                wait_cpl(0, 1); wait_cpl(1, 1);
            end
            // no buffer: the stream has to wait
            send_packet(40, 0);
            repeat (50) begin @(posedge ck); chk(!sr, "no buffer, no TREADY"); end
            s2mm(HALF + 7, 64); wait_cpl(1, 1);
            all_quiet;
        end
    endtask

    // Fast memory: a long transfer runs at one word per clock, commands follow without a gap
    integer beats_m, beats_s, first_m, last_m, first_s, last_s, cyc = 0;
    reg     meas = 0;
    always @(posedge ck) begin
        cyc = cyc + 1;
        if (meas && mv && mrdy) begin if (beats_m == 0) first_m = cyc; last_m = cyc; beats_m = beats_m + 1; end
        if (meas && sv && sr)   begin if (beats_s == 0) first_s = cyc; last_s = cyc; beats_s = beats_s + 1; end
    end
    task t_full_speed;
        if (MAX_BURST >= 8 && MAX_OUT >= 4 && (1 << FIFO_AW) >= 2*MAX_BURST)
        for (k = 0; k < 2; k = k + 1) begin                     // aligned, then unaligned
            speeds(0, 0, 0, 0, 0, 2, 2, 0, 0);
            wr32(CTRL, 0); wr32(S + CTRL, 0);
            beats_m = 0; beats_s = 0; meas = 1;
            for (i = 0; i < 2; i = i + 1) begin
                mm2s(i*8192 + k, 4096, 1); send_packet(4096, 0); s2mm(HALF + i*8192 + k, 4096);
            end
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            wait_cpl(0, 2); wait_cpl(1, 2);
            meas = 0;
            chk(beats_m == 8192/B && beats_s == 8192/B, "number of beats");
            // an unaligned transfer costs one more clock, because it touches one more word
            chk(last_m - first_m == beats_m - 1 + k, "MM2S: one word per clock");
            chk(last_s - first_s == beats_s - 1 + k, "S2MM: one word per clock");
            all_quiet;
        end
    endtask

    // Random commands on both channels at the same time
    integer dptr = 0, maxl;
    task t_random(input integer cnt);
        begin
            sent0 = 0; sent1 = 0; done0 = 0; done1 = 0; inq0 = 0; inq1 = 0;
            maxl = (HALF - 2048) / (QD + 2); if (maxl > 5000) maxl = 5000;
            if (cnt > 100 && pct(50)) maxl = 8*B;
            max_pkt = maxl;
            src_rand = 1;
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            // S2MM goes on until the stream ends between two packets
            while (done0 < cnt || done1 < cnt) begin
                rd32(STAT, v);
                if (sent0 < cnt && v[12:8] != 0 && pct(80)) begin
                    n = pct(50) ? $urandom_range(4*B, 1) : $urandom_range(maxl, 1);
                    j = pct(60) || sent0 == cnt - 1;            // end of packet
                    if (!j) n = ((n + B - 1) / B) * B;
                    mm2s($urandom_range(HALF - 1 - n), n, j[0]);
                    sent0 = sent0 + 1;
                end
                if (v[12:8] == 0) c_qfull = c_qfull + 1;
                if (v[2] && pct(70)) begin completion(0); done0 = done0 + 1; end
                rd32(S + STAT, v);
                if (sent1 < cnt && v[12:8] != 0 && pct(80)) begin
                    n = B * (pct(50) ? $urandom_range(4, 1) : $urandom_range(maxl / B, 1));
                    if (dptr + n + 64 > HALF) dptr = 0;
                    a = dptr + $urandom_range(40);
                    dptr = a + n;
                    s2mm(HALF + a, n);
                    sent1 = sent1 + 1;
                end
                if (v[12:8] == 0) c_qfull = c_qfull + 1;
                if (v[2] && pct(70)) begin completion(1); done1 = done1 + 1; end
            end
            // finish the packets that are still in the source
            src_rand = 0;
            repeat (5) @(posedge ck);
            while (sq.size() != 0 || xv) begin
                if (dptr + 4096 + 64 > HALF) dptr = 0;
                a = dptr; dptr = dptr + 4096;
                s2mm(HALF + a, 4096); wait_cpl(1, 1);
                repeat (100) @(posedge ck);
            end
            wr32(STAT, 24); wr32(S + STAT, 24);
            m.rerr_hi = 0; m.werr_hi = 0; holes = 0;
            speeds(0, 0, 0, 0, 0, 2, 2, 0, 0);
            all_quiet;
        end
    endtask

    // Memory to memory copy: MM2S feeds S2MM
    task t_copy;
        begin
            loop = 1;
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            for (k = 0; k < 12; k = k + 1) begin
                speeds(20, 30, 20, 30, 20, $urandom_range(20), $urandom_range(20), 0, 0);
                n = $urandom_range(6000, 1); a = $urandom_range(HALF - 6100); j = HALF + $urandom_range(HALF - 6200);
                if (k == 5) begin m.rerr_lo = (a / B) * B; m.rerr_hi = m.rerr_lo + B; end
                s2mm(j, ((n + B - 1) / B) * B); mm2s(a, n, 1);
                wait_cpl(1, 1);
                chk(xc[28] == (k == 5), "a read error travels with the data");
                wait_cpl(0, 1);
                m.rerr_hi = 0;
                for (i = 0; i < n; i = i + 1) chk(m.mem[j + i] === m.mem[a + i], "copied byte");
            end
            wr32(STAT, 24); wr32(S + STAT, 24);
            loop = 0;
            speeds(0, 0, 0, 0, 0, 2, 2, 0, 0);
            all_quiet;
        end
    endtask

    // Reset at a random moment in traffic. Afterwards all must work again.
    task t_reset;
        for (k = 0; k < 6; k = k + 1) begin
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            src_rand = 1; speeds(20, 20, 20, 20, 20, 5, 5, 20, 20);
            for (i = 0; i < QD; i = i + 1) begin mm2s(i*300 + i, 1000 + i, 1); s2mm(HALF + i*300, 256); end
            repeat ($urandom_range(150)) @(posedge ck);
            src_rand = 0;
            reset;
            speeds(0, 0, 0, 0, 0, 2, 2, 0, 0);
            fill_memory;
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            send_packet(333, 0); mm2s(5, 333, 1); s2mm(HALF + 5, 512);
            wait_cpl(0, 1); wait_cpl(1, 1);
            all_quiet;
        end
    endtask

    // Speed for tb_perf.v, in percent of one word per clock. Commands are queued first.
    // S2MM is measured from the first stream beat to the last write response.
    integer last_b, pm, ps;
    always @(posedge ck) if (bv && br) last_b = cyc;
    task bench(input integer latency, cnt, len, off);
        begin
            on = 1; fill_memory; reset;
            speeds(0, 0, 0, 0, 0, latency, latency, 0, 0);
            beats_m = 0; beats_s = 0; meas = 1;
            for (i = 0; i < cnt; i = i + 1) begin
                mm2s(i * (HALF / cnt) + off, len, 1);
                send_packet(len, 0); s2mm(HALF + i * (HALF / cnt) + off, ((len + B - 1) / B) * B);
            end
            wr32(CTRL, 1); wr32(S + CTRL, 1);
            wait_cpl(0, cnt); wait_cpl(1, cnt);
            meas = 0;
            pm = (1000 * cnt * len / B / (last_m - first_m + 1) + 5) / 10;
            ps = (1000 * cnt * len / B / (last_b - first_s + 1) + 5) / 10;
            all_quiet;
            errors = errors + bus.total;
            on = 0;
        end
    endtask

    // watchdog: no answer from the DMA for a long time
    integer idle = 0;
    always @(posedge ck) begin
        idle = (mv && mrdy || sv && sr || arv && arr || awv && awr || rv || wv && wr) ? 0 : idle + 1;
        if (idle > 20000) begin
            errors = errors + 1; $display("  ERROR nothing moves any more (t = %0t)", $time);
            $display("TEST FAILED"); $finish;
        end
    end

    task run_all;
        integer c0;
        begin
            on = 1; c0 = checks;
            fill_memory; reset;
            t_registers; t_alignment; t_boundary; t_illegal; t_interrupt; t_errors; t_pause; t_stuck;
            t_full_speed; t_copy;
            t_random(N_RAND);                                           // fast everything
            speeds(50, 0, 0, 0, 0, 30, 0, 0, 0);     t_random(N_RAND/2);   // slow reads
            speeds(0, 0, 50, 0, 50, 0, 40, 0, 0);    t_random(N_RAND/2);   // slow write answers
            speeds(0, 0, 90, 0, 0, 0, 0, 0, 0);      t_random(N_RAND/2);   // data before its address
            speeds(0, 0, 0, 80, 0, 0, 0, 0, 80);     t_random(N_RAND/2);   // slow consumers
            speeds(0, 70, 0, 0, 0, 0, 0, 80, 0);     t_random(N_RAND/2);   // slow producers
            speeds(30, 30, 30, 30, 30, 9, 9, 30, 30); holes = 1;
            m.rerr_lo = 4096; m.rerr_hi = 6144; if (dptr > 24000) dptr = 0;
            m.werr_lo = HALF + ((dptr + 500) / B) * B; m.werr_hi = m.werr_lo + 4096;
            t_random(N_RAND);                                           // all at once, with errors
            t_reset;
            repeat (5) @(posedge ck);
            // the hard cases must have happened
            chk(c_unal > 50 && c_merge > 20 && c_split > 20 && c_zero > 5 && c_short > 20, "coverage: shapes");
            $display("    seen: %0d read errors, %0d write errors, %0d bad TKEEP, %0d TUSER, %0d bad packets, %0d x queue full, %0d x data before address",
                c_rerr, c_werr, c_kerr, c_user, c_perr, c_qfull, m.n_early_w);
            chk(c_rerr > 5 && c_werr > 5 && c_kerr > 5 && c_user > 5 && c_perr > 5 && c_qfull > 20, "coverage: errors and full queues");
            chk(m.n_early_w > 0 || MAX_OUT == 1, "coverage: data before its address");
            chk(bus.n_full > 10 && bus.n_4k > 10, "coverage: full bursts, 4 KB edges");
            chk(bus.max_ar == MAX_OUT || MAX_OUT > (1 << FIFO_AW) / MAX_BURST, "coverage: read bursts in flight");
            chk(bus.max_aw == MAX_OUT || MAX_OUT > (1 << FIFO_AW) / MAX_BURST, "coverage: write bursts in flight");
            chk(m.out_of_range == 0, "address outside the memory");
            errors = errors + bus.total; checks = checks + bus.checks;
            $display("%4d bit | burst %3d | buffer %4d | %2d open | queue %2d | %5d + %5d transfers | %8d + %8d bytes | %8d checks | %0d errors",
                DATA_W, MAX_BURST, 1 << FIFO_AW, MAX_OUT, QD, n_mm, n_s2, mm_bytes, s2_bytes, checks, errors);
            on = 0;
        end
    endtask
endmodule
