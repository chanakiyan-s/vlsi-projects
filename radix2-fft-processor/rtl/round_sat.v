`timescale 1ns/1ps
// =============================================================================
// Scale, round and saturate (combinational)
// -----------------------------------------------------------------------------
//  x is a signed number with F fraction bits.
//  scale = 0: y = round(x / 2^F)        scale = 1: y = round(x / 2^(F+1))
//  RND = 0 truncate (floor), 1 round half up, 2 round half to even.
//  Results outside the OW-bit range are clamped, and ovf goes high.
//  There is only ONE rounding step, even when scaling is on.
// =============================================================================
module round_sat #(
    parameter IW  = 34,
    parameter F   = 14,
    parameter OW  = 16,
    parameter RND = 2
)(
    input  wire signed [IW-1:0] x,
    input  wire                 scale,
    output wire signed [OW-1:0] y,
    output wire                 ovf
);
    // Make the shift constant: without scaling, double the input first.
    localparam AW = IW + 1;              // aligned width, F+1 fraction bits
    localparam QW = AW - (F + 1);        // integer part
    wire signed [AW-1:0] al = scale ? {x[IW-1], x} : {x, 1'b0};

    wire signed [QW-1:0] fl   = al[AW-1:F+1];   // floor
    wire                 half = al[F];          // first dropped bit
    wire                 rest;                  // OR of the bits below it
    generate
        if (F == 0) begin : g_norest
            assign rest = 1'b0;
        end else begin : g_rest
            assign rest = |al[F-1:0];
        end
    endgenerate

    wire inc = (RND == 0) ? 1'b0 :
               (RND == 1) ? half :
                            (half && (rest || fl[0]));

    wire signed [QW:0] r = {fl[QW-1], fl} + {{QW{1'b0}}, inc};

    // In range when all the bits above the output's sign bit agree with it
    wire [QW-OW+1:0] top = r[QW:OW-1];
    assign ovf = !((&top) || !(|top));
    assign y   = !ovf ? r[OW-1:0] :
                 r[QW] ? {1'b1, {(OW-1){1'b0}}} : {1'b0, {(OW-1){1'b1}}};
endmodule
