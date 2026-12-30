`timescale 1ns/1ps
// =============================================================================
// Random test of the core alone. The memory in this file is worse than the one in the SoC:
// it inserts random wait states into every data access, refuses accesses at random, and
// returns garbage on HRDATA until the data is valid. Interrupt lines rise at random times.
//   vvp tb_core.vvp [+n=programs] [+len=instructions] [+seed=first seed] [+stop]
// =============================================================================
`define CORE u_core
module tb_core;
    localparam ROM_BYTES = 1024, RAM_BYTES = 16384;
    reg clk = 0; always #10 clk = ~clk;
    reg rst_n = 0;
    wire [31:0] iaddr, haddr, hwdata; reg [31:0] irdata, hrdata; reg ierr;
    wire [1:0] htrans; wire hwrite, hready, hresp, sleeping; wire [2:0] hsize; wire [3:0] hprot;
    reg irq_timer = 0, irq_ext = 0;

    rv32_core u_core (.clk(clk), .rst_n(rst_n), .iaddr(iaddr), .irdata(irdata), .ierr(ierr),
        .haddr(haddr), .htrans(htrans), .hwrite(hwrite), .hsize(hsize), .hprot(hprot), .hwdata(hwdata),
        .hrdata(hrdata), .hready(hready), .hresp(hresp), .irq_timer(irq_timer), .irq_ext(irq_ext), .sleeping(sleeping));
