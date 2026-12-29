// Protocol rules on every clock. Knows nothing about the DMA's insides.
`timescale 1ns/1ps
module hold_check #(parameter W = 8, parameter [8*8-1:0] NAME = "?")(
    input wire clk, rst_n, valid, ready, input wire [W-1:0] pay, output integer errors, output integer stalls);
    reg pv; reg [W-1:0] pp;
    initial begin errors = 0; stalls = 0; pv = 0; end
    always @(posedge clk) begin
        if (rst_n) begin
            if (valid === 1'bx || ready === 1'bx) begin
                errors = errors + 1; $display("  ERROR %0s valid or ready is X (t = %0t)", NAME, $time); end
            if (valid && ^pay === 1'bx) begin
                errors = errors + 1; $display("  ERROR %0s payload has X (t = %0t)", NAME, $time); end
            if (pv && (!valid || pay !== pp)) begin
                errors = errors + 1; $display("  ERROR %0s changed while waiting for ready (t = %0t)", NAME, $time); end
            if (valid && !ready) stalls = stalls + 1;
        end
        pv <= rst_n && valid && !ready;
        pp <= pay;
    end
endmodule

module axi_checker #(
    parameter DATA_W = 64, parameter MAX_BURST = 16, parameter MAX_OUT = 4
)(
    input wire clk, rst_n,
    input wire arvalid, arready, input wire [31:0] araddr, input wire [7:0] arlen,
    input wire [2:0] arsize, input wire [1:0] arburst,
    input wire rvalid, rready, rlast,
    input wire awvalid, awready, input wire [31:0] awaddr, input wire [7:0] awlen,
    input wire [2:0] awsize, input wire [1:0] awburst,
    input wire wvalid, wready, input wire [DATA_W-1:0] wdata, input wire [DATA_W/8-1:0] wstrb, input wire wlast,
    input wire bvalid, bready,
    input wire mvalid, mready, input wire [DATA_W-1:0] mdata, input wire [DATA_W/8-1:0] mkeep, input wire mlast, muser
);
    localparam B = DATA_W / 8;
    integer errors = 0, checks = 0, n_full = 0, n_4k = 0, max_ar = 0, max_aw = 0;
    integer o_ar = 0, o_aw = 0, wb = 0;
    integer e0, e1, e2, e3, s0, s1, s2, s3;
    integer wl[$];                              // lengths of AW bursts whose data is still missing
    integer we[$];                              // lengths of W bursts that came before their AW
    integer k, i;
    reg     in_w = 0;
    wire integer total = errors + e0 + e1 + e2 + e3;

    hold_check #(45, "AR") c0 (clk, rst_n, arvalid, arready, {araddr, arlen, arsize, arburst}, e0, s0);
    hold_check #(45, "AW") c1 (clk, rst_n, awvalid, awready, {awaddr, awlen, awsize, awburst}, e1, s1);
    // Bytes without strobe or keep are don't care
    reg [DATA_W-1:0] wm, mm;
    always @* for (i = 0; i < B; i = i + 1) wm[8*i +: 8] = wstrb[i] ? wdata[8*i +: 8] : 8'd0;
    integer j;
    always @* for (j = 0; j < B; j = j + 1) mm[8*j +: 8] = mkeep[j] ? mdata[8*j +: 8] : 8'd0;
    hold_check #(DATA_W+B+1, "W")      c2 (clk, rst_n, wvalid, wready, {wm, wstrb, wlast}, e2, s2);
    hold_check #(DATA_W+B+2, "M_AXIS") c3 (clk, rst_n, mvalid, mready, {mm, mkeep, mlast, muser}, e3, s3);

    `define RULE(ok, what) begin checks = checks + 1; if ((ok) !== 1'b1) broken(what); end
    task broken(input [40*8-1:0] what);
        begin
            errors = errors + 1;
            if (errors < 20) $display("  ERROR bus rule: %0s (t = %0t)", what, $time);
        end
    endtask
    task burst(input [31:0] a, input [7:0] l, input [2:0] sz, input [1:0] bt);
        reg [32:0] z;
        begin
            z = {1'b0, a} + (l + 1) * B - 1;
            `RULE((1 << sz) == B && bt == 2'b01, "size and type")
            `RULE((a % B) == 0, "address of a word")
            `RULE(l < MAX_BURST, "burst too long")
            `RULE(a[31:12] == z[31:12] && !z[32], "burst crosses 4 KB")
            if (l == MAX_BURST - 1) n_full = n_full + 1;
            if (z[11:0] == 12'hFFF) n_4k = n_4k + 1;
        end
    endtask

    always @(posedge clk)
        if (!rst_n) begin
            o_ar = 0; o_aw = 0; wb = 0; in_w = 0; wl.delete(); we.delete();
        end else begin
            if (arvalid && arready) begin burst(araddr, arlen, arsize, arburst); o_ar = o_ar + 1; end
            if (awvalid && awready) begin
                burst(awaddr, awlen, awsize, awburst); o_aw = o_aw + 1;
                if (we.size() != 0) begin k = we.pop_front(); `RULE(k == awlen + 1, "WLAST position") end
                else wl.push_back(awlen + 1);
            end
            if (rvalid) `RULE(rready, "read data must never wait")
            if (rvalid && rready && rlast) o_ar = o_ar - 1;
            `RULE(bready, "write response must never wait")
            // the write bus may not idle inside a burst
            if (in_w) `RULE(wvalid, "write data has a gap")
            if (wvalid && wready) begin
                wb = wb + 1; in_w = !wlast;
                if (wlast) begin
                    if (wl.size() != 0) begin k = wl.pop_front(); `RULE(k == wb, "WLAST position") end
                    else we.push_back(wb);
                    wb = 0;
                end else `RULE(wb < MAX_BURST, "WLAST is missing")
            end
            if (bvalid && bready) begin `RULE(o_aw > 0, "response without a burst") o_aw = o_aw - 1; end
            `RULE(o_ar <= MAX_OUT && o_aw <= MAX_OUT, "too many bursts in flight")
            if (o_ar > max_ar) max_ar = o_ar;
            if (o_aw > max_aw) max_aw = o_aw;
        end
endmodule
