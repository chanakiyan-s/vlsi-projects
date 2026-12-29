// The divider against a specification that counts half clocks. Ratio, load strobe
// and their timing are free. clk toggles in every step, so one step is half a clock.
module fv_div #(parameter W = 3, FW = 2) (input wire gclk);
    (* gclk *) wire g;
    reg clk = 1'b0; always @(posedge g) clk <= !clk;
    reg [1:0] n = 0; always @(posedge g) if (n != 3) n <= n + 1'b1;
    wire rst_n = (n == 3);
    (* anyseq *) wire ld_a; (* anyseq *) wire [W-1:0] di_a; (* anyseq *) wire [FW-1:0] df_a;
    reg ld = 0; reg [W-1:0] di = 0; reg [FW-1:0] df = 0;            // change after a falling edge
    always @(posedge g) if (clk) begin ld <= ld_a; di <= di_a; df <= df_a; end
    wire busy, tick, o;
    clkdiv #(.W(W), .FW(FW), .RST_DIV(1)) dut (.clk(clk), .rst_n(rst_n), .div_load(ld), .div_int(di), .div_frac(df),
        .div_busy(busy), .tick(tick), .clk_o(o));

    // Specification: settings wait in p_*, a period of len clocks is 2*len steps long
    reg run = 0, pv = 0; reg [W-1:0] pi = 0, ci = 1; reg [FW-1:0] pf = 0, cf = 0, ph = 0;
    reg [W+1:0] left = 0, len = 0;      // half clocks left after this one; len in clocks
    wire [W-1:0]  ni = pv ? pi : ci;
    wire [FW-1:0] nf = pv ? pf : cf;
    wire [FW:0]   sum = (pv ? 0 : ph) + nf;
    wire [W+1:0]  nl = (ni == 0) ? 0 : ni + sum[FW];
    always @(posedge g) if (rst_n) begin
        if (left != 0) left <= left - 1'b1;
        if (!clk) begin                                             // a rising edge comes now
            run <= 1'b1;
            if (run && left == 0) begin
                len <= nl; left <= (nl == 0) ? 1 : 2 * nl - 1; ci <= ni; cf <= nf; ph <= sum[FW-1:0]; pv <= 1'b0;
            end
            if (ld) begin pv <= 1'b1; pi <= di; pf <= df; end
        end
    end
    wire [W+1:0] done = 2 * len - 1 - left;                         // half clocks already over
    always @(*) if (rst_n) begin
        output_is_spec: assert (o == (run && len != 0 && done < len));
        busy_is_spec:   assert (busy == pv);
    end

`ifndef NOINV
    // ---- how the DUT's registers relate to the specification (for the induction).
    // Yosys joins these wires with the DUT's own signals when it flattens.
    (* hierconn *) wire \dut.run , \dut.odd , \dut.pos , \dut.neg , \dut.u_byp.en_l ;
    (* hierconn *) wire [W-1:0]  \dut.rem , \dut.lo , \dut.cur_int , \dut.new_int ;
    (* hierconn *) wire [FW-1:0] \dut.acc , \dut.cur_frac , \dut.new_frac ;
    wire [W+1:0] left_clk = left >> 1, half_len = len >> 1, done_clk = done >> 1;
    always @(*) if (!rst_n) assert (!run && !pv && len == 0 && left == 0 && ci == 1 && cf == 0 && ph == 0);
    always @(*) if (rst_n) begin
        assert (dut.run == run && dut.cur_int == ci && dut.cur_frac == cf && dut.acc == ph);
        if (pv) assert (dut.new_int == pi && dut.new_frac == pf);
        if (!run) assert (left == 0 && len == 0);
        if (left != 0 || len != 0) assert (left[0] == clk);
        assert (len <= (1 << W));
        if (len == 0) assert (left <= 1); else assert (left <= 2 * len - 1);
        assert (dut.rem == left_clk);
        if (len != 0) assert (dut.lo == len - half_len && dut.odd == len[0]);
        assert (dut.pos == (len >= 2 && done_clk < half_len));
        assert (dut.neg == (len >= 2 && len[0] && done != 0 && done <= 2 * half_len));
        if (clk) assert (dut.u_byp.en_l == (run && len == 1));
    end
`endif
endmodule
