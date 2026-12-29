`timescale 1ns/1ps
// Frame FIFO in both modes over six clock ratios, against a queue of whole frames.
module fifo_bench #(parameter DROP = 0, parameter AW = 6, parameter MAXL = 64) (
    input wire wclk, input wire rclk, input wire start, output reg finished);
    localparam DEPTH = 1 << AW;
    reg rst = 0; wire wr, rr;
    reset_sync a (.clk(wclk), .arst_n(rst), .rst_n(wr));
    reset_sync b (.clk(rclk), .arst_n(rst), .rst_n(rr));
    reg [7:0] sd = 0; reg sv = 0, sl = 0, sx = 0; wire sr, ovf; wire [AW:0] lvl;
    wire [7:0] md; wire mv, ml; reg mr = 0;
    async_frame_fifo #(.AW(AW), .MAX_LEN(MAXL), .DROP_WHEN_FULL(DROP)) dut (
        .wclk(wclk), .wrst_n(wr), .s_tdata(sd), .s_tvalid(sv), .s_tlast(sl), .s_tdrop(sx), .s_tready(sr),
        .w_overflow(ovf), .w_level(lvl), .rclk(rclk), .rrst_n(rr),
        .m_tdata(md), .m_tvalid(mv), .m_tlast(ml), .m_tready(mr));

    integer checks = 0, errors = 0, popped = 0, stored = 0, lost = 0, dropped = 0, n_ovf = 0, stalls = 0;
    task check(input ok, input [8*48-1:0] name);
        begin checks = checks + 1; if (ok !== 1'b1) begin errors = errors + 1; if (errors < 10) $display("  FAIL %0s at %0t (%m)", name, $time); end end
    endtask
    reg [8:0] q [0:65535]; reg [15:0] qw = 0, qr = 0, qv = 0;   // qv: end of the last complete frame
    integer rmode = 0, seed = 11;
    reg hv = 0; reg [8:0] hold;
    always @(posedge rclk) if (rr) begin
        if (hv && !(mv && {ml, md} === hold)) check(0, "output stable while waiting");
        hv = mv & !mr; hold = {ml, md};
        if (mv & mr) begin
            checks = checks + 1;
            if (qr == qv) check(0, "byte belongs to a complete frame");
            if ({ml, md} !== q[qr]) check(0, "byte and last flag");
            qr = qr + 1; popped = popped + 1;
        end
        #1 case (rmode) 0: mr = 1; 1: mr = $random(seed); 2: mr = (($random(seed) & 7) == 0); default: mr = 0; endcase
    end else hv = 0;
    always @(posedge wclk) if (wr) begin
        if (ovf) n_ovf = n_ovf + 1;
        if (!(lvl <= DEPTH)) check(0, "level in range");
        if (sv & !sr) stalls = stalls + 1;
        if (DROP && !sr) check(0, "receive side never waits");
    end

    // The reader may skip commit pointers, but every value it sees must be one that
    // the writer really produced, in order. A torn pointer (some bits old, some new)
    // can stay invisible in the data, so it is checked here directly.
    reg [AW:0] cl [0:4095]; integer cw = 0, cr = 0, cs;
    reg [AW:0] seen_c = 0;
    always @(dut.wcommit) if (wr) begin cl[cw % 4096] = dut.wcommit; cw = cw + 1; end
    always @(posedge rclk) if (rr && dut.rcommit != seen_c) begin
        cs = cr; while (cs < cw && cl[cs % 4096] != dut.rcommit) cs = cs + 1;
        checks = checks + 1;
        if (cs == cw) check(0, "reader sees a pointer that never existed"); else cr = cs + 1;
        seen_c = dut.rcommit;
    end

    // Writes one frame. In DROP mode the outcome depends on the synchroniser
    // delay, so the bench reads the verdict from w_overflow and checks that it
    // was justified: the FIFO must really have been (nearly) full.
    integer slack, minfree;
    task put(input integer len, input drop, input integer gaps);
        integer i, o0; reg [15:0] w0;
        begin
            w0 = qw; o0 = n_ovf; minfree = DEPTH;
            for (i = 0; i < len; i = i + 1) begin
                if (gaps && ($random(seed) & 3) == 0) begin sv = 0; @(posedge wclk); #1; end
                sv = 1; sd = $random(seed); sl = (i == len-1); sx = sl & drop;
                q[qw] = {sl, sd}; qw = qw + 1;
                #1; while (!sr) begin @(posedge wclk); #2; end
                if (DEPTH - $signed({1'b0, qw - qr}) < minfree) minfree = DEPTH - $signed({1'b0, qw - qr});
                if (sl && !drop && len <= MAXL && !DROP) qv = qw;
                @(posedge wclk); #1;
            end
            sv = 0; sl = 0; sx = 0;
            if (DROP && !drop) begin
                repeat (1) @(posedge wclk); #1;
                if (n_ovf != o0) begin
                    check(n_ovf == o0 + 1, "one overflow pulse per frame");
                    check(len > MAXL || minfree <= slack, "loss is justified");
                    qw = w0; lost = lost + 1;
                end else begin check(len <= MAXL, "too long frame is lost"); qv = qw; stored = stored + 1; end
            end else if (drop || len > MAXL) begin
                qw = w0; if (drop) dropped = dropped + 1; else lost = lost + 1;
                repeat (1) @(posedge wclk); #1 check(n_ovf == o0 + (drop ? 0 : 1), "overflow pulse for a good frame only");
            end else stored = stored + 1;
        end
    endtask
    task empty_out; integer t; begin
        t = 0; while (qr != qv && t < 20000) begin @(posedge rclk); t = t + 1; end
        repeat (12) @(posedge rclk); repeat (12) @(posedge wclk); #1
        check(qr == qv && !mv, "all frames came out"); check(lvl == 0, "level back to 0"); end
    endtask
    function integer rnd(input integer m); rnd = ($random(seed) & 32'h7FFFFFFF) % m; endfunction

    integer k, m;
    real tw, tr;
    initial begin
        finished = 0; wait (start);
        @(posedge wclk) tw = $realtime; @(posedge wclk) tw = $realtime - tw;
        @(posedge rclk) tr = $realtime; @(posedge rclk) tr = $realtime - tr;
        slack = 8 + 6 * tw / tr;                        // reads the writer can't see yet
        repeat (3) @(posedge wclk); #1 rst = 1; repeat (8) @(posedge wclk); repeat (8) @(posedge rclk); @(posedge wclk); #1;
        // nothing may appear before the last byte
        rmode = 0;
        fork put(40, 0, 1); begin : early repeat (30) begin @(posedge wclk); if (sl) disable early; check(!mv, "frame invisible until complete"); end end join
        empty_out;
        // exact capacity: with the reader stopped, 1 byte sits in the output register
        rmode = 3; repeat (4) @(posedge rclk); @(posedge wclk); #1;
        put(1, 0, 0); repeat (12) @(posedge rclk); repeat (12) @(posedge wclk); #1 check(lvl == 0 && mv, "first byte moved to the output");
        put(MAXL/2, 0, 0); put(DEPTH - MAXL/2, 0, 0); #1 check(lvl == DEPTH, "exactly full");
        check(stored == 4 && lost == 0, "full depth is usable");
        if (DROP) begin put(1, 0, 0); check(lost == 1, "one byte more is lost"); end
        else begin sv = 1; #1 check(!sr, "full FIFO makes the source wait"); sv = 0; end
        rmode = 0; empty_out;
        // two tiny frames, then silence: the second commit may hit a busy handshake
        for (k = 0; k < 24; k = k + 1) begin put(1, 0, 0); repeat (k) @(posedge wclk); #1 put(1, 0, 0); empty_out; end
        for (m = 0; m < 3; m = m + 1) begin
            rmode = m;
            for (k = 0; k < 500; k = k + 1) begin
                put(1 + rnd(k % 3 ? 20 : MAXL + 8), rnd(5) == 0, k % 2);
                if (rnd(4) == 0) begin repeat (rnd(60)) @(posedge wclk); #1; end
            end
            empty_out;
        end
        rst = 0; #50 finished = 1;
    end
endmodule

module tb_async_frame_fifo;
    integer i, total_c = 0, total_e = 0;
    reg [6:1] go = 0; wire [6:1] d0, d1;
    realtime wp [1:6]; realtime rp [1:6];
    initial begin
        wp[1] = 5;   rp[1] = 5;     wp[2] = 5;  rp[2] = 5.003;  wp[3] = 4;    rp[3] = 5;
        wp[4] = 3.2; rp[4] = 10;    wp[5] = 10; rp[5] = 3.1;    wp[6] = 4.001; rp[6] = 1.7;
    end
    genvar g;
    generate for (g = 1; g <= 6; g = g + 1) begin : c
        reg w = 0, r = 0;
        initial #1 forever #(wp[g]) w = !w;
        initial #1.7 forever #(rp[g]) r = !r;
        fifo_bench #(.DROP(0), .MAXL(50)) tx (.wclk(w), .rclk(r), .start(go[g]), .finished(d0[g]));
        fifo_bench #(.DROP(1), .MAXL(64)) rx (.wclk(w), .rclk(r), .start(go[g]), .finished(d1[g]));
        always @(posedge (d0[g] & d1[g])) begin
            $display("clocks %0.3f / %0.3f ns: wait mode %0d frames, %0d discarded, %0d too long, %0d stall clocks | loss mode %0d frames, %0d discarded, %0d lost",
                2*wp[g], 2*rp[g], tx.stored, tx.dropped, tx.lost, tx.stalls, rx.stored, rx.dropped, rx.lost);
            total_c = total_c + tx.checks + rx.checks; total_e = total_e + tx.errors + rx.errors;
            if (tx.stalls == 0 || tx.lost == 0 || rx.lost < 5) begin $display("  FAIL a case was never reached"); total_e = total_e + 1; end
        end
    end endgenerate
    initial begin
        #10 go = 6'h3F; wait (&d0 & &d1); #10;
        $display("RESULT tb_async_frame_fifo: %0s, %0d checks, %0d errors", total_e ? "FAIL" : "PASS", total_c, total_e);
        $finish;
    end
    initial begin #20_000_000 $display("RESULT tb_async_frame_fifo: FAIL, timeout"); $finish; end
endmodule
