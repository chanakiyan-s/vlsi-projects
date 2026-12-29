// Survivor memory, register-exchange style. Every state keeps the last D bits
// of its own best path. At each step a state copies the list of the state it
// came from and adds its newest bit. Simple and quick, but all D x 2^(K-1)
// flip-flops may switch on every step.
// Delay: the bit of step t is on out_bit after step t + D.
module smu_register_exchange #(
    parameter K = 7,
    parameter D = 64
) (
    input  wire                clk,
    input  wire                en,
    input  wire [2**(K-1)-1:0] dec,
    input  wire [K-2:0]        best,
    output reg                 out_bit
);
    localparam NS = 2**(K-1);
    reg  [D-1:0] path [0:NS-1];
    reg  [K-2:0] best_q;
    integer s;
    always @(posedge clk)
        if (en) begin
            for (s = 0; s < NS; s = s + 1)
                path[s] <= {path[{dec[s], (K-2)'(s >> 1)}][D-2:0], s[0]};
            best_q  <= best;
            out_bit <= path[best_q][D-1];
        end
endmodule
