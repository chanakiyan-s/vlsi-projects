// Count leading zeros and count ones.
module alu_count #(
    parameter W = 32                       // 8 to 64
)(
    input  wire [W-1:0] a,
    output wire [W-1:0] clz,
    output wire [W-1:0] ones
);
    // Both counts fit in 8 bits. Counting in 8 bits also avoids slicing the
    // 32-bit parameter W and the integer i, which would give undefined bits at W = 64.
    reg [7:0] n_clz, n_ones;
    integer i;
    always @* begin
        n_clz  = W[7:0];                   // value when a is 0
        n_ones = 8'd0;
        for (i = 0; i < W; i = i + 1) begin
            if (a[i]) n_clz = W[7:0] - 8'd1 - i[7:0];   // the highest 1 wins
            n_ones = n_ones + {7'd0, a[i]};
        end
    end
    wire [W+7:0] clz_x  = {{W{1'b0}}, n_clz};
    wire [W+7:0] ones_x = {{W{1'b0}}, n_ones};
    assign clz  = clz_x[W-1:0];
    assign ones = ones_x[W-1:0];
    wire unused = &{1'b0, clz_x[W+7:W], ones_x[W+7:W]};
endmodule
