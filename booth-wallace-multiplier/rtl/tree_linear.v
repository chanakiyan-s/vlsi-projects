// Slow baseline: adds one row after another, like a classic array multiplier.
// NR rows need NR-2 carry-save adders in a chain.
module tree_linear #(
    parameter NR = 9,       // at least 3
    parameter PW = 32
) (
    input  wire [NR*PW-1:0] rows,
    output wire [PW-1:0]    s, c
);
    genvar i;
    generate
        for (i = 0; i < NR - 2; i = i + 1) begin : g_csa
            wire [PW-1:0] x, y, si, ci;
            if (i == 0) begin : g_first
                assign x = rows[0 +: PW];
                assign y = rows[PW +: PW];
            end else begin : g_next
                assign x = g_csa[i-1].si;
                assign y = g_csa[i-1].ci;
            end
            csa_row #(.N(PW)) u_csa (.x(x), .y(y), .z(rows[(i+2)*PW +: PW]), .s(si), .c(ci));
        end
    endgenerate
    assign s = g_csa[NR-3].si;
    assign c = g_csa[NR-3].ci;
endmodule
