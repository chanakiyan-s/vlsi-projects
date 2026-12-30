`timescale 1ns/1ps
// =============================================================================
// APB slave front end: turns bus phases into simple one-cycle strobes
// -----------------------------------------------------------------------------
//  Setup phase  : PSEL = 1, PENABLE = 0 (always one cycle)
//  Access phase : PSEL = 1, PENABLE = 1 (one cycle + WAIT_STATES)
//  The transfer completes on the clock edge where PREADY is also 1. wr_en is
//  high only in that last cycle, so a write happens exactly once however many
//  wait states there are.
// =============================================================================
module apb_slave_if #(
    parameter integer WAIT_STATES = 0        // 0 to 15 extra access cycles
)(
    input  wire        pclk,
    input  wire        presetn,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    input  wire [31:0] pwdata,
    input  wire [3:0]  pstrb,
    output wire [31:0] prdata,
    output wire        pready,
    output wire        pslverr,
    // register side
    input  wire        addr_err,             // address or direction not allowed
    input  wire [31:0] rd_data,
    output wire        wr_en,
    output wire [31:0] wr_data,
    output wire [31:0] wr_mask               // PSTRB expanded to one bit per bit
);
    localparam [3:0] LAST = WAIT_STATES[3:0];

    wire access = psel && penable;
    reg [3:0] wait_cnt;

    always @(posedge pclk or negedge presetn)
        if (!presetn)               wait_cnt <= 4'd0;
        else if (access && !pready) wait_cnt <= wait_cnt + 4'd1;
        else                        wait_cnt <= 4'd0;

    assign pready = access && (wait_cnt == LAST);

    wire done = access && pready;
    assign wr_en   = done &&  pwrite && !addr_err;     // a bad write changes nothing
    assign pslverr = done &&  addr_err;                // valid only in the last cycle
    assign prdata  = (done && !pwrite && !addr_err) ? rd_data : 32'd0;

    assign wr_data = pwdata;
    assign wr_mask = {{8{pstrb[3]}}, {8{pstrb[2]}}, {8{pstrb[1]}}, {8{pstrb[0]}}};
endmodule
