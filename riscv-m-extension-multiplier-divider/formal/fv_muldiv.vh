// Formal properties, included at the end of muldiv_unit when FORMAL is defined.
//
// The proof is an induction over whole operations instead of single clocks.
//   GOOD(state) : the unit is waiting (IDLE or RESP), both cores are idle, and every result
//                 that is marked as reusable really is the result for a_q and b_q.
//   Base (FV_BASE) : reset leads to a GOOD state.
//   Step           : from ANY good state, whatever happens at the inputs, the unit is in a
//                    good state again after at most `FV_MAX clocks, and every answer on the
//                    way is right.
// Together: every answer is right, forever, for all operands and all orders of operations.
// Nothing here looks at how a multiplication or division is done. Division is checked by
// its definition: q * d + r = n, |r| < |d|, and r has the sign of n.
    localparam FX = 2*XLEN + 2;

    function signed [FX-1:0] f_ext(input s, input w, input [XLEN-1:0] v);
        f_ext = w ? {{FX-H{s & v[H-1]}}, v[H-1:0]} : {{FX-XLEN{s & v[XLEN-1]}}, v};
    endfunction

    // is q, r the right answer to n / d ?
    function f_div_ok(input s, input w, input [XLEN-1:0] n0, input [XLEN-1:0] d0,
                      input [XLEN-1:0] q0, input [XLEN-1:0] r0);
        reg signed [FX-1:0] fn, fd, fq, fr, an, ar, ad;
        reg ovf;
        begin
            fn = f_ext(s, w, n0); fd = f_ext(s, w, d0);
            fq = f_ext(s, w, q0); fr = f_ext(s, w, r0);
            ar = (fr < 0) ? -fr : fr; ad = (fd < 0) ? -fd : fd;
            ovf = s && (&(w ? {{XLEN-H{1'b1}}, d0[H-1:0]} : d0)) &&
                  (w ? n0[H-1:0] == {1'b1, {H-1{1'b0}}} : n0 == {1'b1, {XLEN-1{1'b0}}});
            if (fd == 0)  f_div_ok = (&(w ? {{XLEN-H{1'b1}}, q0[H-1:0]} : q0)) && fr == fn;
            else if (ovf) f_div_ok = (fq == fn) && (fr == 0);
            else          f_div_ok = (fq * fd + fr == fn) && (ar < ad) && (fr == 0 || (fr < 0) == (fn < 0));
        end
    endfunction

    wire signed [FX-1:0] f_a = f_ext(mul_mode[1], 1'b0, a_q);
    wire signed [FX-1:0] f_b = f_ext(mul_mode[0], 1'b0, b_q);
    wire signed [FX-1:0] f_p = f_a * f_b;

    wire f_wait = (st == IDLE) || (st == RESP);
    // GOOD has three parts: control, saved product, saved quotient and remainder
    wire f_ctl  = f_wait && !m_busy && !d_busy && !start
        && (WORD != 0 || (!word_q && !div_mode[0]))
        && (!word_q || op_q[2] || op_q[1:0] == 2'b00)
        && (st != RESP || (op_q[2] ? have_div && div_mode == {~op_q[0], word_q}
                                   : have_mul && (op_q[1:0] == 2'b00 ||
                                                  mul_mode == {op_q[1:0] != 2'b11, ~op_q[1]})));
    wire f_mgood = !have_mul || {m_hi, m_lo} == f_p[2*XLEN-1:0];
    wire f_dgood = !have_div || f_div_ok(div_mode[1], div_mode[0], a_q, b_q, d_q, d_r);

    reg       f_first = 1'b1;
    reg       f_back  = 1'b0;                 // the operation of this proof step is over
    reg [7:0] f_n     = 8'd0;
    always @(posedge clk) begin
        f_first <= 1'b0;
        if (!f_first && f_wait) f_back <= 1'b1;
        if (f_wait) f_n <= 8'd0; else f_n <= f_n + 1'b1;
    end

`ifdef FV_BASE
    always @(*) if (f_first) assume (!rst_n);
    always @(*) if (!f_first) begin assume (rst_n); if (f_n == 0 && !f_back) assert (f_ctl && f_mgood && f_dgood); end
`else
    // the published answer, written without looking at the saved modes
    wire signed [FX-1:0] f_mp = f_ext(op_q[1:0] != 2'b11, word_q, a_q) * f_ext(!op_q[1], word_q, b_q);
    wire [XLEN-1:0]      f_mr = word_q ? {{XLEN-H{f_mp[H-1]}}, f_mp[H-1:0]}
                              : (op_q[1:0] == 2'b00) ? f_mp[XLEN-1:0] : f_mp[2*XLEN-1:XLEN];
    // One proof per instruction (FV_OP), because it is easier for the solver. A multiplication
    // must leave a correct product, and must not touch a saved quotient that stays valid.
    // A division the other way round.
    localparam f_isdiv = (`FV_OP >= 4);
    reg [2*XLEN-1:0] f_other;                 // result registers of the other core at the start
    reg [2*XLEN+1:0] f_key;                   // and what they belong to
    reg              f_have;
    wire [2*XLEN-1:0] f_other_now = f_isdiv ? {m_hi, m_lo} : {d_q, d_r};
    wire [2*XLEN+1:0] f_key_now   = {a_q, b_q, f_isdiv ? mul_mode : div_mode};
    wire              f_have_now  = f_isdiv ? have_mul : have_div;
    always @(posedge clk) if (f_first) begin f_other <= f_other_now; f_key <= f_key_now; f_have <= f_have_now; end

    always @(*) begin
        assume (rst_n);
        if (f_first) begin
            assume (req_op == `FV_OP);
            assume (f_ctl && (f_isdiv ? f_dgood : f_mgood));
        end
        if (f_back)  assume (!req_valid);     // the next operation is the next induction step
        assert (f_n <= `FV_MAX);              // it always ends
        if (f_wait && !f_back) begin
            assert (f_ctl && (f_isdiv ? f_dgood : f_mgood));
            if (!f_first && f_have_now) assert (f_have && f_other_now == f_other && f_key_now == f_key);
            if (resp_valid && !op_q[2] && !f_isdiv) assert (resp_data == f_mr);
            if (resp_valid &&  op_q[2] &&  f_isdiv)
                assert (f_div_ok(!op_q[0], word_q, a_q, b_q, op_q[1] ? d_q : resp_data, op_q[1] ? resp_data : d_r));
            if (resp_valid && word_q) assert (resp_data[XLEN-1:H] == {XLEN-H{resp_data[H-1]}});
        end
        assert (!(req_ready && flush));
    end
    // handshake: a waiting answer stays, with the same content; the tag comes back
    always @(posedge clk) if (!f_first) begin
        if ($past(resp_valid && !resp_ready && !flush))
            assert (resp_valid && resp_data == $past(resp_data) && resp_tag == $past(resp_tag));
        if ($past(flush)) assert (!resp_valid);
        if ($past(accept)) assert (tag_q == $past(req_tag) && a_q == $past(req_a) && b_q == $past(req_b) && op_q == $past(req_op));
        else assert (tag_q == $past(tag_q) && a_q == $past(a_q) && b_q == $past(b_q) && op_q == $past(op_q));
    end
`endif
