// Plain partial products (Baugh-Wooley) of two signed (W+1)-bit numbers: one row
// for each multiplier bit. Bits with a negative weight are inverted, and a single
// constant 1 in column W+1 repairs the sum. The sum of all rows, modulo 2^(2W),
// is the product.
module pp_and #(
    parameter W = 16
) (
    input  wire [W:0]             a,
    input  wire [W:0]             b,
    output wire [(W+1)*2*W-1:0]   rows
);
    localparam PW = 2*W;
    genvar i;
    generate
        for (i = 0; i <= W; i = i + 1) begin : g_row
            wire [PW+W:0] wide;
            if (i < W) begin : g_mid
                assign wide = {{(PW){1'b0}}, ~(a[W] & b[i]), a[W-1:0] & {W{b[i]}}} << i;
            end else begin : g_top
                assign wide = {{(PW+1){1'b0}}, ~(a[W-1:0] & {W{b[W]}})} << W;
            end
            if (i == 0) begin : g_one
                assign rows[i*PW +: PW] = wide[PW-1:0] | ({{(PW-1){1'b0}}, 1'b1} << (W+1));
            end else begin : g_plain
                assign rows[i*PW +: PW] = wide[PW-1:0];
            end
        end
    endgenerate
endmodule
