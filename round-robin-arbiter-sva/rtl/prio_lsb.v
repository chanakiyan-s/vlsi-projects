// Fixed-priority picker: keeps only the lowest set bit. Bit 0 always wins.
//   req = 0110_1000   ->   pick = 0000_1000
// req & -req works because -req = ~req + 1: the +1 ripples through the zeros
// below the lowest set bit and stops there.
module prio_lsb #(
    parameter N = 4
) (
    input  wire [N-1:0] req,
    output wire [N-1:0] pick
);
    localparam [N-1:0] ONE = 1;
    assign pick = req & (~req + ONE);
endmodule
