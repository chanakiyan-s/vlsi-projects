`timescale 1ns/1ps
// =============================================================================
// Address decoder, answer multiplexer and default slave for one AHB-Lite master.
//
//   0  ROM      0x0000_0000              read only
//   1  RAM      0x2000_0000
//   2  APB      0x0C00_0000 - 0x0FFF_FFFF   PLIC
//               0x4000_0000 - 0x4000_1FFF   UART, timer and GPIO
//   everything else, and writes to the ROM: ERROR from the default slave
// =============================================================================
module ahb_fabric #(parameter ROM_AW = 10, parameter RAM_AW = 14) (     // sizes: 2^AW bytes
    input  wire        hclk, hresetn,
    input  wire [31:0] haddr,
    input  wire [1:0]  htrans,
    input  wire        hwrite,
    output wire [2:0]  hsel,
    input  wire [2:0]  s_ready, s_resp,
    input  wire [31:0] s_rdata0, s_rdata1, s_rdata2,
    output wire        hready, hresp,
    output wire [31:0] hrdata
);
    assign hsel[0] = (haddr[31:ROM_AW] == 0) && !hwrite;
    assign hsel[1] = (haddr[31:28] == 4'h2) && (haddr[27:RAM_AW] == 0);
    assign hsel[2] = (haddr[31:26] == 6'b0000_11) || (haddr[31:13] == 19'h2_0000);
    wire   none    = (hsel == 3'd0);

    // The answer belongs to the address phase of an earlier clock
    reg [2:0] sel_q;
    reg       err1, err2;
    always @(posedge hclk or negedge hresetn)
        if (!hresetn) begin sel_q <= 3'd0; err1 <= 1'b0; err2 <= 1'b0; end
        else begin
            if (hready) sel_q <= htrans[1] ? hsel : 3'd0;
            err1 <= hready && htrans[1] && none;       // first clock:  HRESP = 1, HREADY = 0
            err2 <= err1;                              // second clock: HRESP = 1, HREADY = 1
        end

    assign hready = !err1 && ((sel_q & ~s_ready) == 3'd0);
    assign hresp  = err1 || err2 || ((sel_q & s_resp) != 3'd0);
    assign hrdata = ({32{sel_q[0]}} & s_rdata0) | ({32{sel_q[1]}} & s_rdata1) | ({32{sel_q[2]}} & s_rdata2);
endmodule
