// Barrel shifter. One right-shifter does all four operations: a left shift is
// a right shift of the bit-reversed word, reversed back afterwards.
module alu_shift #(parameter W = 32, parameter SW = $clog2(W)) (
    input  wire [1:0]    op,    // 0 SLL, 1 SRL, 2 SRA, 3 ROR
    input  wire [W-1:0]  a,
    input  wire [SW-1:0] sh,
    output wire [W-1:0]  y
);
    wire         left = (op == 2'd0);
    wire [W-1:0] ar, r;
    // upper half: what is shifted in from the left
    wire [W-1:0] fill = (op == 2'd3) ? a : {W{(op == 2'd2) & a[W-1]}};
    reg  [2*W-1:0] t;
    genvar i;
    generate
        for (i = 0; i < W; i = i + 1) begin : g_rev
            assign ar[i] = a[W-1-i];
            assign y[i]  = left ? r[W-1-i] : r[i];
        end
    endgenerate
    // stage k shifts by 2^k when bit k of the amount is set
    integer k;
    always @(*) begin
        t = {fill, left ? ar : a};
        for (k = 0; k < SW; k = k + 1)
            if (sh[k]) t = t >> (1 << k);
    end
    assign r = t[W-1:0];
    wire unused = &{1'b0, t[2*W-1:W]};
endmodule
