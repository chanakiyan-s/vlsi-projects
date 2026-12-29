// One-hot to binary index with plain OR gates (no priority chain is needed,
// because at most one input bit is high). All-zero input gives 0.
//
// Index bit b is the OR of all inputs whose number has bit b set, for example
// for N = 4:  idx[0] = in[1] | in[3],  idx[1] = in[2] | in[3].
// Written with `assign`, not `always @*`: an always block would leave idx at X
// in simulation until the input changes for the first time.
module onehot_to_bin #(
    parameter N     = 4,
    parameter IDX_W = (N > 1) ? $clog2(N) : 1
) (
    input  wire [N-1:0]     onehot,
    output wire [IDX_W-1:0] idx
);
    genvar b, i;
    generate
        for (b = 0; b < IDX_W; b = b + 1) begin : bit_b
            wire [N-1:0] hit;
            for (i = 0; i < N; i = i + 1) begin : in_i
                assign hit[i] = (((i >> b) & 1) != 0) ? onehot[i] : 1'b0;
            end
            assign idx[b] = |hit;
        end
    endgenerate
endmodule
