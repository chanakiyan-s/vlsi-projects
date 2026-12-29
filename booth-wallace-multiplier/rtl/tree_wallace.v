// Wallace tree: at every level, all rows are taken in groups of three and each
// group becomes two rows. One or two left-over rows pass through. The number of
// rows shrinks by about 2/3 per level, so the depth grows with log(NR).
module tree_wallace #(
    parameter NR = 9,       // at least 3
    parameter PW = 32
) (
    input  wire [NR*PW-1:0] rows,
    output wire [PW-1:0]    s, c
);
    function integer rows_at;           // number of rows that enter level l
        input integer l;
        integer k;
        begin
            rows_at = NR;
            for (k = 0; k < l; k = k + 1) rows_at = 2*(rows_at/3) + rows_at % 3;
        end
    endfunction

    function integer levels;
        input integer unused;
        integer n;
        begin
            levels = 0;
            for (n = NR; n > 2; n = 2*(n/3) + n % 3) levels = levels + 1;
        end
    endfunction

    localparam LV = levels(0);
    genvar l, g;
    generate
        for (l = 0; l < LV; l = l + 1) begin : g_lv
            localparam NI = rows_at(l);
            localparam NG = NI / 3;
            localparam NO = 2*NG + NI % 3;
            wire [NI*PW-1:0] in;
            wire [NO*PW-1:0] out;
            if (l == 0) begin : g_first assign in = rows;            end
            else        begin : g_next  assign in = g_lv[l-1].out;   end
            for (g = 0; g < NG; g = g + 1) begin : g_csa
                csa_row #(.N(PW)) u_csa (
                    .x(in[(3*g)*PW +: PW]), .y(in[(3*g+1)*PW +: PW]), .z(in[(3*g+2)*PW +: PW]),
                    .s(out[(2*g)*PW +: PW]), .c(out[(2*g+1)*PW +: PW]));
            end
            if (NI % 3 != 0) begin : g_pass
                assign out[2*NG*PW +: (NI%3)*PW] = in[3*NG*PW +: (NI%3)*PW];
            end
        end
    endgenerate
    assign s = g_lv[LV-1].out[0 +: PW];
    assign c = g_lv[LV-1].out[PW +: PW];
endmodule
