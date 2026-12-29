`timescale 1ns/1ps
// =============================================================================
// Self-checking async FIFO testbench
//  T1  fill to full, extra writes ignored, drain to empty, extra reads ignored
//  T2  6 clock ratios x 3 traffic patterns, 2000 random words each
//  T3  reset while holding data
// The scoreboard checks order and data. Monitors check that the true number of
// stored words never goes below 0 or above DEPTH, that both flags are safe, and
// that each Gray pointer changes at most one bit per clock.
// CDC jitter: the first synchroniser flop sometimes keeps its old value for a
// bit that is changing, one extra cycle of delay. A real flop does this when
// setup time is violated, and ordinary RTL simulation never shows it.
// =============================================================================
module tb_async_fifo;
    localparam DW = 8, AW = 4, DEPTH = 16;
    reg wclk = 0, rclk = 0, arst_n = 1, wr_en = 0, rd_en = 0;
    reg [DW-1:0] wdata = 0;
    wire [DW-1:0] rdata; wire full, almost_full, empty;
    real wh = 5.0, rh = 5.0;
    always #(wh) wclk = ~wclk;
    always #(rh) rclk = ~rclk;

    async_fifo #(.DW(DW), .AW(AW), .AFULL(2)) dut (.arst_n(arst_n),
        .wclk(wclk), .wr_en(wr_en), .wdata(wdata), .full(full), .almost_full(almost_full),
        .rclk(rclk), .rd_en(rd_en), .rdata(rdata), .empty(empty));

    integer errors = 0, reads = 0, wp = 0, rp = 0, jitters = 0, saw_full = 0, saw_empty = 0, saw_af = 0;
    reg [DW-1:0] sb [0:65535];
    task err(input [8*40-1:0] m); begin errors = errors + 1; if (errors < 15) $display("  [ERR] %0s, t=%0t", m, $time); end endtask

    // ---------------- scoreboard, sampled on each side's own clock ----------------
    reg [AW:0] pw = 0, pr = 0;
    function integer ones(input [AW:0] v); integer i; begin ones = 0; for (i = 0; i <= AW; i = i + 1) ones = ones + v[i]; end endfunction
    always @(posedge wclk) if (dut.wrst_n) begin
        // the flag may be early but never late, whatever the crossing delay is
        if (wp - rp >= DEPTH - 2 && !almost_full) err("almost_full missing while nearly full");
        if (wr_en && !full) begin
            sb[wp] = wdata; wp = wp + 1;
            if (wp - rp > DEPTH) err("overflow: more words stored than DEPTH");
        end
        if (full) saw_full = saw_full + 1;
        if (almost_full && !full) saw_af = saw_af + 1;
        if (full && !almost_full) err("full without almost_full");
        if (ones(dut.wgray ^ pw) > 1) err("write Gray pointer changed several bits");
        pw = dut.wgray;
    end else pw = 0;
    always @(posedge rclk) if (dut.rrst_n) begin
        if (rd_en && !empty) begin
            if (rp >= wp) err("underflow: read a word never written");
            else if (rdata !== sb[rp]) err("wrong data or order");
            rp = rp + 1; reads = reads + 1;
        end
        if (empty) saw_empty = saw_empty + 1;
        if (ones(dut.rgray ^ pr) > 1) err("read Gray pointer changed several bits");
        pr = dut.rgray;
    end else pr = 0;

    // ---------------- CDC jitter model ----------------
    // Only bits that changed since the previous destination clock edge are
    // uncertain. Older bits have settled, so they are always captured correctly.
    reg jitter = 0;
    reg [AW:0] w_now = 0, w_old = 0, r_now = 0, r_old = 0, dw, m, dr, m2;
    reg w_new = 0, r_new = 0;
    always @(dut.wgray) begin w_old = w_now; w_now = dut.wgray; w_new = 1; end
    always @(dut.rgray) begin r_old = r_now; r_now = dut.rgray; r_new = 1; end
    always @(posedge rclk) begin
        if (jitter && dut.rrst_n && w_new) begin
            m = $random; dw = (w_now & m) | (w_old & ~m); w_new = 0;
            if (dw != w_now) begin #0.1 dut.u_w2r.meta = dw; jitters = jitters + 1; end
        end else w_new = 0;
    end
    always @(posedge wclk) begin
        if (jitter && dut.wrst_n && r_new) begin
            m2 = $random; dr = (r_now & m2) | (r_old & ~m2); r_new = 0;
            if (dr != r_now) begin #0.1 dut.u_r2w.meta = dr; jitters = jitters + 1; end
        end else r_new = 0;
    end

    task do_reset; begin
        wr_en = 0; rd_en = 0; #3 arst_n = 0; #43 arst_n = 1; wp = 0; rp = 0;
        repeat (4) @(posedge wclk); repeat (4) @(posedge rclk);
        if (full || !empty) err("flags wrong after reset");
    end endtask

    // pw_/pr_ = chance out of 8 of a write or read in each cycle
    task traffic(input integer n, input integer pw_, input integer pr_);
        integer target;
        begin
            target = wp + n;
            fork
                while (wp < target) begin
                    @(negedge wclk); wr_en = (wp < target) && ($urandom % 8 < pw_); wdata = $random;
                    @(posedge wclk) #0.2 wr_en = 0;
                end
                while (rp < target) begin
                    @(negedge rclk); rd_en = ($urandom % 8 < pr_);
                    @(posedge rclk) #0.2 rd_en = 0;
                end
            join
        end
    endtask

    integer c, p, k;
    initial begin
        $dumpfile("sim/async_fifo.vcd"); $dumpvars(0, tb_async_fifo);
        wh = 5.0; rh = 7.3; do_reset;
        for (k = 0; k < DEPTH + 4; k = k + 1) begin @(negedge wclk) wr_en = 1; wdata = 8'hA0 + k; end
        @(negedge wclk) wr_en = 0;
        if (!full || wp != DEPTH) err("FIFO did not hold exactly DEPTH words");
        repeat (4) @(posedge rclk);
        for (k = 0; k < DEPTH + 4; k = k + 1) @(negedge rclk) rd_en = 1;
        @(negedge rclk) rd_en = 0;
        if (!empty || rp != DEPTH) err("drain did not return exactly DEPTH words");
        repeat (6) @(posedge wclk); if (full || almost_full) err("full did not clear");
        $display("[T1] holds exactly %0d words, extra writes and reads ignored", DEPTH);

        jitter = 1;
        for (c = 0; c < 6; c = c + 1) begin
            case (c)
                0: begin wh = 5.0;  rh = 5.0;   end     // same frequency
                1: begin wh = 5.0;  rh = 5.03;  end     // slowly drifting phase
                2: begin wh = 2.0;  rh = 13.7;  end     // fast write
                3: begin wh = 13.7; rh = 2.0;   end     // fast read
                4: begin wh = 5.0;  rh = 7.3;   end
                5: begin wh = 3.1;  rh = 2.9;   end
            endcase
            do_reset;
            for (p = 0; p < 3; p = p + 1)
                case (p)
                    0: traffic(2000, 8, 8);     // both as fast as possible
                    1: traffic(2000, 8, 3);     // tends to run full
                    2: traffic(2000, 3, 8);     // tends to run empty
                endcase
            $display("[T2] write %5.1f MHz, read %5.1f MHz : 6000 words in order", 500.0/wh, 500.0/rh);
        end

        for (k = 0; k < 7; k = k + 1) begin @(negedge wclk) wr_en = 1; wdata = k; end
        @(negedge wclk) wr_en = 0;
        do_reset; traffic(100, 8, 8);
        $display("[T3] reset with data inside, then 100 words correct");

        if (saw_full == 0 || saw_empty == 0 || saw_af == 0 || jitters == 0) err("coverage hole");
        $display("[COV] full %0d, almost_full %0d, empty %0d cycles; %0d CDC delays injected", saw_full, saw_af, saw_empty, jitters);
        if (errors == 0) $display("\n*** TEST PASSED : %0d words transferred, 0 errors ***\n", reads);
        else             $display("\n*** TEST FAILED : %0d errors ***\n", errors);
        $finish;
    end
    initial begin #5_000_000 $display("*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
