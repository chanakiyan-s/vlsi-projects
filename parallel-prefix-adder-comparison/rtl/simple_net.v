// The three classic carry networks, for comparison. Same ports as prefix_net.
//   ARCH 0 ripple        every carry waits for the one before it
//        1 carry-skip    blocks of B bits. A carry may jump over a block that only passes it on
//        2 carry-select  blocks of B bits. Each works out both answers, the real carry picks one
module simple_net #(
    parameter W    = 32,
    parameter ARCH = 0,
    parameter B    = 4,
    parameter REG  = 0      // 1 = register at the output of the network
) (
    input          clk,
    input  [W-1:0] g, p,
    output [W-1:0] c
);
    localparam BS = (ARCH == 0) ? W : B;            // ripple is one single block
    localparam NB = (W + BS - 1) / BS;

    wire [W-1:0] n;                                 // carries before the optional register

    genvar k;
    generate
        for (k = 0; k < NB; k = k + 1) begin : blk
            localparam LO = k * BS;
            localparam N  = (LO + BS > W) ? W - LO : BS;    // the last block may be shorter
            wire [N-1:0] bg = g[LO +: N], bp = p[LO +: N];
            wire         co;                                // carry out of this block

            // a short ripple chain that starts with the carry x
            function [N-1:0] ripple(input [N-1:0] fg, fp, input x);
                integer i;
                reg     r;
                begin
                    r = x;
                    for (i = 0; i < N; i = i + 1) begin
                        r         = fg[i] | (fp[i] & r);
                        ripple[i] = r;
                    end
                end
            endfunction

            wire [N-1:0] c0 = ripple(bg, bp, 1'b0);         // carries if nothing comes in
            if (k == 0) begin : g_ripple                    // the real carry-in is inside g[0]
                assign n[LO +: N] = c0;
                assign co         = c0[N-1];
            end else if (ARCH == 1) begin : g_skip
                assign n[LO +: N] = ripple(bg, bp, blk[k-1].co);
                assign co         = c0[N-1] | ((&bp) & blk[k-1].co);        // the skip path
            end else begin : g_select
                wire [N-1:0] c1 = ripple(bg, bp, 1'b1);     // carries if a 1 comes in
                assign n[LO +: N] = blk[k-1].co ? c1 : c0;
                assign co         = blk[k-1].co ? c1[N-1] : c0[N-1];
            end
        end
        if (REG) begin : g_reg
            reg [W-1:0] q;
            always @(posedge clk) q <= n;
            assign c = q;
        end else begin : g_comb
            assign c = n;
        end
    endgenerate
endmodule
