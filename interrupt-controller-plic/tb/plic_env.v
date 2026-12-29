`timescale 1ns/1ps
// =============================================================================
// Test environment for one PLIC configuration:
//   - APB master tasks and tasks that drive the interrupt lines
//   - a reference model that predicts EVERY output on EVERY clock
//   - coverage counters
//
// The model has no states and no comparator tree. For each source it only counts
// events: requests, claims, completions. "Pending" and "in service" are differences of
// these counters. The best source is found with a plain search. The delay of the priority
// tree is modelled by keeping the answers of the last clocks.
// =============================================================================
module plic_env #(parameter ID = 0, NSRC = 31, NCTX = 2, PRIO_W = 3, PIPE = 1, SYNC = 2, CNT_W = 2,
                  parameter [1023:0] EDGE_SRC = 0) ();
    localparam LVL = 1 << PRIO_W, MAXW = (1 << CNT_W) - 1;
    reg clk = 0, rst_n = 0, run = 0;
    always #5 if (run) clk = !clk;

    reg  [NSRC:1] irq = 0;
    reg         psel = 0, penable = 0, pwrite = 0;
    reg  [25:0] paddr = 0;
    reg  [31:0] pwdata = 0;
    reg  [3:0]  pstrb = 0;
    wire [31:0] prdata;
    wire        pready, pslverr;
    wire [NCTX-1:0] eip;

    plic #(.NSRC(NSRC), .NCTX(NCTX), .PRIO_W(PRIO_W), .PIPE(PIPE), .SYNC(SYNC), .CNT_W(CNT_W), .EDGE_SRC(EDGE_SRC)) dut (
        .clk(clk), .rst_n(rst_n), .irq(irq), .psel(psel), .penable(penable), .pwrite(pwrite), .paddr(paddr),
        .pwdata(pwdata), .pstrb(pstrb), .prdata(prdata), .pready(pready), .pslverr(pslverr), .eip(eip));

    integer checks = 0, errors = 0, n_xfer = 0, n_claim = 0, n_comp = 0, n_clk = 0;
    task fail(input [8*16-1:0] what, input [31:0] got, input [31:0] want); begin
        errors = errors + 1;
        if (errors <= 10) $display("  ERROR %0s: got %0h, expected %0h (config %0d, addr %h, write %b, t = %0t)", what, got, want, ID, paddr, pwrite, $time);
        if ($test$plusargs("stop")) begin $display("*** TEST FAILED ***"); $finish; end
    end endtask

    // ================================================================= reference model
    integer n_req [0:NSRC], n_clm [0:NSRC], n_cmp [0:NSRC];   // requests, claims, completions
    integer edges [0:NSRC];                                   // edges that wait for a request
    integer m_prio [0:NSRC], m_thr [0:NCTX-1];
    reg [NSRC:0] m_en [0:NCTX-1];
    reg [NSRC:1] l_hist [0:4];                                // irq as it was 0..4 clocks ago
    integer b_id [0:NCTX*4-1], b_pr [0:NCTX*4-1];             // best source, 0..3 clocks ago
    integer t_change;                                         // clock of the last change that the tree must see
    reg [NCTX-1:0] m_eip;
    integer i, c, k, best, ex, ex_ready, ex_err, x_c, x_id, off; reg [31:0] ex_data; reg line, was, is_claim;
    reg dirty;                                                // only to save time: search again only after a change

    // ---- coverage
    localparam NCOV = 18;
    integer cov [0:NCOV-1]; reg [8*52-1:0] cname [0:NCOV-1];
    initial begin
        for (k = 0; k < NCOV; k = k + 1) cov[k] = 0;
        cname[0]  = "claim among equal priorities";         cname[1]  = "claim that returns 0";
        cname[2]  = "claim at or below the threshold";      cname[3]  = "claim waits for the tree";
        cname[4]  = "completion of a disabled source";      cname[5]  = "completion of a source not in service";
        cname[6]  = "completion of ID 0 or too large";      cname[7]  = "completion by another context";
        cname[8]  = "level line falls while pending";       cname[9]  = "level line still high at completion";
        cname[10] = "edge while busy";                      cname[11] = "edge while the counter is full";
        cname[12] = "two contexts wait for one source";     cname[13] = "claim of the last source";
        cname[14] = "source disabled while in service";     cname[15] = "request and claim in the same clock";
        cname[16] = "access with PSLVERR";                  cname[17] = "completion and new request back to back";
    end
    integer clm_ctx [0:NSRC], t_cmp [0:NSRC];

    task model_reset; begin
        for (i = 0; i <= NSRC; i = i + 1) begin
            n_req[i] = 0; n_clm[i] = 0; n_cmp[i] = 0; edges[i] = 0; m_prio[i] = 0; clm_ctx[i] = 0; t_cmp[i] = -9;
        end
        for (c = 0; c < NCTX; c = c + 1) begin m_thr[c] = 0; m_en[c] = 0; end
        for (c = 0; c < NCTX*4; c = c + 1) begin b_id[c] = 0; b_pr[c] = 0; end
        for (k = 0; k < 5; k = k + 1) l_hist[k] = 0;
        m_eip = 0; t_change = -9; dirty = 1;
    end endtask

    // best source of context c, from the counters
    task find_best(input integer cx, output integer id, output integer pr); integer s; begin
        id = 0; pr = 0;
        for (s = NSRC; s >= 1; s = s - 1)                    // downwards: the lowest ID is seen last
            if (n_req[s] != n_clm[s] && m_en[cx][s] && m_prio[s] != 0 && m_prio[s] >= pr) begin id = s; pr = m_prio[s]; end
    end endtask

    always @(posedge clk) if (!rst_n) begin
        model_reset;
    end else begin
        n_clk = n_clk + 1;
        // ---- 1. what the outputs must be in the clock that ends now
        if (dirty) for (c = 0; c < NCTX; c = c + 1) find_best(c, b_id[4*c], b_pr[4*c]);
        dirty = 0;
        off = paddr[11:0]; x_c = 0; ex_data = 0; x_id = 0;
        is_claim = psel && !pwrite && paddr >= 26'h200000 && off[11:2] == 1;
        ex_ready = !(is_claim && PIPE == 2 && n_clk - t_change <= PIPE);
        ex_err   = paddr[1:0] != 0 || (pwrite && pstrb != 4'hF);
        if (psel && penable && ex_ready && !ex_err && !pwrite) begin
            if (paddr < 26'h1000) begin if (paddr[11:2] <= NSRC) ex_data = m_prio[paddr[11:2]]; end
            else if (paddr < 26'h2000) begin
                for (k = 0; k < 32; k = k + 1) begin i = (paddr - 26'h1000) * 8 + k; if (i <= NSRC) ex_data[k] = n_req[i] != n_clm[i]; end
            end else if (paddr < 26'h200000) begin
                x_c = (paddr - 26'h2000) / 128;
                for (k = 0; k < 32; k = k + 1) begin i = (paddr % 128) * 8 + k; if (i <= NSRC && x_c < NCTX) ex_data[k] = m_en[x_c][i]; end
            end else begin
                x_c = (paddr - 26'h200000) / 4096;
                if (x_c < NCTX && off == 0) ex_data = m_thr[x_c];
                if (x_c < NCTX && off == 4) begin x_id = b_id[4*x_c + PIPE]; ex_data = x_id; end
            end
        end
        // ---- 2. compare
        checks = checks + 1;
        if (eip !== m_eip) fail("eip", eip, m_eip);
        if (psel && penable) begin
            checks = checks + 3;
            if (pready  !== ex_ready[0]) fail("pready", pready, ex_ready);
            if (pslverr !== (ex_err && ex_ready)) fail("pslverr", pslverr, ex_err && ex_ready);
            if (prdata  !== ex_data) fail("prdata", prdata, ex_data);
        end
        // ---- 3. what changes at this clock edge
        for (c = 0; c < NCTX; c = c + 1) begin
            m_eip[c] = b_pr[4*c + PIPE] > m_thr[c];
            for (k = 3; k > 0; k = k - 1) begin b_id[4*c + k] = b_id[4*c + k - 1]; b_pr[4*c + k] = b_pr[4*c + k - 1]; end
        end
        l_hist[0] = irq;
        for (i = 1; i <= NSRC; i = i + 1) if (l_hist[SYNC][i] || l_hist[SYNC+1][i] || edges[i] != 0) begin   // gateways
            line = l_hist[SYNC][i]; was = l_hist[SYNC+1][i];
            if (EDGE_SRC[i] && line && !was) begin
                if (n_req[i] != n_cmp[i]) begin cov[10] = cov[10] + 1; if (edges[i] == MAXW) cov[11] = cov[11] + 1; end
                edges[i] = edges[i] + 1;
            end
            if (!EDGE_SRC[i]) begin
                if (!line && was && n_req[i] != n_clm[i]) cov[8] = cov[8] + 1;
                edges[i] = line;
            end
            if (n_req[i] == n_cmp[i] && edges[i] > 0) begin
                n_req[i] = n_req[i] + 1; edges[i] = edges[i] - 1; dirty = 1;
                if (x_id != 0) cov[15] = cov[15] + 1;
                if (t_cmp[i] == n_clk - 1) cov[17] = cov[17] + 1;
            end
            if (edges[i] > MAXW) edges[i] = MAXW;
        end
        for (k = 4; k > 0; k = k - 1) l_hist[k] = l_hist[k-1];
        if (psel && penable && ex_ready) begin
            n_xfer = n_xfer + 1;
            if (ex_err) cov[16] = cov[16] + 1;
            else if (!pwrite) begin
                if (x_id != 0) begin                           // a successful claim
                    best = 0; for (i = 1; i <= NSRC; i = i + 1) if (i != x_id && n_req[i] != n_clm[i] && m_en[x_c][i] && m_prio[i] == m_prio[x_id]) best = 1;
                    cov[0] = cov[0] + best;
                    if (m_prio[x_id] <= m_thr[x_c]) cov[2] = cov[2] + 1;
                    if (x_id == NSRC) cov[13] = cov[13] + 1;
                    for (c = 0; c < NCTX; c = c + 1) if (c != x_c && b_id[4*c + 1] == x_id) cov[12] = cov[12] + 1;
                    n_clm[x_id] = n_clm[x_id] + 1; clm_ctx[x_id] = x_c; n_claim = n_claim + 1; t_change = n_clk; dirty = 1;
                end else if (is_claim && x_c < NCTX) cov[1] = cov[1] + 1;
            end else if (paddr < 26'h1000) begin
                if (paddr[11:2] >= 1 && paddr[11:2] <= NSRC) m_prio[paddr[11:2]] = pwdata % LVL;
                t_change = n_clk; dirty = 1;
            end else if (paddr >= 26'h2000 && paddr < 26'h200000) begin
                x_c = (paddr - 26'h2000) / 128;
                for (k = 0; k < 32; k = k + 1) begin
                    i = (paddr % 128) * 8 + k;
                    if (i >= 1 && i <= NSRC && x_c < NCTX) begin
                        if (m_en[x_c][i] && !pwdata[k] && n_clm[i] != n_cmp[i]) cov[14] = cov[14] + 1;
                        m_en[x_c][i] = pwdata[k];
                    end
                end
                t_change = n_clk; dirty = 1;
            end else if (paddr >= 26'h200000) begin
                x_c = (paddr - 26'h200000) / 4096;
                if (x_c < NCTX && off == 0) m_thr[x_c] = pwdata % LVL;
                if (x_c < NCTX && off == 4) begin               // completion
                    if (pwdata == 0 || pwdata > NSRC) cov[6] = cov[6] + 1;
                    else if (n_clm[pwdata] == n_cmp[pwdata]) cov[5] = cov[5] + 1;
                    else if (!m_en[x_c][pwdata]) cov[4] = cov[4] + 1;
                    else begin
                        n_cmp[pwdata] = n_cmp[pwdata] + 1; n_comp = n_comp + 1; t_cmp[pwdata] = n_clk;
                        if (clm_ctx[pwdata] != x_c) cov[7] = cov[7] + 1;
                        if (!EDGE_SRC[pwdata] && l_hist[SYNC+1][pwdata]) cov[9] = cov[9] + 1;
                    end
                end
            end
        end else if (psel && penable) cov[3] = cov[3] + 1;
    end

    // ================================================================= APB master
    // Signals change just after the clock edge. Without idle clocks, transfers are back to back.
    reg [31:0] rdata; reg rerr;
    task apb(input w, input [25:0] a, input [31:0] d, input [3:0] s); begin
        psel <= 1; penable <= 0; pwrite <= w; paddr <= a; pwdata <= d; pstrb <= s;
        @(posedge clk); penable <= 1;
        @(posedge clk); while (!pready) @(posedge clk);
        rdata = prdata; rerr = pslverr;
        psel <= 0; penable <= 0;
    end endtask
    task wr(input [25:0] a, input [31:0] d);  apb(1, a, d, 4'hF); endtask
    task rd(input [25:0] a);                  apb(0, a, $urandom, $urandom); endtask
    task idle(input integer n); repeat (n) @(posedge clk); endtask
    // Register names
    function [25:0] A_PRIO(input integer s); A_PRIO = 4*s; endfunction
    function [25:0] A_PEND(input integer s); A_PEND = 26'h1000 + 4*(s/32); endfunction
    function [25:0] A_EN(input integer cx, input integer s); A_EN = 26'h2000 + 128*cx + 4*(s/32); endfunction
    function [25:0] A_THR(input integer cx); A_THR = 26'h200000 + 4096*cx; endfunction
    function [25:0] A_CC(input integer cx);  A_CC  = 26'h200004 + 4096*cx; endfunction

    // Software keeps a copy of the enable bits, as a driver does
    reg [1023:0] sw_en [0:NCTX-1];
    task enable(input integer cx, input integer s, input on); begin
        sw_en[cx][s] = on; wr(A_EN(cx, s), sw_en[cx][32*(s/32) +: 32]);
    end endtask
    task claim(input integer cx, output integer id); begin rd(A_CC(cx)); id = rdata; end endtask
    task complete(input integer cx, input integer id); wr(A_CC(cx), id); endtask
    task lines(input [NSRC:1] v); irq <= v; endtask

    integer q;
    task reset; begin
        #1 rst_n = 0; psel <= 0; penable <= 0; irq <= 0;
        for (q = 0; q < NCTX; q = q + 1) sw_en[q] = 0;
        repeat (2) @(posedge clk);
        #1 rst_n = 1;
        @(posedge clk);
    end endtask
endmodule
