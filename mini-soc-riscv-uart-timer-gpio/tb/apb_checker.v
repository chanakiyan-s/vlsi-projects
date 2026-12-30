`timescale 1ns/1ps
// APB4 rules, sampled on PCLK edges (hclk with pclken). MAX_ACC > 0 allows the
// master to give up after that many access cycles (the bridge's watchdog).
module apb_checker #(parameter N = 4, parameter MAX_ACC = 0) (
    input wire         hclk, pclken, presetn,
    input wire [N-1:0] psel, pready,
    input wire         penable, pwrite,
    input wire [31:0]  paddr, pwdata,
    input wire [3:0]   pstrb,
    input wire [2:0]   pprot
);
    integer errors = 0, acc = 0;
    reg ok, p_en, p_done, chg_ok; reg [N-1:0] p_sel; reg [71:0] p_ctl; reg [72+N:0] p_all;
    wire [71:0] ctl = {pwrite, paddr, pwrite ? pwdata : 32'd0, pstrb, pprot};
    wire [72+N:0] all = {psel, penable, ctl};
    task bad(input [8*56-1:0] m); begin
        errors = errors + 1; if (errors < 5) $display("  ERROR bus rule: APB %0s (t = %0t)", m, $time);
    end endtask
    always @(posedge hclk or negedge presetn) if (!presetn) begin ok <= 0; chg_ok <= 1; p_sel <= 0; p_en <= 0; p_done <= 0; acc = 0; end
    else begin
        if ((^{psel, penable}) === 1'bx) bad("unknown value on PSEL or PENABLE");
        if (!chg_ok && all !== p_all) bad("output changed away from a PCLK edge");
        chg_ok <= pclken; p_all <= all;
        if (pclken) begin
            if ((psel & (psel - 1'b1)) != 0) bad("more than one PSEL");
            if (penable && psel == 0) bad("PENABLE without PSEL");
            if (psel != 0 && !pwrite && pstrb != 0) bad("PSTRB must be 0 for a read");
            if (psel != 0 && paddr[1:0] != 0) bad("PADDR is not word aligned");
            if (ok) begin
                if (p_sel == 0 && penable) bad("no setup phase");
                if (p_sel != 0 && !p_en && !(penable && psel == p_sel)) bad("setup must last one PCLK");
                if (p_sel != 0 && p_en && !p_done && !(penable && psel == p_sel)) bad("transfer dropped before PREADY");
                if (p_done && penable) bad("PENABLE must fall after a transfer");
                if (p_sel != 0 && !p_done && ctl !== p_ctl) bad("address, data or control changed in a transfer");
            end
            ok <= 1; p_sel <= psel; p_en <= penable; p_ctl <= ctl;
            acc = penable ? acc + 1 : 0;
            p_done <= penable && ((psel & pready) != 0 || (MAX_ACC != 0 && acc == MAX_ACC));
        end
    end
endmodule
