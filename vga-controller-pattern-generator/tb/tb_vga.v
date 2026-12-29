`timescale 1ns/1ps
// =============================================================================
// Self-checking testbench for vga_controller
//   The reference model has no counters for lines or pixels and no pipeline. It
//   takes the number n of the clock inside a frame and calculates every output
//   with plain formulas (division, modulo, multiplication, text strings).
//   All outputs are compared in every clock, also in blanking.
//   A second, separate check looks only at the picture in stream mode.
// =============================================================================
module tb_vga;
    parameter CW = 8, BOX = 32, STEP = 29, SEED = 1, SOAK = 20;
    reg clk = 0, rst_n = 0, pix_ce = 1;
    always #5 clk = ~clk;

    reg         cfg_load = 0, cfg_osd = 0;
    reg  [2:0]  cfg_mode = 0;
    reg  [97:0] cfg_custom = 0;
    reg  [3:0]  cfg_pattern = 0;
    reg  [23:0] cfg_color = 0;
    wire        cfg_busy, cfg_err, s_ready, err_underflow, err_sync;
    reg         s_valid = 0, s_user = 0, s_last = 0;
    reg  [23:0] s_data = 0;
    wire        vga_hs, vga_vs, vga_de, frame_start;
    wire [CW-1:0] vga_r, vga_g, vga_b;

    vga_controller #(.CW(CW), .BOX(BOX), .STEP(STEP)) dut (.*);

    integer checks = 0, errors = 0;
    reg [31:0] seed = 32'h9E3779B9 * SEED;
    task err(input [8*48-1:0] m); begin
        errors = errors + 1;
        if (errors <= 12) $display("  [ERR] t=%0t %0s", $time, m);
        if ($test$plusargs("stop")) $finish;
    end endtask
    // own generator (xorshift32), so that a seed means the same in every simulator
    function [31:0] r32(input dummy); begin
        seed = seed ^ (seed << 13); seed = seed ^ (seed >> 17); seed = seed ^ (seed << 5); r32 = seed;
    end endfunction
    function integer rnd(input integer lo, input integer hi); rnd = lo + r32(0) % (hi - lo + 1); endfunction

    // ------------------------------------------------------------- settings
    reg  [97:0] act_t, sh_t;           // active and waiting
    reg  [2:0]  act_mode, sh_mode;
    reg  [3:0]  act_pat, sh_pat;
    reg  [23:0] act_col, sh_col;
    reg         act_osd, sh_osd, m_busy, m_err;
    integer     n, frame;              // clock inside the frame, frames since the last change
    integer     frames_done = 0;
    localparam [97:0] VGA = {12'd640, 12'd656, 12'd752, 12'd800, 12'd480, 12'd490, 12'd492, 12'd525, 2'b00};

    function legal(input [97:0] t);
        legal = t[97:86] >= 256 && t[97:86] < t[85:74] && t[85:74] < t[73:62] && t[73:62] < t[61:50] &&
                t[49:38] >= 4   && t[49:38] < t[37:26] && t[37:26] < t[25:14] && t[25:14] < t[13:2];
    endfunction

    // ------------------------------------------------------------- picture
    reg [34:0] font [0:127];
    reg        bits [0:2400000];       // PRBS-23 as a plain bit sequence
    integer    i;
    initial begin
        $readmemb("tb/font.mem", font);
        for (i = 0; i <= 2400000; i = i + 1)
            bits[i] = ((i < 23) ? 1'b1 : bits[i-23]) ^ ((i < 18) ? 1'b1 : bits[i-18]);
    end

    // position of the box after f frames: a triangle wave with a short last step
    function integer box_at(input integer f, input integer room_);
        integer room, legs, p;
        begin
            room = (room_ > 0) ? room_ : 0;
            legs = (room + STEP - 1) / STEP;
            if (legs == 0) box_at = 0;
            else begin
                p = f % (2 * legs);
                if (p <= legs) box_at = (p * STEP > room) ? room : p * STEP;
                else           box_at = (room - (p - legs) * STEP < 0) ? 0 : room - (p - legs) * STEP;
            end
        end
    endfunction

    reg [8*24-1:0] line;               // the text as ASCII
    task make_line;
        reg [8*12-1:0] nm;
        begin
            nm = (act_mode == 0) ? "640X480@60  " : "CUSTOM      ";
            $sformat(line, " %s P%02d F%04d ", nm, act_pat, frame % 10000);
        end
    endtask

    // {de, r, g, b} of one clock; stream pixels are filled in later
    function [24:0] paint(input integer nn);
        integer ha, ht, va, x, y, r2, bxx, byy, gx, gy, ci, v;
        reg [23:0] c; reg [7:0] g, ch; reg [2:0] rgb1;
        begin
            ha = act_t[97:86]; ht = act_t[61:50]; va = act_t[49:38];
            x = nn % ht; y = nn / ht; c = 0;
            if (x < ha && y < va) begin
                g = (256 * x) / ha;
                case (act_pat)
                    0: c = act_col;
                    1: begin
                        case ((8 * x) / ha)            // white yellow cyan green magenta red blue black
                            0: rgb1 = 7; 1: rgb1 = 6; 2: rgb1 = 3; 3: rgb1 = 2;
                            4: rgb1 = 5; 5: rgb1 = 4; 6: rgb1 = 1; default: rgb1 = 0;
                        endcase
                        c = {{8{rgb1[2]}}, {8{rgb1[1]}}, {8{rgb1[0]}}};
                    end
                    2: case ((4 * y) / va)
                        0: c = {g, g, g}; 1: c = {g, 16'd0}; 2: c = {8'd0, g, 8'd0}; default: c = {16'd0, g};
                    endcase
                    3: c = ((x / 32 + y / 32) % 2 == 1) ? act_col : 24'hFFFFFF;
                    4: c = ((x + y) % 2 == 1) ? 24'hFFFFFF : 24'd0;
                    5: if (x == 0 || y == 0 || x == ha - 1 || y == va - 1) c = 24'hFFFFFF;
                       else if (x == ha / 2 || y == va / 2) c = 24'hFF0000;
                       else if (x % 32 == 0 || y % 32 == 0) c = 24'h606060;
                    6: begin
                        bxx = box_at(frame, ha - BOX); byy = box_at(frame, va - BOX);
                        c = (x >= bxx && x < bxx + BOX && y >= byy && y < byy + BOX) ? 24'hFFFFFF : act_col;
                    end
                    7: begin
                        gx = ha / 2; gy = va / 2;
                        r2 = (x - gx) * (x - gx) + (y - gy) * (y - gy) - gx * gx - gy * gy + 32 * frame;
                        v = ((r2 % 4096) + 4096) % 4096;
                        v = (v < 2048) ? v / 8 : (4095 - v) / 8;
                        c = {3{v[7:0]}};
                    end
                    8: for (v = 0; v < 24; v = v + 1) c[23 - v] = bits[24 * (y * ha + x) + v];
                    default: c = 0;
                endcase
                if (act_osd && x >= 16 && x < 400 && y >= 16 && y < 32) begin
                    ci = (x - 16) / 16; gx = ((x - 16) / 2) % 8; gy = (y - 16) / 2;
                    ch = line[8 * (23 - ci) +: 8];
                    c = (gx >= 1 && gx <= 5 && gy >= 1 && font[ch][34 - 5 * (gy - 1) - (gx - 1)]) ? 24'hFFFFFF : 24'd0;
                end
                paint = {1'b1, c};
            end else paint = 25'd0;
        end
    endfunction

    function text_here(input integer nn);
        integer x, y;
        begin
            x = nn % act_t[61:50]; y = nn / act_t[61:50];
            text_here = act_osd && x >= 16 && x < 400 && y >= 16 && y < 32;
        end
    endfunction

    // ----------------------------------------------------------- comparison
    // e[k] = outputs expected k pixel clocks from now: {stream, last_y, last_x, text, sof, hs, vs, de, rgb}
    reg [31:0] e [0:4];
    // stream model: list of accepted pixels
    reg [25:0] acc [0:15];             // ring buffer
    integer    wr = 0, rd = 0;
    reg        locked = 0, m_uf = 0, m_sy = 0, hit;
    integer    n_uf = 0, n_sy = 0;
    // second stream check
    integer    px, py, whole = 0, partial = 0, black = 0;
    reg        lit, bad; reg [7:0] fid; reg [23:0] want;
    reg        hs_, vs_;
    integer    ht_, k;
    reg        ce_q = 0;               // did the last clock edge move the raster?

    task model_reset; begin
        act_t = VGA; act_mode = 0; act_pat = 1; act_col = 24'h2060C0; act_osd = 0;
        sh_t = VGA; sh_mode = 0; sh_pat = 1; sh_col = 24'h2060C0; sh_osd = 0;
        m_busy = 1; m_err = 0; n = -1; frame = 0; locked = 0; m_uf = 0; m_sy = 0;
        rd = wr; for (k = 0; k < 5; k = k + 1) e[k] = {4'd0, 1'b0, 1'b1, 1'b1, 25'd0};
        px = 0; py = 0; make_line;
    end endtask

    always @(posedge clk) if (!rst_n) model_reset; else begin
        // ---- 1. the pixel that now needs stream data (two clocks ahead of the output)
        m_uf = 0; m_sy = 0;
        if (pix_ce) begin
            for (k = 0; k < 4; k = k + 1) e[k] = e[k+1];
            // e[1] is the pixel entering stage 3
            if (act_pat == 9) begin
                hit = (rd < wr);
                if (e[1][24]) begin
                    if (e[1][27]) begin
                        locked = hit && acc[rd % 16][25];
                        if (!locked) m_uf = 1;
                    end else if (locked) begin
                        if (!hit) m_uf = 1; else if (acc[rd % 16][25]) m_sy = 1;
                        locked = hit && !acc[rd % 16][25];
                    end
                    if (locked) begin
                        if (!e[1][28]) e[1][23:0] = acc[rd % 16][23:0];
                        if (acc[rd % 16][24] != e[1][29]) begin locked = 0; m_sy = 1; end
                        if (e[1][29] && e[1][30]) locked = 0;
                        rd = rd + 1;
                    end else if (hit && !acc[rd % 16][25]) rd = rd + 1;
                end else if (hit && !locked && !acc[rd % 16][25]) rd = rd + 1;
            end else locked = 0;
        end
        if (s_valid && s_ready) begin acc[wr % 16] = {s_user, s_last, s_data}; wr = wr + 1; end
        if (m_uf) n_uf = n_uf + 1;
        if (m_sy) n_sy = n_sy + 1;

        // ---- 2. raster position and settings
        m_err = 0;
        if (pix_ce) begin
            n = n + 1;
            if (n == act_t[61:50] * act_t[13:2] || n == 0) begin
                n = 0; frame = frame + 1; frames_done = frames_done + 1;
                if (m_busy) begin
                    act_t = sh_t; act_mode = sh_mode; act_pat = sh_pat; act_col = sh_col; act_osd = sh_osd;
                    m_busy = 0; frame = 0;
                end
                make_line;
            end
            ht_ = act_t[61:50];
            hs_ = (n % ht_) >= act_t[85:74] && (n % ht_) < act_t[73:62];
            vs_ = n >= (act_t[37:26] - 1) * ht_ + act_t[85:74] && n < (act_t[25:14] - 1) * ht_ + act_t[85:74];
            e[4] = {act_pat == 9, n / ht_ == act_t[49:38] - 1, n % ht_ == act_t[97:86] - 1, text_here(n),
                    n == 0, hs_ == act_t[1], vs_ == act_t[0], paint(n)};
        end
        if (cfg_load) begin
            if (cfg_mode == 7 && !legal(cfg_custom)) m_err = 1;
            else if (cfg_mode == 7 || cfg_mode == 0) begin
                sh_t = (cfg_mode == 7) ? cfg_custom : VGA; sh_mode = cfg_mode; sh_pat = cfg_pattern;
                sh_col = cfg_color; sh_osd = cfg_osd; m_busy = 1;
            end
        end

        ce_q = pix_ce;
        // ---- 3. compare after the outputs have settled
        #1 if (rst_n) begin
        checks = checks + 1;
        if ({frame_start, vga_hs, vga_vs, vga_de} !== e[0][27:24]) err("sync, enable or frame_start wrong");
        if ({vga_r, vga_g, vga_b} !== {e[0][23 -: CW], e[0][15 -: CW], e[0][7 -: CW]}) err("wrong colour");
        if (cfg_busy !== m_busy || cfg_err !== m_err) err("cfg_busy or cfg_err wrong");
        if (err_underflow !== m_uf || err_sync !== m_sy) err("err_underflow or err_sync wrong");
        if (wr - rd > 1) err("more than one pixel stored");
        if (rd == wr && s_ready !== 1'b1) err("s_ready low although the input register is empty");
        if (^s_ready === 1'bx) err("s_ready unknown");

        // ---- 4. picture check for the stream, knows nothing about the design:
        // every line must be the right line of ONE source frame. A lost pixel can
        // shift the rest of its own line, because only "last" reveals it. After
        // that line, everything must be black until the frame ends.
        if (ce_q && CW == 8 && e[0][31] && vga_de && !act_osd && !skip_pic) begin
            if (frame_start) begin px = 0; py = 0; lit = |vga_r; bad = 0; fid = vga_r; end
            want = {fid, px[7:0], py[7:0]};
            if (px == 0 && bad) lit = 0;
            if (lit && {vga_r, vga_g, vga_b} == 24'd0) lit = 0;
            else if (lit && {vga_r, vga_g, vga_b} !== want) bad = 1;
            else if (!lit && {vga_r, vga_g, vga_b} !== 24'd0) err("stream picture not black after an error");
            if (e[0][29] && e[0][30]) begin
                if (lit && !bad) whole = whole + 1; else if (fid != 0) partial = partial + 1; else black = black + 1;
            end
            if (e[0][29]) begin px = 0; py = py + 1; end else px = px + 1;
        end
        end
    end
    reg skip_pic = 0;                  // set while the stream is switched on and off

    // -------------------------------------------------------------- stimulus
    reg     hold = 0;                  // keeps pix_ce low
    integer ce_mode = 0;               // 0 always, 1 one in four, 2 random
    integer ce_cnt = 0;
    always @(negedge clk) begin
        ce_cnt = ce_cnt + 1;
        pix_ce = hold ? 1'b0 : (ce_mode == 0) ? 1'b1 : (ce_mode == 1) ? (ce_cnt % 4 == 0) : (rnd(0, 2) != 0);
    end

    task pulse_load; begin
        @(negedge clk); cfg_load = 1;
        @(negedge clk); cfg_load = 0;
        // garbage afterwards: only the clock with cfg_load counts
        cfg_mode = r32(0); cfg_custom = {r32(0), r32(0), r32(0), r32(0)};
        cfg_pattern = r32(0); cfg_color = r32(0); cfg_osd = r32(0);
    end endtask
    function [97:0] timing_of(input integer ha, input integer va, input [1:0] pol);
        integer a, b, c, d, f, g;
        begin
            a = ha + rnd(1, 20); b = a + rnd(1, 30); c = b + rnd(1, 30);
            d = va + rnd(1, 4);  f = d + rnd(1, 4);  g = f + rnd(1, 5);
            timing_of = {ha[11:0], a[11:0], b[11:0], c[11:0], va[11:0], d[11:0], f[11:0], g[11:0], pol};
        end
    endfunction
    task custom(input [97:0] t, input [3:0] p, input o); begin
        cfg_mode = 7; cfg_custom = t; cfg_pattern = p; cfg_osd = o; cfg_color = r32(0);
        pulse_load;
    end endtask
    task frames(input integer c); integer goal; begin
        goal = frames_done + c; while (frames_done < goal) @(negedge clk);
    end endtask
    task tail; repeat (24) @(negedge clk); endtask

    // stream source: frames with id 1, 2, ... of the size it is told
    integer src_w = 256, src_h = 4, gap = 0;       // gap = percent of idle clocks
    integer fault = 0;                             // chance in percent that a frame is broken
    reg     src_on = 0, stall = 0;
    integer f_id = 0, sx, sy, kind, at, faults_sent = 0;
    initial begin
        forever begin
            if (!src_on || !rst_n) begin s_valid = 0; @(negedge clk); end
            else begin
                f_id = f_id % 255 + 1;
                kind = (rnd(0, 99) < fault) ? rnd(1, 7) : 0;
                at   = rnd(0, src_w * src_h - 1);
                if (kind != 0) faults_sent = faults_sent + 1;
                // 1 pixel lost, 2 pixel doubled, 3 frame cut, 4 one line too many,
                // 5 last wrong, 6 a new frame starts and stops after one pixel, 7 long pause
                if (kind == 4) put_frame(src_w, src_h + 1); else put_frame(src_w, src_h);
            end
        end
    end
    task put_pixel(input [25:0] p); begin
        while (rnd(0, 99) < gap || stall) begin
            s_valid = 0; {s_user, s_last, s_data} = r32(0); @(negedge clk);
        end
        s_valid = 1; {s_user, s_last, s_data} = p;
        #4; while (!s_ready && src_on && rst_n) begin @(negedge clk); #4; end   // 1 ns before the edge
        @(negedge clk);
        s_valid = 0; {s_user, s_last, s_data} = r32(0);
    end endtask
    task put_frame(input integer w, input integer h);
        integer q; reg [25:0] p; reg stop;
        begin
            stop = 0;
            for (q = 0; q < w * h && !stop && src_on && rst_n; q = q + 1) begin
                p = {q == 0, q % w == w - 1, f_id[7:0], 8'(q % w), 8'(q / w)};
                if (q == at) case (kind)
                    2: put_pixel(p);
                    3: stop = 1;
                    5: p[24] = !p[24];
                    6: begin p = {2'b10, f_id[7:0], 16'd0}; put_pixel(p); stop = 1; end
                    7: repeat (3 * w) @(negedge clk);
                endcase
                if (!stop && !(q == at && kind == 1)) put_pixel(p);
            end
        end
    endtask

    integer c, t, w0, p0, u0, s0;
    reg [97:0] tt;
    initial begin
        if ($test$plusargs("wave")) begin $dumpfile("sim/vga.vcd"); $dumpvars(0, tb_vga); end
        repeat (3) @(negedge clk); rst_n = 1;
        if ($test$plusargs("t1")) begin frames(2); $finish; end

        // T1 -------------------------------------------------------------
        frames(2); tail;
        $display("[T1] after reset: 640x480 colour bars, one full frame, every clock compared");
        if ($test$plusargs("wave")) $dumpoff;

        // T2 -------------------------------------------------------------
        for (c = 0; c < 11; c = c + 1) for (t = 0; t < 4; t = t + 1) begin
            if (c == 9) src_on = 0;
            custom(timing_of((t == 0) ? 256 : rnd(256, 460), (t == 0) ? 4 : (t == 1) ? 5 : rnd(33, 44), t[1:0]),
                   (c == 10) ? rnd(10, 15) : c, t[0]);
            frames(2); tail;
        end
        $display("[T2] patterns 0 to 15, sizes from 256x4 to 460x44, all four sync polarities");

        // T3 -------------------------------------------------------------
        for (t = 0; t < 4; t = t + 1) begin
            case (t)
                0: tt = timing_of(300, 40, 1);          // box 8 lines smaller than the picture
                1: tt = timing_of(256 + BOX, 4, 2);     // box higher than the picture
                2: tt = timing_of(BOX + 9 * STEP, BOX + STEP, 0);   // room = whole number of steps
                3: tt = timing_of(BOX + 9 * STEP + 1, BOX + 1, 3);
            endcase
            custom(tt, 6, 0); frames(22); tail;
        end
        custom(timing_of(410, 33, 0), 7, 1); frames(3);
        for (c = 0; c < 4; c = c + 1) begin             // jump close to each carry of the frame counter
            t = (c == 0) ? 98 : (c == 1) ? 998 : (c == 2) ? 9998 : 126;
            while (n < act_t[49:38] * act_t[61:50] + 20) @(negedge clk);     // vertical blanking
            dut.u_config.frame_bcd = {4'(t / 1000), 4'(t / 100 % 10), 4'(t / 10 % 10), 4'(t % 10)};
            dut.u_config.frame_bin = t % 128; frame = t;
            frames(4); tail;
        end
        $display("[T3] box reaches and leaves every wall, frame number carries 99, 999 and 9999");

        // T4 -------------------------------------------------------------
        for (c = 0; c < 8; c = c + 1) begin             // each rule broken by exactly one
            tt = {12'd256, 12'd257, 12'd258, 12'd259, 12'd4, 12'd5, 12'd6, 12'd7, 2'b01};
            case (c)
                0: tt = {12'd255, tt[85:0]};
                1: tt[85:74] = 256;
                2: tt[73:62] = 257;
                3: tt[61:50] = 258;
                4: tt[49:38] = 3;
                5: tt[37:26] = 4;
                6: tt[25:14] = 5;
                7: tt[13:2]  = 6;
            endcase
            custom(tt, 0, 0); repeat (5) @(negedge clk);
        end
        // the smallest legal timing, then loads around the clock in which settings change
        tt = {12'd256, 12'd257, 12'd258, 12'd259, 12'd4, 12'd5, 12'd6, 12'd7, 2'b01};
        custom(tt, 5, 0); frames(2);
        for (c = -3; c <= 3; c = c + 1) begin
            custom(tt, 0, 0);                           // one load is already waiting
            while (n != 259 * 7 - 1 + ((c < 0) ? c : 0)) @(negedge clk);
            if (c > 0) repeat (c) @(negedge clk);
            cfg_mode = 7; cfg_custom = tt; cfg_pattern = 3; cfg_color = r32(0); cfg_osd = 0;
            cfg_load = 1; @(negedge clk); cfg_load = 0;
            frames(2); tail;
        end
        $display("[T4] 8 illegal timings refused, settings change only between frames");

        // T5 -------------------------------------------------------------
        for (c = 1; c < 3; c = c + 1) begin
            ce_mode = c;
            for (t = 0; t < 10; t = t + 1) begin custom(timing_of(rnd(256, 290), (t % 3 == 0) ? 32 : 6, t[1:0]), t, 1); frames(2); end
        end
        ce_mode = 0;
        $display("[T5] the same pictures with pix_ce high in 1 of 4 clocks and at random");

        // T6 -------------------------------------------------------------
        w0 = whole; u0 = n_uf; s0 = n_sy;
        src_w = 270; src_h = 8; gap = 0; fault = 0;
        custom(timing_of(src_w, src_h, 3), 9, 0); frames(1); src_on = 1; frames(12); tail;
        if (CW == 8 && whole - w0 < 10) err("a healthy stream did not give whole frames");
        if (n_uf - u0 > 1 || n_sy != s0) err("a healthy stream gave errors");
        $display("[T6] healthy stream: %0d whole frames without a gap", whole - w0);

        // T7 -------------------------------------------------------------
        for (c = 0; c < 4; c = c + 1) begin
            ce_mode = (c == 1) ? 1 : (c == 3) ? 2 : 0;
            gap = (c == 1) ? 5 : 0;                     // slower source, but fast enough for 1 in 4
            fault = (c == 2) ? 90 : 40; w0 = whole; p0 = partial; at = 0; u0 = faults_sent;
            frames((c == 1) ? 20 : 50); tail;
            if (CW == 8 && whole - w0 < ((c == 0 || c == 3) ? 15 : 2)) err("stream does not recover");
            $display("[T7] %0d broken source frames: %0d frames whole, %0d cut, rest black",
                     faults_sent - u0, whole - w0, partial - p0);
        end
        ce_mode = 0; gap = 1; fault = 0; frames(6); gap = 0;    // too slow: underflow in every frame
        stall = 1; frames(3); stall = 0; frames(3); tail;       // source stops completely, then comes back
        skip_pic = 1; custom(timing_of(src_w, src_h, 0), 9, 1); frames(3); // text over the stream
        custom(timing_of(src_w, src_h, 1), 2, 0); frames(2);    // stream stopped by another pattern
        custom(timing_of(src_w, src_h, 1), 9, 0); frames(1); skip_pic = 0; frames(3); tail;
        w0 = whole; frames(2); tail;
        if (CW == 8 && whole - w0 != 2) err("stream does not restart after another pattern");

        // T8 -------------------------------------------------------------
        for (c = 0; c < 25; c = c + 1) begin
            #(rnd(0, 1) ? rnd(1, 4) : rnd(7, 9)) rst_n = 0; hold = 1; #2;
            if ({vga_hs, vga_vs, vga_de, vga_r, vga_g, vga_b, frame_start} !== {2'b11, {(3*CW+2){1'b0}}}) err("outputs wrong in reset");
            repeat (2) @(negedge clk); #1 rst_n = 1;
            custom(timing_of(256, 4, c[1:0]), c % 10, 0);       // loaded before the first pixel clock
            hold = 0;
            repeat (rnd(100, 4000)) @(negedge clk);
        end
        $display("[T8] 25 resets at random moments");

        // T9 -------------------------------------------------------------
        skip_pic = 1;
        for (c = 0; c < SOAK; c = c + 1) begin
            ce_mode = rnd(0, 5) > 3 ? 2 : 0; gap = rnd(0, 3) ? 0 : rnd(0, 40); fault = rnd(0, 60);
            src_w = rnd(256, 400); src_h = rnd(4, 36);
            t = rnd(0, 13); if (t > 10) t = 9;
            custom(timing_of(src_w, src_h, rnd(0, 3)), t, rnd(0, 1));
            if (rnd(0, 2) == 0) begin repeat (rnd(0, 3000)) @(negedge clk); custom(timing_of(src_w, src_h, rnd(0, 3)), t, rnd(0, 1)); end
            frames(rnd(1, 4)); repeat (rnd(0, 2000)) @(negedge clk);
        end
        tail;
        $display("[T9] %0d random settings changes", SOAK);

        $display("clocks compared: %0d, frames: %0d, stream pixels: %0d, underflows: %0d, sync errors: %0d",
                 checks, frames_done, wr, n_uf, n_sy);
        $display("errors: %0d", errors);
        if (errors == 0) $display("ALL TESTS PASSED"); else $display("TESTS FAILED");
        $finish;
    end
    initial begin #2_000_000_000 $display("TIMEOUT"); $display("TESTS FAILED"); $finish; end
endmodule
