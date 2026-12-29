`timescale 1ns/1ps
// Two complete MACs joined by a "cable" that can damage bits. All four clocks are
// different. Every payload byte is a function of (frame number, position), so the
// scoreboard can check a received frame and see exactly which ones are missing.
module tb_eth_mac;
    localparam [47:0] MACA = 48'h02000000000A, MACB = 48'h02000000000B;
`ifdef SMALL_QUANTA
    localparam [15:0] Q = 16'd128;           // pause must be refreshed many times
`else
    localparam [15:0] Q = 16'hFFFF;
`endif
    reg ca = 0, cb = 0, ga = 0, gb = 0, arst_n = 0;
    initial #0.3 forever #3.7   ca = !ca;    // user clocks 135 MHz and 156.25 MHz
    initial #0.9 forever #3.2   cb = !cb;
    initial #1.1 forever #4     ga = !ga;    // 125 MHz, the other one 250 ppm slower
    initial #2.3 forever #4.001 gb = !gb;

    reg  [1:0]  sv = 0, sl = 0, su = 0, mr = 0; reg [7:0] sd [0:1];
    wire [1:0]  sr, mv, ml, ten, ter, long_p, tsv, tsp, tsu, rsv, rov;
    wire [7:0]  md0, md1, td0, td1; wire [5:0] rsf0, rsf1;
    reg         fc = 1;                      // flow control on both sides
    reg  [7:0]  flip0 = 0, flip1 = 0; reg [1:0] ferr = 0;
    // the cable: one register, plus errors
    reg [7:0] wa_d = 0, wb_d = 0; reg wa_v = 0, wb_v = 0, wa_e = 0, wb_e = 0;
    always @(posedge ga) begin wa_d <= td0 ^ flip0; wa_v <= ten[0]; wa_e <= ter[0] | ferr[0]; end
    always @(posedge gb) begin wb_d <= td1 ^ flip1; wb_v <= ten[1]; wb_e <= ter[1] | ferr[1]; end

    eth_mac #(.PAUSE_QUANTA(Q)) a (.clk(ca), .gtx_clk(ga), .rx_clk(gb), .arst_n(arst_n), .cfg_mac(MACA),
        .cfg_promisc(1'b0), .cfg_multicast(1'b0), .cfg_pause_rx(fc), .cfg_pause_tx(fc),
        .s_tdata(sd[0]), .s_tvalid(sv[0]), .s_tlast(sl[0]), .s_tuser(su[0]), .s_tready(sr[0]),
        .m_tdata(md0), .m_tvalid(mv[0]), .m_tlast(ml[0]), .m_tready(mr[0]),
        .gmii_txd(td0), .gmii_tx_en(ten[0]), .gmii_tx_er(ter[0]), .gmii_rxd(wb_d), .gmii_rx_dv(wb_v), .gmii_rx_er(wb_e),
        .tx_too_long(long_p[0]), .tx_stat_valid(tsv[0]), .tx_stat_pause(tsp[0]), .tx_stat_underrun(tsu[0]),
        .rx_stat_valid(rsv[0]), .rx_stat_flags(rsf0), .rx_overflow(rov[0]));
    eth_mac #(.PAUSE_QUANTA(Q)) b (.clk(cb), .gtx_clk(gb), .rx_clk(ga), .arst_n(arst_n), .cfg_mac(MACB),
        .cfg_promisc(1'b0), .cfg_multicast(1'b0), .cfg_pause_rx(fc), .cfg_pause_tx(fc),
        .s_tdata(sd[1]), .s_tvalid(sv[1]), .s_tlast(sl[1]), .s_tuser(su[1]), .s_tready(sr[1]),
        .m_tdata(md1), .m_tvalid(mv[1]), .m_tlast(ml[1]), .m_tready(mr[1]),
        .gmii_txd(td1), .gmii_tx_en(ten[1]), .gmii_tx_er(ter[1]), .gmii_rxd(wa_d), .gmii_rx_dv(wa_v), .gmii_rx_er(wa_e),
        .tx_too_long(long_p[1]), .tx_stat_valid(tsv[1]), .tx_stat_pause(tsp[1]), .tx_stat_underrun(tsu[1]),
        .rx_stat_valid(rsv[1]), .rx_stat_flags(rsf1), .rx_overflow(rov[1]));
    gmii_monitor ma (.clk(ga), .rst_n(arst_n), .d(td0), .en(ten[0]), .er(ter[0]));
    gmii_monitor mb (.clk(gb), .rst_n(arst_n), .d(td1), .en(ten[1]), .er(ter[1]));

    integer checks = 0, errors = 0;
    task check(input ok, input [8*56-1:0] name);
        begin checks = checks + 1; if (ok !== 1'b1) begin errors = errors + 1; if (errors < 20) $display("  FAIL %0s at %0t", name, $time); end end
    endtask

    // ---- scoreboard: one ring per direction, x = sending side ----
    reg [13:0] len [0:8191];                       // {side, id[11:0]}
    integer wr [0:1], rd [0:1], sent [0:1], got [0:1], missing [0:1], hurt [0:1], over [0:1], pz [0:1], sent_long [0:1];
    integer bytes [0:1], maxlvl = 0, k0, seed = 5;
    function [7:0] pay(input side, input [11:0] id, input integer i, input integer n);
        reg [31:0] h; reg [47:0] da;
        begin
            da = side ? MACA : MACB; h = ({side, id} * 32'h9E3779B1) ^ (i * 32'h85EBCA77);
            pay = i < 6 ? da[47-8*i -: 8] : i < 12 ? 8'h22 : i == 12 ? 8'h88 : i == 13 ? 8'hB5 :
                  i == 14 ? {4'd0, id[11:8]} : i == 15 ? id[7:0] : h[31:24] ^ h[15:8];
        end
    endfunction
    function integer rnd(input integer m); rnd = ($random(seed) & 32'h7FFFFFFF) % m; endfunction

    task automatic send(input side, input integer n, input drop);
        integer i; reg [11:0] id;
        begin
            if (side) @(posedge cb); else @(posedge ca);     // align to the user clock first
            #1 id = wr[side];
            if (!drop && n <= 1518) begin len[{side, id}] = n; wr[side] = wr[side] + 1; sent[side] = sent[side] + 1; end
            for (i = 0; i < n; i = i + 1) begin
                sv[side] = 1; sd[side] = pay(side, id, i, n); sl[side] = i == n-1; su[side] = drop && i == n-1;
                if (side) begin #1; while (!sr[1]) begin @(posedge cb); #1; end @(posedge cb); #1; end
                else      begin #1; while (!sr[0]) begin @(posedge ca); #1; end @(posedge ca); #1; end
            end
            sv[side] = 0; sl[side] = 0; su[side] = 0;
        end
    endtask

    // receive one byte on the side that listens to sender s
    reg [7:0] rb [0:4095]; integer rn [0:1];
    task take(input s, input [7:0] d, input last);
        integer n, i, el; reg [11:0] id; reg ok;
        begin
            rb[{s, 11'd0} + rn[s]] = d; rn[s] = rn[s] + 1; bytes[s] = bytes[s] + 1;
            if (last) begin
                n = rn[s]; rn[s] = 0;
                id = {rb[{s, 11'd0} + 14][3:0], rb[{s, 11'd0} + 15]};
                while (rd[s] < wr[s] && rd[s] % 4096 != id) begin rd[s] = rd[s] + 1; missing[s] = missing[s] + 1; end
                check(rd[s] < wr[s], "received frame was sent, in order, once");
                el = len[{s, id}];
                ok = n == (el < 60 ? 60 : el);
                for (i = 0; i < n; i = i + 1) if (rb[{s, 11'd0} + i] !== (i < el ? pay(s, id, i, el) : 8'h00)) ok = 0;
                check(ok, "received frame is identical");
                rd[s] = rd[s] + 1; got[s] = got[s] + 1;
            end
        end
    endtask
    integer rmode [0:1];
    always @(posedge cb) if (b.rst_n) begin if (mv[1] & mr[1]) take(0, md1, ml[1]); #0.5
        case (rmode[1]) 0: mr[1] = 1; 1: mr[1] = $random; 2: mr[1] = (($random & 3) == 0); default: mr[1] = 0; endcase end
    always @(posedge ca) if (a.rst_n) begin if (mv[0] & mr[0]) take(1, md0, ml[0]); #0.5
        case (rmode[0]) 0: mr[0] = 1; 1: mr[0] = $random; 2: mr[0] = (($random & 3) == 0); default: mr[0] = 0; endcase end
    always @(posedge ga) if (b.rx_rst_n) begin
        if (rsv[1] && (rsf1 & 6'h1F) != 0) hurt[0] = hurt[0] + 1;
        if (rov[1]) over[0] = over[0] + 1;
        if (b.level > maxlvl) maxlvl = b.level;
        if (tsv[0] & tsp[0]) pz[0] = pz[0] + 1;
        if (tsv[0] & tsu[0]) check(0, "no underrun behind the FIFO");
    end
    always @(posedge gb) if (a.rx_rst_n) begin
        if (rsv[0] && (rsf0 & 6'h1F) != 0) hurt[1] = hurt[1] + 1;
        if (rov[0]) over[1] = over[1] + 1;
        if (tsv[1] & tsp[1]) pz[1] = pz[1] + 1;
        if (tsv[1] & tsu[1]) check(0, "no underrun behind the FIFO");
    end
    always @(posedge ca) if (long_p[0]) sent_long[0] = sent_long[0] + 1;
    always @(posedge cb) if (long_p[1]) sent_long[1] = sent_long[1] + 1;

    // last pause time that B put on the wire
    integer lastq = -1;
    always @(posedge gb) if (mb.done && {mb.f[12], mb.f[13]} == 16'h8808) lastq = {mb.f[16], mb.f[17]};

    // ---- cable faults: flip one random bit, or raise rx_er, now and then ----
    integer rate = 0, faults = 0;
    always @(posedge ga) begin #0.5 flip0 = 0; ferr[0] = 0;
        if (rate != 0 && ten[0] && rnd(rate) == 0) begin faults = faults + 1; if (rnd(4) == 0) ferr[0] = 1; else flip0 = 8'd1 << rnd(8); end end
    always @(posedge gb) begin #0.5 flip1 = 0; ferr[1] = 0;
        if (rate != 0 && ten[1] && rnd(rate) == 0) begin faults = faults + 1; if (rnd(4) == 0) ferr[1] = 1; else flip1 = 8'd1 << rnd(8); end end

    integer s0, idle_n;
    task clear; for (k0 = 0; k0 < 2; k0 = k0 + 1) begin sent[k0] = 0; got[k0] = 0; missing[k0] = 0; hurt[k0] = 0; over[k0] = 0; pz[k0] = 0; bytes[k0] = 0; sent_long[k0] = 0; maxlvl = 0; faults = 0; end endtask
    task settle;                                   // wait until both directions are quiet
        begin idle_n = 0;
            while (idle_n < 400) begin @(posedge ga);
                if (ten != 0 || mv != 0 || a.t_valid || b.t_valid || a.level != 0 || b.level != 0) idle_n = 0; else idle_n = idle_n + 1; end
            #1 for (s0 = 0; s0 < 2; s0 = s0 + 1) begin missing[s0] = missing[s0] + wr[s0] - rd[s0]; rd[s0] = wr[s0]; end
        end
    endtask
    task none_lost; begin check(got[0] == sent[0] && got[1] == sent[1] && missing[0] + missing[1] == 0, "no frame lost"); end endtask
    task start; begin
        arst_n = 0; #100 for (k0 = 0; k0 < 2; k0 = k0 + 1) begin rn[k0] = 0; rd[k0] = wr[k0]; end
        #3 arst_n = 1; #200; @(posedge ga); #1; end
    endtask

    integer i, j, f0, c0, nf, nl;
    initial begin
        for (i = 0; i < 2; i = i + 1) begin wr[i] = 0; rd[i] = 0; rn[i] = 0; rmode[i] = 0; sd[i] = 0; end
        clear; start;

        fork for (i = 0; i < 400; i = i + 1) begin send(0, 16 + rnd(i % 8 ? 200 : 1503), 0); if (rnd(3) == 0) #(rnd(3000)); end
             for (j = 0; j < 400; j = j + 1) begin send(1, 16 + rnd(j % 8 ? 200 : 1503), 0); if (rnd(3) == 0) #(rnd(3000)); end join
        settle; none_lost;
        $display("T1 random traffic both ways: %0d + %0d frames, %0d bytes, none lost", got[0], got[1], bytes[0] + bytes[1]);

        // B's user clock (156 MHz) can keep the gigabit line full
        clear; for (i = 0; i < 40; i = i + 1) send(1, 1514, 0);
        settle; none_lost;
        clear; f0 = mb.frames;
        fork for (j = 0; j < 300; j = j + 1) send(1, 60, 0);
            begin wait (mb.frames == f0 + 20); c0 = mb.start_t; wait (mb.frames == f0 + 270); c0 = mb.start_t - c0; end join
        settle; none_lost; check(c0 == 250 * 84, "64-byte frames use exactly 84 byte times");
        $display("T2 line rate: 250 frames of 64 bytes in %0d clocks = %0d frames/s", c0, 64'd250 * 125_000_000 / c0);
        clear; f0 = mb.frames;
        fork for (j = 0; j < 60; j = j + 1) send(1, 1514, 0);
            begin wait (mb.frames == f0 + 10); c0 = mb.start_t; wait (mb.frames == f0 + 50); c0 = mb.start_t - c0; end join
        settle; none_lost; check(c0 == 40 * 1538, "1518-byte frames use exactly 1538 byte times");
        $display("   40 frames of 1518 bytes in %0d clocks = %0d.%02d%% of the line for user data", c0, 40*151400/c0, (40*15140000/c0) % 100);

        clear; rate = 4000;
        fork for (i = 0; i < 500; i = i + 1) send(0, 16 + rnd(400), 0);
             for (j = 0; j < 500; j = j + 1) send(1, 16 + rnd(400), 0); join
        settle; rate = 0;
        check(missing[0] > 20 && missing[1] > 20, "faults did hit frames");
        check(got[0] + missing[0] == sent[0] && got[1] + missing[1] == sent[1], "every frame is accounted for");
        // a damaged preamble makes a frame vanish without a status pulse
        check(hurt[0] <= missing[0] && hurt[1] <= missing[1], "no good frame was rejected");
        check(over[0] + over[1] == 0, "no overflow");
        $display("T3 noisy cable: %0d faults, %0d of %0d frames rejected, 0 damaged frames delivered", faults, missing[0] + missing[1], sent[0] + sent[1]);

        clear; nl = 0;
        for (i = 0; i < 200; i = i + 1) case (i % 4)
            0: send(0, 1 + rnd(1518), 1);                      // user changes his mind
            1: begin send(0, 1519 + rnd(6000), 0); nl = nl + 1; end   // too long, even longer than the FIFO
            default: send(0, 16 + rnd(300), 0);
        endcase
        settle; none_lost; check(sent_long[0] == nl, "too long frames reported");
        $display("T4 aborted and too long frames never reach the cable: %0d good ones pass, %0d too long", got[0], nl);

        // slow reader, no flow control: whole frames are lost, but never a part of one
        fc = 0; clear; rmode[1] = 2;
        for (i = 0; i < 300; i = i + 1) send(0, 16 + rnd(1000), 0);
        rmode[1] = 0; settle;
        check(over[0] == missing[0] && missing[0] > 50, "loss equals the overflow count");
        check(got[0] + missing[0] == sent[0], "every frame is accounted for");
        $display("T5 slow reader, flow control OFF: %0d of %0d frames lost, FIFO peak %0d", missing[0], sent[0], maxlvl);

        // the same with flow control, while B also sends long frames
        #2000 fc = 1; clear; rmode[1] = 2;
        fork for (i = 0; i < 300; i = i + 1) send(0, 16 + rnd(1000), 0);
             for (j = 0; j < 100; j = j + 1) begin send(1, 1514, 0); if (rnd(2)) #(rnd(20000)); end join
        settle; none_lost; check(over[0] == 0, "no overflow with flow control"); check(pz[1] >= 4, "pause frames were used");
        check(lastq == 0, "the last pause frame says go on");
        $display("T6 slow reader, flow control ON: 0 of %0d frames lost, %0d pause frames, FIFO peak %0d of 8192", sent[0], pz[1], maxlvl);

        // reader stopped completely, longer than one pause lasts
        clear; rmode[1] = 3;
        fork for (i = 0; i < 60; i = i + 1) send(0, 1514, 0);
             for (j = 0; j < 60; j = j + 1) send(1, 1514, 0);
             begin #400000 check(got[0] == 0, "reader is stopped"); f0 = pz[1]; rmode[1] = 0; end join
        settle; none_lost; check(over[0] == 0, "no overflow in a long stop");
        check(lastq == 0, "the last pause frame says go on");
        if (Q == 16'd128) check(f0 >= 8, "pause was refreshed");
        $display("T7 reader stopped for 50,000 clocks: none lost, %0d pause frames during the stop, FIFO peak %0d", f0, maxlvl);

        // reset in full traffic
        for (nf = 0; nf < 6; nf = nf + 1) begin
            fork : traffic
                forever send(0, 16 + rnd(300), 0);
                forever send(1, 16 + rnd(300), 0);
                begin #(5000 + rnd(9000)) disable traffic; end
            join
            sv = 0; sl = 0; su = 0; start; settle; clear;
            for (i = 0; i < 10; i = i + 1) begin send(0, 16 + rnd(100), 0); send(1, 16 + rnd(100), 0); end
            settle; none_lost;
        end
        $display("T8 reset in full traffic, 6 times: clean restart");
        check(ma.violations == 0 && mb.violations == 0, "no GMII violation");
        check(ma.min_gap == 12 && mb.min_gap == 12, "smallest gap is 12");
        $display("RESULT tb_eth_mac: %0s, %0d checks, %0d errors, %0d frames on the wires", errors ? "FAIL" : "PASS", checks, errors, ma.frames + mb.frames);
        $finish;
    end
    initial begin #200_000_000 $display("RESULT tb_eth_mac: FAIL, timeout"); $finish; end
endmodule
