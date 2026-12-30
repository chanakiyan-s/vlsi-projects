`timescale 1ns/1ps
// =============================================================================
// AHB-Lite to APB4 bridge
//
//   AHB side : one 32-bit AHB-Lite slave port (pipelined address/data phases)
//   APB side : NSLV APB4 slaves, each with a window of 2^SLV_AW bytes
//
// LOW_LATENCY = 0 : every output comes from flip-flops, no input-to-output path
// LOW_LATENCY = 1 : reads start one clock earlier and the APB answer goes
//                   straight to the AHB bus (fewer wait states, longer paths)
// POSTED      = 1 : a write marked bufferable (HPROT[2]) is answered as soon as
//                   the APB stage has taken it. A late error is reported on
//                   bwerr, because the AHB transfer is already over.
// TIMEOUT     > 0 : give up on a slave after TIMEOUT access cycles without PREADY
//
// PCLK runs at HCLK or an integer fraction of it. pclken is high in the last
// HCLK cycle before each rising edge of PCLK. Tie it to 1 if both are equal.
// =============================================================================
module ahb_apb_bridge #(
    parameter NSLV        = 4,      // 1 to 16
    parameter SLV_AW      = 12,     // 4 KB per slave
    parameter LOW_LATENCY = 0,
    parameter POSTED      = 1,
    parameter TIMEOUT     = 0       // 0 = wait for ever
) (
    input  wire               hclk,
    input  wire               hresetn,
    input  wire               pclken,
    // AHB-Lite slave port
    input  wire               hsel,
    input  wire [31:0]        haddr,
    input  wire [1:0]         htrans,
    input  wire               hwrite,
    input  wire [2:0]         hsize,
    input  wire [3:0]         hprot,
    input  wire [31:0]        hwdata,
    input  wire               hready,      // the bus-wide HREADY
    output wire               hreadyout,   // this slave's own HREADY
    output wire               hresp,
    output wire [31:0]        hrdata,
    // APB4 master port
    output wire [NSLV-1:0]    psel,
    output wire               penable,
    output wire [31:0]        paddr,
    output wire               pwrite,
    output wire [31:0]        pwdata,
    output wire [3:0]         pstrb,
    output wire [2:0]         pprot,
    input  wire [NSLV-1:0]    pready,
    input  wire [32*NSLV-1:0] prdata,
    input  wire [NSLV-1:0]    pslverr,
    // error report for posted writes
    output wire               bwerr,       // sticky
    output wire [31:0]        bwerr_addr,  // address of the first failed write
    input  wire               bwerr_clr
);
    wire            can_load, start;
    wire [NSLV-1:0] st_sel;
    wire [31:0]     st_addr, st_wdata, rdata;
    wire            st_write, st_posted, fin, fin_err, fin_posted;
    wire [3:0]      st_strb;
    wire [2:0]      st_prot;

    ahb_slave_if #(.NSLV(NSLV), .SLV_AW(SLV_AW), .LOW_LATENCY(LOW_LATENCY), .POSTED(POSTED)) u_ahb (
        .hclk(hclk), .hresetn(hresetn),
        .hsel(hsel), .haddr(haddr), .htrans(htrans), .hwrite(hwrite), .hsize(hsize),
        .hprot(hprot), .hwdata(hwdata), .hready(hready),
        .hreadyout(hreadyout), .hresp(hresp), .hrdata(hrdata),
        .can_load(can_load), .start(start), .st_sel(st_sel), .st_addr(st_addr),
        .st_write(st_write), .st_wdata(st_wdata), .st_strb(st_strb), .st_prot(st_prot),
        .st_posted(st_posted),
        .fin(fin), .fin_err(fin_err), .fin_posted(fin_posted), .rdata(rdata));

    apb_master_if #(.NSLV(NSLV), .TIMEOUT(TIMEOUT)) u_apb (
        .hclk(hclk), .hresetn(hresetn), .pclken(pclken),
        .can_load(can_load), .start(start), .st_sel(st_sel), .st_addr(st_addr),
        .st_write(st_write), .st_wdata(st_wdata), .st_strb(st_strb), .st_prot(st_prot),
        .st_posted(st_posted),
        .fin(fin), .fin_err(fin_err), .fin_posted(fin_posted), .rdata(rdata),
        .psel(psel), .penable(penable), .paddr(paddr), .pwrite(pwrite), .pwdata(pwdata),
        .pstrb(pstrb), .pprot(pprot), .pready(pready), .prdata(prdata), .pslverr(pslverr),
        .bwerr(bwerr), .bwerr_addr(bwerr_addr), .bwerr_clr(bwerr_clr));
endmodule
