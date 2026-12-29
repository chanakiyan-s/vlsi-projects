// =============================================================================
// Clock muxes under formal proof. Time advances in steps, and in every step the
// solver may toggle any clock, or none: any frequency, any phase, stopped clocks
// and any sel are covered. The synchronisers may take a changed input late.
// =============================================================================
module sync_2ff (input wire clk, input wire rst_n, input wire d, output reg q);
    (* anyseq *) wire late;
    reg meta, d_old;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin meta <= 0; q <= 0; d_old <= 0; end
        else        begin d_old <= d; meta <= late ? d_old : d; q <= meta; end
endmodule

module fv_mux #(parameter N = 3, SW = 2, TIMEOUT = 8) (input wire gclk);
    (* gclk *) wire g;
    (* anyseq *) wire [N-1:0]  clk_i;
    (* anyseq *) wire          cclk;
    (* anyseq *) wire [SW-1:0] sel_any;
    reg init = 1'b1;  always @(posedge g) init <= 1'b0;
    reg rst_n = 1'b0; always @(posedge g) rst_n <= 1'b1;
    reg [N-1:0] c1 = 0;  always @(posedge g) c1 <= clk_i;
    reg cc1 = 0;         always @(posedge g) cc1 <= cclk;
    reg [SW-1:0] sel = 0; always @(posedge g) sel <= (cclk && !cc1) ? sel_any : sel;
    integer i;

