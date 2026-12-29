// Round-robin arbiter. The grant is combinational. When `advance` is high the
// winner becomes the last choice for next time; otherwise priority is kept,
// so a requester that won here but lost a later stage does not lose its turn.
module rr_arb #(
    parameter N = 5
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire [N-1:0] req,
    input  wire         advance,
    output wire [N-1:0] gnt
);
    localparam [N-1:0] ONE = 1;
    reg  [N-1:0] mask;                       // 1 = above the last winner
    wire [N-1:0] hi  = req & mask;
    wire [N-1:0] sel = (|hi) ? hi : req;     // nobody above? wrap around
    assign gnt = sel & (~sel + ONE);         // lowest set bit

    always @(posedge clk or negedge rst_n)
        if (!rst_n)                 mask <= {N{1'b1}};
        else if (advance && (|gnt)) mask <= ~(gnt | (gnt - ONE));
endmodule
