`timescale 1ns/1ps
// =============================================================================
// AHB side of the bridge: takes the address phase, decodes it, asks the APB side
// to run the transfer, and answers in the data phase.
//
// The "slot" registers (a_*) hold the transfer that is in its AHB data phase.
// =============================================================================
module ahb_slave_if #(
    parameter NSLV        = 4,
    parameter SLV_AW      = 12,
    parameter LOW_LATENCY = 0,
    parameter POSTED      = 1
) (
    input  wire            hclk, hresetn,
    input  wire            hsel,
    input  wire [31:0]     haddr,
    input  wire [1:0]      htrans,
    input  wire            hwrite,
    input  wire [2:0]      hsize,
    input  wire [3:0]      hprot,
    input  wire [31:0]     hwdata,
    input  wire            hready,
    output wire            hreadyout,
    output wire            hresp,
    output wire [31:0]     hrdata,
    // request to the APB side: taken on a clock edge with start && can_load
    input  wire            can_load,
    output wire            start,
    output wire [NSLV-1:0] st_sel,
    output wire [31:0]     st_addr,
    output wire            st_write,
    output wire [31:0]     st_wdata,
    output wire [3:0]      st_strb,
    output wire [2:0]      st_prot,
    output wire            st_posted,
    // result from the APB side, valid for one HCLK cycle
    input  wire            fin, fin_err, fin_posted,
    input  wire [31:0]     rdata
);
    localparam LL = (LOW_LATENCY != 0);
    localparam PW = (POSTED != 0);

    // ---------------- address phase: decode and check ----------------
    // An address phase counts only when the whole bus is ready. IDLE and BUSY
    // (htrans[1] = 0) need no transfer.
    wire        accept = hsel && hready && htrans[1];
    wire [3:0]  idx    = haddr[SLV_AW +: 4];
    wire        no_slave   = ({1'b0, idx} >= NSLV[4:0]);
    wire        too_wide   = (hsize > 3'd2);
    wire        misaligned = (hsize == 3'd1 && haddr[0]) || (hsize == 3'd2 && haddr[1:0] != 2'd0);
    wire        bad    = no_slave || too_wide || misaligned;

    reg  [15:0] sel16;
    reg  [3:0]  strb;
    always @* begin
        sel16 = 16'd1 << idx;
        case (hsize[1:0])
            2'd0:    strb = 4'b0001 << haddr[1:0];
            2'd1:    strb = haddr[1] ? 4'b1100 : 4'b0011;
            default: strb = 4'b1111;
        endcase
        if (!hwrite) strb = 4'b0000;          // APB4: PSTRB must be 0 for reads
    end
    // PPROT = {instruction, non-secure, privileged}, HPROT[1:0] = {privileged, data}
    wire [2:0] prot = {~hprot[0], 1'b0, hprot[1]};

    // ---------------- slot: the transfer in its data phase ----------------
    reg            a_valid, a_bad, a_issued, a_write, a_posted;
    reg [NSLV-1:0] a_sel;
    reg [31:0]     a_addr;
    reg [3:0]      a_strb;
    reg [2:0]      a_prot;

    wire req    = a_valid && !a_bad && !a_issued;   // slot still waits for the APB side
    wire issue  = req && can_load;
    // Low latency: a read needs no write data, so it can go to the APB side during
    // its address phase, unless the slot itself uses the APB side in this cycle.
    wire bypass = LL && accept && !hwrite && !bad && !req;

    always @(posedge hclk or negedge hresetn)
        if (!hresetn) begin
            a_valid <= 1'b0; a_bad <= 1'b0; a_issued <= 1'b0; a_write <= 1'b0; a_posted <= 1'b0;
            a_sel <= {NSLV{1'b0}}; a_addr <= 32'd0; a_strb <= 4'd0; a_prot <= 3'd0;
        end else if (accept) begin
            a_valid  <= 1'b1;
            a_bad    <= bad;
            a_issued <= bypass && can_load;
            a_write  <= hwrite;
            a_posted <= PW && hwrite && hprot[2];
            a_sel    <= sel16[NSLV-1:0];
            a_addr   <= {haddr[31:2], 2'b00};
            a_strb   <= strb;
            a_prot   <= prot;
        end else begin
            if (hreadyout) a_valid  <= 1'b0;
            if (issue)     a_issued <= 1'b1;
        end

    // HWDATA is valid for the whole data phase, so it needs no register here.
    assign start     = req || bypass;
    assign st_sel    = req ? a_sel  : sel16[NSLV-1:0];
    // APB slaves may do anything with an unaligned PADDR, so it is always word
    // aligned. PSTRB says which bytes of the word are written.
    assign st_addr   = req ? a_addr : {haddr[31:2], 2'b00};
    assign st_write  = req && a_write;
    assign st_wdata  = hwdata;
    assign st_strb   = req ? a_strb : 4'd0;
    assign st_prot   = req ? a_prot : prot;
    assign st_posted = req && a_posted;

    // ---------------- response ----------------
    wire done_ok  = (issue && a_posted) || (fin && !fin_posted && !fin_err);
    wire done_err = fin && !fin_posted && fin_err;

    // ERROR takes two cycles: first HREADYOUT = 0, then HREADYOUT = 1, with
    // HRESP = 1 in both. The master uses the first one to cancel its next transfer.
    reg r_err1, r_err2;
    always @(posedge hclk or negedge hresetn)
        if (!hresetn) {r_err2, r_err1} <= 2'b00;
        else          {r_err2, r_err1} <= {r_err1, (accept && bad) || done_err};
    assign hresp = r_err1 || r_err2;

    wire [31:0] rd_now = (fin && !fin_posted && !fin_err) ? rdata : 32'd0;

    generate if (LOW_LATENCY != 0) begin : g_fast
        assign hreadyout = !a_valid || done_ok || r_err2;
        assign hrdata    = rd_now;
    end else begin : g_reg
        reg        r_ok;
        reg [31:0] r_data;
        always @(posedge hclk or negedge hresetn)
            if (!hresetn) begin r_ok <= 1'b0; r_data <= 32'd0; end
            else          begin r_ok <= done_ok; r_data <= rd_now; end
        assign hreadyout = !a_valid || r_ok || r_err2;
        assign hrdata    = r_data;
    end endgenerate
endmodule
