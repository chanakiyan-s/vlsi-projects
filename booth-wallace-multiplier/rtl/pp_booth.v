// Radix-4 Booth partial products of two signed (W+1)-bit numbers.
// Row i is digit(i) * a, shifted left by 2i. The sum of all rows, modulo 2^(2W),
// is the product. Three details keep the rows short:
//   -x is ~x + 1. The "+1" bit sits in the empty corner of the next row.
//   Sign extension is replaced by an inverted sign bit and constant ones.
//   An odd W needs one more row that holds only the last "+1" bit.
module pp_booth #(
    parameter W  = 16,
    parameter ND = W/2 + 1,         // Booth digits
    parameter NR = ND + (W % 2)     // rows
) (
    input  wire [W:0]          a,
    input  wire [W:0]          b,
    output wire [NR*2*W-1:0]   rows
);
    localparam PW = 2*W;
    wire [W+2:0]  bx = {b[W], b, 1'b0};    // bit -1 is 0, one spare sign bit on top
    wire [ND-1:0] neg;

    genvar i;
    generate
        for (i = 0; i < ND; i = i + 1) begin : g_row
            wire         one, two;
            wire [W+1:0] m;                // digit * a, W+2 bits signed, "+1" missing
            booth_enc u_enc (.t(bx[2*i +: 3]), .one(one), .two(two), .neg(neg[i]));
            assign m = (({(W+2){one}} & {a[W], a}) | ({(W+2){two}} & {a, 1'b0})) ^ {(W+2){neg[i]}};

            wire [PW+W+3:0] wide;          // wide enough for the shift, then cut to 2W bits
            if (i == 0) begin : g_first
                assign wide = {{PW{1'b0}}, ~m[W+1], m[W+1], m[W+1], m[W:0]};
            end else begin : g_next
                assign wide = {{PW{1'b0}}, 1'b1, ~m[W+1], m[W:0], 1'b0} << (2*i - 1)
                            | {{(PW+W+3){1'b0}}, neg[i-1]} << (2*i - 2);
            end
            assign rows[i*PW +: PW] = wide[PW-1:0];
        end
        if (W % 2 == 1) begin : g_last_neg
            assign rows[ND*PW +: PW] = {{(PW-1){1'b0}}, neg[ND-1]} << (2*ND - 2);
        end
    endgenerate
endmodule
