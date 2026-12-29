`timescale 1ns/1ps
// =============================================================================
// Complex multiplier, full precision, 2 clocks:  (a + jb) * (c + jd)
// -----------------------------------------------------------------------------
//  MUL3 = 0: four multipliers, two adders
//  MUL3 = 1: three multipliers, five adders (Gauss's trick):
//      k1 = c(a+b)   k2 = a(d-c)   k3 = b(c+d)
//      re = k1 - k3 = ac - bd      im = k1 + k2 = ad + bc
//  Both give identical results (proved in formal/).
//  c + jd is a twiddle factor, |c| and |d| never exceed 1.0 = 2^(BW-2).
// =============================================================================
module cmul #(
    parameter AW   = 17,
    parameter BW   = 16,
    parameter MUL3 = 0
)(
    input  wire                    clk,
    input  wire                    ce,
    input  wire signed [AW-1:0]    a, b,
    input  wire signed [BW-1:0]    c, d,
    output reg  signed [AW+BW:0]   re, im
);
    localparam PW = AW + BW + 1;
    generate
        if (MUL3 == 0) begin : g_mul4
            reg signed [AW+BW-1:0] ac, bd, ad, bc;
            always @(posedge clk) if (ce) begin
                ac <= a * c;  bd <= b * d;
                ad <= a * d;  bc <= b * c;
                re <= {ac[AW+BW-1], ac} - {bd[AW+BW-1], bd};
                im <= {ad[AW+BW-1], ad} + {bc[AW+BW-1], bc};
            end
        end else begin : g_mul3
            wire signed [AW:0] apb = {a[AW-1], a} + {b[AW-1], b};
            wire signed [BW:0] dmc = {d[BW-1], d} - {c[BW-1], c};
            wire signed [BW:0] cpd = {c[BW-1], c} + {d[BW-1], d};
            // Intermediate sums may wrap: the final result fits in PW bits, and
            // two's complement arithmetic is exact modulo 2^PW.
            reg signed [PW-1:0] k1, k2, k3;
            always @(posedge clk) if (ce) begin
                k1 <= c * apb;
                k2 <= a * dmc;
                k3 <= b * cpd;
                re <= k1 - k3;
                im <= k1 + k2;
            end
        end
    endgenerate
endmodule
