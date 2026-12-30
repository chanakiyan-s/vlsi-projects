// Prefix cell: joins two neighbouring groups of bits into one bigger group.
//   g = 1: the group creates a carry by itself
//   p = 1: the group passes an incoming carry through
// GRAY = 1: the joined group reaches bit 0, nothing can come in below it, so p is not needed.
module pg_cell #(parameter GRAY = 0) (
    input  g_hi, p_hi,      // upper group
    input  g_lo, p_lo,      // lower group
    output g, p
);
    assign g = g_hi | (p_hi & g_lo);
    generate
        if (GRAY) begin : g_gray
            wire unused = p_lo;
            assign p = 1'b0;
        end else begin : g_black
            assign p = p_hi & p_lo;
        end
    endgenerate
endmodule
