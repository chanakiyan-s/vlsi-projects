`timescale 1ns/1ps
// =============================================================================
// State and timing of one bank
// Three down-counters answer "which command may this bank take now?". A command
// in cycle t that needs N clocks loads N-1, so the counter reads 0 in cycle t+N.
// A counter is only ever raised, never lowered: the longest rule wins.
// =============================================================================
module sdram_bank #(
    parameter ROW_W    = 13,
    parameter BL       = 4,
    parameter AUTO_PRE = 0,                 // 1: every RD/WR closes the row by itself
    parameter T_RCD    = 2,                 // all times in clock cycles
    parameter T_RP     = 2,
    parameter T_RAS    = 5,
    parameter T_RC     = 7,
    parameter T_RFC    = 7,
    parameter T_WR     = 2
)(
    input  wire             clk,
    input  wire             rst_n,
    input  wire             act,            // commands sent to this bank now
    input  wire             rd,
    input  wire             wr,
    input  wire             pre,
    input  wire             refresh,
    input  wire [ROW_W-1:0] row_in,
    output reg              open,
    output reg  [ROW_W-1:0] row,
    output wire             act_ok,         // rules allow ACTIVATE or REFRESH
    output wire             rd_ok,
    output wire             wr_ok,
    output wire             pre_ok
);
    localparam CW = 6;
    localparam RD_PRE = BL;                 // READ  -> PRECHARGE without cutting the burst
    localparam WR_PRE = BL - 1 + T_WR;      // WRITE -> PRECHARGE after the last word is stored
    localparam [31:0] L_RCD = T_RCD - 1, L_RP = T_RP - 1, L_RAS = T_RAS - 1, L_RC = T_RC - 1, L_RFC = T_RFC - 1;
    localparam [31:0] L_RDP = RD_PRE - 1, L_WRP = WR_PRE - 1;
    localparam [31:0] L_RDA = RD_PRE + T_RP - 1, L_WRA = WR_PRE + T_RP - 1;
    localparam [31:0] N_RDP = RD_PRE, N_WRP = WR_PRE;

    reg [CW-1:0] c_act, c_rw, c_pre;        // clocks until ACTIVATE, READ/WRITE, PRECHARGE

    function [CW-1:0] dec(input [CW-1:0] c);
        dec = (c == 0) ? c : c - 1'b1;
    endfunction
    function [CW-1:0] max(input [CW-1:0] a, input [CW-1:0] b);
        max = (a > b) ? a : b;
    endfunction

    assign act_ok = (c_act == 0);
    assign pre_ok = (c_pre == 0);
    // With auto precharge the chip closes the row right after the burst, so the
    // READ or WRITE itself must wait until tRAS will be over by then.
    assign rd_ok = open && (c_rw == 0) && (AUTO_PRE == 0 || c_pre <= N_RDP[CW-1:0]);
    assign wr_ok = open && (c_rw == 0) && (AUTO_PRE == 0 || c_pre <= N_WRP[CW-1:0]);

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            open <= 1'b0;  c_act <= 0;  c_rw <= 0;  c_pre <= 0;
        end else begin
            c_act <= dec(c_act);
            c_rw  <= dec(c_rw);
            c_pre <= dec(c_pre);
            if (act) begin
                open  <= 1'b1;
                c_act <= max(dec(c_act), L_RC[CW-1:0]);
                c_rw  <= L_RCD[CW-1:0];
                c_pre <= L_RAS[CW-1:0];
            end
            if (rd) begin
                c_pre <= max(dec(c_pre), L_RDP[CW-1:0]);
                if (AUTO_PRE != 0) begin open <= 1'b0;  c_act <= max(dec(c_act), L_RDA[CW-1:0]); end
            end
            if (wr) begin
                c_pre <= max(dec(c_pre), L_WRP[CW-1:0]);
                if (AUTO_PRE != 0) begin open <= 1'b0;  c_act <= max(dec(c_act), L_WRA[CW-1:0]); end
            end
            if (pre) begin
                open  <= 1'b0;
                c_act <= max(dec(c_act), L_RP[CW-1:0]);
            end
            if (refresh) c_act <= L_RFC[CW-1:0];
        end

    always @(posedge clk) if (act) row <= row_in;
endmodule
