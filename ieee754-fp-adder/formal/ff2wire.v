// Yosys techmap rule: a register becomes a wire (see fp_miter.v)
(* techmap_celltype = "$dff" *)
module ff2wire (input CLK, input [WIDTH-1:0] D, output [WIDTH-1:0] Q);
    parameter WIDTH = 1;
    parameter CLK_POLARITY = 1;
    assign Q = D;
endmodule
