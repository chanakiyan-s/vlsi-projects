`timescale 1ns/1ps
// =============================================================================
// Data path: turns a wide word into a write burst, and a read burst into a word
//   Write: the first word goes out together with the WRITE command.
//   Read:  the first word is captured CL clocks after the chip has seen READ,
//          which is CL+1 clocks after `rd_go`.
// =============================================================================
module sdram_data #(
    parameter DW = 16,
    parameter BL = 4,
    parameter CL = 2
)(
    input  wire               clk,
    input  wire               rst_n,
    input  wire               quiet,        // keep DQM high (during power-up)
    input  wire               wr_go,        // WRITE or READ command goes out now
    input  wire               rd_go,
    input  wire [DW*BL-1:0]   wdata,
    input  wire [DW/8*BL-1:0] wstrb,
    output reg                rsp_valid,
    output wire [DW*BL-1:0]   rsp_rdata,
    output reg  [DW-1:0]      dq_o,
    output reg                dq_oe,
    output reg  [DW/8-1:0]    dqm,
    input  wire [DW-1:0]      dq_i
);
    localparam MW = DW/8;
    localparam [31:0] LAST = BL - 1;

    // ---------------- write burst ----------------
    reg [DW*BL-1:0] wsh;
    reg [MW*BL-1:0] msh;
    reg [2:0]       wcnt;                   // words still to send
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            dq_oe <= 1'b0;  dqm <= {MW{1'b1}};  wcnt <= 3'd0;
        end else if (wr_go) begin
            dq_oe <= 1'b1;  dqm <= ~wstrb[MW-1:0];  wcnt <= LAST[2:0];
        end else if (wcnt != 0) begin
            dqm <= ~msh[MW-1:0];  wcnt <= wcnt - 1'b1;
        end else begin
            dq_oe <= 1'b0;  dqm <= {MW{quiet}};
        end
    always @(posedge clk)
        if (wr_go) begin
            dq_o <= wdata[DW-1:0];  wsh <= wdata >> DW;  msh <= wstrb >> MW;
        end else begin
            dq_o <= wsh[DW-1:0];    wsh <= wsh >> DW;    msh <= msh >> MW;
        end

    // ---------------- read burst ----------------
    reg [CL:0]      pipe;                   // one bit per READ on its way
    reg [2:0]       rcnt;
    reg [DW*BL-1:0] rbuf;
    wire            cap  = pipe[CL] || (rcnt != 0);
    /* verilator lint_off UNUSEDSIGNAL */   // the oldest word drops out
    wire [DW*BL+DW-1:0] shifted = {dq_i, rbuf};
    /* verilator lint_on UNUSEDSIGNAL */
    assign rsp_rdata = rbuf;
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            pipe <= 0;  rcnt <= 3'd0;  rsp_valid <= 1'b0;
        end else begin
            pipe      <= {pipe[CL-1:0], rd_go};
            rsp_valid <= cap && (rcnt == LAST[2:0]);
            if (cap) rcnt <= (rcnt == LAST[2:0]) ? 3'd0 : rcnt + 1'b1;
        end
    always @(posedge clk) if (cap) rbuf <= shifted[DW*BL+DW-1:DW];
endmodule
