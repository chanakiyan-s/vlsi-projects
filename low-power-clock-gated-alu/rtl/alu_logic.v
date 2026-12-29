module alu_logic #(parameter W = 32) (
    input  wire [1:0]   op,     // 0 AND, 1 OR, 2 XOR, 3 NOR
    input  wire [W-1:0] a, b,
    output reg  [W-1:0] y
);
    always @(*)
        case (op)
            2'd0:    y = a & b;
            2'd1:    y = a | b;
            2'd2:    y = a ^ b;
            default: y = ~(a | b);
        endcase
endmodule
