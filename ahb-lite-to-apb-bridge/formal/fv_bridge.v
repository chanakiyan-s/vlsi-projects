// Formal proof for the bridge (Yosys + Z3). All inputs are free, except for the
// assumptions marked "assume". `pick` lets the solver choose ANY legal transfer and
// follow it, so what is proved for that one holds for every transfer.
module fv_bridge #(parameter NSLV = 3, LL = 0, POSTED = 1, TIMEOUT = 0) (
    input wire hclk, hresetn, pclken, hsel, hwrite, other_ready, bwerr_clr, pick,
    input wire [31:0] haddr, hwdata, input wire [1:0] htrans, input wire [2:0] hsize, input wire [3:0] hprot,
    input wire [NSLV-1:0] pready, pslverr, input wire [32*NSLV-1:0] prdata
);
    wire hreadyout, hresp, penable, pwrite, bwerr; wire [31:0] hrdata, paddr, pwdata, bwerr_addr;
    wire [NSLV-1:0] psel; wire [3:0] pstrb; wire [2:0] pprot;
    reg own = 0;                                   // our data phase
    wire hready = own ? hreadyout : other_ready;
    ahb_apb_bridge #(.NSLV(NSLV), .LOW_LATENCY(LL), .POSTED(POSTED), .TIMEOUT(TIMEOUT)) dut (.*);

    // internal registers, used only to help the induction
    (* hierconn *) wire \dut.u_ahb.a_valid ;  wire s_valid = \dut.u_ahb.a_valid ;
    (* hierconn *) wire \dut.u_ahb.a_bad ;  wire s_bad = \dut.u_ahb.a_bad ;
    (* hierconn *) wire \dut.u_ahb.a_issued ;  wire s_issued = \dut.u_ahb.a_issued ;
    (* hierconn *) wire \dut.u_ahb.a_write ;  wire s_write = \dut.u_ahb.a_write ;
    (* hierconn *) wire \dut.u_ahb.a_posted ;  wire s_posted = \dut.u_ahb.a_posted ;
    (* hierconn *) wire \dut.u_ahb.r_err1 ;  wire e1 = \dut.u_ahb.r_err1 ;
    (* hierconn *) wire \dut.u_ahb.r_err2 ;  wire e2 = \dut.u_ahb.r_err2 ;
    (* hierconn *) wire \dut.u_apb.posted ;  wire o_posted = \dut.u_apb.posted ;
    (* hierconn *) wire [31:0] \dut.u_ahb.a_addr ;
    (* hierconn *) wire [NSLV-1:0] \dut.u_ahb.a_sel ;
    (* hierconn *) wire [3:0] \dut.u_ahb.a_strb ;
    (* hierconn *) wire [2:0] \dut.u_ahb.a_prot ;

    localparam CW = TIMEOUT == 0 ? 1 : $clog2(TIMEOUT + 1);
    wire [CW-1:0] cnt_i;
`ifdef WATCHDOG
    (* hierconn *) wire [CW-1:0] \dut.u_apb.g_tmo.cnt ;  assign cnt_i = \dut.u_apb.g_tmo.cnt ;
`else
    assign cnt_i = 0;
