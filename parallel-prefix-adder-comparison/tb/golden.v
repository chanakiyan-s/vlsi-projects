// Specification for the formal proof: the adder written as one plus sign.
// Same ports and same latency as prefix_adder.
module golden #(parameter W = 32, parameter PIPE = 0) (
    input              clk, rst_n, in_valid,
    input      [W-1:0] a, b,
    input              cin, sub,
    output             out_valid,
    output     [W-1:0] sum,
    output             cout, ovf, zero
);
    wire [W-1:0] y = sub ? ~b : b;
    wire [W:0]   u = {1'b0, a} + {1'b0, y} + {{W{1'b0}}, cin};
    // overflow: both inputs have the same sign and the result has the other one
    wire         o = (a[W-1] == y[W-1]) && (u[W-1] != a[W-1]);
    wire [W+2:0] r = {u[W-1:0] == {W{1'b0}}, o, u};
    generate
        if (PIPE == 0) begin : g_comb
            assign {zero, ovf, cout, sum} = r;
            assign out_valid = in_valid;
        end else begin : g_pipe
            reg [(W+3)*PIPE-1:0] d;
            reg [PIPE-1:0]       v;
            integer i;
            always @(posedge clk) begin
                d[W+2:0] <= r;
                for (i = 1; i < PIPE; i = i + 1) d[(W+3)*i +: W+3] <= d[(W+3)*(i-1) +: W+3];
            end
            always @(posedge clk or negedge rst_n)
                if (!rst_n) v <= 0; else v <= (v << 1) | {{(PIPE){1'b0}}, in_valid};
            assign {zero, ovf, cout, sum} = d[(W+3)*(PIPE-1) +: W+3];
            assign out_valid = v[PIPE-1];
        end
    endgenerate
endmodule
