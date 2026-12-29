// Small show-ahead FIFO for the flits of one virtual channel.
// The oldest flit is always visible on `front`; `pop` removes it at the clock
// edge. There is no `full` output on purpose: the sender counts credits and
// must never send to a full buffer. A push into a full FIFO is ignored.
module flit_fifo #(
    parameter W     = 34,
    parameter DEPTH = 4
) (
    input  wire         clk,
    input  wire         rst_n,
    input  wire         push,
    input  wire [W-1:0] din,
    input  wire         pop,
    output wire [W-1:0] front,
    output wire         nonempty
);
    localparam AW = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    localparam CW = $clog2(DEPTH + 1);
    localparam [31:0] LAST32 = DEPTH - 1;
    localparam [31:0] FULL32 = DEPTH;

    reg [W-1:0]  mem [0:DEPTH-1];
    reg [AW-1:0] wp, rp;
    reg [CW-1:0] cnt;

    assign nonempty = (cnt != 0);
    assign front    = mem[rp];
    wire do_pop  = pop && nonempty;
    wire do_push = push && (cnt != FULL32[CW-1:0]);

    always @(posedge clk)
        if (do_push) mem[wp] <= din;            // storage needs no reset

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wp <= 0; rp <= 0; cnt <= 0;
        end else begin
            // Explicit wrap, so DEPTH need not be a power of two.
            if (do_push) wp <= (wp == LAST32[AW-1:0]) ? {AW{1'b0}} : wp + 1'b1;
            if (do_pop)  rp <= (rp == LAST32[AW-1:0]) ? {AW{1'b0}} : rp + 1'b1;
            case ({do_push, do_pop})
                2'b10:   cnt <= cnt + 1'b1;
                2'b01:   cnt <= cnt - 1'b1;
                default: cnt <= cnt;
            endcase
        end
    end
endmodule
