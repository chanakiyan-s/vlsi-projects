// Carry-save adder: turns three numbers into two in one full-adder delay, whatever
// the width. No carry travels sideways. x + y + z = s + c, modulo 2^N
module csa_row #(
    parameter N = 32
) (
    input  wire [N-1:0] x, y, z,
    output wire [N-1:0] s, c
);
    wire [N-1:0] k;
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : g_bit
            full_adder u_fa (.x(x[i]), .y(y[i]), .z(z[i]), .s(s[i]), .c(k[i]));
        end
    endgenerate
    assign c = {k[N-2:0], 1'b0};
endmodule
