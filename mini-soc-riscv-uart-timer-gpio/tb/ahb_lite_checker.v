`timescale 1ns/1ps
// AHB-Lite rules, seen from the bus only. It can watch any AHB-Lite slave.
// The matching SVA is shown in the README.
module ahb_lite_checker (
    input wire        hclk, hresetn,
    input wire        hsel, hready, hreadyout, hresp, hwrite,
    input wire [1:0]  htrans,
    input wire [2:0]  hsize,
    input wire [31:0] haddr, hwdata, hrdata
);
    integer errors = 0;
    reg p_ok, p_hready, p_hresp, d_valid, d_first;
    reg [1:0] p_trans; reg [36:0] p_ctl; reg [31:0] p_wdata; reg d_write;
    task bad(input [8*56-1:0] m); begin
        errors = errors + 1; if (errors < 5) $display("  ERROR bus rule: AHB %0s (t = %0t)", m, $time);
    end endtask
    always @(posedge hclk or negedge hresetn) if (!hresetn) begin p_ok <= 0; d_valid <= 0; d_first <= 0; end
    else begin
        if ((^{hreadyout, hresp}) === 1'bx) bad("unknown value on HREADYOUT or HRESP");
        if (!d_valid && !(hreadyout && !hresp))  bad("slave must answer OKAY without wait when idle");
        if (hready && hresp && p_ok && !(p_hresp && !p_hready)) bad("ERROR without its first cycle");
        if (p_ok && p_hresp && !p_hready && !(hresp && hreadyout)) bad("ERROR must finish in the second cycle");
        if (d_valid && hreadyout && !hresp && !d_write && (^hrdata) === 1'bx) bad("unknown read data");
        // rules for the master, so that a wrong testbench is noticed as well
        if (p_ok && !p_hready && !p_hresp && p_trans[1] && {htrans, hsel, hwrite, hsize, haddr[29:0]} !== {p_trans, p_ctl[34:0]})
            bad("address phase changed during a wait state");
        if (d_valid && !d_first && d_write && hwdata !== p_wdata) bad("HWDATA changed during a wait state");
        p_ok <= 1; p_hready <= hready; p_hresp <= hresp; p_trans <= htrans; p_wdata <= hwdata;
        p_ctl <= {2'b0, hsel, hwrite, hsize, haddr[29:0]};
        d_first <= 0;
        if (hready) begin d_valid <= hsel && htrans[1]; d_write <= hwrite; d_first <= 1; end
    end
endmodule
