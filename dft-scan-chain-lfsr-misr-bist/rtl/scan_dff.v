// Mux-D scan flip-flop: a 2:1 mux in front of a normal flip-flop.
//   se = 0 : capture the functional data d
//   se = 1 : shift, take the previous cell of the chain from si
module scan_dff (
    input  wire clk,
    input  wire rst_n,
    input  wire d,
    input  wire si,
    input  wire se,
    output reg  q
);
    always @(posedge clk or negedge rst_n)
        if (!rst_n) q <= 1'b0;
        else        q <= se ? si : d;
endmodule
