`timescale 1ns/1ps
// =============================================================================
// AHB-Lite RAM without wait states, plus a second port for instruction fetches.
//
// The problem: AHB sends the write data one clock after the address. In that clock the next
// transfer may already be a read, and the memory port can do only one of the two.
// The solution: the write waits in a one-entry buffer until the port is free, and reads
// take the bytes from the buffer if it holds a newer version.
//
// The buffer is always empty when the next write needs it: a write follows only after its
// own address phase, and in that clock no read uses the port, so the buffer is emptied.
// =============================================================================
module ahb_ram #(
    parameter WORDS = 4096,
    parameter INIT  = "",
    parameter AW    = $clog2(WORDS)
) (
    input  wire          hclk, hresetn,
    // fetch port
    input  wire [AW-1:0] f_addr,
    output wire [31:0]   f_rdata,
    // AHB-Lite slave port
    input  wire          hsel, hready, hwrite,
    input  wire [1:0]    htrans,
    input  wire [2:0]    hsize,
    input  wire [AW+1:0] haddr,
    input  wire [31:0]   hwdata,
    output wire          hreadyout, hresp,
    output wire [31:0]   hrdata
);
    wire accept = hsel && hready && htrans[1];
    wire rd_now = accept && !hwrite;                    // read address phase: uses the port

    reg  [3:0] strb;
    always @* case (hsize[1:0])
        2'd0:    strb = 4'b0001 << haddr[1:0];
        2'd1:    strb = haddr[1] ? 4'b1100 : 4'b0011;
        default: strb = 4'b1111;
    endcase

    reg          wr_dp;                                 // write in its data phase
    reg [AW-1:0] w_addr;                                // address of that write or of the buffer
    reg [3:0]    w_strb;
    reg          buf_valid;
    reg [31:0]   buf_data;
    reg [3:0]    fwd;                                   // bytes the current read takes from the buffer

    wire         pending = wr_dp || buf_valid;          // never both
    wire [31:0]  q;

    always @(posedge hclk or negedge hresetn)
        if (!hresetn) begin
            wr_dp <= 1'b0; w_addr <= {AW{1'b0}}; w_strb <= 4'd0; buf_valid <= 1'b0; fwd <= 4'd0;
        end else begin
            wr_dp     <= accept && hwrite;
            buf_valid <= pending && rd_now;
            if (accept && hwrite) begin w_addr <= haddr[AW+1:2]; w_strb <= strb; end
            if (rd_now) fwd <= (pending && w_addr == haddr[AW+1:2]) ? w_strb : 4'd0;
        end
    always @(posedge hclk) if (wr_dp) buf_data <= hwdata;

    sram_2p #(.WORDS(WORDS), .INIT(INIT)) u_mem (
        .clk(hclk), .a_addr(f_addr), .a_q(f_rdata),
        .b_en(rd_now || pending), .b_we(rd_now ? 4'd0 : w_strb),
        .b_addr(rd_now ? haddr[AW+1:2] : w_addr), .b_d(wr_dp ? hwdata : buf_data), .b_q(q));

    assign hrdata = {fwd[3] ? buf_data[31:24] : q[31:24], fwd[2] ? buf_data[23:16] : q[23:16],
                     fwd[1] ? buf_data[15:8]  : q[15:8],  fwd[0] ? buf_data[7:0]   : q[7:0]};
    assign hreadyout = 1'b1;
    assign hresp     = 1'b0;
endmodule
