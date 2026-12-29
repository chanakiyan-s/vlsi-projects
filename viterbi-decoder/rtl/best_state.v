// Finds the state with the smallest (wrapping) path metric with a compare
// tree. On a tie the lower state number wins.
module best_state #(
    parameter K  = 7,
    parameter MW = 9
) (
    input  wire [MW*2**(K-1)-1:0] pm,
    output wire [K-2:0]           best
);
    localparam NS = 2**(K-1);
    // Heap order: node 1 is the root, nodes NS..2*NS-1 are the leaves, and
    // node i compares its children 2i and 2i+1
    genvar i;
    generate
        for (i = 1; i < 2*NS; i = i + 1) begin : g_node
            wire [MW-1:0] val;
            wire [K-2:0]  idx;
            if (i >= NS) begin : g_leaf
                assign val = pm[(i-NS)*MW +: MW];
                assign idx = (K-1)'(i - NS);
            end else begin : g_cmp
                wire [MW-1:0] d = g_node[2*i+1].val - g_node[2*i].val;
                assign val = d[MW-1] ? g_node[2*i+1].val : g_node[2*i].val;
                assign idx = d[MW-1] ? g_node[2*i+1].idx : g_node[2*i].idx;
            end
        end
    endgenerate
    assign best = g_node[1].idx;
endmodule
