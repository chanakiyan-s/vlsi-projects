`timescale 1ns/1ps
// =============================================================================
// Measured lessons: what goes wrong when a crossing is done badly, and how much
// margin the good ones have. Every table is printed twice where it matters: with
// ideal flops (ordinary RTL simulation) and with the synchroniser model.
// =============================================================================
module tb_lessons;
    localparam DW = 8;
    reg s_clk = 0, d_clk = 0, s_rst_n = 1, d_rst_n = 1;
    real sh = 5.0, dh = 12.7;
    always #(sh) s_clk = ~s_clk;
    always #(dh) d_clk = ~d_clk;
    integer errors = 0;
    task must(input ok, input [8*60-1:0] m); if (ok !== 1'b1) begin errors = errors + 1; $display("  [ERR] not as expected: %0s", m); end endtask
    task window(input real w); begin cdc_cfg.window = w; cdc_cfg.hold = w / 10; end endtask
    task rst; begin #1 s_rst_n = 0; d_rst_n = 0; repeat (3) @(posedge d_clk); repeat (3) @(posedge s_clk); #1 s_rst_n = 1; d_rst_n = 1; repeat (4) @(posedge d_clk); end endtask

    // ---------------------------------------------------------------- L1 naive bus
    reg [DW-1:0] nb_in = 0; wire [DW-1:0] nb_out;
    reg [DW-1:0] nb_a = 0, nb_b = 0;      // the last two values sent
    naive_bus #(.W(DW)) u_nb (.s_clk(s_clk), .s_bus(nb_in), .d_clk(d_clk), .d_rst_n(d_rst_n), .d_bus(nb_out));
    integer nb_bad = 0, nb_n = 0; reg nb_on = 0;
    always @(posedge d_clk) if (nb_on && nb_out !== nb_a && nb_out !== nb_b) nb_bad = nb_bad + 1;
    task l1(output integer bad); integer i; begin
        nb_in = 0; nb_a = 0; nb_b = 0; rst; nb_bad = 0; nb_on = 1;
        for (i = 0; i < 5000; i = i + 1) begin
            @(posedge s_clk) nb_in <= $urandom; #1 nb_a = nb_b; nb_b = nb_in;
            repeat (14) @(posedge s_clk);                 // much slower than the destination
        end
        nb_on = 0; bad = nb_bad;
    end endtask

    // ------------------------------------------------------- L2 pulses, naive and toggle
    reg pu = 0; wire np_out, tp_out;
    naive_pulse u_np (.s_clk(s_clk), .s_pulse(pu), .d_clk(d_clk), .d_rst_n(d_rst_n), .d_pulse(np_out));
    cdc_pulse   u_tp (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_pulse(pu), .d_clk(d_clk), .d_rst_n(d_rst_n), .d_pulse(tp_out));
    integer np = 0, tp = 0;
    always @(posedge d_clk) begin np = np + np_out; tp = tp + tp_out; end
    task l2(input integer gap, output integer a, output integer b); integer i; begin   // gap in s_clk cycles
        rst; np = 0; tp = 0;
        for (i = 0; i < 2000; i = i + 1) begin
            @(posedge s_clk) pu <= 1; if (gap > 1) begin @(posedge s_clk) pu <= 0; repeat (gap - 2) @(posedge s_clk); end
        end
        @(posedge s_clk) pu <= 0; repeat (10) @(posedge d_clk);
        a = 2000 - np; b = 2000 - tp;
    end endtask

    // ------------------------------------------------------------- L3 glitch, L4 one-hot
    reg gl_en = 0, sel = 0; wire gl_out, oa, ob, ow;
    naive_glitch u_gl (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_en(gl_en), .d_clk(d_clk), .d_rst_n(d_rst_n), .d_err(gl_out));
    naive_onehot u_oh (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_sel(sel), .d_clk(d_clk), .d_rst_n(d_rst_n), .d_a(oa), .d_b(ob), .d_wrong(ow));
    integer gl = 0, oh = 0; reg oh_on = 0;
    always @(posedge d_clk) begin if (gl_out) gl = gl + 1; if (oh_on && ow) oh = oh + 1; end
    task l34(output integer a, output integer b); begin
        rst; gl = 0; oh = 0; oh_on = 1;
        repeat (20000) begin @(posedge s_clk); gl_en <= 1; sel <= ($urandom % 4 == 0) ? ~sel : sel; end
        gl_en <= 0; oh_on = 0; a = gl; b = oh;
    end endtask

    // ------------------------------------------- L5 one side reset alone, raw resets
    integer r5bad = 0;
    reg sa = 1, da = 1;                    // reset requests of each side
    wire srw, drw, srp, drp;               // raw (each side its own) and paired
    cdc_reset_sync u_rs (.clk(s_clk), .arst_n(sa), .rst_n(srw));
    cdc_reset_sync u_rd (.clk(d_clk), .arst_n(da), .rst_n(drw));
    cdc_reset_pair u_rp (.s_clk(s_clk), .s_arst_n(sa), .s_rst_n(srp), .d_clk(d_clk), .d_arst_n(da), .d_rst_n(drp));
    genvar g;
    generate for (g = 0; g < 6; g = g + 1) begin : r5
        wire sr = (g < 3) ? srw : srp, dr = (g < 3) ? drw : drp;
        wire v, r; wire [15:0] q; reg [15:0] n = 0; reg [15:0] quota = 0;
        integer last = -1, bad = 0, got = 0;
        wire sv = (quota != 0) && sr;
        if (g % 3 == 0)      cdc_hs4   #(.DW(16)) u (.s_clk(s_clk), .s_rst_n(sr), .s_valid(sv), .s_ready(r), .s_data(n), .d_clk(d_clk), .d_rst_n(dr), .d_valid(v), .d_ready(1'b1), .d_data(q));
        else if (g % 3 == 1) cdc_hs2   #(.DW(16)) u (.s_clk(s_clk), .s_rst_n(sr), .s_valid(sv), .s_ready(r), .s_data(n), .d_clk(d_clk), .d_rst_n(dr), .d_valid(v), .d_ready(1'b1), .d_data(q));
        else                 cdc_fifo2 #(.DW(16)) u (.s_clk(s_clk), .s_rst_n(sr), .s_valid(sv), .s_ready(r), .s_data(n), .d_clk(d_clk), .d_rst_n(dr), .d_valid(v), .d_ready(1'b1), .d_data(q));
        always @(posedge s_clk) if (sv && r) begin n <= n + 1; quota <= quota - 1; end
        // the data is a running number, so a word that isn't newer than the last one
        // was repeated or invented
        always @(posedge d_clk) if (dr && v) begin if ($signed({1'b0, q}) <= last) bad = bad + 1; last = q; got = got + 1; end
    end endgenerate
    integer b5 [0:5]; integer m5 [0:5]; integer g0 [0:5]; integer h0 [0:5];
    `define R5(i) begin b5[i] = b5[i] + (r5[i].bad != g0[i]); m5[i] = m5[i] + (r5[i].got - h0[i] != 4); end
    `define S5(i) begin h0[i] = r5[i].got; r5[i].quota = 4; end
    `define G5(i) g0[i] = r5[i].bad;
    `define Q5(i) r5[i].quota = 
    task l5(input which, input busy); integer t, k; real slow; begin
        slow = sh > dh ? sh : dh;
        for (k = 0; k < 6; k = k + 1) begin b5[k] = 0; m5[k] = 0; end
        for (t = 0; t < 500; t = t + 1) begin
            // a clean start of both sides, then 1 to 4 words
            sa = 0; da = 0; #(5*slow) sa = 1; da = 1; #(10*slow);
            k = 1 + $urandom % 4;
            @(negedge s_clk) `G5(0) `G5(1) `G5(2) `G5(3) `G5(4) `G5(5)
            `Q5(0) k; `Q5(1) k; `Q5(2) k; `Q5(3) k; `Q5(4) k; `Q5(5) k;
            if (busy) #(20 + $urandom % 300); else #(80*slow);
            // now reset one side only, and let everything settle
            #($urandom % 10) if (which) da = 0; else sa = 0;
            @(negedge s_clk);
            `Q5(0) 0; `Q5(1) 0; `Q5(2) 0; `Q5(3) 0; `Q5(4) 0; `Q5(5) 0;
            #(5*slow) sa = 1; da = 1; #(50*slow);
            // four new words must arrive as four words
            @(negedge s_clk) `S5(0) `S5(1) `S5(2) `S5(3) `S5(4) `S5(5)
            #(80*slow);
            `R5(0) `R5(1) `R5(2) `R5(3) `R5(4) `R5(5)
        end
        $display("  %3.0f to %3.0f MHz, %0s side, %0s | %4d %4d | %4d %4d | %4d %4d | %4d %4d | %4d %4d | %4d %4d", 500.0/sh, 500.0/dh, which ? "destination" : "source     ", busy ? "in traffic" : "idle      ",
                 b5[0], m5[0], b5[1], m5[1], b5[2], m5[2], b5[3], m5[3], b5[4], m5[4], b5[5], m5[5]);
        r5bad = r5bad + b5[0] + b5[1] + b5[2];
        must(b5[3] + b5[4] + b5[5] + m5[3] + m5[4] + m5[5] == 0, "paired resets are clean");
    end endtask

    // -------------------------------------------------- L6 wire delay and skew margins
    reg w_go = 0;
    generate for (g = 2; g < 5; g = g + 1) begin : m6
        wire r, v; wire [DW-1:0] q; reg [DW-1:0] n = 0, e = 0; integer bad = 0, got = 0;
        cdc_hs2 #(.DW(DW), .STAGES(g)) u (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_valid(w_go), .s_ready(r), .s_data(n),
                                          .d_clk(d_clk), .d_rst_n(d_rst_n), .d_valid(v), .d_ready(1'b1), .d_data(q));
        always @(posedge s_clk or negedge s_rst_n) if (!s_rst_n) n <= 0; else if (w_go && r) n <= n + 37;
        always @(posedge d_clk or negedge d_rst_n) if (!d_rst_n) e = 0; else if (v) begin got = got + 1; if (q !== e) bad = bad + 1; e = e + 37; end
    end endgenerate
    reg  [DW-1:0] cnt = 0; wire [DW-1:0] dcnt; reg [DW-1:0] dc_q = 0; reg [DW-1:0] step; integer gb = 0, gn = 0; reg g_on = 0;
    cdc_gray #(.W(DW)) u_g6 (.s_clk(s_clk), .s_rst_n(s_rst_n), .s_bin(cnt), .d_clk(d_clk), .d_rst_n(d_rst_n), .d_bin(dcnt));
    always @(posedge s_clk or negedge s_rst_n) if (!s_rst_n) cnt <= 0; else cnt <= cnt + 1;
    // the counter only goes up, by d period / s period = 1.4 on average per sample,
    // so a step of more than 5 or backwards is a garbled value
    always @(posedge d_clk) begin step = dcnt - dc_q; if (g_on) begin gn = gn + 1; if (step > 5) gb = gb + 1; end dc_q = dcnt; end

    integer a, b, c, d, i, x2, x3, x4; real f;
    initial begin
        $display("L1  8-bit bus, two flops per bit, 5000 random words (100 MHz to 39 MHz)");
        window(0);   l1(a); $display("    ordinary simulation         : %4d samples that were never sent", a);
        window(2.0); l1(b); $display("    with the synchroniser model : %4d samples that were never sent", b);
        must(a == 0 && b > 0, "naive bus hides in ordinary simulation");

        $display("L2  2000 one-cycle pulses, 100 MHz to 39.4 MHz (destination period = 2.54 source cycles)");
        $display("    distance  |  lost, ordinary simulation  |  lost, synchroniser model");
        $display("    (cycles)  |  two flops      toggle      |  two flops      toggle");
        for (i = 1; i <= 7; i = i + 1) begin
            window(0); l2(i, a, b); window(2.0); l2(i, c, d);
            $display("    %4d      |  %8d    %8d      |  %8d    %8d", i, a, b, c, d);
            if (i >= 3) must(b == 0 && d == 0, "toggle is safe when pulses are far enough apart");
            if (i >= 2) must(a > 0 && c > 0, "two flops lose pulses at any distance");
        end

        window(0); cdc_cfg.skew = 0;     l34(a, b);
        window(2.0); cdc_cfg.skew = 2.0; l34(c, d); cdc_cfg.skew = 0;
        $display("L3  XOR in front of a synchroniser, result should always be 0: %0d wrong samples in ordinary simulation, %0d with wire skew", a, c);
        $display("L4  two one-hot bits, one synchroniser each: %0d samples with both or none in ordinary simulation, %0d with the model", b, d);
        must(a == 0 && b == 0 && c > 0 && d > 0, "glitch and reconvergence hide in ordinary simulation");

        $display("L5  reset of one side only, 500 trials each. First number: trials with a repeated or invented word.");
        $display("    Second number: trials in which four words sent later did not arrive as four words.");
        $display("                                               |        each side its own reset        |          cdc_reset_pair");
        $display("                                               |    hs4    |    hs2    |   fifo2   |    hs4    |    hs2    |   fifo2");
        window(2.0);
        for (i = 0; i < 2; i = i + 1) begin
            if (i) begin sh = 12.7; dh = 5.0; end
            l5(0, 0); l5(1, 0); l5(0, 1); l5(1, 1);
        end
        sh = 5.0;
        must(r5bad > 0, "separate resets fail");

        $display("L6  slowest data wire (in destination periods) and wrong words of cdc_hs2, by number of synchroniser stages");
        $display("    delay |  2 stages |  3 stages |  4 stages");
        window(2.0); dh = 7.03;
        for (i = 1; i <= 11; i = i + 1) begin
            case (i) 1: f = 1.0; 2: f = 1.5; 3: f = 1.9; 4: f = 2.1; 5: f = 2.5; 6: f = 2.9; 7: f = 3.1; 8: f = 3.5; 9: f = 3.9; 10: f = 4.1; default: f = 4.5; endcase
            cdc_cfg.dly = f * 14.06; rst; m6[2].bad = 0; m6[3].bad = 0; m6[4].bad = 0; m6[2].got = 0; m6[3].got = 0; m6[4].got = 0;
            w_go = 1; repeat (4000) @(posedge d_clk); x2 = m6[2].bad; x3 = m6[3].bad; x4 = m6[4].bad;
            $display("    %4.1f  | %4.1f %%    | %4.1f %%    | %4.1f %%", f, 100.0*x2/m6[2].got, 100.0*x3/m6[3].got, 100.0*x4/m6[4].got);
            w_go = 0; repeat (40) @(posedge d_clk);
            must((f < 2.0) == (x2 == 0), "2 stages allow 2 periods");
            must((f < 3.0) == (x3 == 0), "3 stages allow 3 periods");
            must((f < 4.0) == (x4 == 0), "4 stages allow 4 periods");
        end
        cdc_cfg.dly = 0;

        $display("    skew between the bits of a Gray counter that changes in every source cycle (in source periods), window 0.05");
        window(0.5); cdc_cfg.hold = 0.05;
        for (i = 0; i <= 8; i = i + 1) begin
            f = (i < 4) ? 0.3 * i : 0.9 + 0.1 * (i - 3);
            cdc_cfg.skew = f * 10.0; rst; repeat (10) @(posedge d_clk); gb = 0; gn = 0; g_on = 1;
            repeat (20000) @(posedge d_clk); g_on = 0;
            $display("    %4.1f  | %0d garbled values in %0d samples", f, gb, gn);
            if (f < 0.94) must(gb == 0, "Gray is safe with less than one period of skew");
            if (f > 1.15) must(gb > 0, "Gray breaks with more than one period of skew");
        end
        if (errors == 0) $display("*** LESSONS AS EXPECTED ***"); else $display("*** TEST FAILED : %0d surprises ***", errors);
        $finish;
    end
    initial begin #1_000_000_000 $display("*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
