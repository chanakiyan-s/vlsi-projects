// First-word-fall-through FIFO. It has no "full" output: the credits in
// conv_seq guarantee that a write always finds room.
module out_fifo #(
    parameter D = 32
) (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       wr,
    input  wire [7:0] din,
    output wire       valid,
    input  wire       ready,
    output wire [7:0] dout
);
    localparam A = $clog2(D);
    reg [7:0] mem [0:D-1];
    reg [A:0] wp, rp;

    assign valid = (wp != rp);
    assign dout  = mem[rp[A-1:0]];

    always @(posedge clk or negedge rst_n)
        if (!rst_n) begin
            wp <= 0; rp <= 0;
        end else begin
            if (wr)             wp <= wp + 1'b1;
            if (valid && ready) rp <= rp + 1'b1;
        end

    always @(posedge clk) if (wr) mem[wp[A-1:0]] <= din;
endmodule
