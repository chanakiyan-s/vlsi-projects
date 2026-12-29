`timescale 1ns/1ps
// Receive MAC on its own. A driver puts good and damaged frames on the wire; a
// behavioural model decides from the raw bytes what the MAC must do with them.
module tb_eth_mac_rx;
    localparam [47:0] MAC = 48'h02AABBCCDDEE;
    localparam MAXF = 1522;
`include "crc_ref.vh"
    reg clk = 0, rst_n = 0; always #4 clk = !clk;
    reg promisc = 0, mcast = 0, pen = 1;
    reg [7:0] d = 0; reg dv = 0, er = 0;
    wire [7:0] md; wire mv, ml, mx, gp, sv; wire [15:0] gq; wire [5:0] sf;
    eth_mac_rx #(.MAX_FRAME(MAXF)) dut (.clk(clk), .rst_n(rst_n), .cfg_mac(MAC), .cfg_promisc(promisc),
        .cfg_multicast(mcast), .cfg_pause_en(pen), .gmii_rxd(d), .gmii_rx_dv(dv), .gmii_rx_er(er),
        .m_tdata(md), .m_tvalid(mv), .m_tlast(ml), .m_tdrop(mx), .got_pause(gp), .got_quanta(gq),
        .stat_valid(sv), .stat_flags(sf));

    integer checks = 0, errors = 0;
    task check(input ok, input [8*48-1:0] name);
        begin checks = checks + 1; if (ok !== 1'b1) begin errors = errors + 1; if (errors < 20) $display("  FAIL %0s at %0t", name, $time); end end
    endtask

    // expected results, in rings
    reg [9:0]  xb [0:65535]; reg [15:0] xbw = 0, xbr = 0;     // {last, drop, byte}
    reg [5:0]  xs [0:255];   reg [7:0]  xsw = 0, xsr = 0;     // flags
    reg [15:0] xp [0:255];   reg [7:0]  xpw = 0, xpr = 0;     // pause quanta
    integer n_frames = 0, n_good = 0, n_flag [0:5], n_fcsonly = 0;
    reg mute = 0;                                 // only while a frame is about to be cut by reset
    always @(posedge clk) if (rst_n && !mute) begin
        if (mv) begin
            checks = checks + 1;
            if (xbr == xbw) check(0, "output byte was not expected");
            if ({ml, mx, md} !== xb[xbr]) check(0, "output byte, last and drop");
            xbr = xbr + 1;
        end
        if (sv) begin
            check(xsr != xsw, "status was expected"); check(sf == xs[xsr], "status flags");
            if (sf != xs[xsr]) $display("    got %b, expected %b, length %0d", sf, xs[xsr], dut.cnt);
            if (sf == 0) n_good = n_good + 1;
            for (j = 0; j < 6; j = j + 1) if (sf[j]) n_flag[j] = n_flag[j] + 1;
            if (sf == 6'b000001) n_fcsonly = n_fcsonly + 1;
            xsr = xsr + 1; n_frames = n_frames + 1;
        end
        if (gp) begin check(xpr != xpw, "pause was expected"); check(gq == xp[xpr], "pause quanta"); xpr = xpr + 1; end
    end
    integer j;

    reg [7:0] g [0:20000]; integer n;                // frame with FCS
    integer er_at = -1;                              // byte with rx_er
    integer seed = 3;
    function integer rnd(input integer m); rnd = ($random(seed) & 32'h7FFFFFFF) % m; endfunction

    localparam ME = 0, BC = 1, MC = 2, OTHER = 3, PAUSE = 4, NEAR = 5, PAUSE_ME = 6;
    task build(input integer kind, input integer len, input [15:0] quanta);     // len with FCS
        integer i, b; reg [47:0] da; reg [31:0] c;
        begin
            n = len;
            for (i = 0; i < n; i = i + 1) g[i] = $random(seed);
            case (kind)
                ME, PAUSE_ME: da = MAC;
                BC: da = 48'hFFFFFFFFFFFF;
                MC: begin da = {$random(seed), $random(seed)}; da[40] = 1; end
                PAUSE: da = 48'h0180C2000001;
                NEAR: begin b = rnd(48); da = MAC ^ (48'd1 << b); end           // one address bit wrong
                default: begin da = {$random(seed), $random(seed)}; da[40] = 0; end
            endcase
            for (i = 0; i < 6 && i < n; i = i + 1) g[i] = da[47-8*i -: 8];
            if (n > 13) begin g[12] = 8'h08; g[13] = 8'h00; end
            if ((kind == PAUSE || kind == PAUSE_ME) && n > 17) begin
                g[12] = 8'h88; g[13] = 8'h08; g[14] = 0; g[15] = 1; {g[16], g[17]} = quanta;
            end
            refcs;
        end
    endtask
    task refcs; integer i; reg [31:0] c; begin       // put a right FCS on g[]
        if (n >= 4) begin
            ref_start; for (i = 0; i < n-4; i = i + 1) ref_byte(g[i]);
            c = ref_result(0); for (i = 0; i < 4; i = i + 1) g[n-4+i] = c[8*i +: 8];
        end end
    endtask

    // the reference model
    task predict;
        integer i; reg [47:0] da; reg fcs_bad, runt, big, ger, isme, ispause, ours, drop;
        begin
            fcs_bad = 1;
            if (n >= 4) begin
                ref_start; for (i = 0; i < n-4; i = i + 1) ref_byte(g[i]);
                fcs_bad = {g[n-1], g[n-2], g[n-3], g[n-4]} != ref_result(0);
            end
            da = {g[0],g[1],g[2],g[3],g[4],g[5]};
            runt = n < 64; big = n > MAXF; ger = er_at >= 0 && er_at < n;
            isme = da == MAC;
            ispause = pen && n >= 64 && (isme || da == 48'h0180C2000001) && {g[12],g[13],g[14],g[15]} == 32'h88080001;
            ours = promisc || isme || da == 48'hFFFFFFFFFFFF || (mcast && da[40]);
            drop = fcs_bad || runt || big || ger || ispause || !ours;
            for (i = 0; i < n-4; i = i + 1) begin
                xb[xbw] = {i == n-5, i == n-5 && drop, g[i]}; xbw = xbw + 1;
            end
            // address flags of frames shorter than a header mean nothing, so mask them out
            xs[xsw] = {ispause && !(fcs_bad|runt|big|ger), !ours && !ispause, big, runt, ger, fcs_bad};
            xsw = xsw + 1;
            if (ispause && !(fcs_bad|runt|big|ger)) begin xp[xpw] = {g[16], g[17]}; xpw = xpw + 1; end
        end
    endtask
    task drive(input integer npre, input integer gap);
        integer i;
        begin
            for (i = 0; i < npre; i = i + 1) begin dv = 1; d = 8'h55; @(posedge clk); #1; end
            dv = 1; d = 8'hD5; @(posedge clk); #1;
            for (i = 0; i < n; i = i + 1) begin d = g[i]; er = (i == er_at); @(posedge clk); #1; end
            dv = 0; er = 0; d = $random(seed); repeat (gap) @(posedge clk); #1;
        end
    endtask
    task go(input integer npre, input integer gap); begin predict; drive(npre, gap); er_at = -1; end endtask
    task settle; begin repeat (10) @(posedge clk); #1
        check(xbr == xbw && xsr == xsw && xpr == xpw, "nothing missing"); end endtask

    integer k, m, b, w, x0;
    initial begin
        for (k = 0; k < 6; k = k + 1) n_flag[k] = 0;
        repeat (4) @(posedge clk); #1 rst_n = 1; repeat (4) @(posedge clk); #1;

        promisc = 1;                                       // lengths 6..: address flags defined
        for (k = 6; k <= 200; k = k + 1) begin build(ME, k, 0); go(7, 12); end
        for (k = 1500; k <= 1540; k = k + 1) begin build(ME, k, 0); go(7, 12); end
        build(ME, 9000, 0); go(7, 12); build(ME, 17000, 0); go(7, 12);
        build(ME, 64, 0); go(7, 12); settle;
        $display("T1 lengths 6..200, 1500..1540, 9000, 17000: %0d frames, %0d good", n_frames, n_good);
        // fragments that end inside the address or right after the SFD
        x0 = n_good;
        for (k = 0; k < 6; k = k + 1) begin
            build(ME, k, 0); predict; xs[xsw-8'd1][4] = 1'b0; drive(7, 12);
            build(ME, 64, 0); go(7, 12);
        end
        settle; check(n_good - x0 == 6, "good frame after each fragment");

        promisc = 0;
        for (m = 0; m < 8; m = m + 1) begin
            {promisc, mcast, pen} = m[2:0]; settle;
            for (k = 0; k < 7; k = k + 1) for (b = 0; b < (k == NEAR ? 48 : 6); b = b + 1) begin
                build(k, 64 + rnd(40), $random(seed));
                if (k == NEAR) begin {g[0],g[1],g[2],g[3],g[4],g[5]} = MAC ^ (48'd1 << b); refcs; end
                go(7, 12);
            end
            // almost pause frames: one of the four type/opcode bytes, or one address bit, is wrong
            for (b = 0; b < 32; b = b + 1) begin build(PAUSE, 64, 5); g[12 + b/8][b%8] = !g[12 + b/8][b%8]; refcs; go(7, 12); end
            for (b = 0; b < 48; b = b + 1) begin build(PAUSE, 64, 5); g[b/8][b%8] = !g[b/8][b%8]; refcs; go(7, 12); end
        end
        settle; {promisc, mcast, pen} = 3'b001;
        $display("T2 address filter and pause decode in all 8 settings: %0d frames so far", n_frames);

        for (k = 0; k <= 12; k = k + 1) begin build(ME, 80, 0); go(k, 1 + k); end          // preamble may shrink
        for (k = 0; k < 40; k = k + 1) begin build(ME, 64, 0); go(7, 1); end               // gap of one clock
        settle;
        // no frame: preamble without SFD, or damaged preamble hiding a complete frame
        for (k = 0; k < 8; k = k + 1) begin
            for (b = 0; b < 8; b = b + 1) begin dv = 1; d = (b == k) ? 8'h54 : 8'h55; @(posedge clk); #1; end
            build(ME, 70, 0); drive(7, 3); settle;
            build(ME, 70, 0); go(7, 3); settle;
        end
        for (b = 0; b < 8; b = b + 1) begin dv = 1; d = 8'h55; er = (b == 3); @(posedge clk); #1; end
        er = 0; build(ME, 70, 0); drive(7, 3); settle;
        dv = 1; d = 8'h55; repeat (30) @(posedge clk); #1 dv = 0; repeat (5) @(posedge clk); #1;
        er = 1; repeat (5) @(posedge clk); #1 er = 0;                                      // false carrier
        build(ME, 64, 0); go(7, 12); settle;
        $display("T3 short, long and damaged preambles, gap of 1 clock: ok");

        for (k = 0; k < 90; k = k + 1) begin build(ME, 90, 0); er_at = k; go(7, 12); end
        settle;
        $display("T4 RX_ER in each of 90 byte positions: %0d frames flagged", n_flag[1]);

        // every burst error of up to 32 bits must be caught, that is what CRC-32 promises
        x0 = n_fcsonly;
        for (k = 0; k < 3200; k = k + 1) begin
            build(ME, 64 + rnd(40), 0);
            w = 1 + k % 32; b = rnd(n*8 - w - 48) + 48;    // keep the address, so only the CRC can object
            for (m = 0; m < w; m = m + 1)
                if (m == 0 || m == w-1 || rnd(2)) g[(b+m)/8][(b+m)%8] = !g[(b+m)/8][(b+m)%8];
            go(7, 12);
        end
        settle; check(n_fcsonly - x0 == 3200, "all burst errors caught");
        $display("T5 burst errors of 1..32 bits: %0d of 3200 caught", n_fcsonly - x0);

        // reset in the middle of a frame: the rest of that frame must be ignored
        for (k = 1; k < 80; k = k + 1) begin
            build(ME, 100, 0);
            fork drive(7, 12);
                begin mute = 1; repeat (k) @(posedge clk); #1 rst_n = 0; mute = 0; repeat (3) @(posedge clk); #1 rst_n = 1; end
            join
            settle;
            // bytes 55 55 D5 in the payload look like a new preamble to a careless receiver
            build(ME, 100, 0); g[60] = 8'h55; g[61] = 8'h55; g[62] = 8'hD5; refcs;
            fork drive(7, 12);
                begin mute = 1; repeat (45 + k % 30) @(posedge clk); #1 rst_n = 0; mute = 0; repeat (3) @(posedge clk); #1 rst_n = 1; end
            join
            settle; build(ME, 100, 0); go(7, 12); settle;
        end
        $display("T6 reset inside a frame: ok");

        for (k = 0; k < 4000; k = k + 1) begin
            if (k % 200 == 0) begin settle; {promisc, mcast, pen} = $random(seed); end
            build(rnd(7), 6 + (k % 20 == 0 ? rnd(1700) : rnd(200)), $random(seed));
            case (rnd(8))
                0: g[rnd(n)] = $random(seed);
                1: er_at = rnd(n);
                2: n = 6 + rnd(n-5);                          // cable pulled out: cut anywhere
                3: begin g[n] = $random(seed); n = n + 1; end // one byte too many
                default: ;
            endcase
            go(rnd(9), 1 + rnd(20));
        end
        settle;
        $display("T7 random: %0d frames in total, %0d good; flags fcs %0d, er %0d, runt %0d, long %0d, not ours %0d, pause %0d",
            n_frames, n_good, n_flag[0], n_flag[1], n_flag[2], n_flag[3], n_flag[4], n_flag[5]);
        $display("RESULT tb_eth_mac_rx: %0s, %0d checks, %0d errors", errors ? "FAIL" : "PASS", checks, errors);
        $finish;
    end
    initial begin #100_000_000 $display("RESULT tb_eth_mac_rx: FAIL, timeout"); $finish; end
endmodule
