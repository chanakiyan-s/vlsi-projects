`timescale 1ns/1ps
// =============================================================================
// AXI4-Lite slave register file, 16 x 32 bits
// -----------------------------------------------------------------------------
//   offset 0x00        ID       read-only constant
//   offset 0x04        STATUS   read-only, driven by hardware (hw_status)
//   offset 0x08-0x3C   R2-R15   read/write, byte strobes supported
//   0x40 and above     not mapped
//  * Write to a read-only or unmapped address: SLVERR, nothing changes.
//  * Read of an unmapped address: SLVERR, data = 0.
//  * AW and W may arrive in any order. Each has a one-entry holding register.
//  * Every output comes from a flop, so no combinational path crosses the bus.
// =============================================================================
module axil_regfile #(
    parameter        AW     = 8,
    parameter [31:0] ID_VAL = 32'hC0DE_0001
)(
    input  wire          aclk,
    input  wire          aresetn,
    // write address channel
    input  wire [AW-1:0] s_awaddr,
    input  wire          s_awvalid,
    output wire          s_awready,
    // write data channel
    input  wire [31:0]   s_wdata,
    input  wire [3:0]    s_wstrb,
    input  wire          s_wvalid,
    output wire          s_wready,
    // write response channel
    output reg  [1:0]    s_bresp,
    output reg           s_bvalid,
    input  wire          s_bready,
    // read address channel
    input  wire [AW-1:0] s_araddr,
    input  wire          s_arvalid,
    output wire          s_arready,
    // read data channel
    output reg  [31:0]   s_rdata,
    output reg  [1:0]    s_rresp,
    output reg           s_rvalid,
    input  wire          s_rready,
    // hardware side
    input  wire [31:0]   hw_status,
    output wire [31:0]   ctrl_out        // R2, for example a control register
);
    localparam [1:0] OKAY = 2'b00, SLVERR = 2'b10;

    reg [31:0] regs [2:15];
    assign ctrl_out = regs[2];

    // ------------------------------------------------------------------ write
    reg          run;                    // low in reset, keeps READY low
    reg          aw_full, w_full;
    reg [AW-1:2] aw_q;
    reg [31:0]   wd_q;
    reg [3:0]    ws_q;

    assign s_awready = run && !aw_full;
    assign s_wready  = run && !w_full;

    wire commit   = aw_full && w_full && !s_bvalid;
    wire wr_ok    = (aw_q[AW-1:6] == 0) && (aw_q[5:2] >= 4'd2);

    integer i, b;
    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            run <= 1'b0; aw_full <= 1'b0; w_full <= 1'b0;
            aw_q <= 0; wd_q <= 0; ws_q <= 0;
            s_bvalid <= 1'b0; s_bresp <= OKAY;
            for (i = 2; i < 16; i = i + 1) regs[i] <= 32'd0;
        end else begin
            run <= 1'b1;
            if (s_awvalid && s_awready) begin aw_full <= 1'b1; aw_q <= s_awaddr[AW-1:2]; end
            if (s_wvalid  && s_wready)  begin w_full  <= 1'b1; wd_q <= s_wdata; ws_q <= s_wstrb; end
            if (s_bvalid  && s_bready)  s_bvalid <= 1'b0;

            if (commit) begin            // both halves are here
                aw_full  <= 1'b0;
                w_full   <= 1'b0;
                s_bvalid <= 1'b1;
                s_bresp  <= wr_ok ? OKAY : SLVERR;
                if (wr_ok)
                    for (b = 0; b < 4; b = b + 1)
                        if (ws_q[b]) regs[aw_q[5:2]][8*b +: 8] <= wd_q[8*b +: 8];
            end
        end
    end

    // ------------------------------------------------------------------- read
    assign s_arready = run && !s_rvalid;

    always @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            s_rvalid <= 1'b0; s_rdata <= 32'd0; s_rresp <= OKAY;
        end else if (s_arvalid && s_arready) begin
            s_rvalid <= 1'b1;
            s_rresp  <= OKAY;
            if (s_araddr[AW-1:6] != 0) begin
                s_rdata <= 32'd0;
                s_rresp <= SLVERR;
            end else case (s_araddr[5:2])
                4'd0:    s_rdata <= ID_VAL;
                4'd1:    s_rdata <= hw_status;
                default: s_rdata <= regs[s_araddr[5:2]];
            endcase
        end else if (s_rready) begin
            s_rvalid <= 1'b0;
        end
    end
endmodule
