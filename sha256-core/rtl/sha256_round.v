// One round of the SHA-256 compression function (combinational).
//
// The round needs   T1 = (h + K + W) + S1(e) + Ch(e,f,g)
//                   new e = d + T1
//                   new a = T1 + S0(a) + Maj(a,b,c)
// The caller gives h + K + W as two numbers, x and y, whose sum it is.
//
// CSA = 0: plain adders in a chain. T1 is finished before it is used.
// CSA = 1: carry-save adders. T1 stays in two parts (sum and carry), and only
//          the last adder of each result has a carry chain.
module sha256_round #(
    parameter CSA = 0
) (
    input  wire [255:0] s_in,    // {a,b,c,d,e,f,g,h}
    input  wire [31:0]  x,
    input  wire [31:0]  y,
    output wire [255:0] s_out
);
    wire [31:0] a, b, c, d, e, f, g;
    assign {a, b, c, d, e, f, g} = s_in[255:32];

    // Rotations are only wiring
    wire [31:0] sum0 = {a[1:0], a[31:2]} ^ {a[12:0], a[31:13]} ^ {a[21:0], a[31:22]};
    wire [31:0] sum1 = {e[5:0], e[31:6]} ^ {e[10:0], e[31:11]} ^ {e[24:0], e[31:25]};
    wire [31:0] ch   = g ^ (e & (f ^ g));            // e ? f : g
    wire [31:0] maj  = (a & b) | (c & (a | b));      // majority of three

    wire [31:0] new_a, new_e;

    // 3:2 compressor: x + y + z = sum + carry, one full adder deep at any width
    function [31:0] csa_s(input [31:0] p, input [31:0] q, input [31:0] r);
        csa_s = p ^ q ^ r;
    endfunction
    function [31:0] csa_c(input [31:0] p, input [31:0] q, input [31:0] r);
        reg [31:0] m;
        begin
            m     = (p & q) | (r & (p | q));
            csa_c = {m[30:0], 1'b0};
        end
    endfunction

    generate
        if (CSA != 0) begin : g_csa
            // T1 = x + y + sum1 + ch  ->  t1s + t1c
            wire [31:0] p_s = csa_s(x, sum1, ch);
            wire [31:0] p_c = csa_c(x, sum1, ch);
            wire [31:0] t1s = csa_s(p_s, p_c, y);
            wire [31:0] t1c = csa_c(p_s, p_c, y);
            // new e = d + T1
            assign new_e = csa_s(t1s, t1c, d) + csa_c(t1s, t1c, d);
            // new a = T1 + sum0 + maj
            wire [31:0] q_s = csa_s(t1s, sum0, maj);
            wire [31:0] q_c = csa_c(t1s, sum0, maj);
            assign new_a = csa_s(q_s, q_c, t1c) + csa_c(q_s, q_c, t1c);
        end else begin : g_plain
            wire [31:0] t1 = x + y + sum1 + ch;
            wire [31:0] t2 = sum0 + maj;
            assign new_e = d + t1;
            assign new_a = t1 + t2;
        end
    endgenerate

    assign s_out = {new_a, a, b, c, new_e, e, f, g};
endmodule
