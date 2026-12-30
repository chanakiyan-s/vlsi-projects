// Shift and rotate unit: SLL, SRL, SRA, ROR with one right shifter.
// The amount is a full 8-bit number (as in Arm), so amounts of W and more are legal.
// carry = last bit shifted out. The caller ignores carry when the amount is 0.
module alu_shift #(
    parameter W = 32                       // power of two, 8 to 64
)(
    input  wire [W-1:0] a,
    input  wire [7:0]   amt,
    input  wire         left,
    input  wire         arith,
    input  wire         rotate,
    output wire [W-1:0] y,
    output wire         carry
);
    localparam LW = $clog2(W);
    localparam [7:0] WB = W[7:0];

    // A left shift is a right shift between two bit reversals.
    wire [W-1:0] a_rev, x, r_rev;
    wire [W-1:0] r;
    genvar i;
    generate
        for (i = 0; i < W; i = i + 1) begin : g_rev
            assign a_rev[i] = a[W-1-i];
            assign r_rev[i] = r[W-1-i];
        end
    endgenerate
    assign x = left ? a_rev : a;

    wire         fill   = arith & a[W-1];
    wire [W-1:0] upper  = rotate ? x : {W{fill}};
    wire [LW-1:0] sh    = amt[LW-1:0];

    // One extra bit below the operand catches the last bit shifted out.
    wire [2*W:0] wide = {upper, x, 1'b0} >> sh;
    wire         unused = &{1'b0, wide[2*W:W+1]};

    wire at_w   = (amt == WB);             // everything out, last bit is x[W-1]
    wire over_w = (amt >  WB);             // everything out, only fill bits follow
    wire all_out = (at_w | over_w) & ~rotate;

    assign r     = all_out ? {W{fill}} : wide[W:1];
    assign y     = left ? r_rev : r;
    assign carry = rotate ? r[W-1]
                 : at_w   ? x[W-1]
                 : over_w ? fill
                 :          wide[0];
endmodule
