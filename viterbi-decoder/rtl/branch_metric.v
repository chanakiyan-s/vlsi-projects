// Branch metrics: how badly the received soft pair fits each possible pair.
// Soft value 0 = surely 0, all ones = surely 1. An erased bit costs nothing.
module branch_metric #(
    parameter SW = 3
) (
    input  wire [SW-1:0]       a,
    input  wire [SW-1:0]       b,
    input  wire [1:0]          erase,     // {B, A}
    output wire [4*(SW+1)-1:0] bm         // entry {B,A} = cost of that pair
);
    wire [SW-1:0] a0 = erase[0] ? {SW{1'b0}} : a;      // cost if A was 0
    wire [SW-1:0] a1 = erase[0] ? {SW{1'b0}} : ~a;     // cost if A was 1
    wire [SW-1:0] b0 = erase[1] ? {SW{1'b0}} : b;
    wire [SW-1:0] b1 = erase[1] ? {SW{1'b0}} : ~b;
    assign bm = {{1'b0, b1} + {1'b0, a1}, {1'b0, b1} + {1'b0, a0},
                 {1'b0, b0} + {1'b0, a1}, {1'b0, b0} + {1'b0, a0}};
endmodule
