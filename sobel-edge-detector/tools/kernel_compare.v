// Only for "make compare": the textbook form of the 3x3 filter, which keeps
// nine pixels and adds them directly, against the separable form of the RTL.
module kernel_direct #(parameter DW = 8) (input wire clk, en, input wire [DW-1:0] t, m, b,
                                          output reg signed [DW+2:0] gx, gy);
    reg signed [DW+2:0] t0, t1, t2, m0, m1, m2, b0, b1, b2;
    always @(posedge clk) if (en) begin
        t2 <= {3'b0, t}; t1 <= t2; t0 <= t1;
        m2 <= {3'b0, m}; m1 <= m2; m0 <= m1;
        b2 <= {3'b0, b}; b1 <= b2; b0 <= b1;
        gx <= (t2 - t0) + ((m2 - m0) <<< 1) + (b2 - b0);
        gy <= (b0 - t0) + ((b1 - t1) <<< 1) + (b2 - t2);
    end
endmodule
module kernel_separable #(parameter DW = 8) (input wire clk, en, input wire [DW-1:0] t, m, b,
                                             output reg signed [DW+2:0] gx, gy);
    reg        [DW+1:0] s0, s1, s2;
    reg signed [DW:0]   d0, d1, d2;
    always @(posedge clk) if (en) begin
        s2 <= {2'b0, t} + {1'b0, m, 1'b0} + {2'b0, b}; s1 <= s2; s0 <= s1;
        d2 <= $signed({1'b0, b}) - $signed({1'b0, t}); d1 <= d2; d0 <= d1;
        gx <= $signed({1'b0, s2}) - $signed({1'b0, s0});
        gy <= $signed({{2{d0[DW]}}, d0}) + $signed({d1[DW], d1, 1'b0}) + $signed({{2{d2[DW]}}, d2});
    end
endmodule
