// Integer unit: ALU, branch comparison and jump targets. Purely combinational, one clock.
module alu (
    input  wire [3:0]  op,         // {alternative, funct3}
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [31:0] pc,
    input  wire [31:0] imm,
    output reg  [31:0] y,
    output reg         taken,
    output wire [31:0] br_target,
    output wire [31:0] jalr_target
);
    wire [32:0] diff = {1'b0, a} - {1'b0, b};
    wire ltu = diff[32];
    wire lt  = (a[31] ^ b[31]) ? a[31] : diff[32];
    wire eq  = (a == b);
    wire [31:0] jt = a + imm;
    assign br_target   = pc + imm;
    assign jalr_target = {jt[31:1], 1'b0};

    always @(*) begin
        case (op[2:0])
            3'd0: y = op[3] ? diff[31:0] : a + b;
            3'd1: y = a << b[4:0];
            3'd2: y = {31'd0, lt};
            3'd3: y = {31'd0, ltu};
            3'd4: y = a ^ b;
            3'd5: y = op[3] ? $unsigned($signed(a) >>> b[4:0]) : a >> b[4:0];
            3'd6: y = a | b;
            default: y = a & b;
        endcase
        case (op[2:1])
            2'b00: taken = eq ^ op[0];
            2'b10: taken = lt ^ op[0];
            default: taken = ltu ^ op[0];
        endcase
    end
endmodule
