// Formal equivalence: the same free inputs drive two arbiters and the outputs
// must be equal in every clock, forever.
//   PAIR 0: mask architecture  ==  rotate architecture
//   PAIR 1: mask architecture  ==  weighted arbiter with all weights 0 or 1
module f_equiv #(
    parameter PAIR = 0,
    parameter N    = 4,
    parameter LOCK = 1
) (
    input wire         clk,
    input wire         rst_in,
    input wire [N-1:0] req,
    input wire         accept,
    input wire [N-1:0] w1
);
    localparam IDX_W = (N > 1) ? $clog2(N) : 1;
    reg started = 1'b0;
    always @(posedge clk) started <= 1'b1;
    wire rst_n = started && !rst_in;

    wire [N-1:0]     ga, gb;
    wire [IDX_W-1:0] ia, ib;
    wire             va, vb;
    rr_arbiter #(.N(N), .LOCK(LOCK)) a (.clk(clk), .rst_n(rst_n), .req(req),
        .accept(accept), .gnt(ga), .gnt_idx(ia), .gnt_valid(va));
    generate
        if (PAIR == 0)
            rr_arbiter_rotate #(.N(N), .LOCK(LOCK)) b (.clk(clk), .rst_n(rst_n), .req(req),
                .accept(accept), .gnt(gb), .gnt_idx(ib), .gnt_valid(vb));
        else begin : g
            wire [2*N-1:0] weight;
            genvar i;
            for (i = 0; i < N; i = i + 1) begin : w
                assign weight[2*i +: 2] = {1'b0, w1[i]};
            end
            wrr_arbiter #(.N(N), .W(2), .LOCK(LOCK)) b (.clk(clk), .rst_n(rst_n), .weight(weight),
                .req(req), .accept(accept), .gnt(gb), .gnt_idx(ib), .gnt_valid(vb));
        end
    endgenerate
    always @* if (rst_n) assert (ga == gb && ia == ib && va == vb);
endmodule
