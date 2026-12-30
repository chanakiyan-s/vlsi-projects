`timescale 1ns/1ps
// =============================================================================
// Test of the whole SoC. The reference model follows the core in every test, and rule
// checkers watch the AHB-Lite and the APB bus.
//   vvp tb_soc.vvp [+only=0..4] [+n=random programs] [+vcd] [+stop]
//   0 isa   1 peripherals   2 benchmark   3 boot over UART and console   4 random programs
// =============================================================================
`define CORE dut.u_core
module tb_soc;
    localparam ROM_BYTES = 1024, RAM_BYTES = 16384, BIT = 320;        // 320 ns = 3.125 Mbaud
    reg clk = 0; always #10 clk = ~clk;                               // 50 MHz
    reg arst_n = 1;
    reg uart_rxd = 1, loop = 0, ext = 0; reg [15:0] pins = 0;
    wire uart_txd, pwm, sleeping; wire [15:0] gpio_out, gpio_oe;
    wire [15:0] gpio_in = loop ? {gpio_out[7:0] & gpio_oe[7:0], gpio_out[7:0]} : pins;

    mini_soc #(.ROM_BYTES(ROM_BYTES), .RAM_BYTES(RAM_BYTES), .ROM_INIT("fw/boot.hex"), .BAUD_RESET(16'hFFFF)) dut (
        .clk(clk), .arst_n(arst_n), .uart_rxd(loop ? uart_txd : uart_rxd), .uart_txd(uart_txd),
        .gpio_in(gpio_in), .gpio_out(gpio_out), .gpio_oe(gpio_oe), .pwm(pwm),
        .ext_irq(loop ? gpio_out[0] : ext), .sleeping(sleeping));
