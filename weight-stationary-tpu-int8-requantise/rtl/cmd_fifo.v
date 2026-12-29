// Small first-word-fall-through FIFO for layer commands (2^AW entries).
module cmd_fifo #(parameter W = 8, parameter AW = 2) (
    input  wire         clk, rst_n,
    input  wire         in_valid,
    output wire         in_ready,
    input  wire [W-1:0] in_data,
    output wire         out_valid,
    input  wire         out_ready,
    output wire [W-1:0] out_data
);
    reg [W-1:0] mem [0:(1<<AW)-1];
    reg [AW:0]  wp, rp;
    assign in_ready  = (wp != {~rp[AW], rp[AW-1:0]});
    assign out_valid = (wp != rp);
    assign out_data  = mem[rp[AW-1:0]];
    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            wp <= 0;
            rp <= 0;
        end else begin
            if (in_valid && in_ready)   wp <= wp + 1'b1;
            if (out_valid && out_ready) rp <= rp + 1'b1;
        end
    always @(posedge clk) if (in_valid && in_ready) mem[wp[AW-1:0]] <= in_data;
endmodule
