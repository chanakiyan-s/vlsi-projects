// Single-clock FIFO, first word falls through: rdata shows the oldest entry.
// Writing when full or reading when empty is a mistake of the user and is not
// guarded here. The testbench checks that it never happens.
module sync_fifo #(
    parameter W  = 8,
    parameter AW = 2                    // depth = 2**AW, AW >= 1
)(
    input  wire         clk,
    input  wire         rst_n,
    input  wire         wr,
    input  wire [W-1:0] wdata,
    input  wire         rd,
    output wire [W-1:0] rdata,
    output wire         empty,
    output wire         full,
    output wire [AW:0]  level               // number of entries
);
    reg [W-1:0] mem [0:(1<<AW)-1];
    reg [AW:0]  wp, rp;                 // one extra bit tells full from empty

    assign empty = (wp == rp);
    assign full  = (wp == {~rp[AW], rp[AW-1:0]});
    assign level = wp - rp;
    assign rdata = mem[rp[AW-1:0]];

    always @(posedge clk)
        if (wr) mem[wp[AW-1:0]] <= wdata;

    always @(posedge clk)
        if (!rst_n) begin
            wp <= 0;
            rp <= 0;
        end else begin
            if (wr) wp <= wp + 1'b1;
            if (rd) rp <= rp + 1'b1;
        end
endmodule