`ifdef CLASSIC
    // sel may change at any time. The mutual exclusion then fails.
    wire o; reg sc = 0; (* anyseq *) wire sa; always @(posedge g) sc <= sa;
    clkmux2 dut (.clk0(clk_i[0]), .clk1(clk_i[1]), .rst_n(rst_n), .sel(sc), .clk_o(o));
    (* hierconn *) wire \dut.en0 , \dut.en1 ;
    always @(*) if (rst_n) both_enables_on: assert (!(dut.en0 && dut.en1));
`else
    wire o, ready, forced, noclk; wire [SW-1:0] active;
    clkmux_safe #(.N(N), .SW(SW), .TIMEOUT(TIMEOUT)) dut (.cclk(cclk), .rst_n(rst_n), .sel(sel), .clk_i(clk_i),
        .clk_o(o), .active(active), .ready(ready), .forced_off(forced), .no_clock(noclk));
    // Yosys joins these wires with the DUT's own signals when it flattens the design
    (* hierconn *) wire [N-1:0]  \dut.en , \dut.ch_rst_n , \dut.req ;
    (* hierconn *) wire [SW-1:0] \dut.active ;
    (* hierconn *) wire [2:0]    \dut.st ;
    (* hierconn *) wire [$clog2(TIMEOUT+1)-1:0] \dut.tmr ;
    wire [N-1:0] en = dut.en, cr = dut.ch_rst_n, rq = dut.req;
    reg  [N-1:0] en1 = 0, cr1 = 0; reg o1 = 0;
    always @(posedge g) begin en1 <= en; cr1 <= cr; o1 <= o; end

    always @(*) if (rst_n) begin
        one_enable:  assert ((en & (en - 1'b1)) == 0);              // never two at once
        out_is_gate: assert (o == |(clk_i & en));
    end
    // Control clocks since the running clock was given up, or since the new one was
    // released from reset. Only after TIMEOUT of them may a channel be cut off.
    reg [7:0] wc = 0;
    always @(posedge cclk) if (ready || cr == 0) wc <= 0; else if (wc != 255) wc <= wc + 1'b1;
    wire [N-1:0] cut = cr1 & ~cr & en1;         // put in reset with the enable still on
    always @(*) if (rst_n && !init) begin
        on_while_low:       assert ((en & ~en1 & clk_i) == 0);
        off_while_low:      assert ((~en & en1 & clk_i & ~cut) == 0);
        cut_after_timeout:  assert (cut == 0 || wc >= TIMEOUT);
        // An output edge is always an edge of the enabled clock, or such a cut
        if (o && !o1)  rise_is_clock: assert (|(en1 & en & clk_i & ~c1));
        if (!o && o1)  fall_is_clock: assert (|(en1 & c1 & ~clk_i) || cut != 0);
    end

`ifndef NOINV
    // ---- facts about the inside that make the induction work
    wire [N-1:0] m, q, dq, am, ak, da;       // the flops of the two synchronisers
    (* hierconn *) wire \dut.ch[2].u_ch.u_req.meta , \dut.ch[1].u_ch.u_req.meta , \dut.ch[0].u_ch.u_req.meta ;
    assign m  = {\dut.ch[2].u_ch.u_req.meta , \dut.ch[1].u_ch.u_req.meta , \dut.ch[0].u_ch.u_req.meta };
    (* hierconn *) wire \dut.ch[2].u_ch.u_req.q , \dut.ch[1].u_ch.u_req.q , \dut.ch[0].u_ch.u_req.q ;
    assign q  = {\dut.ch[2].u_ch.u_req.q , \dut.ch[1].u_ch.u_req.q , \dut.ch[0].u_ch.u_req.q };
    (* hierconn *) wire \dut.ch[2].u_ch.u_req.d_old , \dut.ch[1].u_ch.u_req.d_old , \dut.ch[0].u_ch.u_req.d_old ;
    assign dq = {\dut.ch[2].u_ch.u_req.d_old , \dut.ch[1].u_ch.u_req.d_old , \dut.ch[0].u_ch.u_req.d_old };
    (* hierconn *) wire \dut.ch[2].u_ack.meta , \dut.ch[1].u_ack.meta , \dut.ch[0].u_ack.meta ;
    assign am = {\dut.ch[2].u_ack.meta , \dut.ch[1].u_ack.meta , \dut.ch[0].u_ack.meta };
    (* hierconn *) wire \dut.ch[2].u_ack.q , \dut.ch[1].u_ack.q , \dut.ch[0].u_ack.q ;
    assign ak = {\dut.ch[2].u_ack.q , \dut.ch[1].u_ack.q , \dut.ch[0].u_ack.q };
    (* hierconn *) wire \dut.ch[2].u_ack.d_old , \dut.ch[1].u_ack.d_old , \dut.ch[0].u_ack.d_old ;
    assign da = {\dut.ch[2].u_ack.d_old , \dut.ch[1].u_ack.d_old , \dut.ch[0].u_ack.d_old };
    wire [N-1:0] hot = 1 << dut.active;
    always @(*) if (rst_n) begin
        assert (!init);
        assert (dut.st <= 6); assert (dut.active < N);
        if (dut.st == 1) assert (wc == 0);
        if (dut.st == 2) assert (wc == dut.tmr + 1);
        if (dut.st == 4) assert (wc == dut.tmr);
        if (dut.st == 2 || dut.st == 4) assert (dut.tmr < TIMEOUT);
        if (dut.st == 0 || dut.st == 5 || dut.st == 6) begin assert (cr == 0); assert (rq == 0); end
        if (dut.st == 1) begin assert (cr == hot); assert (rq == 0); end
        if (dut.st == 2 || dut.st == 3) begin assert (cr == hot); assert (rq == hot); end
        if (dut.st == 4) begin assert (cr == hot); assert (rq == 0); end
        for (i = 0; i < N; i = i + 1) begin
            if (!cr[i]) assert (!m[i] && !q[i] && !en[i] && !dq[i]);
            // switching on, the ones move along the chain; switching off, the zeros
            if (dut.st == 1) assert (!m[i] && !q[i] && !en[i] && !dq[i]);
            if (dut.st == 2) assert ((!m[i] || dq[i]) && (!q[i] || m[i]) && (!en[i] || q[i]) && (!da[i] || en[i]) && (!am[i] || da[i]) && (!ak[i] || am[i]));
            if (dut.st == 3 && hot[i]) assert (m[i] && q[i] && en[i] && am[i] && ak[i] && dq[i] && da[i]);
            if (dut.st == 4 && hot[i]) assert ((!dq[i] || m[i]) && (!m[i] || q[i]) && (!q[i] || en[i]) && (!en[i] || da[i]) && (!da[i] || am[i]) && (!am[i] || ak[i]));
            if (dut.st != 5 && !hot[i]) assert (!da[i] && !am[i] && !ak[i]);
            if (dut.st == 0 || dut.st == 1 || dut.st == 6) assert (!da[i] && !am[i] && !ak[i]);
            if (dut.st == 5) begin
                assert (dut.tmr <= 3);
                if (dut.tmr >= 1) assert (!da[i]);
                if (dut.tmr >= 2) assert (!am[i]);
                if (dut.tmr >= 3) assert (!ak[i]);
            end
        end
    end
`endif
`ifdef COVER
    always @(posedge g) assume (cclk != cc1);           // a regular control clock keeps the search short
    reg [3:0] seen = 0;
    always @(posedge g) begin if (o) seen[active] <= 1'b1; end
    always @(*) begin two_clocks_used: cover (ready && seen[0] && seen[1]); dead_clock_left: cover (forced && ready && o); end
`endif
`endif
endmodule
