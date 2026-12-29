`timescale 1ns/1ps
// =============================================================================
// Self-checking AXI4-Lite testbench
//  T1  reset values and read-only registers
//  T2  AW first, W first, both together
//  T3  every byte-strobe combination
//  T4  error responses, and proof that a rejected write changes nothing
//  T5  2000 random writes and 2000 random reads at the same time, with every
//      channel driven by its own process and random gaps
//  T6  reset in the middle of a transaction
//  T7  best-case throughput
// A shadow model predicts all data and responses. axil_checker watches the bus.
// =============================================================================
module tb_axil_regfile;
    reg aclk = 0, aresetn = 1;
    reg [7:0] awaddr = 0, araddr = 0; reg [31:0] wdata = 0; reg [3:0] wstrb = 0;
    reg awvalid = 0, wvalid = 0, bready = 0, arvalid = 0, rready = 0;
    wire awready, wready, bvalid, arready, rvalid; wire [1:0] bresp, rresp; wire [31:0] rdata, ctrl;
    reg [31:0] hw_status = 32'h1234_5678;

    axil_regfile dut (.aclk(aclk), .aresetn(aresetn),
        .s_awaddr(awaddr), .s_awvalid(awvalid), .s_awready(awready),
        .s_wdata(wdata), .s_wstrb(wstrb), .s_wvalid(wvalid), .s_wready(wready),
        .s_bresp(bresp), .s_bvalid(bvalid), .s_bready(bready),
        .s_araddr(araddr), .s_arvalid(arvalid), .s_arready(arready),
        .s_rdata(rdata), .s_rresp(rresp), .s_rvalid(rvalid), .s_rready(rready),
        .hw_status(hw_status), .ctrl_out(ctrl));

    axil_checker chk (.aclk(aclk), .aresetn(aresetn),
        .awaddr(awaddr), .awvalid(awvalid), .awready(awready),
        .w({wstrb, wdata}), .wvalid(wvalid), .wready(wready),
        .bresp(bresp), .bvalid(bvalid), .bready(bready),
        .araddr(araddr), .arvalid(arvalid), .arready(arready),
        .r({rresp, rdata}), .rvalid(rvalid), .rready(rready));

    always #5 aclk = ~aclk;

    integer errors = 0, checks = 0;
    reg [31:0] model [0:15];

    // ---------------- reference model ----------------
    function [1:0] exp_bresp(input [7:0] a); exp_bresp = (a >= 8'h08 && a < 8'h40) ? 2'b00 : 2'b10; endfunction
    task model_write(input [7:0] a, input [31:0] d, input [3:0] s);
        integer k;
        if (a >= 8'h08 && a < 8'h40)
            for (k = 0; k < 4; k = k + 1) if (s[k]) model[a[5:2]][8*k +: 8] = d[8*k +: 8];
    endtask
    function [33:0] exp_read(input [7:0] a);
        exp_read = (a >= 8'h40) ? {2'b10, 32'd0} : {2'b00, model[a[5:2]]};
    endfunction
    task check(input [33:0] got, input [33:0] exp, input [8*16-1:0] what);
        begin
            checks = checks + 1;
            if (got !== exp) begin
                errors = errors + 1;
                if (errors < 20) $display("  [ERR] %0s got %h expected %h, t=%0t", what, got, exp, $time);
            end
        end
    endtask

    // ---------------- one driver per channel (inputs change after the clock) ----
    task drv_aw(input [7:0] a, input integer gap); begin
        repeat (gap) @(posedge aclk); #1 awaddr = a; awvalid = 1;
        @(posedge aclk); while (!awready) @(posedge aclk); #1 awvalid = 0;
    end endtask
    task drv_w(input [31:0] d, input [3:0] s, input integer gap); begin
        repeat (gap) @(posedge aclk); #1 wdata = d; wstrb = s; wvalid = 1;
        @(posedge aclk); while (!wready) @(posedge aclk); #1 wvalid = 0;
    end endtask
    task drv_b(input integer gap, output [1:0] resp); begin
        repeat (gap) @(posedge aclk); #1 bready = 1;
        @(posedge aclk); while (!bvalid) @(posedge aclk); resp = bresp; #1 bready = 0;
    end endtask
    task drv_ar(input [7:0] a, input integer gap); begin
        repeat (gap) @(posedge aclk); #1 araddr = a; arvalid = 1;
        @(posedge aclk); while (!arready) @(posedge aclk); #1 arvalid = 0;
    end endtask
    task drv_r(input integer gap, output [33:0] v); begin
        repeat (gap) @(posedge aclk); #1 rready = 1;
        @(posedge aclk); while (!rvalid) @(posedge aclk); v = {rresp, rdata}; #1 rready = 0;
    end endtask

    reg [1:0] br; reg [33:0] rv;
    task wr(input [7:0] a, input [31:0] d, input [3:0] s, input integer ga, input integer gw, input integer gb);
        begin
            fork drv_aw(a, ga); drv_w(d, s, gw); drv_b(gb, br); join
            check({32'd0, br}, {32'd0, exp_bresp(a)}, "bresp"); model_write(a, d, s);
        end
    endtask
    task rd(input [7:0] a, input integer ga, input integer gr);
        begin fork drv_ar(a, ga); drv_r(gr, rv); join check(rv, exp_read(a), "read"); end
    endtask
    task do_reset; integer k; begin
        aresetn = 0; awvalid = 0; wvalid = 0; bready = 0; arvalid = 0; rready = 0;
        repeat (3) @(posedge aclk); #1 aresetn = 1; repeat (2) @(posedge aclk);
        for (k = 0; k < 16; k = k + 1) model[k] = 0;
        model[0] = 32'hC0DE_0001; model[1] = hw_status;
    end endtask

    // T5 stimulus. Writes go to one half of the registers while reads use the other.
    localparam N = 2000;
    reg [7:0] qa [0:N-1]; reg [31:0] qd [0:N-1]; reg [3:0] qs [0:N-1]; reg [7:0] qr [0:N-1];
    reg half; integer n, k, iaw, iw, ib, iar, ir, t0, cyc = 0; reg [1:0] bb; reg [33:0] rr;
    always @(posedge aclk) cyc = cyc + 1;
    integer cov_aw_first = 0, cov_w_first = 0, cov_same = 0;
    always @(posedge aclk) if (aresetn) begin
        if (awvalid && awready && wvalid && wready) cov_same = cov_same + 1;
        else if (awvalid && awready && !dut.w_full) cov_aw_first = cov_aw_first + 1;
        else if (wvalid && wready && !dut.aw_full)  cov_w_first = cov_w_first + 1;
    end

    initial begin
        $dumpfile("sim/axil.vcd"); $dumpvars(0, tb_axil_regfile);
        #2 do_reset;
        for (n = 0; n < 16; n = n + 1) rd(n*4, 0, 0);
        hw_status = 32'hAABB_CCDD; model[1] = hw_status; rd(8'h04, 0, 0);
        $display("[T1] reset values, ID and STATUS checked");

        wr(8'h08, 32'h1111_1111, 4'hF, 0, 4, 0); rd(8'h08, 0, 0);
        wr(8'h0C, 32'h2222_2222, 4'hF, 4, 0, 0); rd(8'h0C, 0, 0);
        wr(8'h10, 32'h3333_3333, 4'hF, 0, 0, 6); rd(8'h10, 0, 6);
        check({2'b0, ctrl}, {2'b0, 32'h1111_1111}, "ctrl_out");
        $display("[T2] AW first, W first, together: checked");

        for (n = 0; n < 16; n = n + 1) begin
            wr(8'h14, 32'hFFFF_FFFF, 4'hF, 0, 0, 0);
            wr(8'h14, 32'h0403_0201, n[3:0], 0, 0, 0); rd(8'h14, 0, 0);
        end
        $display("[T3] all 16 byte-strobe patterns checked");

        wr(8'h00, 32'hDEAD_BEEF, 4'hF, 0, 0, 0); wr(8'h04, 32'hDEAD_BEEF, 4'hF, 0, 0, 0);
        wr(8'h40, 32'hDEAD_BEEF, 4'hF, 0, 0, 0); wr(8'h48, 32'hDEAD_BEEF, 4'hF, 0, 0, 0);
        wr(8'hFC, 32'hDEAD_BEEF, 4'hF, 0, 0, 0);
        rd(8'h40, 0, 0); rd(8'h88, 0, 0); rd(8'hFC, 0, 0);
        for (n = 0; n < 16; n = n + 1) rd(n*4, 0, 0);
        $display("[T4] SLVERR cases checked, registers unchanged");

        for (n = 0; n < 2; n = n + 1) begin
            half = n[0];
            for (k = 0; k < N/2; k = k + 1) begin
                // bit 5 picks the register half; one write in eight is unmapped
                qa[k] = {($random & 7) == 0 ? 2'b01 : 2'b00, half, 3'b0, 2'b0} | (($random & 7) << 2);
                qd[k] = $random; qs[k] = $random;
                qr[k] = {($random & 7) == 0 ? 2'b10 : 2'b00, ~half, 3'b0, 2'b0} | (($random & 7) << 2);
            end
            fork
                for (iaw = 0; iaw < N/2; iaw = iaw + 1) drv_aw(qa[iaw], $urandom % 4);
                for (iw = 0; iw < N/2; iw = iw + 1)     drv_w(qd[iw], qs[iw], $urandom % 4);
                for (ib = 0; ib < N/2; ib = ib + 1) begin
                    drv_b($urandom % 4, bb);
                    check({32'd0, bb}, {32'd0, exp_bresp(qa[ib])}, "T5 bresp"); model_write(qa[ib], qd[ib], qs[ib]);
                end
                for (iar = 0; iar < N/2; iar = iar + 1) drv_ar(qr[iar], $urandom % 4);
                for (ir = 0; ir < N/2; ir = ir + 1) begin drv_r($urandom % 4, rr); check(rr, exp_read(qr[ir]), "T5 read"); end
            join
            for (k = 0; k < 16; k = k + 1) rd(k*4, 0, 0);
        end
        $display("[T5] %0d writes and %0d reads in parallel. Order seen: AW first %0d, W first %0d, same cycle %0d",
                 N, N, cov_aw_first, cov_w_first, cov_same);

        drv_aw(8'h08, 0);                       // address accepted, data never sent
        do_reset;
        for (n = 0; n < 16; n = n + 1) rd(n*4, 0, 0);
        wr(8'h0C, 32'h5555_AAAA, 4'hF, 0, 0, 0); rd(8'h08, 0, 0); rd(8'h0C, 0, 0);
        $display("[T6] reset mid-transaction leaves nothing behind");

        #1 awaddr = 8'h20; wdata = 1; wstrb = 4'hF; awvalid = 1; wvalid = 1; bready = 1; araddr = 8'h00; arvalid = 1; rready = 1;
        @(posedge aclk); t0 = cyc; n = chk.n_b; k = chk.n_r; repeat (300) @(posedge aclk);
        $display("[T7] throughput: %0d writes and %0d reads in %0d cycles", chk.n_b - n, chk.n_r - k, cyc - t0);
        #1 awvalid = 0; wvalid = 0; arvalid = 0; repeat (6) @(posedge aclk);

        errors = errors + chk.errors;
        if (cov_aw_first == 0 || cov_w_first == 0 || cov_same == 0) begin errors = errors + 1; $display("  [ERR] an AW/W order was never tested"); end
        if (errors == 0) $display("\n*** TEST PASSED : 7 AXI4-Lite tests, %0d checks, 0 errors, 0 protocol violations ***\n", checks);
        else             $display("\n*** TEST FAILED : %0d errors (%0d protocol) ***\n", errors, chk.errors);
        $finish;
    end
    initial begin #2_000_000 $display("*** TEST FAILED : TIMEOUT ***"); $finish; end
endmodule
