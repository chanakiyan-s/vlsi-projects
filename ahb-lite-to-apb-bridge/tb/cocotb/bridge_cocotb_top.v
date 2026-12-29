`timescale 1ns/1ps
// Gives each APB slave its own set of named pins, as the cocotb models expect.
module bridge_cocotb_top #(parameter LOW_LATENCY = 0) (
    input  wire hclk, hresetn,
    input  wire hsel, hwrite, input wire [31:0] haddr, hwdata, input wire [1:0] htrans, input wire [2:0] hsize, input wire [3:0] hprot,
    output wire hready, hresp, output wire [31:0] hrdata, output wire bwerr,
    output wire s0_psel, s1_psel, s2_psel, s3_psel, s0_penable, s1_penable, s2_penable, s3_penable,
    output wire s0_pwrite, s1_pwrite, s2_pwrite, s3_pwrite,
    output wire [31:0] s0_paddr, s1_paddr, s2_paddr, s3_paddr, s0_pwdata, s1_pwdata, s2_pwdata, s3_pwdata,
    output wire [3:0] s0_pstrb, s1_pstrb, s2_pstrb, s3_pstrb, output wire [2:0] s0_pprot, s1_pprot, s2_pprot, s3_pprot,
    input  wire s0_pready, s1_pready, s2_pready, s3_pready, s0_pslverr, s1_pslverr, s2_pslverr, s3_pslverr,
    input  wire [31:0] s0_prdata, s1_prdata, s2_prdata, s3_prdata
);
    wire penable, pwrite; wire [31:0] paddr, pwdata; wire [3:0] pstrb; wire [2:0] pprot;
    ahb_apb_bridge #(.NSLV(4), .LOW_LATENCY(LOW_LATENCY)) dut (
        .hclk(hclk), .hresetn(hresetn), .pclken(1'b1), .hsel(hsel), .haddr(haddr), .htrans(htrans), .hwrite(hwrite),
        .hsize(hsize), .hprot(hprot), .hwdata(hwdata), .hready(hready), .hreadyout(hready), .hresp(hresp), .hrdata(hrdata),
        .psel({s3_psel, s2_psel, s1_psel, s0_psel}), .penable(penable), .paddr(paddr), .pwrite(pwrite), .pwdata(pwdata),
        .pstrb(pstrb), .pprot(pprot), .pready({s3_pready, s2_pready, s1_pready, s0_pready}),
        .prdata({s3_prdata, s2_prdata, s1_prdata, s0_prdata}), .pslverr({s3_pslverr, s2_pslverr, s1_pslverr, s0_pslverr}),
        .bwerr(bwerr), .bwerr_addr(), .bwerr_clr(1'b0));
    assign {s0_penable, s1_penable, s2_penable, s3_penable} = {4{penable}};
    assign {s0_pwrite, s1_pwrite, s2_pwrite, s3_pwrite} = {4{pwrite}};
    assign {s0_paddr, s1_paddr, s2_paddr, s3_paddr} = {4{paddr}};
    assign {s0_pwdata, s1_pwdata, s2_pwdata, s3_pwdata} = {4{pwdata}};
    assign {s0_pstrb, s1_pstrb, s2_pstrb, s3_pstrb} = {4{pstrb}};
    assign {s0_pprot, s1_pprot, s2_pprot, s3_pprot} = {4{pprot}};
endmodule
