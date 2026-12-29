`timescale 1ns/1ps
// Complete test environment for one configuration of the hash engine.
module tb_env #(
    parameter UNROLL   = 1,
    parameter PRECOMP  = 1,
    parameter CSA      = 1,
    parameter N_RANDOM = 100,
    parameter N_CHAIN  = 40,
    parameter MAX_LEN  = 130,    // every length up to this one is tested
    parameter MILLION  = 0       // also hash one million letters "a"
) (
    output reg      done,
    output integer  checks,
    output integer  errors,
    output integer  hashes
);
    localparam ID     = UNROLL * 100 + PRECOMP * 10 + CSA;
    localparam BLK    = 64 / UNROLL + 1;       // clocks per block
    localparam PERIOD = (BLK < 17) ? 17 : BLK; // a block also needs 17 clocks of input

    reg clk = 0;
    always #5 clk = ~clk;

    reg          rst_n = 0, clear = 0, in_valid = 0, in_last = 0, in_sha224 = 0, dig_ready = 0;
    reg  [31:0]  in_data = 0;
    reg  [3:0]   in_keep = 0;
    wire         in_ready, dig_valid, dig_sha224;
    wire [255:0] digest;

    sha256_top #(.UNROLL(UNROLL), .PRECOMP(PRECOMP), .CSA(CSA)) dut (
        .clk(clk), .rst_n(rst_n), .clear(clear), .in_valid(in_valid), .in_ready(in_ready),
        .in_data(in_data), .in_keep(in_keep), .in_last(in_last), .in_sha224(in_sha224),
        .dig_valid(dig_valid), .dig_ready(dig_ready), .digest(digest), .dig_sha224(dig_sha224));

    sha256_ref ref_model();

    integer seed;
    function integer rnd(input integer n);       // 0 .. n-1
        rnd = $unsigned($random(seed)) % n;
    endfunction

    task check(input ok, input [8*48-1:0] what);
        begin
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                if (errors <= 5) $display("  ERROR U%0d P%0d C%0d t=%0t %0s", UNROLL, PRECOMP, CSA, $time, what);
                if ($test$plusargs("stop")) begin $display("TEST FAILED"); $finish; end
            end
        end
    endtask

    // ------------------------------------------------------------ expected digests
    reg  [255:0] exp_dig [0:15];
    reg          exp_224 [0:15];
    integer      exp_id  [0:15];
    integer      wp, rp, next_id, vec;

    // ------------------------------------------------------------ monitors
    integer      cyc = 0, load_cyc = 0, busy = 0, first_take = 0, dig_cyc = 0;
    reg          sop = 1;        // the next accepted word starts a message
    reg          held = 0, was_last = 0;
    reg  [255:0] held_dig = 0, last_dig = 0;
    wire         load = dut.u_core.blk_valid && dut.u_core.blk_ready;
    integer      quiet = 0;       // clocks since the last word or digest
    always @(posedge clk) begin
        cyc <= cyc + 1;
        quiet <= ((in_valid && in_ready) || (dig_valid && dig_ready)) ? 0 : quiet + 1;
        if (quiet == 30000 && !done) begin
            $display("  ERROR U%0d P%0d C%0d t=%0t design hangs", UNROLL, PRECOMP, CSA, $time);
            $display("TEST FAILED");
            $finish;
        end
        if (rst_n && !clear) begin
            if (!dig_valid) check(digest === 256'd0, "digest visible before it is ready");
            if (held) check(dig_valid && digest === held_dig, "digest changed while stalled");
            if (dig_valid) check(wp != rp, "digest without a message");
            if (dig_valid && dig_ready) begin
                check(digest === exp_dig[rp % 16], "wrong digest");
                check(dig_sha224 === exp_224[rp % 16], "wrong mode flag");
                if (vec != 0) $fdisplay(vec, "D %0d_%0d %h", ID, exp_id[rp % 16], digest);
                last_dig <= digest;
                dig_cyc  <= cyc;
                rp     <= rp + 1;
                hashes <= hashes + 1;
            end
            held     <= dig_valid && !dig_ready;
            held_dig <= digest;

            if (in_valid && in_ready) begin
                if (sop) first_take <= cyc;
                sop <= in_last;
            end

            // Exact block timing: not ready for BLK-1 clocks, then ready or done
            if (busy != 0) begin
                if (cyc - load_cyc < BLK)
                    check(!dut.u_core.blk_ready && !dig_valid, "core finished a block too early");
                else if (cyc - load_cyc == BLK)
                    check(dut.u_core.blk_ready === !was_last && !dig_valid, "wrong block timing");
                else begin
                    check(dig_valid === was_last, "digest at the wrong time");
                    busy <= 0;
                end
            end
            if (load) begin
                load_cyc <= cyc;  busy <= 1;  was_last <= dut.u_core.blk_last;
            end
        end else begin
            held <= 0;  busy <= 0;  sop <= 1;
        end
    end

    // ------------------------------------------------------------ digest consumer
    integer stall_mode = 0, hold = 0;
    always @(negedge clk) begin
        if (stall_mode == 0) dig_ready = 1;
        else if (stall_mode == 1) dig_ready = (rnd(2) == 0);
        else if (hold > 0) begin hold = hold - 1; dig_ready = 0; end
        else begin dig_ready = 1; hold = rnd(3 * PERIOD); end
    end

    // ------------------------------------------------------------ driver
    // Everything is driven at the falling edge and observed at the rising edge,
    // so no simulator can see a race between the testbench and the design.
    integer gap;            // average idle clocks between words, 0 = full speed
    reg     dbl_end;        // end a whole-word message with an extra empty word
    reg     stop;           // T7: abandon the message when cyc reaches stop_cyc
    integer stop_cyc;
    reg     const_a;        // message is all "a", without the byte array

    task word(input [31:0] d, input [3:0] k, input l, input m224);
        if (!(stop && cyc >= stop_cyc)) begin
            if (gap > 0) while (rnd(gap + 1) != 0) begin
                in_valid = 0;  in_data = $random(seed);  in_last = $random(seed);
                @(negedge clk);
            end
            in_valid = 1;  in_data = d;  in_keep = k;  in_last = l;  in_sha224 = m224;
            while (!in_ready && !(stop && cyc >= stop_cyc)) @(negedge clk);
            @(negedge clk);      // the rising edge in between takes the word
        end
    endtask

    function [31:0] get(input integer p);
        get = const_a ? "aaaa" : {ref_model.msg[p], ref_model.msg[p+1], ref_model.msg[p+2], ref_model.msg[p+3]};
    endfunction

    // Drive one message. Bytes that are not valid carry garbage, and the mode
    // input is random except with the first word.
    task drive(input integer len, input m224);
        integer p, r;
        reg [31:0] junk;
        reg m;
        begin
            p = 0;  m = m224;
            while (len - p > 4 || (len - p == 4 && dbl_end)) begin
                word(get(p), $random(seed), 1'b0, m);
                p = p + 4;  m = $random(seed);
            end
            r = len - p;  junk = $random(seed);
            case (r)
                0: word(junk, 4'b0000, 1'b1, m);
                1: word((get(p) & 32'hFF000000) | (junk & 32'h00FFFFFF), 4'b1000, 1'b1, m);
                2: word((get(p) & 32'hFFFF0000) | (junk & 32'h0000FFFF), 4'b1100, 1'b1, m);
                3: word((get(p) & 32'hFFFFFF00) | (junk & 32'h000000FF), 4'b1110, 1'b1, m);
                default: word(get(p), 4'b1111, 1'b1, m);
            endcase
            in_valid = 0;
        end
    endtask

    task expect_dig(input [255:0] d, input m224);
        begin
            exp_dig[wp % 16] = d;  exp_224[wp % 16] = m224;  exp_id[wp % 16] = next_id;
            wp = wp + 1;  next_id = next_id + 1;
        end
    endtask

    integer vi;
    reg [255:0] model;
    // Hash msg[0..len-1]
    task send(input integer len, input m224);
        begin
            ref_model.hash(len, m224, 64'd0, model);
            if (vec != 0) begin
                $fwrite(vec, "M %0d_%0d %0d %0d ", ID, next_id, m224 ? 224 : 256, len);
                for (vi = 0; vi < len; vi = vi + 1) $fwrite(vec, "%h", ref_model.msg[vi]);
                $fwrite(vec, "\n");
            end
            expect_dig(model, m224);
            drive(len, m224);
        end
    endtask

    task drain;
        integer guard;
        begin
            guard = 0;
            while (wp != rp && guard < 20000) begin @(negedge clk); guard = guard + 1; end
            check(wp == rp, "digest never arrived");
            if (wp != rp) begin rp = wp; end
            @(negedge clk);
        end
    endtask

    integer i, n, len, c0, pick;
    task random_bytes(input integer count);
        for (i = 0; i < count; i = i + 1) ref_model.msg[i] = $random(seed);
    endtask

    // Load up to 128 characters, right-aligned text as Verilog strings are
    task text(input [8*128-1:0] s, input integer count);
        for (i = 0; i < count; i = i + 1) ref_model.msg[i] = s[8*(count-1-i) +: 8];
    endtask

    // Known answer: checks the reference model here, and the DUT in the monitor
    task known(input integer count, input m224, input [255:0] want);
        begin
            send(count, m224);
            check(model === want, "reference model fails a published vector");
            drain;
        end
    endtask

    // HMAC built from two hashes. key in kb (bytes), data in db
    reg [7:0] kb [0:255], db [0:255];
    task hmac(input integer klen, input integer dlen, input [255:0] want);
        reg [255:0] t;  integer q, kl;
        begin
            kl = klen;
            if (klen > 64) begin         // long keys are hashed first
                for (q = 0; q < klen; q = q + 1) ref_model.msg[q] = kb[q];
                send(klen, 1'b0);  drain;
                for (q = 0; q < 32; q = q + 1) kb[q] = last_dig[255 - 8*q -: 8];
                kl = 32;
            end
            for (q = kl; q < 64; q = q + 1) kb[q] = 0;
            for (q = 0; q < 64; q = q + 1) ref_model.msg[q] = kb[q] ^ 8'h36;
            for (q = 0; q < dlen; q = q + 1) ref_model.msg[64 + q] = db[q];
            send(64 + dlen, 1'b0);  drain;
            t = last_dig;
            for (q = 0; q < 64; q = q + 1) ref_model.msg[q] = kb[q] ^ 8'h5c;
            for (q = 0; q < 32; q = q + 1) ref_model.msg[64 + q] = t[255 - 8*q -: 8];
            send(96, 1'b0);  drain;
            check(last_dig === want, "HMAC differs from RFC 4231");
        end
    endtask
    task dbtext(input [8*64-1:0] s, input integer count);
        for (i = 0; i < count; i = i + 1) db[i] = s[8*(count-1-i) +: 8];
    endtask

    // All registers that can hold message data
    wire [1:0] kw_dirty;
    generate
        if (PRECOMP == 0)      assign kw_dirty = 2'b00;
        else if (UNROLL == 1)  assign kw_dirty = {1'b0, |dut.u_core.g_round[0].g_early.kw};
        else if (UNROLL == 2)  assign kw_dirty = {|dut.u_core.g_round[1].g_early.kw,
                                                  |dut.u_core.g_round[0].g_early.kw};
        else                   assign kw_dirty = {|{dut.u_core.g_round[3].g_early_kw.kw, dut.u_core.g_round[2].g_early_kw.kw},
                                                  |{dut.u_core.g_round[1].g_early_kw.kw, dut.u_core.g_round[0].g_early_kw.kw}};
    endgenerate
    task check_wiped;
        begin
            check(dut.u_core.w === 512'd0 && dut.u_core.s === 256'd0 && dut.u_core.hash === 256'd0
                  && dut.u_pad.buffer === 512'd0 && kw_dirty === 2'b00, "data left after clear or reset");
            check(!dig_valid && in_ready && !dut.u_pad.full && dut.u_core.blk_ready, "not idle after clear or reset");
        end
    endtask

    reg [255:0] rnd256;
    reg [639:0] header;
    initial begin
        done = 0; checks = 0; errors = 0; hashes = 0; wp = 0; rp = 0; next_id = 0; vec = 0;
        gap = 0; dbl_end = 0; const_a = 0; stop = 0; stop_cyc = 0; seed = 32'h5EED0000 + ID;
        if ($test$plusargs("vec")) vec = $fopen(ID == 100 ? "sim/vec_100.txt" : ID == 101 ? "sim/vec_101.txt" :
            ID == 110 ? "sim/vec_110.txt" : ID == 111 ? "sim/vec_111.txt" : ID == 200 ? "sim/vec_200.txt" :
            ID == 201 ? "sim/vec_201.txt" : ID == 210 ? "sim/vec_210.txt" : ID == 211 ? "sim/vec_211.txt" :
            ID == 400 ? "sim/vec_400.txt" : ID == 401 ? "sim/vec_401.txt" : ID == 410 ? "sim/vec_410.txt" :
                        "sim/vec_411.txt", "w");
        repeat (3) @(negedge clk);
        rst_n = 1;
        @(negedge clk);

        // ---- T1: examples from FIPS 180-4 / NIST
        text("abc", 3);
        known(3, 0, 256'hba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad);
        known(3, 1, {224'h23097d223405d8228642a477bda255b32aadbce4bda0b3f7e36c9da7, 32'd0});
        known(0, 0, 256'he3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855);
        known(0, 1, {224'hd14a028c2a3a2bc9476102bb288234c415a2b01f828ea62ac5b3e42f, 32'd0});
        text("abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq", 56);
        known(56, 0, 256'h248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1);
        known(56, 1, {224'h75388b16512776cc5dba5da1fd890150b0c6455cb4f58b1952522525, 32'd0});
        text({"abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmn",
              "hijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu"}, 112);
        known(112, 0, 256'hcf5b16a778af8380036ce59e7b0492370b249b11e8f07a51afac45037afee9d1);
        known(112, 1, {224'hc97ca9a559850ce97a04a96def6d99a9e0e0e2ab14e6b8df265fc0b3, 32'd0});

        // ---- T2: every length from 0 to MAX_LEN bytes, both modes, both ways to end
        for (n = 0; n <= MAX_LEN; n = n + 1) begin
            random_bytes(n);
            dbl_end = 0;  send(n, n[0]);
            if (n % 4 == 0 && n > 0) begin dbl_end = 1; send(n, ~n[2]); end
            dbl_end = 0;  random_bytes(n);  send(n, ~n[0]);
        end
        drain;

        // ---- T3: exact speed. First word taken to digest taken, no gaps
        for (n = 1; n <= 20; n = n + (n < 5 ? 1 : 5)) begin
            repeat (3) @(negedge clk);
            random_bytes(64 * n - 9);          // fills exactly n blocks with padding
            send(64 * n - 9, 0);  c0 = first_take;  drain;
            // 16 clocks of input, n blocks, 1 clock to show the digest
            check(dig_cyc - c0 == 16 + (n - 1) * PERIOD + BLK + 1, "wrong total time for a message");
        end
        // Many one-block messages without a gap
        repeat (3) @(negedge clk);
        random_bytes(55);
        send(55, 0);  c0 = first_take;
        for (n = 1; n < 10; n = n + 1) begin random_bytes(55); send(55, n[0]); end
        drain;
        check(dig_cyc - c0 == 16 + 9 * ((BLK + 1 < 17) ? 17 : BLK + 1) + BLK + 1, "wrong time for ten short messages");

        // ---- T4: length counter, up to the 64-bit limit. The counter is set by
        //          the testbench after the first block, the model adds the same amount
        for (n = 0; n < 6; n = n + 1) begin : t4
            reg [54:0] base;
            case (n)
                0: base = 55'h7FFFFE;                // crosses 2^32 bits
                1: base = 55'h7FFFFFFFFFFFF0;        // close to 2^64 bits
                2: base = 55'h2AAAAAAAAAAAAA;
                3: base = 55'h55555555555555;
                4: base = 55'h00FFFFFFFFFFFD;
                default: base = 55'h000001FFFFFFFE;
            endcase
            len = 260 + n;  random_bytes(len);
            ref_model.hash(len, 1'b0, {base, 9'd0}, model);
            expect_dig(model, 1'b0);
            fork
                drive(len, 1'b0);
                begin : poke
                    while (!(dut.u_pad.blocks == 55'd1 && dut.u_pad.cnt == 5'd0)) @(negedge clk);
                    dut.u_pad.blocks = base + 55'd1;
                end
            join
            drain;
        end

        // ---- T5: digest of one message is the next message
        random_bytes(32);
        for (n = 0; n < N_CHAIN; n = n + 1) begin
            send(n[0] ? 28 : 32, n[0]);  drain;
            for (i = 0; i < 32; i = i + 1) ref_model.msg[i] = last_dig[255 - 8*i -: 8];
        end

        // ---- T6: random messages, gaps, stalls, modes
        for (n = 0; n < N_RANDOM; n = n + 1) begin
            if (n % 8 == 0) stall_mode = rnd(3);
            pick = rnd(4);  gap = (pick < 2) ? 0 : (pick == 2) ? 1 : rnd(12);
            dbl_end = rnd(2);
            pick = rnd(8);
            case (pick)
                0:       len = rnd(1200);
                1, 2:    len = 64 * (1 + rnd(4)) - 12 + rnd(16);    // around block ends
                default: len = rnd(150);
            endcase
            random_bytes(len);
            send(len, rnd(2));
        end
        drain;
        gap = 0;  dbl_end = 0;

        // ---- T7: clear or reset in every clock of a two-block message
        for (n = 0; n < 16 + 2 * PERIOD + 12; n = n + 1) begin
            stall_mode = 0;  hold = 0;
            random_bytes(70);
            if (n >= 16 + 2 * PERIOD + 8) stall_mode = 2;
            ref_model.hash(70, 1'b0, 64'd0, model);  expect_dig(model, 1'b0);
            stop_cyc = cyc + n + 1;  stop = 1;     // drive() gives up at this clock
            drive(70, 1'b0);
            while (cyc < stop_cyc) @(negedge clk);
            stop = 0;
            if (n % 3 == 0) begin #2 rst_n = 0; #1; end
            else begin clear = 1; end
            in_valid = 0;
            @(negedge clk);
            if (n % 3 != 0) begin clear = 0; #1; end
            check_wiped;
            rst_n = 1;  wp = rp;
            if (n % 2 == 0) @(negedge clk);
            // The next message must not notice anything
            stall_mode = 0;
            random_bytes(60);  send(60, n[1]);  drain;
        end

        // ---- T8: real uses: HMAC (RFC 4231) and a Bitcoin block header
        for (i = 0; i < 20; i = i + 1) kb[i] = 8'h0b;
        dbtext("Hi There", 8);
        hmac(20, 8, 256'hb0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7);
        {kb[0], kb[1], kb[2], kb[3]} = "Jefe";
        dbtext("what do ya want for nothing?", 28);
        hmac(4, 28, 256'h5bdcc146bf60754e6a042426089575c75a003f089d2739839dec58b964ec3843);
        for (i = 0; i < 131; i = i + 1) kb[i] = 8'haa;
        dbtext("Test Using Larger Than Block-Size Key - Hash Key First", 54);
        hmac(131, 54, 256'h60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54);

        header = {32'h01000000, 256'd0,
                  256'h3ba3edfd7a7b12b27ac72c3e67768f617fc81bc3888a51323a9fb8aa4b1e5e4a,
                  32'h29ab5f49, 32'hffff001d, 32'h1dac2b7c};
        for (i = 0; i < 80; i = i + 1) ref_model.msg[i] = header[639 - 8*i -: 8];
        send(80, 0);  drain;
        for (i = 0; i < 32; i = i + 1) ref_model.msg[i] = last_dig[255 - 8*i -: 8];
        send(32, 0);  drain;
        check(last_dig === 256'h6fe28c0ab6f1b372c1a6a246ae63f74f931e8365e15a089c68d6190000000000, "Bitcoin genesis block hash");

        // ---- T9: one million letters "a" (FIPS 180-4)
        if (MILLION != 0) begin
            const_a = 1;
            expect_dig(256'hcdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0, 1'b0);
            c0 = cyc;
            drive(1000000, 1'b0);  drain;
            const_a = 0;
            $display("  U%0d P%0d C%0d: 1,000,000 bytes in %0d clocks", UNROLL, PRECOMP, CSA, dig_cyc - c0);
        end

        if (vec != 0) $fclose(vec);
        done = 1;
    end
endmodule
