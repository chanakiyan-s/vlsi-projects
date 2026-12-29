// Small first-in first-out queue made of registers. dout shows the oldest entry
// without a read request ("show-ahead"). The user must never write when full.
`timescale 1ns/1ps
module sync_fifo #(
    parameter W  = 8,
    parameter AW = 2                 // 2^AW entries
)(
    input  wire         clk,
    input  wire         rst_n,
    input  wire         wr,
    input  wire [W-1:0] din,
    input  wire         rd,
    output wire [W-1:0] dout,
    output wire         empty,
    output wire         full,
    output wire [AW:0]  count
);
    reg [W-1:0] mem [0:(1<<AW)-1];
    reg [AW:0]  wp, rp;              // one extra bit tells full from empty

    assign empty = (wp == rp);
    assign full  = (wp == {~rp[AW], rp[AW-1:0]});
    assign count = wp - rp;
    assign dout  = mem[rp[AW-1:0]];

    always @(posedge clk)
        if (!rst_n) begin
            wp <= 0;
            rp <= 0;
        end else begin
            if (wr) wp <= wp + 1'b1;
            if (rd) rp <= rp + 1'b1;
        end

    always @(posedge clk)
        if (wr) mem[wp[AW-1:0]] <= din;

`ifdef FORMAL
    always @(posedge clk) if (rst_n) begin
        a_no_overflow:  assert (!(wr && full));
        a_no_underflow: assert (!(rd && empty));
    end
`endif
endmodule
