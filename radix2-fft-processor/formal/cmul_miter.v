// The 3-multiplier and 4-multiplier versions side by side.
module cmul_miter #(parameter AW = 5, parameter BW = 5)(
    input wire clk, ce,
    input wire signed [AW-1:0] a, b,
    input wire signed [BW-1:0] c, d
);
    wire signed [AW+BW:0] r3, i3, r4, i4;
    cmul #(.AW(AW), .BW(BW), .MUL3(0)) u4 (.clk(clk), .ce(ce), .a(a), .b(b), .c(c), .d(d), .re(r4), .im(i4));
    cmul #(.AW(AW), .BW(BW), .MUL3(1)) u3 (.clk(clk), .ce(ce), .a(a), .b(b), .c(c), .d(d), .re(r3), .im(i3));
    // Two clocks with ce after start-up, the results come from known operands
    reg [1:0] n = 0;
    always @(posedge clk) if (ce && !n[1]) n <= n + 1'b1;
    always @(*) if (n[1]) begin
        assert (r3 == r4);
        assert (i3 == i4);
    end
endmodule
