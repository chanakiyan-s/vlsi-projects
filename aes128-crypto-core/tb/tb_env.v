// One DUT with its driver, monitor and tests.
// The monitor only watches the pins. It follows every accepted key,
// configuration and block, predicts the output with aes_ref, and checks:
//   data, order, exact latency, back-to-back rate, key-load time, stable output
//   under back-pressure, out_data = 0 when out_valid = 0, ready rules.
`timescale 1ns/1ps
module tb_env #(
    parameter COMPOSITE = 1,
    parameter DECRYPT   = 1,
    parameter N_RANDOM  = 120,
    parameter N_CHAIN   = 200,
    parameter SEED      = 1
) (
    input  wire    clk,
    input  wire    go,
    output reg     finished,
    output integer checks,
    output integer errors
);
    localparam [1:0] ECB = 0, CBC = 1, CTR = 2;

    reg          rst_n = 0, zeroize = 0;
    reg          key_valid = 0, cfg_valid = 0, in_valid = 0, out_ready = 0, cfg_decrypt = 0;
    reg  [1:0]   cfg_mode = 0;
    reg  [127:0] key = 0, cfg_iv = 0, in_data = 0;
    wire         key_ready, cfg_ready, in_ready, out_valid;
    wire [127:0] out_data;

    aes128_modes #(.COMPOSITE(COMPOSITE), .DECRYPT(DECRYPT)) dut (
        .clk(clk), .rst_n(rst_n), .zeroize(zeroize),
        .key_valid(key_valid), .key_ready(key_ready), .key(key),
        .cfg_valid(cfg_valid), .cfg_ready(cfg_ready), .cfg_mode(cfg_mode),
        .cfg_decrypt(cfg_decrypt), .cfg_iv(cfg_iv),
        .in_valid(in_valid), .in_ready(in_ready), .in_data(in_data),
        .out_valid(out_valid), .out_ready(out_ready), .out_data(out_data));

    aes_ref ref_m ();

    integer seed;
    function automatic integer rnd(input integer n);          // 0 .. n-1
        rnd = $unsigned($random(seed)) % n;
    endfunction
    function automatic [127:0] rnd128(input integer dummy);
        rnd128 = {$random(seed), $random(seed), $random(seed), $random(seed)};
    endfunction

    // automatic: the monitor and the tests may call it in the same time step
    task automatic check(input ok, input [8*48-1:0] what);
        begin
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                if (errors <= 5) $display("  ERROR [CF=%0d DEC=%0d] %0t: %0s", COMPOSITE, DECRYPT, $time, what);
            end
        end
    endtask

    // ------------------------------------------------------------ monitor
    integer cyc = 0, t_take = 0, t_key = 0, t_prev = 0;
    reg [1:0]   m_mode = 0;
    reg         m_dec = 0, m_key_ok = 0, m_expand = 0, busy = 0;
    reg [127:0] m_chain = 0, expd = 0, x, last_out = 0, m_key = 0;
    reg         p_valid = 0, p_ready = 0, p_kill = 1;
    reg [127:0] p_data = 0;
    integer n_out = 0;                               // blocks received
    integer cov [0:2][0:1];                          // mode x direction
    integer c_b2b = 0, c_stall = 0, c_keywait = 0, c_cfgwait = 0, c_wrap = 0, c_zero = 0, c_keys = 0;
    integer vec_file = 0;
    initial begin cov[0][0]=0; cov[0][1]=0; cov[1][0]=0; cov[1][1]=0; cov[2][0]=0; cov[2][1]=0; end

    wire m_real_dec = m_dec && DECRYPT != 0;

    always @(posedge clk) begin
        cyc <= cyc + 1;
        if (!rst_n || zeroize) begin
            if (zeroize && rst_n) check(!key_ready && !cfg_ready && !in_ready, "ready high during zeroize");
            busy = 0;  m_key_ok = 0;  m_expand = 0;  m_mode = 0;  m_dec = 0;  m_chain = 0;
            p_kill <= 1;
        end else begin
            p_kill <= 0;
            // ready and valid outputs, predicted from the outside
            if (m_expand && cyc - t_key == 11) begin m_expand = 0; m_key_ok = 1; end
            check(key_ready === (!busy && !m_expand), "key_ready");
            check(cfg_ready === (!busy && !m_expand), "cfg_ready");
            check(out_valid === (busy && cyc - t_take >= 11), "out_valid (latency)");
            check(in_ready  === (m_key_ok && !key_valid && !cfg_valid &&
                                 (!busy || (out_valid && out_ready))), "in_ready");
            if (!out_valid) check(out_data === 128'h0 && dut.core_out === 128'h0, "unfinished data visible");
            if (!p_kill && p_valid && !p_ready)
                check(out_valid && out_data === p_data, "output changed while stalled");

            if (out_valid && out_ready) begin
                check(out_data === expd, "wrong output data");
                last_out <= out_data;
                n_out    <= n_out + 1;
                busy = 0;
                if (in_valid && in_ready) c_b2b = c_b2b + 1;
            end
            if (out_valid && !out_ready) c_stall = c_stall + 1;
            if (key_valid && !key_ready) c_keywait = c_keywait + 1;
            if (cfg_valid && !cfg_ready) c_cfgwait = c_cfgwait + 1;

            if (in_valid && in_ready) begin
                case (m_mode)
                    CBC: if (m_real_dec) begin
                             ref_m.decrypt(in_data, x);  expd = x ^ m_chain;
                         end else ref_m.encrypt(in_data ^ m_chain, expd);
                    CTR: begin ref_m.encrypt(m_chain, x);  expd = in_data ^ x; end
                    default: if (m_real_dec) ref_m.decrypt(in_data, expd);
                             else ref_m.encrypt(in_data, expd);
                endcase
                if (vec_file != 0)
                    $fdisplay(vec_file, "%0d %0d %h %h %h %h", m_mode, m_real_dec, m_key, m_chain, in_data, expd);
                if (m_mode < 3) cov[m_mode][m_dec] = cov[m_mode][m_dec] + 1;
                if (m_mode == CTR && &m_chain) c_wrap = c_wrap + 1;
                if (m_mode == CBC) m_chain = m_real_dec ? in_data : expd;
                if (m_mode == CTR) m_chain = m_chain + 1;
                busy = 1;  t_take = cyc;
            end
            if (key_valid && key_ready) begin
                ref_m.set_key(key);
                m_key = key;  m_key_ok = 0;  m_expand = 1;  t_key = cyc;  c_keys = c_keys + 1;
            end
            if (cfg_valid && cfg_ready) begin
                m_mode = cfg_mode;  m_dec = cfg_decrypt;  m_chain = cfg_iv;
            end
        end
        p_valid <= out_valid;  p_ready <= out_ready;  p_data <= out_data;
    end

    // ------------------------------------------------------------ driver
    // Signals change just after the clock edge, like the output of a flop.
    integer stall_pct = 0, gap_pct = 0;
    reg     hold_ready = 0;
    always @(posedge clk) out_ready <= #1 hold_ready ? 1'b0 : (rnd(100) >= stall_pct);

    task load_key(input [127:0] k);
        begin
            key <= #1 k;  key_valid <= #1 1;
            @(posedge clk);  while (!key_ready) @(posedge clk);
            key_valid <= #1 0;  key <= #1 rnd128(0);        // must not matter any more
        end
    endtask
    task config_mode(input [1:0] m, input d, input [127:0] iv);
        begin
            cfg_mode <= #1 m;  cfg_decrypt <= #1 d;  cfg_iv <= #1 iv;  cfg_valid <= #1 1;
            @(posedge clk);  while (!cfg_ready) @(posedge clk);
            cfg_valid <= #1 0;  cfg_mode <= #1 rnd(4);  cfg_decrypt <= #1 rnd(2);  cfg_iv <= #1 rnd128(0);
        end
    endtask
    task send(input [127:0] d);
        begin
            while (rnd(100) < gap_pct) @(posedge clk);
            in_data <= #1 d;  in_valid <= #1 1;
            @(posedge clk);  while (!in_ready) @(posedge clk);
            in_valid <= #1 0;  in_data <= #1 rnd128(0);
        end
    endtask
    task drain;
        begin @(posedge clk); while (busy) @(posedge clk); @(posedge clk); end
    endtask
    // Send one block, wait for the answer and compare it with a published value.
    task kat(input [127:0] d, input [127:0] answer);
        begin
            send(d);  drain;
            check(last_out === answer, "published test vector");
        end
    endtask

    // ------------------------------------------------------------ tests
    integer i, j, n_mark, t0, n;
    reg [127:0] k, v, first;
    localparam [127:0] KF = 128'h2b7e151628aed2a6abf7158809cf4f3c;
    reg [127:0] P [0:3];
    reg [127:0] C [0:3];

    task expect_clean;          // no secret may survive in any register
        check({dut.chain, dut.hold, dut.u_core.state, dut.u_core.rk, dut.u_core.rk_first,
               dut.u_core.rk_last} === 768'h0 && !dut.u_core.key_ok && !out_valid, "secret left behind");
    endtask

    initial begin
        finished = 0;  checks = 0;  errors = 0;  seed = SEED;
        P[0] = 128'h6bc1bee22e409f96e93d7e117393172a;  P[1] = 128'hae2d8a571e03ac9c9eb76fac45af8e51;
        P[2] = 128'h30c81c46a35ce411e5fbc1191a0a52ef;  P[3] = 128'hf69f2445df4f9b17ad2b417be66c3710;
        wait (go);
        if ($test$plusargs("vec") && COMPOSITE && DECRYPT) vec_file = $fopen("sim/vectors.txt", "w");
        repeat (3) @(posedge clk);
        #1 expect_clean;
        rst_n = 1;
        // No key yet: data must wait
        in_valid <= #1 1;  repeat (5) @(posedge clk);  in_valid <= #1 0;

        // T1: FIPS-197 examples and NIST CAVP known answers, ECB
        load_key(KF);
        kat(128'h3243f6a8885a308d313198a2e0370734, 128'h3925841d02dc09fbdc118597196a0b32);
        load_key(128'h000102030405060708090a0b0c0d0e0f);
        kat(128'h00112233445566778899aabbccddeeff, 128'h69c4e0d86a7b0430d8cdb78070b4c55a);
        if (DECRYPT) begin
            config_mode(ECB, 1, 0);
            kat(128'h69c4e0d86a7b0430d8cdb78070b4c55a, 128'h00112233445566778899aabbccddeeff);
            config_mode(ECB, 0, 0);
        end
        load_key(0);
        kat(128'hf34481ec3cc627bacd5dc3fb08f273e6, 128'h0336763e966d92595a567cc9ce537f5e);
        kat(128'h80000000000000000000000000000000, 128'h3ad78e726c1ec02b7ebfe92b23d9ec34);
        load_key(128'h10a58869d74be5a374cf867cfb473859);
        kat(0, 128'h6d251e6944b051e04eaa6fb4dbf78465);
        load_key(128'h80000000000000000000000000000000);
        kat(0, 128'h0edd33d3c621e546455bd8ba1418bec8);

        // T2: SP 800-38A examples: F.1 ECB, F.2 CBC, F.5 CTR
        load_key(KF);
        C[0] = 128'h3ad77bb40d7a3660a89ecaf32466ef97;  C[1] = 128'hf5d3d58503b9699de785895a96fdbaaf;
        C[2] = 128'h43b1cd7f598ece23881b00e3ed030688;  C[3] = 128'h7b0c785e27e8ad3f8223207104725dd4;
        config_mode(ECB, 0, 0);                    for (i = 0; i < 4; i = i + 1) kat(P[i], C[i]);
        if (DECRYPT) begin config_mode(ECB, 1, 0); for (i = 0; i < 4; i = i + 1) kat(C[i], P[i]); end
        C[0] = 128'h7649abac8119b246cee98e9b12e9197d;  C[1] = 128'h5086cb9b507219ee95db113a917678b2;
        C[2] = 128'h73bed6b8e3c1743b7116e69e22229516;  C[3] = 128'h3ff1caa1681fac09120eca307586e1a7;
        v = 128'h000102030405060708090a0b0c0d0e0f;
        config_mode(CBC, 0, v);                    for (i = 0; i < 4; i = i + 1) kat(P[i], C[i]);
        if (DECRYPT) begin config_mode(CBC, 1, v); for (i = 0; i < 4; i = i + 1) kat(C[i], P[i]); end
        C[0] = 128'h874d6191b620e3261bef6864990db6ce;  C[1] = 128'h9806f66b7970fdff8617187bb9fffdff;
        C[2] = 128'h5ae4df3edbd5d35e5b4f09020db03eab;  C[3] = 128'h1e031dda2fbe03d1792170a0f3009cee;
        v = 128'hf0f1f2f3f4f5f6f7f8f9fafbfcfdfeff;
        config_mode(CTR, 0, v);                    for (i = 0; i < 4; i = i + 1) kat(P[i], C[i]);
        config_mode(CTR, 1, v);                    for (i = 0; i < 4; i = i + 1) kat(C[i], P[i]);

        // T3: every single key bit and every single data bit
        config_mode(ECB, 0, 0);
        load_key(0);
        for (i = 0; i < 128; i = i + 1) send(128'h1 << i);
        if (DECRYPT) begin
            config_mode(ECB, 1, 0);
            for (i = 0; i < 128; i = i + 1) send(128'h1 << i);
        end
        for (i = 0; i < 128; i = i + 1) begin load_key(128'h1 << i); send(0); end
        drain;

        // T4: N_CHAIN encryptions, each fed with the previous result, then all the way back
        load_key(rnd128(0));  config_mode(ECB, 0, 0);
        first = rnd128(0);  v = first;
        for (i = 0; i < N_CHAIN; i = i + 1) begin send(v); drain; v = last_out; end
        if (DECRYPT) begin
            config_mode(ECB, 1, 0);
            for (i = 0; i < N_CHAIN; i = i + 1) begin send(v); drain; v = last_out; end
            check(v === first, "decrypting does not undo encrypting");
        end

        // T5: full speed: 32 blocks need exactly 11 clocks each in every mode
        for (j = 0; j < 6; j = j + 1) begin
            config_mode(j / 2, j % 2, rnd128(0));
            send(rnd128(0));  #1 t0 = t_take;    // #1: after the monitor has seen the edge
            for (i = 0; i < 32; i = i + 1) send(rnd128(0));
            #1 check(t_take - t0 == 32 * 11, "not 11 clocks per block");
        end
        drain;

        // T6: counter carry through all 128 bits and wrap to 0
        config_mode(CTR, 0, {128{1'b1}} - 128'd1);        repeat (4) send(rnd128(0));
        config_mode(CTR, 0, {64'h5, {64{1'b1}}});         repeat (3) send(rnd128(0));
        config_mode(CTR, 1, {96'h7, 32'hFFFF_FFFF});      repeat (3) send(rnd128(0));
        drain;

        // T7: random messages, gaps, stalls, key and configuration changes
        for (i = 0; i < N_RANDOM; i = i + 1) begin
            case (rnd(4))
                0: begin stall_pct = 0;  gap_pct = 0;  end
                1: begin stall_pct = 90; gap_pct = 0;  end
                2: begin stall_pct = 0;  gap_pct = 80; end
                3: begin stall_pct = 50; gap_pct = 50; end
            endcase
            k = rnd128(0);
            fork                    // key and configuration arrive in any order, data can wait early
                if (rnd(2)) begin repeat (rnd(15)) @(posedge clk); load_key(k); end
                begin repeat (rnd(15)) @(posedge clk); config_mode(rnd(4), rnd(2), rnd128(0)); end
                begin n = 1 + rnd(8); for (j = 0; j < n; j = j + 1) send(rnd128(0)); end
            join
        end
        stall_pct = 0;  gap_pct = 0;  drain;

        // T8: zeroize (even i) or reset (odd i) at every point of a key load and
        // of a block, including while the result is waiting
        for (i = 0; i < 64; i = i + 1) begin
            hold_ready = 1;
            load_key(rnd128(0));
            if (i >= 28) begin
                config_mode(i[2] ? CTR : CBC, i[1], rnd128(0));
                send(rnd128(0));
                repeat ((i - 28) / 2) @(posedge clk);
            end else repeat (i / 2) @(posedge clk);
            if (i % 2 == 0) begin
                zeroize <= #1 1;  @(posedge clk);  zeroize <= #1 0;
            end else begin
                #2 rst_n = 0;
            end
            #2 expect_clean;
            hold_ready = 0;  n_mark = n_out;
            in_valid <= #1 1;                       // no key: must not be accepted
            repeat (3) @(posedge clk);
            #1 rst_n = 1;
            repeat (15) @(posedge clk);
            in_valid <= #1 0;
            check(n_out == n_mark, "output after zeroize or reset");
            c_zero = c_zero + 1;
            @(posedge clk);
        end
        load_key(KF);                               // still works afterwards
        kat(128'h3243f6a8885a308d313198a2e0370734, 128'h3925841d02dc09fbdc118597196a0b32);

        // The tests are only worth something if these situations really happened
        for (i = 0; i < 3; i = i + 1)
            for (j = 0; j < 2; j = j + 1) check(cov[i][j] > 50, "coverage: mode x direction");
        check(c_b2b > 100 && c_stall > 100 && c_keywait > 100 && c_cfgwait > 100 && c_wrap > 0,
              "coverage: handshakes");
        $display("  S-box %0s, decrypt %0d: %0d blocks, %0d keys, %0d checks, %0d errors",
                 COMPOSITE ? "composite" : "table    ", DECRYPT, n_out, c_keys, checks, errors);
        $display("    ECB enc/dec %0d/%0d, CBC %0d/%0d, CTR %0d/%0d, back-to-back %0d, stalled clocks %0d, zeroize/reset %0d",
                 cov[0][0], cov[0][1], cov[1][0], cov[1][1], cov[2][0], cov[2][1], c_b2b, c_stall, c_zero);
        if (vec_file != 0) $fclose(vec_file);
        finished = 1;
    end
endmodule