`endif

    reg past = 0; always @(posedge hclk) past <= 1;
    always @* if (!past) assume (!hresetn);

    // ------------------------------------------------ the transfer rules again
    wire accept = hsel && hready && htrans[1];
    wire legal  = haddr[15:12] < NSLV && (hsize == 0 || (hsize == 1 && !haddr[0]) || (hsize == 2 && haddr[1:0] == 0));
    wire [3:0] lanes = !hwrite ? 4'd0 : hsize == 0 ? (4'd1 << haddr[1:0]) : hsize == 1 ? (4'd3 << haddr[1:0]) : 4'd15;
    integer i; reg [31:0] seld; reg [31:0] acc = 0;
    always @* begin seld = 0; for (i = 0; i < NSLV; i = i + 1) if (psel[i]) seld = prdata[32*i +: 32]; end
    wire answered = |(psel & pready);
    wire gave_up  = TIMEOUT != 0 && acc == TIMEOUT - 1 && !answered;
    wire fin      = pclken && penable && (answered || gave_up);
    wire fin_bad  = gave_up || |(psel & pslverr);

    // ------------------------------------------------ bookkeeping
    reg [1:0] open = 0;                             // accepted, not yet finished on APB
    reg own_bad = 0, own_post = 0, own_wr = 0, own_done = 0, own_fail = 0; reg [31:0] own_rd = 0;
    reg trk = 0, trk_w1 = 0, f_wr = 0; reg [1:0] ahead = 0; reg [31:0] f_addr = 0, f_wd = 0; reg [3:0] f_strb = 0; reg [2:0] f_prot = 0;
    reg [NSLV-1:0] f_sel = 0;
    // the transfer in our data phase is the newest one: it ends when it is the only one open
    wire own_fin = fin && open == 1 && own && !own_bad && !own_post && !own_done;
    always @(posedge hclk)
        if (!hresetn) begin own <= 0; open <= 0; acc <= 0; trk <= 0; trk_w1 <= 0; own_done <= 0; end
        else begin
            if (pclken) acc <= (penable && !fin) ? acc + 1 : 0;
            open <= open + (accept && legal) - fin;
            if (own_fin) begin own_done <= 1; own_fail <= fin_bad; own_rd <= pwrite ? 0 : seld; end
            if (hready) begin
                own <= accept; own_bad <= !legal; own_wr <= hwrite; own_done <= 0;
                own_post <= POSTED && hwrite && hprot[2];
            end
            trk_w1 <= 0;
            if (trk_w1) f_wd <= hwdata;
            if (trk && fin) begin if (ahead == 0) trk <= 0; else ahead <= ahead - 1; end
            if (accept && legal && pick && !trk) begin
                trk <= 1; trk_w1 <= 1; ahead <= open - fin; f_wr <= hwrite; f_addr <= haddr & ~32'd3; f_strb <= lanes;
                f_sel <= 1 << haddr[15:12]; f_prot <= {!hprot[0], 1'b0, hprot[1]};
            end
        end

    reg was = 0; always @(posedge hclk) was <= hresetn;   // no reset in the last clock
    always @(posedge hclk) if (hresetn && past) begin
        // assumption: an AHB master keeps HWDATA during wait states
        if (was && $past(own && !hreadyout)) assume ($stable(hwdata));

        // ---- P1 APB protocol
        p1_onehot:  assert ((psel & (psel - 1'b1)) == 0);
        p1_enable:  assert (!penable || psel != 0);
        if (was) begin
            if ($past(!pclken)) p1_pclk: assert ($stable({psel, penable, paddr, pwrite, pwdata, pstrb, pprot}));
            if ($past(pclken && psel != 0 && !penable)) p1_setup: assert (penable);
            if ($past(psel != 0 && !fin)) p1_stable: assert ($stable({psel, paddr, pwrite, pwdata, pstrb, pprot}));
            if ($past(penable && !fin)) p1_wait: assert (penable);
            if (psel == 0) p1_hold: assert ($stable({paddr, pwrite, pwdata, pstrb, pprot}));   // quiet when idle
            if ($past(fin || psel == 0)) p1_newsetup: assert (!penable);
        end
        if (psel != 0 && !pwrite) p1_rdstrb: assert (pstrb == 0);
        if (TIMEOUT != 0) p1_limit: assert (acc < TIMEOUT);

        // without posting and with registered answers, APB always gets an idle cycle.
        // The testbench relies on this: it does not ask for back-to-back coverage there.
        if (LL == 0 && POSTED == 0 && was && $past(fin)) p1_gap: assert (psel == 0);

        // ---- P2 AHB answer
        if (!own) p2_idle: assert (hreadyout && !hresp);
        if (was && $past(hresp && !hreadyout)) p2_err2: assert (hresp && hreadyout);
        if (hresp && hreadyout) p2_err1: assert (was && $past(hresp && !hreadyout));

        // ---- P3 the answer is the right one
        if (own && hreadyout) begin
            p3_kind: assert (hresp == (own_bad || (!own_post && (own_done ? own_fail : fin_bad))));
            if (!own_bad && !own_post) begin
                p3_after: assert (own_done || own_fin);         // never before the APB transfer is over
                if (!hresp && !own_wr) p3_data: assert (hrdata == (own_done ? own_rd : seld));
            end
        end

        // ---- P4 nothing lost, nothing twice, nothing invented
        p4_count: assert (open == (s_valid && !s_bad && !s_issued) + (psel != 0));
        // ---- P5 the followed transfer appears on APB unchanged and in order
        if (trk && ahead == 0 && psel != 0) begin
            p5_ctrl: assert (psel == f_sel && paddr == f_addr && pwrite == f_wr && pstrb == f_strb && pprot == f_prot);
            if (f_wr) p5_wdata: assert (pwdata == (trk_w1 ? hwdata : f_wd));
        end

        // ---- invariants for the induction (also proved)
        if (POSTED == 0) i_nopost: assert (!s_posted && !o_posted);
        i_ahead: assert (!trk || ahead < open);
        i_max:   assert ((!trk || ahead <= 1) && open <= 2);
        if (s_valid && !s_bad && !s_write) i_strb: assert (\dut.u_ahb.a_strb == 0);
        if (s_valid && !s_bad) i_sel: assert (\dut.u_ahb.a_sel != 0 && (\dut.u_ahb.a_sel & (\dut.u_ahb.a_sel - 1'b1)) == 0);
        if (TIMEOUT != 0) i_cnt: assert (cnt_i == acc);
        i_own:   assert (own == s_valid && (!own || own_bad == s_bad));
        if (own && !own_bad) i_attr: assert (own_wr == s_write && own_post == s_posted);
        if (trk && (ahead == 1 || psel == 0)) begin
            i_slot: assert (s_valid && !s_bad && !s_issued && \dut.u_ahb.a_addr == f_addr && \dut.u_ahb.a_sel == f_sel
                            && \dut.u_ahb.a_strb == f_strb && \dut.u_ahb.a_prot == f_prot && s_write == f_wr);
            if (!trk_w1) i_wd: assert (f_wd == hwdata || !f_wr);
        end
        if (trk_w1) i_w1: assert (trk && own);
        i_err:  assert (!(e1 && e2) && (!(e1 || e2) || (own && (own_bad || (own_done && own_fail && !own_post)))));
        if (own && own_bad) i_bad: assert (e1 || e2);
        if (own && !own_bad && !own_post) begin
            i_done:  assert (!own_done || s_issued);
            i_iss:   assert (!(s_issued && !own_done) || (psel != 0 && !o_posted && pwrite == s_write));
            if (own_done && own_fail) i_fail: assert (e1 || e2);
            if (own_done && !own_fail) i_ok:  assert (hreadyout && !hresp && (own_wr || hrdata == own_rd));
            if (psel != 0 && !s_issued) i_oth: assert (o_posted);
        end
        if (psel != 0 && !o_posted) i_np: assert (own && !own_bad && !own_post && s_issued && !own_done);
        if (own && !own_bad && own_post && psel != 0) i_op: assert (o_posted);
        if (own_done && own_wr) i_rd0: assert (own_rd == 0);
        if (LL && own && !own_bad && own_done && !own_fail) i_ll: assert (0);   // answered in the same clock
        if (own && own_post && !own_bad) i_pi: assert (LL ? !s_issued : hreadyout == s_issued);
    end

    // ---- bounded check: with PCLK at least every 2nd clock, a transfer always ends
    reg [7:0] stall = 0;
    always @(posedge hclk) stall <= (hresetn && own && !hreadyout) ? stall + 1 : 0;
`ifdef LIVE
    reg [1:0] acc2 = 0;
    always @(posedge hclk) if (pclken) acc2 <= (penable && !fin) ? acc2 + 1 : 0;
    always @(posedge hclk) if (past) begin
        assume (pclken || $past(pclken));
        if (acc2 == 2) assume (answered);            // at most 2 wait states
        l_end: assert (stall <= 19);
    end
`endif
`ifdef COVER
    always @(posedge hclk) if (hresetn && past) begin
        c_err:    cover (own && !own_bad && hresp && hreadyout);
        c_bwerr:  cover (bwerr);
        c_b2b:    cover (was && $past(fin) && psel != 0 && $past(psel) != psel);
        c_two:    cover (open == 2 && trk && ahead == 1);
        c_read:   cover (trk == 0 && own && own_wr == 0 && hreadyout && !hresp && hrdata == 32'hCAFE_F00D);
    end
`endif
endmodule
