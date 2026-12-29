`timescale 1ns/1ps
// =============================================================================
// One complete test environment: APB master, DUT, protocol checker and model.
// The top testbench creates it with several pin counts and wait-state settings.
// The directed tests measure real clock counts, so they don't rely on the model.
// =============================================================================
module tb_env #(parameter integer N = 16, WAIT_STATES = 0, NRAND = 20000)(
    input wire go, output reg finished
);
    localparam [11:0] CTRL = 12'h000, PRESC = 12'h004, LOAD = 12'h008, CMP = 12'h00C, COUNT = 12'h010,
                      STATUS = 12'h014, DIR = 12'h100, OUT = 12'h104, IN = 12'h108, SET = 12'h10C,
                      CLR = 12'h110, IEN = 12'h114, TYP = 12'h118, POL = 12'h11C, STAT = 12'h120;
    reg pclk = 0, presetn = 0;             // held in reset until this environment starts
    always #5 pclk = ~pclk;
    reg psel = 0, penable = 0, pwrite = 0;
    reg [11:0] paddr = 0; reg [31:0] pwdata = 0; reg [3:0] pstrb = 0;
    reg [N-1:0] gpio_in = 0;
    wire [31:0] prdata; wire pready, pslverr;
    wire [N-1:0] gpio_out, gpio_oe; wire timer_pwm, timer_irq, gpio_irq;
    wire [31:0] M = (N == 32) ? 32'hFFFF_FFFF : ((32'd1 << N) - 1);

    apb_timer_gpio #(.N(N), .WAIT_STATES(WAIT_STATES)) dut (
        .pclk(pclk), .presetn(presetn), .psel(psel), .penable(penable), .pwrite(pwrite),
        .paddr(paddr), .pwdata(pwdata), .pstrb(pstrb), .prdata(prdata), .pready(pready), .pslverr(pslverr),
        .gpio_in(gpio_in), .gpio_out(gpio_out), .gpio_oe(gpio_oe),
        .timer_pwm(timer_pwm), .timer_irq(timer_irq), .gpio_irq(gpio_irq));
    apb_checker #(.WAIT_STATES(WAIT_STATES)) chk (
        .pclk(pclk), .presetn(presetn), .psel(psel), .penable(penable), .pwrite(pwrite),
        .paddr(paddr), .pwdata(pwdata), .pstrb(pstrb), .prdata(prdata), .pready(pready), .pslverr(pslverr));
    ref_model #(.N(N)) model (
        .pclk(pclk), .presetn(presetn), .psel(psel), .penable(penable), .pwrite(pwrite),
        .paddr(paddr), .pwdata(pwdata), .pstrb(pstrb), .prdata(prdata), .pready(pready), .pslverr(pslverr),
        .gpio_in(gpio_in), .gpio_out(gpio_out), .gpio_oe(gpio_oe),
        .timer_pwm(timer_pwm), .timer_irq(timer_irq), .gpio_irq(gpio_irq));

    integer errors = 0, checks = 0, xfers = 0, cyc = 0;
    always @(negedge pclk) cyc = cyc + 1;     // falling edge, so no reader races with it
    task expect_eq(input [31:0] got, input [31:0] want, input [8*40-1:0] m);
        begin
            checks = checks + 1;
            if (got !== want) begin
                errors = errors + 1;
                if (errors < 15) $display("  [ERR] %0s: got %h, expected %h, t=%0t", m, got, want, $time);
            end
        end
    endtask

    // ------------------------------------------------------------ APB master
    // Called just after a clock edge, returns just after the completing edge.
    reg [31:0] rd; reg er; integer t_done;
    task xfer(input w, input [11:0] a, input [31:0] d, input [3:0] s);
        reg fin;
        begin
            psel = 1; penable = 0; pwrite = w; paddr = a; pwdata = d; pstrb = w ? s : 4'd0;
            @(posedge pclk); #1 penable = 1;
            fin = 0;
            while (!fin) begin
                @(posedge pclk); fin = pready; rd = prdata; er = pslverr;
            end
            t_done = cyc; xfers = xfers + 1;
            #1 psel = 0; penable = 0;
        end
    endtask
    task wr(input [11:0] a, input [31:0] d); begin xfer(1, a, d, 4'hF); expect_eq(er, 0, "write error flag"); end endtask
    task rdchk(input [11:0] a, input [31:0] want); begin xfer(0, a, 0, 0); expect_eq(er, 0, "read error flag"); expect_eq(rd, want, "read data"); end endtask
    task idle(input integer n); begin repeat (n) @(posedge pclk); #1; end endtask
    task do_reset; begin #2 presetn = 0; psel = 0; penable = 0; #37 presetn = 1; @(posedge pclk); #1; end endtask

    // ------------------------------------------------------------ PWM and interrupt timing
    integer irq_at = 0, irq_n = 0, hi = 0;
    reg irq_q = 0;
    always @(posedge pclk) begin
        if (timer_irq && !irq_q) begin irq_at = cyc; irq_n = irq_n + 1; end
        irq_q = timer_irq;
        if (timer_pwm) hi = hi + 1;
    end
    task measure_pwm(input [15:0] p, input [31:0] l, input [31:0] c);
        integer period, h0;
        begin
            period = (l + 1) * (p + 1);
            wr(CTRL, 0); wr(PRESC, p); wr(LOAD, l); wr(CMP, c); wr(CTRL, 3);
            idle(3);
            h0 = hi; idle(period * 4);           // any 4 whole periods, whatever the phase
            expect_eq(hi - h0, 4 * ((c > l) ? period : c * (p + 1)), "PWM high clocks in 4 periods");
        end
    endtask

    integer k, j, r, t0, n0; reg [11:0] a; reg [31:0] d;
    reg wiggle = 0;
    always begin                                  // asynchronous pin activity
        #(17 + ($urandom % 200) / 10.0);
        if (wiggle && pclk !== 1'bx) begin
            if ($time % 10 != 5) gpio_in = gpio_in ^ ($random & $random);
        end
    end

    initial begin
        finished = 0; wait (go); #1;
        do_reset;
        // -------- demo for the waveform: PWM, then a GPIO write
        wr(LOAD, 3); wr(CMP, 1); wr(CTRL, 7); wr(DIR, 'hFF); wr(SET, 'h0F); idle(1); wr(STATUS, 1); xfer(0, COUNT, 0, 0);
        idle(4); wr(CLR, 'h05); xfer(1, COUNT, 5, 4'hF); idle(5);

        // -------- T1 registers and byte strobes
        do_reset;
        for (k = 0; k < 6; k = k + 1) rdchk(k * 4, 0);
        rdchk(DIR, 0); rdchk(OUT, 0); rdchk(IEN, 0); rdchk(TYP, M); rdchk(POL, M); rdchk(STAT, 0);
        for (k = 0; k < 32; k = k + 1) begin
            d = 32'd1 << k;
            wr(LOAD, d); wr(CMP, ~d); wr(PRESC, d); wr(DIR, d); wr(OUT, ~d); wr(IEN, d);
            rdchk(LOAD, d); rdchk(CMP, ~d); rdchk(PRESC, d & 32'hFFFF); rdchk(DIR, d & M); rdchk(OUT, ~d & M); rdchk(IEN, d & M);
        end
        for (k = 0; k < 16; k = k + 1) begin
            wr(LOAD, 32'h11223344); xfer(1, LOAD, 32'hAABBCCDD, k[3:0]);
            rdchk(LOAD, {k[3] ? 8'hAA : 8'h11, k[2] ? 8'hBB : 8'h22, k[1] ? 8'hCC : 8'h33, k[0] ? 8'hDD : 8'h44});
        end
        $display("[T1] reset values, every register bit and all 16 byte-strobe patterns");

        // -------- T2 every address in the 4 KB space, read and write
        do_reset; n0 = 0;
        for (k = 0; k < 4096; k = k + 1) begin
            a = k;
            j = !((a[1:0] == 0) && (a <= 12'h014 || (a >= 12'h100 && a <= 12'h120)));
            xfer(0, a, 0, 0); expect_eq(er, j, "PSLVERR on read"); n0 = n0 + er;
            if (j || a == COUNT || a == IN) begin
                xfer(1, a, 32'hFFFF_FFFF, 4'hF); expect_eq(er, 1, "PSLVERR on bad write"); n0 = n0 + er;
            end
        end
        rdchk(CTRL, 0); rdchk(LOAD, 0); rdchk(CMP, 0); rdchk(OUT, 0); rdchk(DIR, 0);
        $display("[T2] all 4096 addresses probed, %0d error responses, no side effects", n0);

        // -------- T3 PWM period and duty, measured in clocks
        do_reset;
        measure_pwm(0, 9, 3);  measure_pwm(0, 9, 0);   measure_pwm(0, 9, 10); measure_pwm(0, 9, 9);
        measure_pwm(4, 7, 2);  measure_pwm(1, 0, 1);   measure_pwm(0, 0, 0);  measure_pwm(99, 3, 1);
        measure_pwm(2, 100, 50);
        $display("[T3] 9 PWM settings: high time exact, including 0%% and 100%% duty");

        // -------- T4 one-shot and periodic latency, measured in clocks
        do_reset;
        for (k = 0; k < 40; k = k + 1) begin
            r = $urandom % 6; j = $urandom % 30;
            wr(PRESC, r); wr(LOAD, j); wr(STATUS, 1); wr(CTRL, 5); t0 = t_done; n0 = irq_n;
            idle((j + 1) * (r + 1) * 3 + 5);
            expect_eq(irq_n - n0, 1, "one-shot interrupt count");
            // the flag is set (j+1)(r+1) clocks after the start edge, seen one edge later
            expect_eq(irq_at - t0, (j + 1) * (r + 1) + 1, "one-shot latency");
            rdchk(CTRL, 4); rdchk(COUNT, 0);
        end
        wr(PRESC, 2); wr(LOAD, 19); wr(STATUS, 1); wr(CTRL, 7); t0 = t_done;
        for (k = 1; k <= 10; k = k + 1) begin
            wait (timer_irq); @(posedge pclk); #1;
            expect_eq(irq_at - t0, 60 * k + 1, "periodic interrupt time"); wr(STATUS, 1);
        end
        $display("[T4] 40 one-shot delays and 10 periodic interrupts, exact to the clock");

        // -------- T5 software and hardware touch the same bit in the same clock
        do_reset; wr(LOAD, 11);
        for (k = 0; k < 14; k = k + 1) begin      // slide a STATUS clear across the expiry
            wr(CTRL, 0); wr(STATUS, 1); wr(CTRL, 5); t0 = t_done;
            idle(k); wr(STATUS, 1); r = t_done - t0; idle(15);
            rdchk(STATUS, r <= 12);               // a clear at or before the expiry must not hide it
        end
        for (k = 0; k < 14; k = k + 1) begin      // slide a restart across the auto-stop
            wr(CTRL, 0); wr(STATUS, 1); wr(CTRL, 1); t0 = t_done;
            idle(k); wr(CTRL, 1); r = t_done - t0;
            // Early: EN was already 1, so nothing changes. From clock 12: a new run.
            xfer(0, COUNT, 0, 0);
            j = t_done - (r < 12 ? t0 : t0 + r) - 1;   // clocks since the run that counts began
            expect_eq(rd, (j > 11) ? 0 : 11 - j, "restart count");   // a stopped one-shot holds 0
            idle(20);
        end
        $display("[T5] clear against expiry, and restart against auto-stop, at every offset");

        // -------- T6 GPIO
        do_reset;
        wr(OUT, 32'hF0F0F0F0); wr(SET, 32'h00000F01); rdchk(OUT, 32'hF0F0FFF1 & M);
        wr(CLR, 32'h000000F0); rdchk(OUT, 32'hF0F0FF01 & M); rdchk(SET, 0); rdchk(CLR, 0);
        for (k = 0; k < N; k = k + 1) begin       // walking pin, all four interrupt modes
            d = 32'd1 << k;
            for (j = 0; j < 4; j = j + 1) begin
                gpio_in = 0; idle(5);
                wr(IEN, 0); wr(TYP, j[1] ? M : ~d); wr(POL, j[0] ? M : ~d); wr(STAT, M); wr(IEN, M);
                rdchk(STAT, (j == 0) ? d : 0);    // active-low level is already active
                gpio_in = d; t0 = cyc;
                n0 = 0; while (!gpio_irq && n0 < 6) begin @(posedge pclk); #1; n0 = n0 + 1; end
                if (j[0]) expect_eq(n0, 3, "pin to interrupt latency");
                idle(4); rdchk(IN, d);
                wr(STAT, M); rdchk(STAT, (j == 1) ? d : 0);   // only an active level comes back
                gpio_in = 0; idle(5);
                rdchk(STAT, (j == 3) ? 0 : d);
                wr(STAT, M); rdchk(STAT, (j == 0) ? d : 0);
            end
        end
        $display("[T6] set/clear registers, %0d pins x 4 interrupt modes, 3-clock latency", N);

        // -------- T7 random traffic with random pin activity
        do_reset; wiggle = 1;
        for (k = 0; k < NRAND; k = k + 1) begin
            r = $urandom % 100;
            if      (r < 8)  a = $urandom;                             // mostly illegal
            else if (r < 50) a = ($urandom % 6) * 4;
            else             a = 12'h100 + ($urandom % 9) * 4;
            d = $random;
            if (a == LOAD || a == CMP) d = ($urandom % 10 == 0) ? d : d & 32'h0F;
            if (a == PRESC)            d = ($urandom % 20 == 0) ? d : d & 32'h03;
            if (a == CTRL)             d[0] = ($urandom % 4 != 0);
            if (a == IEN)              d = d & $random & $random;
            xfer($urandom % 2, a, d, ($urandom % 4 == 0) ? $urandom : 4'hF);
            if ($urandom % 2) idle($urandom % 6);
            if ($urandom % 200 == 0) idle(100);
            if (k % 4000 == 3999) begin                                // reset in mid-transfer
                psel = 1; penable = 0; @(posedge pclk); #1 penable = 1; do_reset;
            end
        end
        wiggle = 0;
        $display("[T7] %0d random transfers with asynchronous pin changes and %0d mid-transfer resets", NRAND, NRAND / 4000);

        if (model.c_expire == 0 || model.c_oneshot == 0 || model.c_setclr == 0 || model.c_restart == 0 ||
            model.c_stop == 0 || model.c_gpio_setclr == 0 || model.c_rise == 0 || model.c_fall == 0 ||
            model.c_high == 0 || model.c_low == 0 || model.c_err == 0 || model.c_partial == 0 || chk.b2b == 0)
            expect_eq(0, 1, "coverage hole");
        $display("[COV] expiries %0d, one-shot stops %0d; same-clock cases: clear/expiry %0d, restart/stop %0d, stop/expiry %0d, GPIO clear/event %0d",
                 model.c_expire, model.c_oneshot, model.c_setclr, model.c_restart, model.c_stop, model.c_gpio_setclr);
        $display("[COV] partial strobes %0d, bus errors %0d, back-to-back transfers %0d", model.c_partial, model.c_err, chk.b2b);
        finished = 1;
    end
endmodule