`include "monitor.vh"
    ahb_lite_checker u_ahb (.hclk(clk), .hresetn(dut.rst_n), .hsel(1'b1), .hready(dut.hready), .hreadyout(dut.hready), .hresp(dut.hresp),
        .hwrite(dut.hwrite), .htrans(dut.htrans), .hsize(dut.hsize), .haddr(dut.haddr), .hwdata(dut.hwdata), .hrdata(dut.hrdata));
    apb_checker #(.N(5)) u_apb (.hclk(clk), .pclken(1'b1), .presetn(dut.rst_n), .psel(dut.psel), .pready(dut.u_bridge.pready),
        .penable(dut.penable), .pwrite(dut.pwrite), .paddr(dut.paddr), .pwdata(dut.pwdata), .pstrb(dut.pstrb), .pprot(dut.u_bridge.pprot));

    integer errors = 0, checks = 0, k, buf_hits = 0, buf_waits = 0;
    task check(input ok, input [8*60-1:0] what); begin
        checks = checks + 1;
        if (!ok) begin errors = errors + 1; $display("  ERROR %0s (t = %0t)", what, $time); end
    end endtask
    always @(posedge clk) begin
        if (dut.u_ram.fwd != 0 && dut.u_fab.sel_q[1] && !dut.u_core.exmem_store) buf_hits = buf_hits + 1;
        if (dut.u_ram.wr_dp && dut.u_ram.rd_now) buf_waits = buf_waits + 1;
        if (dut.rst_n && dut.u_ram.wr_dp && dut.u_ram.buf_valid) check(0, "write buffer lost a store");
    end

    // ---------------------------------------------------------------- UART on the outside
    reg [7:0] rxbuf [0:4095]; integer rxn = 0, rxp = 0; reg [7:0] rb; integer rk;
    initial forever begin
        @(negedge uart_txd); #(BIT/2);
        if (!uart_txd && !loop && arst_n) begin
            for (rk = 0; rk < 8; rk = rk + 1) begin #(BIT) rb[rk] = uart_txd; end
            #(BIT) check(uart_txd === 1'b1, "stop bit");
            rxbuf[rxn % 4096] = rb; rxn = rxn + 1;
        end
    end
    task send(input [7:0] c); integer j; begin
        uart_rxd = 0; #(BIT); for (j = 0; j < 8; j = j + 1) begin uart_rxd = c[j]; #(BIT); end
        uart_rxd = 1; #(BIT);
    end endtask
    task send_word(input [31:0] w); begin send(w[7:0]); send(w[15:8]); send(w[23:16]); send(w[31:24]); end endtask
    task expect_char(input [7:0] c, input [8*60-1:0] what); integer to; begin
        to = 0; while (rxp == rxn && to < 20000) begin @(posedge clk); to = to + 1; end
        check(rxp != rxn && rxbuf[rxp % 4096] == c, what); if (rxp != rxn) rxp = rxp + 1;
    end endtask

    // ---------------------------------------------------------------- start a program
    reg [31:0] image [0:RAM_BYTES/4-1];
    task poke(input [31:0] a, input [31:0] w); begin
        dut.u_ram.u_mem.mem[(a - 32'h2000_0000) >> 2] = w; mon.m.ram[(a - 32'h2000_0000) >> 2] = w;
    end endtask
    task load_image(input [8*32-1:0] name); begin
        for (k = 0; k < RAM_BYTES/4; k = k + 1) image[k] = 0;
        $readmemh(name, image);
    end endtask
    task reset(input keep); begin                                     // keep = 0: put the image into the RAM
        arst_n = 0; uart_rxd = 1; ext = 0;
        repeat (3) @(negedge clk);
        for (k = 0; k < RAM_BYTES/4; k = k + 1) poke(32'h2000_0000 + 4*k, keep ? 32'hDEAD_BEEF : image[k]);
        for (k = 0; k < ROM_BYTES/4; k = k + 1) mon.m.rom[k] = dut.u_rom.mem[k];
        for (k = 1; k < 32; k = k + 1) begin dut.u_core.u_rf.rf[k] = $random; mon.m.x[k] = dut.u_core.u_rf.rf[k]; end
        rxn = 0; rxp = 0;
        #3 arst_n = 1;                                                // not on a clock edge
    end endtask
    wire [31:0] result = dut.u_ram.u_mem.mem[(RAM_BYTES - 16)/4], note = dut.u_ram.u_mem.mem[(RAM_BYTES - 12)/4];
    task wait_result(input [8*20-1:0] name); integer to; begin
        to = 0; @(posedge clk); while (result == 0 && to < 200000) begin @(posedge clk); to = to + 1; end
        repeat (4) @(posedge clk);
        check(result == 1, name);
        if (result != 1) $display("  the program reports %0d (0x%h)", result & 16'hFFFF, result);
    end endtask
    task compare_ram; integer bad; begin                              // the RAM of the design and of the model
        bad = 0; repeat (3) @(posedge clk);
        for (k = 0; k < RAM_BYTES/4; k = k + 1) if (dut.u_ram.u_mem.mem[k] !== mon.m.ram[k]) bad = bad + 1;
        check(bad == 0, "RAM differs from the model");
    end endtask

    // ---------------------------------------------------------------- measurements
    integer pwm_hi = 0, pwm_n = 0; time pwm_r = 0, pwm_f = 0, pwm_per = 0;
    always @(posedge pwm) begin if (note == 1 && pwm_r != 0) begin pwm_per = $time - pwm_r;
        check(pwm_per == 700*20, "PWM period"); check(pwm_f - pwm_r == 175*20, "PWM high time"); pwm_n = pwm_n + 1; end pwm_r = $time; end
    always @(negedge pwm) pwm_f = $time;
    time u_t = 0; integer ubits = 0;
    always @(uart_txd) begin
        // the start bit may be up to 1/16 shorter, because it does not wait for the next baud tick
        if (note == 2 && u_t != 0) begin ubits = ubits + 1;
            check($time - u_t >= (ubits == 1 ? 406*20 : 433*20) && $time - u_t <= 435*20, "115200 baud: bit time"); end
        u_t = (note == 2) ? $time : 0; end
    // latency: line of the core high -> first clock with the handler address on the fetch port
    integer lat = 0, lat_max = 0, lat_min = 999, lat_wfi = -1; reg was_sleep = 0, sleep_q = 0, counting = 0, irq_q = 0;
    wire line = (dut.irq_timer && mon.m.en_t) || (dut.irq_ext && mon.m.en_e);
    always @(posedge clk) begin
        irq_q <= line; sleep_q <= sleeping;
        if (line && !irq_q && mon.m.mie) begin counting = 1; lat = 0; was_sleep = sleep_q; end
        if (counting) begin
            lat = lat + 1;
            if (dut.u_core.u_csr.trap && dut.u_core.u_csr.trap_irq) begin
                counting = 0; if (lat > lat_max) lat_max = lat; if (lat < lat_min) lat_min = lat; if (was_sleep) lat_wfi = lat; end
            else if (!line || !mon.m.mie) counting = 0;
        end
    end

    // ---------------------------------------------------------------- console
    task cmd(input [8*32-1:0] c, input [8*48-1:0] want); integer i, j, to; reg [8*48-1:0] got; begin
        for (i = 31; i >= 0; i = i - 1) if (c[8*i +: 8] != 0) send(c[8*i +: 8]);
        send(8'h0D);
        got = 0; to = 0; j = 0;
        // skip the echo (up to the first line feed), then read up to the prompt
        while (j < 2 && to < 100000) begin
            @(posedge clk); to = to + 1;
            if (rxp != rxn) begin
                if (rxbuf[rxp] == 8'h0A) j = j + 1;
                else if (j == 1 && rxbuf[rxp] != 8'h0D) got = {got, rxbuf[rxp]};
                rxp = rxp + 1;
            end
        end
        expect_char(">", "prompt"); expect_char(" ", "prompt");
        if (want == 0) $display("    > %0s  ->  %0s", c, got);
        else begin check(got == want, "console answer"); $display("    > %0s  ->  %0s%0s", c, got, got == want ? "" : "   WRONG"); end
        answer = got;
    end endtask
    reg [8*48-1:0] answer;
    function [31:0] unhex(input [8*8-1:0] s); integer i; begin unhex = 0;
        for (i = 7; i >= 0; i = i - 1) unhex = (unhex << 4) | (s[8*i +: 8] > "9" ? s[8*i +: 8] - "a" + 10 : s[8*i +: 8] - "0"); end endfunction
    task sync_prompt; integer to; begin to = 0;
        while (!(rxn >= 2 && rxbuf[rxn-1] == " " && rxbuf[rxn-2] == ">") && to < 100000) begin @(posedge clk); to = to + 1; end
        check(to < 100000, "prompt after the start"); rxp = rxn; end endtask
    function [31:0] crc32(input [31:0] c, input [31:0] w); integer i; begin crc32 = c ^ w;
        for (i = 0; i < 32; i = i + 1) crc32 = crc32[0] ? (crc32 >> 1) ^ 32'hEDB8_8320 : crc32 >> 1; end endfunction
`include "rand_prog.vh"

    integer only, n, p, len, i, nw, c0, r0, s0, left, prev; reg [31:0] c, r, cyc, ins, t1, t2; reg [31:0] want [0:4];
    integer sum_c, sum_i, start, asleep;
    reg [8*10-1:0] nm;
    initial begin
        if (!$value$plusargs("only=%d", only)) only = -1;
        if (!$value$plusargs("n=%d", n)) n = 300;
        if ($test$plusargs("trace")) mon.tr = $fopen("sim/soc.trace");
        if ($test$plusargs("vcd")) begin $dumpfile("sim/soc.vcd"); $dumpvars(0, dut); end
        if (only < 0 || only == 0) begin
            load_image("fw/isa.hex"); reset(0); wait_result("directed ISA test"); compare_ram;
            $display("ISA test: traps, CSRs, FENCE.I, WFI, vectored interrupts   %0d instructions", mon.retired);
        end
        if (only < 0 || only == 1) begin
            loop = 1; load_image("fw/periph.hex"); reset(0); wait_result("peripheral test"); compare_ram;
            loop = 0; check(pwm_n >= 10, "PWM periods seen"); check(ubits >= 8, "bits at 115200 baud seen");
            $display("Peripheral test: GPIO, timer, PWM, UART, PLIC, bus errors   %0d PWM periods and %0d UART bits measured", pwm_n, ubits);
        end
        if (only < 0 || only == 2) begin
            $readmemh("fw/bench.expected", want);
            load_image("fw/bench.hex"); reset(0); i = 0;
            while (!(rxn > 0 && rxbuf[rxn-1] == "$") && i < 2000000) begin @(posedge clk); i = i + 1; end
            check(rxn == 5*27 + 1, "benchmark output"); sum_c = 0; sum_i = 0;
            $display("Benchmark              result    clocks  instructions   CPI");
            for (i = 0; i < 5; i = i + 1) begin
                for (k = 0; k < 8; k = k + 1) begin
                    r[31-4*k -: 4] = unhex(rxbuf[27*i+k]); cyc[31-4*k -: 4] = unhex(rxbuf[27*i+9+k]); ins[31-4*k -: 4] = unhex(rxbuf[27*i+18+k]); end
                case (i) 0: nm = "sort"; 1: nm = "crc32"; 2: nm = "matmul"; 3: nm = "strings"; default: nm = "collatz"; endcase
                check(r == want[i], "benchmark result differs from the PC"); sum_c = sum_c + cyc; sum_i = sum_i + ins;
                $display("  %s         %h  %8d  %8d    %5.3f", nm, r, cyc, ins, 1.0 * cyc / ins);
            end
            $display("  all                            %8d  %8d    %5.3f", sum_c, sum_i, 1.0 * sum_c / sum_i);
            compare_ram;
        end
        if (only < 0 || only == 3) begin
            load_image("fw/console.hex"); nw = 0;
            for (k = 0; k < RAM_BYTES/4; k = k + 1) if (image[k] != 0) nw = k + 1;
            pins = 16'h8000; reset(1);
            expect_char("B", "boot loader greets");
            send_word(0);                  expect_char("E", "length 0 refused");
            send_word(RAM_BYTES/4 + 1);    expect_char("E", "program larger than the RAM refused");
            send_word(2); send_word(32'h0000_0013); send_word(32'h0000_006F); send_word(32'h1234_5678);
                                           expect_char("E", "wrong CRC refused");
            c = 32'hFFFF_FFFF; send_word(nw);
            for (k = 0; k < nw; k = k + 1) begin send_word(image[k]); c = crc32(c, image[k]); end
            send_word(~c);                 expect_char("K", "program accepted");
            $display("Boot over UART: 3 bad images refused, %0d bytes loaded and started", 4*nw);
            prev = 0; for (k = 0; k < nw; k = k + 1) if (image[k] != 0 && mon.m.ram[k] !== image[k]) prev = prev + 1;
            sync_prompt; c0 = mon.clocks; s0 = mon.slept;
            cmd("l a5", "ok");            check(gpio_out[7:0] == 8'hA5 && gpio_oe == 16'h00FF, "LEDs");
            cmd("r 40001104", "000000a5");
            cmd("w 20003000 cafe1234", "ok"); cmd("r 20003000", "cafe1234");
            cmd("r 30000000", "bus error"); cmd("w 0 1", "bus error"); cmd("r 40000200", "bus error");
            cmd("r 0", "00000297");
            repeat (3) begin pins[8] = 1; #2000 pins[8] = 0; #2000; end
            for (i = 0; i < 4; i = i + 1) begin ext = 1; #60 ext = 0; #100; end       // faster than the handler
            #20000 cmd("b", "0003 0004");
            cmd("t", 0); t1 = unhex(answer[63:0]); r0 = mon.clocks;
            #1000000 cmd("t", 0); t2 = unhex(answer[63:0]);
            k = (mon.clocks - r0) / 2500 - (t2 - t1); check(k >= -1 && k <= 1, "tick rate");
            cmd("xyz", "unknown command");
            $display("  the CPU slept %0d %% of the session", (mon.slept - s0) * 100 / (mon.clocks - c0));
        end
        if (only < 0 || only == 4) begin
            pins = 0; left = 0; r0 = mon.retired; prev = mon.irqs; load_image("fw/kernel.hex"); c0 = 0;
            for (p = 0; p < n; p = p + 1) begin
                reset(0); arst_n = 0; make_program(5000 + p); #3 arst_n = 1;
                start = mon.retired; asleep = 0;
                while (mon.retired - start < 700) begin
                    @(negedge clk); #1;
                    if (rnd(200) == 0) pins = pins ^ (1 << rnd(15));
                    if (rnd(300) == 0) ext = !ext;
                    if (rnd(2000) == 0 && uart_rxd) fork send($random(seed)); join_none
                    asleep = sleeping ? asleep + 1 : 0;
                    if (asleep == 1000) ext = 0; if (asleep == 1100) ext = 1;       // by chance no edge came
                    if (asleep == 2000) begin start = -700; if (mon.m.en_e) check(0, "sleeps although an interrupt is enabled"); end
                    if (mon.m.in_ram(mon.m.pc) && !in_program(mon.m.pc)) begin left = left + 1; start = -700; end
                    if (mon.m.errors != c0) begin c0 = mon.m.errors; $display("  random program %0d", p); end
                end
                for (k = 0; k < RAM_BYTES/4; k = k + 1)               // a store may still be in the buffer
                    if (dut.u_ram.u_mem.mem[k] !== mon.m.ram[k] && !(dut.u_ram.pending && dut.u_ram.w_addr == k)) check(0, "RAM differs from the model");
                wait (uart_rxd); arst_n = 0; @(posedge clk);
            end
            $display("Random programs: %0d, %0d instructions, %0d interrupts, %0d left the program area", n, mon.retired - r0, mon.irqs - prev, left);
        end
        errors = errors + mon.m.errors + u_ahb.errors + u_apb.errors;
        $display("Interrupt latency: %0d to %0d clocks from the line to the trap, %0d out of WFI", lat_min, lat_max, lat_wfi);
        $display("RAM write buffer: used %0d times, a load took bytes from it %0d times", buf_waits, buf_hits);
        $display("%0d instructions, %0d traps of which %0d interrupts, %0d clocks", mon.retired, mon.traps, mon.irqs, mon.clocks);
        $display("%0d checks by the model, %0d by the testbench, %0d errors (bus rules: AHB %0d, APB %0d)", mon.m.checks, checks, errors, u_ahb.errors, u_apb.errors);
        if (errors == 0) $display("SOC TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
    // give up early, for the bug injection
    always @(posedge clk) if ($test$plusargs("stop") && errors + mon.m.errors + u_ahb.errors + u_apb.errors != 0) begin $display("TEST FAILED"); $finish; end
endmodule
