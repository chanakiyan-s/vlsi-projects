`timescale 1ns/1ps
`include "rv_defs.vh"
// Main decoder + immediate generator for RV32IM (from the 5-stage pipeline project,
// extended by the output muldiv)
module decoder (
    input  wire [31:0] instr,
    output reg  [31:0] imm,
    output reg  [3:0]  alu_op,
    output reg         alu_a_pc,     // A operand = PC   (AUIPC, JAL)
    output reg         alu_a_zero,   // A operand = 0    (LUI)
    output reg         alu_b_imm,    // B operand = imm
    output reg         reg_write,
    output reg         mem_read,
    output reg         mem_write,
    output reg  [1:0]  wb_sel,
    output reg         branch,
    output reg         jal,
    output reg         jalr,
    output reg         uses_rs1,
    output reg         uses_rs2,
    output reg         muldiv,       // M extension: result comes from muldiv_unit
    output reg         illegal
);
    wire [6:0] opcode = instr[6:0];
    wire [2:0] f3     = instr[14:12];
    wire       f7b5   = instr[30];

    wire [31:0] imm_i = {{20{instr[31]}}, instr[31:20]};
    wire [31:0] imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    wire [31:0] imm_b = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
    wire [31:0] imm_u = {instr[31:12], 12'b0};
    wire [31:0] imm_j = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

    // funct3 -> ALU op for OP / OP-IMM
    reg [3:0] f3_op;
    always @(*) begin
        case (f3)
            3'b000: f3_op = `ALU_ADD;
            3'b001: f3_op = `ALU_SLL;
            3'b010: f3_op = `ALU_SLT;
            3'b011: f3_op = `ALU_SLTU;
            3'b100: f3_op = `ALU_XOR;
            3'b101: f3_op = f7b5 ? `ALU_SRA : `ALU_SRL;
            3'b110: f3_op = `ALU_OR;
            default:f3_op = `ALU_AND;
        endcase
    end

    always @(*) begin
        imm = 32'b0; alu_op = `ALU_ADD;
        alu_a_pc = 0; alu_a_zero = 0; alu_b_imm = 0;
        reg_write = 0; mem_read = 0; mem_write = 0; wb_sel = `WB_ALU;
        branch = 0; jal = 0; jalr = 0; uses_rs1 = 0; uses_rs2 = 0; muldiv = 0; illegal = 0;
        case (opcode)
            `OP_LUI:   begin imm = imm_u; alu_a_zero = 1; alu_b_imm = 1; reg_write = 1; end
            `OP_AUIPC: begin imm = imm_u; alu_a_pc = 1;   alu_b_imm = 1; reg_write = 1; end
            `OP_JAL:   begin imm = imm_j; jal = 1; reg_write = 1; wb_sel = `WB_PC4; end
            `OP_JALR:  begin imm = imm_i; jalr = 1; reg_write = 1; wb_sel = `WB_PC4; uses_rs1 = 1; end
            `OP_BRANCH:begin imm = imm_b; branch = 1; uses_rs1 = 1; uses_rs2 = 1; end
            `OP_LOAD:  begin imm = imm_i; alu_b_imm = 1; mem_read = 1; reg_write = 1;
                             wb_sel = `WB_MEM; uses_rs1 = 1; end
            `OP_STORE: begin imm = imm_s; alu_b_imm = 1; mem_write = 1; uses_rs1 = 1; uses_rs2 = 1; end
            `OP_IMM:   begin imm = imm_i; alu_b_imm = 1; reg_write = 1; uses_rs1 = 1;
                             alu_op = (f3 == 3'b101) ? (f7b5 ? `ALU_SRA : `ALU_SRL) : f3_op; end
            `OP_REG:   begin reg_write = 1; uses_rs1 = 1; uses_rs2 = 1;
                             alu_op = (f3 == 3'b000 && f7b5) ? `ALU_SUB : f3_op;
                             muldiv = (instr[31:25] == 7'b0000001); end
            `OP_FENCE, `OP_SYSTEM: ; // treated as NOP
            default:   illegal = (instr != 32'b0);
        endcase
    end
endmodule