`include "monitor.vh"
    ahb_lite_checker u_chk (.hclk(clk), .hresetn(rst_n), .hsel(1'b1), .hready(hready), .hreadyout(hready), .hresp(hresp),
        .hwrite(hwrite), .htrans(htrans), .hsize(hsize), .haddr(haddr), .hwdata(hwdata), .hrdata(hrdata));

    // ---------------------------------------------------------------- memory with a bad mood
    reg [31:0] rom [0:ROM_BYTES/4-1], ram [0:RAM_BYTES/4-1];
    integer rs = 1, waits = 0, irq_rate = 0;
    function [31:0] fetch(input [31:0] a); fetch = a < ROM_BYTES ? rom[a >> 2] : ram[(a - 32'h2000_0000) >> 2]; endfunction
    wire i_ok = mon.m.in_rom(iaddr) || mon.m.in_ram(iaddr);
    always @(posedge clk) begin ierr <= !i_ok; irdata <= i_ok ? fetch(iaddr) : $random(rs); end

    reg dp, dw, derr, e2; reg [31:0] da, dq; reg [2:0] ds; integer cnt, i;
    assign hready = !dp || (cnt == 0 && (!derr || e2));
    assign hresp  = dp && cnt == 0 && derr;
    always @* hrdata = (dp && hready && !hresp) ? dq : ~dq ^ 32'h5A5A_1234;
    function bad(input [31:0] a, input w);
        bad = !(mon.m.in_ram(a) || (mon.m.in_rom(a) && !w) || mon.m.in_dev(a)) || (mon.m.in_dev(a) && a[31:28] == 4 && a[11:0] >= 12'h200);
    endfunction
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin dp <= 0; e2 <= 0; cnt <= 0; dq <= 0; irq_timer <= 0; irq_ext <= 0; end
        else begin
            if (irq_rate != 0 && $unsigned($random(rs)) % irq_rate == 0) irq_timer <= 1;
            if (irq_rate != 0 && $unsigned($random(rs)) % irq_rate == 0) irq_ext <= 1;
            if (dp && cnt != 0) cnt <= cnt - 1;
            else if (dp && derr && !e2) e2 <= 1;
            if (hready) begin
                if (dp && dw && !derr) begin
                    if (mon.m.in_ram(da)) for (i = 0; i < (1 << ds); i = i + 1)
                        ram[(da - 32'h2000_0000) >> 2][8*((da[1:0] + i) & 3) +: 8] <= hwdata[8*((da[1:0] + i) & 3) +: 8];
                    if (da == 32'h4000_1014) irq_timer <= 0;          // the handler acknowledges
                    if (da == 32'h0C20_0004) irq_ext <= 0;
                end
                e2 <= 0; dp <= htrans[1];
                if (htrans[1]) begin
                    dw <= hwrite; da <= haddr; ds <= hsize; derr <= bad(haddr, hwrite);
                    cnt <= waits == 0 ? 0 : ($unsigned($random(rs)) % 3 == 0) ? $unsigned($random(rs)) % (waits + 1) : 0;
                    // a read directly behind a write sees the written data
                    dq <= (mon.m.in_ram(haddr) || mon.m.in_rom(haddr)) ? fwd_read(haddr) : $random(rs);
                end
            end
        end
    function [31:0] fwd_read(input [31:0] a); integer j; begin
        fwd_read = fetch(a);
        if (dp && dw && !derr && a[31:2] == da[31:2]) for (j = 0; j < (1 << ds); j = j + 1)
            fwd_read[8*((da[1:0] + j) & 3) +: 8] = hwdata[8*((da[1:0] + j) & 3) +: 8];
    end endfunction

    // ---------------------------------------------------------------- programs
    task poke(input [31:0] a, input [31:0] w); begin
        ram[(a - 32'h2000_0000) >> 2] = w; mon.m.ram[(a - 32'h2000_0000) >> 2] = w;
    end endtask
`include "rand_prog.vh"

    integer p, n, len, s0, start, asleep, left = 0, stuck = 0, stop, k, nfail = 0, last, idle;
    reg [8*200-1:0] tname;
    task finish; begin
        $display("%0d programs, %0d instructions, %0d traps of which %0d interrupts, %0d clocks", n, mon.retired, mon.traps, mon.irqs, mon.clocks);
        $display("%0d programs ended early: jump out of the program area %0d, asleep with interrupts off %0d", left + stuck, left, stuck);
        $display("%0d checks by the model, %0d errors, %0d bus rule errors", mon.m.checks, mon.m.errors, u_chk.errors);
    end endtask
    initial begin
        if (!$value$plusargs("n=%d", n)) n = 1000;
        if (!$value$plusargs("len=%d", len)) len = 600;
        if (!$value$plusargs("seed=%d", s0)) s0 = 1;
        stop = $test$plusargs("stop");
        for (p = 0; p < n; p = p + 1) begin
            rst_n = 0; rs = s0 + p;
            for (k = 0; k < ROM_BYTES/4; k = k + 1) begin rom[k] = $random(rs); mon.m.rom[k] = rom[k]; end
            for (k = 0; k < RAM_BYTES/4; k = k + 1) ram[k] = 0;
            $readmemh("fw/kernel.hex", ram, 0, 135);
            for (k = 0; k < RAM_BYTES/4; k = k + 1) mon.m.ram[k] = ram[k];
            rom[0] = 32'h2000_00B7; rom[1] = 32'h0000_8067;           // lui x1, 0x20000 ; jr x1
            mon.m.rom[0] = rom[0]; mon.m.rom[1] = rom[1];
            make_program(s0 + p);
            case (p % 4) 0: waits = 0; 1: waits = 1; 2: waits = 3; default: waits = 9; endcase
            case ((p / 4) % 4) 0: irq_rate = 0; 1: irq_rate = 400; 2: irq_rate = 60; default: irq_rate = 15; endcase
            if ($test$plusargs("trace")) begin
                if (!$value$plusargs("trace=%s", tname)) tname = "sim/core.trace";
                if (p == 0) mon.tr = $fopen(tname);
                $fdisplay(mon.tr, "P %0d", p);
                for (k = 0; k < ROM_BYTES/4; k = k + 1) $fdisplay(mon.tr, "M %h %h", 4*k, rom[k]);
                for (k = 0; k < RAM_BYTES/4; k = k + 1) $fdisplay(mon.tr, "M %h %h", 32'h2000_0000 + 4*k, ram[k]);
            end
            repeat (3) @(negedge clk);
            for (k = 1; k < 32; k = k + 1) begin                      // registers have no reset
                u_core.u_rf.rf[k] = $random(rs); mon.m.x[k] = u_core.u_rf.rf[k];
                if (mon.tr != 0) $fdisplay(mon.tr, "X %0d %h", k, mon.m.x[k]); end
            rst_n = 1;
            start = mon.retired; asleep = 0; idle = 0; last = -1;
            while (mon.retired - start < len) begin
                @(negedge clk);
                idle = (mon.retired + mon.traps == last) ? idle + 1 : 0; last = mon.retired + mon.traps;
                asleep = sleeping ? asleep + 1 : 0;
                if (asleep == 100) begin irq_timer = 1; irq_ext = 1; end
                if (asleep == 110) begin stuck = stuck + 1; start = -len;
                    if (mon.m.en_t || mon.m.en_e) mon.m.fail("sleeps although an interrupt is enabled", 0, 0); end
                if (idle > 300) begin mon.m.fail("the core hangs", 0, 0); start = -len; end
                if (mon.m.in_ram(mon.m.pc) && !in_program(mon.m.pc)) begin left = left + 1; start = -len; end
                if (stop && mon.m.errors + u_chk.errors != 0) begin finish; $display("TEST FAILED"); $finish; $stop; end
            end
            // whole memory at the end: wait until the last store has arrived
            for (k = 0; k < RAM_BYTES/4; k = k + 1) if (!(dp && dw && k == (da[13:2])) && ram[k] !== mon.m.ram[k])
                mon.m.fail("memory at the end, word", k, 0);
            if (mon.m.errors != nfail) begin nfail = mon.m.errors; $display("  seed %0d has errors", s0 + p); end
        end
        finish;
        if (n >= 100) mon.coverage;
        if (mon.m.errors + u_chk.errors == 0 && (n < 100 || mon.missing == 0)) $display("CORE TEST PASSED");
        else $display("TEST FAILED");
        $finish;
    end
endmodule
