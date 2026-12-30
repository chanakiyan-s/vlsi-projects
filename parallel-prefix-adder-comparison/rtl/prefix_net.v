// Carry network built from prefix cells. One file, six famous shapes.
// In:  g[i], p[i] of single bits. The carry-in is already merged into g[0].
// Out: c[i] = carry OUT of bit i.
//
// The shape is one question: "in level l, which column does bit i join with?"
// The function src() answers it, or returns -1 for "no cell, just a wire".
//   ARCH 3 Sklansky        fewest levels, but one cell drives up to W/2 others
//        4 Kogge-Stone     fewest levels, small fan-out, most cells and wires
//        5 Brent-Kung      fewest cells and wires, almost twice the levels
//        6 Han-Carlson     Kogge-Stone on the odd bits, one more level for the even bits
//        7 Ladner-Fischer  Sklansky on the odd bits, one more level for the even bits
//        8 Knowles         Kogge-Stone where 2^KF neighbours share one long wire
module prefix_net #(
    parameter W    = 32,
    parameter ARCH = 4,
    parameter KF   = 1,
    parameter REG  = 0      // 1 = pipeline register in the middle of the network
) (
    input          clk,
    input  [W-1:0] g, p,
    output [W-1:0] c
);
    localparam L  = $clog2(W);
    localparam NL = (W == 1)                 ? 0 :
                    (ARCH == 5)              ? 2*L - 1 :
                    (ARCH == 6 || ARCH == 7) ? L + 1 : L;
    localparam MID = (NL + 1) / 2;          // the register sits after this many levels

    function integer src(input integer l, input integer i);
        integer s, k, m;
        begin
            s   = 1 << l;
            src = -1;
            case (ARCH)
                3: if ((i >> l) % 2 == 1) src = ((i >> l) << l) - 1;
                4: if (i >= s) src = i - s;
                5: if (l < L) begin                             // going up: groups of 2, 4, 8 ...
                       if ((i + 1) % (2*s) == 0) src = i - s;
                   end else begin                               // coming down: fill the gaps
                       k = 1 << (2*L - 2 - l);
                       if ((i + 1) % (2*k) == k && i >= 2*k) src = i - k;
                   end
                6: if (l == L) begin if (i % 2 == 0 && i > 0) src = i - 1; end
                   else if (i % 2 == 1 && i >= s) src = i - s;
                7: if (l == L) begin if (i % 2 == 0 && i > 0) src = i - 1; end
                   else if (i % 2 == 1 && (i >> l) % 2 == 1) src = ((i >> l) << l) - 1;
                8: if (i >= s) begin
                       m   = (l < KF) ? l : KF;
                       src = ((i >> m) << m) + (1 << m) - 1 - s;
                   end
                default: src = -1;
            endcase
        end
    endfunction

    // lowest bit of the group that column i covers before level l
    function integer low(input integer l, input integer i);
        integer n, j;
        begin
            j = i;
            for (n = l - 1; n >= 0; n = n - 1)
                if (src(n, j) >= 0) j = src(n, j);
            low = j;
        end
    endfunction

    // One pair of wires per column and level, not one wide bus per level: a simulator then
    // wakes up only the cells that really use a bit that changed.
    genvar l, i;
    generate
        for (l = 0; l <= NL; l = l + 1) begin : lv      // lv[l] = after l levels of cells
            for (i = 0; i < W; i = i + 1) begin : col
                wire go, po;                            // generate, propagate of the group so far
                if (l == 0) begin : g_in
                    assign go = g[i];
                    assign po = p[i];
                end else begin : g_level
                    localparam S = src(l - 1, i);
                    wire gn, pn;
                    if (S >= 0) begin : g_cell
                        pg_cell #(.GRAY(low(l - 1, S) == 0)) u (
                            .g_hi(lv[l-1].col[i].go), .p_hi(lv[l-1].col[i].po),
                            .g_lo(lv[l-1].col[S].go), .p_lo(lv[l-1].col[S].po),
                            .g(gn), .p(pn));
                    end else begin : g_wire
                        assign gn = lv[l-1].col[i].go;
                        assign pn = lv[l-1].col[i].po;
                    end
                    if (REG && l == MID) begin : g_reg
                        reg gq, pq;
                        always @(posedge clk) begin gq <= gn; pq <= pn; end
                        assign go = gq;
                        assign po = pq;
                    end else begin : g_comb
                        assign go = gn;
                        assign po = pn;
                    end
                end
            end
        end
        for (i = 0; i < W; i = i + 1) begin : out
            if (REG && NL == 0) begin : g_reg           // 1-bit adder: no middle to cut
                reg cq;
                always @(posedge clk) cq <= lv[NL].col[i].go;
                assign c[i] = cq;
            end else begin : g_comb
                assign c[i] = lv[NL].col[i].go;
            end
        end
    endgenerate
endmodule
