`timescale 1ns/1ps
// Transmit MAC on its own, without the FIFO, so that the source can also be too
// slow (underrun). Frames on the wire are compared byte by byte.
module tb_eth_mac_tx;
    localparam [47:0] MAC = 48'h02AABBCCDDEE;
    reg clk = 0, rst_n = 0; always #4 clk = !clk;
    reg [7:0] s_d = 0; reg s_v = 0, s_l = 0; wire s_r;
    reg sp = 0, gp = 0; reg [15:0] sq = 0, gq = 0;
    wire [7:0] txd; wire en, er, st_v, st_p, st_u;
    eth_mac_tx dut (.clk(clk), .rst_n(rst_n), .cfg_mac(MAC), .s_tdata(s_d), .s_tvalid(s_v), .s_tlast(s_l),
        .s_tready(s_r), .send_pause(sp), .send_quanta(sq), .got_pause(gp), .got_quanta(gq),
        .gmii_txd(txd), .gmii_tx_en(en), .gmii_tx_er(er),
        .stat_valid(st_v), .stat_pause(st_p), .stat_underrun(st_u));
    gmii_monitor mon (.clk(clk), .rst_n(rst_n), .d(txd), .en(en), .er(er));

    integer checks = 0, errors = 0;
    task check(input ok, input [8*48-1:0] name);
        begin checks = checks + 1; if (ok !== 1'b1) begin errors = errors + 1; if (errors < 20) $display("  FAIL %0s at %0t", name, $time); end end
    endtask

    // expected data frames: ring of {id, length, cut position (0 = whole)}
    integer eid [0:4095], elen [0:4095], ecut [0:4095], ewr = 0, erd = 0;
    reg [15:0] pq [0:255]; integer pwr = 0, prd = 0;     // expected pause quanta
    integer n_data = 0, n_pause = 0, n_cut = 0, st_data = 0, st_pause = 0, st_cut = 0;
    integer last_data_start = 0, last_pause_start = 0, last_start = 0, last_len = 0;
    integer b2b_on = 0, b2b_n = 0;
    function [7:0] pay(input integer id, input integer i); reg [31:0] h;
        begin h = (id * 32'h9E3779B1) ^ (i * 32'h85EBCA77); pay = h[31:24] ^ h[15:8]; end
    endfunction

    integer j, body; reg ok, isp;
    always @(posedge clk) if (rst_n) begin
        if (st_v) begin if (st_p) st_pause = st_pause + 1; else if (st_u) st_cut = st_cut + 1; else st_data = st_data + 1; end
        if (mon.done) begin
            isp = {mon.f[0],mon.f[1],mon.f[2],mon.f[3],mon.f[4],mon.f[5]} == 48'h0180C2000001 && mon.f[12] == 8'h88;
            last_start = mon.start_t; last_len = mon.f_len;
            if (isp) begin
                n_pause = n_pause + 1; last_pause_start = mon.start_t;
                check(prd < pwr, "pause frame was asked for");
                check(mon.f_len == 64 && !mon.f_er && mon.f_fcs_ok, "pause frame is 64 good bytes");
                check({mon.f[6],mon.f[7],mon.f[8],mon.f[9],mon.f[10],mon.f[11]} == MAC, "pause source address");
                check({mon.f[12],mon.f[13],mon.f[14],mon.f[15]} == 32'h88080001, "pause type and opcode");
                check({mon.f[16],mon.f[17]} == pq[prd], "pause quanta");
                ok = 1; for (j = 18; j < 60; j = j + 1) if (mon.f[j] != 0) ok = 0;
                check(ok, "pause padding is zero");
                prd = prd + 1;
            end else begin
                last_data_start = mon.start_t;
                check(erd < ewr, "data frame was sent");
                body = elen[erd];
                if (ecut[erd] != 0) begin
                    n_cut = n_cut + 1;
                    check(mon.f_er && !mon.f_fcs_ok, "cut frame is marked bad twice");
                    check(mon.f_len == ecut[erd] + 5, "cut frame length");
                end else begin
                    n_data = n_data + 1;
                    check(mon.f_len == (body < 60 ? 64 : body + 4), "frame length");
                    check(!mon.f_er && mon.f_fcs_ok, "frame is good");
                    ok = 1;
                    for (j = 0; j < mon.f_len - 4; j = j + 1)
                        if (mon.f[j] !== (j < body ? pay(eid[erd], j) : 8'h00)) ok = 0;
                    check(ok, "frame bytes and padding");
                end
                if (b2b_on) begin b2b_n = b2b_n + 1; if (b2b_n > 1) check(mon.f_gap == 12, "gap is exactly 12"); end
                erd = erd + 1;
            end
        end
    end

    // send one frame. cut > 0: stop supplying data after `cut` bytes for a while
    integer next_id = 1, i;
    task send(input integer len, input integer cut, input integer stall);
        integer id;
        begin
            id = next_id; next_id = next_id + 1;
            eid[ewr] = id; elen[ewr] = len; ecut[ewr] = cut; ewr = ewr + 1;
            for (i = 0; i < len; i = i + 1) begin
                if (cut != 0 && i == cut) begin s_v = 0; repeat (stall) @(posedge clk); #1; end
                s_v = 1; s_d = pay(id, i); s_l = (i == len-1);
                #1; while (!s_r) begin @(posedge clk); #2; end
                @(posedge clk); #1;
            end
            s_v = 0; s_l = 0;
        end
    endtask
    task ask_pause(input [15:0] q); begin sp = 1; sq = q; @(posedge clk); #1 sp = 0; end endtask
    task hear_pause(input [15:0] q); begin gp = 1; gq = q; @(posedge clk); #1 gp = 0; end endtask
    task drain_all; begin
        i = 0; while ((erd != ewr || prd != pwr) && i < 100000) begin @(posedge clk); i = i + 1; end
        check(erd == ewr && prd == pwr, "everything was sent"); repeat (20) @(posedge clk); #1; end
    endtask

    integer k, t0, len, q, seed = 7;
    initial begin
        repeat (5) @(posedge clk); #1 rst_n = 1; repeat (5) @(posedge clk); #1;
        b2b_on = 1;
        for (k = 1; k <= 200; k = k + 1) send(k, 0, 0);
        send(1514, 0, 0); send(1518, 0, 0); send(60, 0, 0); send(59, 0, 0); send(61, 0, 0);
        drain_all; b2b_on = 0;
        $display("T1 every length 1..200 back to back, gap exactly 12: %0d frames", n_data);

        for (k = 1; k <= 90; k = k + 1) begin
            send(k + 20, k, 1 + k % 40);                 // short and long gaps in the data
            if (k % 2 == 0) send(70, 0, 0);              // must be clean again at once
        end
        drain_all;
        $display("T2 underrun after 1..90 bytes: %0d cut frames, all with TX_ER and a wrong FCS", n_cut);

        for (k = 0; k < 20; k = k + 1) begin
            q = $random(seed); pq[pwr] = q[15:0]; pwr = pwr + 1; ask_pause(q[15:0]); drain_all;
        end
        // several requests while a frame is on the wire: only the newest is sent
        fork send(300, 0, 0);
            begin repeat (60) @(posedge clk); #1 ask_pause(16'h1111); ask_pause(16'h2222); ask_pause(16'h3333);
                pq[pwr] = 16'h3333; pwr = pwr + 1; end
        join
        drain_all;
        // a request goes in front of waiting data
        fork begin send(100, 0, 0); send(100, 0, 0); end
            begin repeat (50) @(posedge clk); #1 pq[pwr] = 16'h0042; pwr = pwr + 1; ask_pause(16'h0042); end
        join
        drain_all;
        check(last_data_start - last_pause_start == 84, "pause frame went before the second frame");
        // a new request while a pause frame is already leaving must not change it
        pq[pwr] = 16'hAAAA; pwr = pwr + 1; pq[pwr] = 16'h5555; pwr = pwr + 1;
        ask_pause(16'hAAAA); repeat (12) @(posedge clk); #1 ask_pause(16'h5555); drain_all;
        $display("T3 pause frames sent: %0d, byte exact", n_pause);

        for (k = 0; k < 12; k = k + 1) begin             // hold time is exactly quanta x 64
            q = (k < 4) ? k + 1 : 1 + ($random(seed) & 31);
            hear_pause(q[15:0]); t0 = mon.clocks;
            send(64, 0, 0); drain_all;
            check(last_start - t0 >= q*64 && last_start - t0 <= q*64 + 4, "hold time");
        end
        hear_pause(16'hFFFF); repeat (500) @(posedge clk); #1;
        check(last_start < mon.clocks - 400, "silent while paused");
        pq[pwr] = 16'h0007; pwr = pwr + 1; k = mon.clocks; ask_pause(16'h0007);
        repeat (120) @(posedge clk); #1 check(last_pause_start > k, "pause frame leaves during a pause");
        hear_pause(16'd0); t0 = mon.clocks; send(64, 0, 0); drain_all;
        check(last_start - t0 <= 4, "quanta 0 ends the pause");
        fork send(400, 0, 0); begin repeat (100) @(posedge clk); #1 hear_pause(16'd20); end join
        drain_all;                                        // checked as a whole, uncut frame
        $display("T4 received pause is obeyed, hold time right to within 4 clocks");

        repeat (1280) @(posedge clk); #1;
        for (k = 0; k < 1200; k = k + 1) begin
            len = 1 + ($random(seed) & 32'h7FFFFFFF) % (k % 10 == 0 ? 1518 : 150);
            q = ($random(seed) & 7);
            if (q == 0 && len > 3) send(len, 1 + ($random(seed) & 32'h7FFFFFFF) % (len-1), 1 + ($random(seed) & 63));
            else send(len, 0, 0);
            if (q == 1) hear_pause($random(seed) & 7);
            if (q == 2) begin drain_all; pq[pwr % 256] = k; pwr = pwr + 1; ask_pause(k); drain_all; end
            if (q == 3) begin repeat ($random(seed) & 31) @(posedge clk); #1; end
            if (pwr > 200) begin drain_all; pwr = 0; prd = 0; end
        end
        drain_all;
        check(st_data == n_data && st_pause == n_pause && st_cut == n_cut, "statistics");
        check(mon.violations == 0, "no GMII violation");
        check(mon.min_gap == 12, "smallest gap is 12");
        $display("T5 random mix: %0d data, %0d cut, %0d pause frames", n_data, n_cut, n_pause);
        $display("RESULT tb_eth_mac_tx: %0s, %0d checks, %0d errors", errors ? "FAIL" : "PASS", checks, errors);
        $finish;
    end
    initial begin #60_000_000 $display("RESULT tb_eth_mac_tx: FAIL, timeout"); $finish; end
endmodule
