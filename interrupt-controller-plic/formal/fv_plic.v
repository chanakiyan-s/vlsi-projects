// Formal proof for the PLIC (Yosys + Z3), 3 sources and 2 contexts.
// Source 1: edge, 2: level, 3: edge. The interrupt lines and the bus are free, except that the bus
// follows the APB protocol. A small specification model looks only at the bus and the lines.
module fv_plic #(parameter PIPE = 1, CNT_W = 1) (
    input wire clk, rst_n, input wire [3:1] irq, input wire psel, penable, pwrite,
    input wire [25:0] paddr, input wire [31:0] pwdata, input wire [3:0] pstrb
);
    localparam PW = 2;
    wire [31:0] prdata; wire pready, pslverr; wire [1:0] eip;
    plic #(.NSRC(3), .NCTX(2), .PRIO_W(PW), .PIPE(PIPE), .SYNC(0), .CNT_W(CNT_W), .EDGE_SRC(1024'b1010)) dut (.*);

    reg past = 0; always @(posedge clk) past <= 1;
    always @* if (!past) assume (!rst_n);

    // ------------------------------------------------ APB protocol of the master (assumed)
    reg p_setup = 0, p_wait = 0, p_wr = 0; reg [25:0] p_a = 0; reg [31:0] p_d = 0; reg [3:0] p_s = 0;
    always @(posedge clk) begin
        p_setup <= rst_n && psel && !penable; p_wait <= rst_n && psel && penable && !pready;
        p_wr <= pwrite; p_a <= paddr; p_d <= pwdata; p_s <= pstrb;
    end
    always @* if (rst_n) begin
        if (p_setup || p_wait) assume (psel && penable && pwrite == p_wr && paddr == p_a && pwdata == p_d && pstrb == p_s);
        else                   assume (!penable);
    end

    // ------------------------------------------------ specification model
    reg [3:1] pend = 0, serv = 0, lineq = 0; reg w1 = 0, w3 = 0;       // w1, w3: one more edge waits
    reg [PW-1:0] pr [0:3]; reg [3:0] en [0:1]; reg [PW-1:0] th [0:1];
    wire done  = psel && penable && pready && !pslverr;
    wire is_cc = paddr == 26'h200004 || paddr == 26'h201004;
    wire cx    = paddr[12];
    wire clm   = done && !pwrite && is_cc;
    wire cmp   = done &&  pwrite && is_cc;
    // best source by a plain search: s beats all others
    function [4:0] best(input [3:1] a, input [PW-1:0] p1, p2, p3); begin   // {priority, ID}
        best = 0;
        if (a[1] && p1 > best[4:2]) best = {1'b0, p1, 2'd1};
        if (a[2] && p2 > best[4:2]) best = {1'b0, p2, 2'd2};
        if (a[3] && p3 > best[4:2]) best = {1'b0, p3, 2'd3};
    end endfunction
    wire [4:0] b0 = best(pend & en[0][3:1], pr[1], pr[2], pr[3]);
    wire [4:0] b1 = best(pend & en[1][3:1], pr[1], pr[2], pr[3]);
    reg [4:0] h0 [1:2], h1 [1:2]; reg [1:0] s_eip = 0;                 // answers 1 and 2 clocks ago
    wire [4:0] o0 = PIPE == 0 ? b0 : h0[PIPE == 0 ? 1 : PIPE];
    wire [4:0] o1 = PIPE == 0 ? b1 : h1[PIPE == 0 ? 1 : PIPE];
    wire [1:0] want_id = cx ? o1[1:0] : o0[1:0];

    wire [3:1] rise = irq & ~lineq;
    wire [3:1] free = ~pend & ~serv;
    wire [3:1] want = {rise[3] || w3, irq[2], rise[1] || w1};
    wire [3:1] is_c = clm ? {want_id == 3, want_id == 2, want_id == 1} : 3'b0;
    wire [3:1] is_e = cmp ? {pwdata == 3 && en[cx][3], pwdata == 2 && en[cx][2], pwdata == 1 && en[cx][1]} : 3'b0;
    always @(posedge clk) if (!rst_n) begin
        pend <= 0; serv <= 0; lineq <= 0; w1 <= 0; w3 <= 0; s_eip <= 0;
        pr[0] <= 0; pr[1] <= 0; pr[2] <= 0; pr[3] <= 0; en[0] <= 0; en[1] <= 0; th[0] <= 0; th[1] <= 0;
        h0[1] <= 0; h0[2] <= 0; h1[1] <= 0; h1[2] <= 0;
    end else begin
        lineq <= irq; h0[1] <= b0; h0[2] <= h0[1]; h1[1] <= b1; h1[2] <= h1[1];
        s_eip <= {o1[4:2] > th[1], o0[4:2] > th[0]};
        pend <= (pend & ~is_c) | (free & want);
        serv <= (serv & ~is_e) | is_c;
        w1 <= CNT_W != 0 && (free[1] ? (w1 && rise[1]) : (w1 || rise[1]));
        w3 <= CNT_W != 0 && (free[3] ? (w3 && rise[3]) : (w3 || rise[3]));
        if (done && pwrite) begin
            if (paddr >= 4 && paddr <= 12) pr[paddr[3:2]] <= pwdata[PW-1:0];
            if (paddr == 26'h2000) en[0] <= pwdata[3:0] & 4'hE;
            if (paddr == 26'h2080) en[1] <= pwdata[3:0] & 4'hE;
            if (paddr == 26'h200000) th[0] <= pwdata[PW-1:0];
            if (paddr == 26'h201000) th[1] <= pwdata[PW-1:0];
        end
    end
    reg [31:0] want_rd;
    always @* begin
        want_rd = 0;
        if (paddr >= 4 && paddr <= 12) want_rd = pr[paddr[3:2]];
        if (paddr == 26'h1000) want_rd = {pend, 1'b0};
        if (paddr == 26'h2000) want_rd = en[0];
        if (paddr == 26'h2080) want_rd = en[1];
        if (paddr == 26'h200000) want_rd = th[0];
        if (paddr == 26'h201000) want_rd = th[1];
        if (is_cc) want_rd = want_id;
    end

    // ------------------------------------------------ helper: internal registers, needed for the induction only
    (* hierconn *) wire [7:0] \dut.prio ;
    (* hierconn *) wire [3:0] \dut.g_ctx[0].en ;  (* hierconn *) wire [3:0] \dut.g_ctx[1].en ;
    (* hierconn *) wire [1:0] \dut.g_ctx[0].thr ; (* hierconn *) wire [1:0] \dut.g_ctx[1].thr ;
    (* hierconn *) wire \dut.g_src[1].u_gw.pending ; (* hierconn *) wire \dut.g_src[1].u_gw.busy ;
    (* hierconn *) wire \dut.g_src[2].u_gw.pending ; (* hierconn *) wire \dut.g_src[2].u_gw.busy ;
    (* hierconn *) wire \dut.g_src[3].u_gw.pending ; (* hierconn *) wire \dut.g_src[3].u_gw.busy ;
    (* hierconn *) wire \dut.g_src[1].u_gw.g_edge.line_q ; (* hierconn *) wire \dut.g_src[3].u_gw.g_edge.line_q ;
`ifdef CNT
    (* hierconn *) wire \dut.g_src[1].u_gw.g_edge.g_cnt.waiting ; (* hierconn *) wire \dut.g_src[3].u_gw.g_edge.g_cnt.waiting ;
`endif

    reg [1:0] quiet = 0;                                               // clocks that a transfer has waited
    always @(posedge clk) quiet <= (rst_n && psel && penable && !pready) ? quiet + 1 : 0;
    integer i; wire [1:0] rid = prdata[1:0];
    wire [3:0] cen = en[cx];

    always @(posedge clk) if (past && rst_n) begin
        // the rules, in the words of the specification
        if (clm) begin
            p_zero_or_req: assert (prdata <= 3 && (rid == 0 || (pend[rid] && !serv[rid])));   // only a waiting request
            p_enabled:     assert (rid == 0 || (cen[rid] && pr[rid] != 0));                   // enabled, priority > 0
        end
        p_one_state:  assert ((pend & serv) == 0);                                            // one request at a time
        // exact behaviour
        p_claim:      assert (!clm || prdata == want_id);
        p_eip:        assert (eip == s_eip);
        p_read:       assert (!(done && !pwrite) || prdata == want_rd);
        p_slverr:     assert (!(psel && penable && pready) || pslverr == (paddr[1:0] != 0 || (pwrite && pstrb != 15)));
        a_wait:       assert (quiet <= 1 && (PIPE == 2 || quiet == 0));                       // at most one wait state
        // helpers
        i_prio: assert (\dut.prio == {pr[3], pr[2], pr[1], 2'b00} && pr[0] == 0);
        i_en:   assert (\dut.g_ctx[0].en == en[0] && \dut.g_ctx[1].en == en[1] && !en[0][0] && !en[1][0]);
        i_thr:  assert (\dut.g_ctx[0].thr == th[0] && \dut.g_ctx[1].thr == th[1]);
        i_pend: assert (pend == {\dut.g_src[3].u_gw.pending , \dut.g_src[2].u_gw.pending , \dut.g_src[1].u_gw.pending });
        i_serv: assert (serv == {\dut.g_src[3].u_gw.busy , \dut.g_src[2].u_gw.busy , \dut.g_src[1].u_gw.busy });
        i_line: assert (lineq[1] == \dut.g_src[1].u_gw.g_edge.line_q && lineq[3] == \dut.g_src[3].u_gw.g_edge.line_q );
`ifdef CNT
        i_cnt:  assert (w1 == \dut.g_src[1].u_gw.g_edge.g_cnt.waiting && w3 == \dut.g_src[3].u_gw.g_edge.g_cnt.waiting );
`endif
    end
`ifdef COVER
    reg [1:0] got = 0; always @(posedge clk) if (clm && prdata != 0 && got != 3) got <= got + 1;
    always @(posedge clk) if (past && rst_n) begin
        c_three:  cover (got == 3 && serv == 3'b111);                  // all three in service
        c_low:    cover (clm && prdata == 1 && th[cx] == 3);           // claim below the threshold
        c_ignore: cover (cmp && pwdata == 2 && serv[2] && !cen[2]);    // completion of a disabled source
        c_again:  cover (is_e[1] && w1);                               // completion while an edge waits
        c_both:   cover (eip == 3);
    end
`endif
endmodule
