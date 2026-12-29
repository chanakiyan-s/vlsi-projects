// One-hot to binary index with plain OR gates (no priority chain is needed,
// because at most one input bit is high). All-zero input gives 0.
module onehot_to_bin #(
    parameter N     = 4,
    parameter IDX_W = (N > 1) ? $clog2(N) : 1
) (
    input  wire [N-1:0]     onehot,
    output reg  [IDX_W-1:0] idx
);
    integer i;
    always @* begin
        idx = {IDX_W{1'b0}};
        for (i = 0; i < N; i = i + 1)
            if (onehot[i]) idx = idx | i[IDX_W-1:0];
    end
endmodule
