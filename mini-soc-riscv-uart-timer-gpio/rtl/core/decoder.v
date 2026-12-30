`timescale 1ns/1ps
`include "rv_defs.vh"
// =============================================================================
// Decoder for RV32I + Zicsr + Zifencei + the machine-mode instructions MRET and WFI.
// It is strict: every encoding that is not a legal instruction raises "illegal", because
// an operating system relies on that trap (for example to emulate a multiply).
// =============================================================================
module decoder (
    input  wire [31:0] instr,
    output reg  [31:0] imm,
    output reg  [3:0]  alu_op,
    output reg         a_pc,         // ALU operand A = PC  (AUIPC)
    output reg         a_zero,       // ALU operand A = 0   (LUI)
    output reg         b_imm,        // ALU operand B = immediate
    output reg         reg_write,
    output reg         load, store, branch, jal, jalr,
    output reg         csr, mret, wfi, fence_i, ecall, ebreak,
    output reg         uses_rs1, uses_rs2,
    output reg         illegal
);
    wire [6:0] op = instr[6:0];
    wire [2:0] f3 = instr[14:12];
    wire [6:0] f7 = instr[31:25];

    wire [31:0] imm_i = {{20{instr[31]}}, instr[31:20]};
    wire [31:0] imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    wire [31:0] imm_b = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
    wire [31:0] imm_u = {instr[31:12], 12'b0};
    wire [31:0] imm_j = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};

    wire f7_zero = (f7 == 7'b0000000);
    wire f7_alt  = (f7 == 7'b0100000);        // SUB and SRA

    reg [3:0] f3_op;
    always @* case (f3)
        3'b000:  f3_op = `ALU_ADD;
        3'b001:  f3_op = `ALU_SLL;
        3'b010:  f3_op = `ALU_SLT;
        3'b011:  f3_op = `ALU_SLTU;
        3'b100:  f3_op = `ALU_XOR;
        3'b101:  f3_op = f7_alt ? `ALU_SRA : `ALU_SRL;
        3'b110:  f3_op = `ALU_OR;
        default: f3_op = `ALU_AND;
    endcase

    always @* begin
        imm = imm_i; alu_op = `ALU_ADD; a_pc = 0; a_zero = 0; b_imm = 1;
        reg_write = 0; load = 0; store = 0; branch = 0; jal = 0; jalr = 0;
        csr = 0; mret = 0; wfi = 0; fence_i = 0; ecall = 0; ebreak = 0;
        uses_rs1 = 0; uses_rs2 = 0; illegal = 0;
        case (op)
            `OP_LUI:    begin imm = imm_u; a_zero = 1; reg_write = 1; end
            `OP_AUIPC:  begin imm = imm_u; a_pc = 1;   reg_write = 1; end
            `OP_JAL:    begin imm = imm_j; jal = 1;    reg_write = 1; end
            `OP_JALR:   begin jalr = 1; reg_write = 1; uses_rs1 = 1; illegal = (f3 != 3'b000); end
            `OP_BRANCH: begin imm = imm_b; branch = 1; uses_rs1 = 1; uses_rs2 = 1;
                              illegal = (f3[2:1] == 2'b01); end
            `OP_LOAD:   begin load = 1; reg_write = 1; uses_rs1 = 1;
                              illegal = (f3 == 3'b011) || (f3[2:1] == 2'b11); end
            `OP_STORE:  begin imm = imm_s; store = 1; uses_rs1 = 1; uses_rs2 = 1;
                              illegal = (f3 > 3'b010); end
            `OP_IMM:    begin alu_op = f3_op; reg_write = 1; uses_rs1 = 1;
                              if (f3 == 3'b001) illegal = !f7_zero;
                              if (f3 == 3'b101) illegal = !f7_zero && !f7_alt; end
            `OP_REG:    begin alu_op = (f3 == 3'b000 && f7_alt) ? `ALU_SUB : f3_op;
                              b_imm = 0; reg_write = 1; uses_rs1 = 1; uses_rs2 = 1;
                              illegal = !(f7_zero || (f7_alt && (f3 == 3'b000 || f3 == 3'b101))); end
            `OP_FENCE:  begin fence_i = (f3 == 3'b001);     // FENCE itself: nothing to do, one
                              illegal = (f3 > 3'b001); end  // hart and all accesses in order
            `OP_SYSTEM:
                if (f3 == 3'b000) case (instr[31:7])
                    25'h0000000: ecall  = 1;
                    25'h0002000: ebreak = 1;
                    25'h0604000: mret   = 1;
                    25'h020a000: wfi    = 1;
                    default:     illegal = 1;
                endcase else begin
                    csr = 1; reg_write = 1; uses_rs1 = !f3[2]; illegal = (f3 == 3'b100);
                end
            default:    illegal = 1;
        endcase
    end
endmodule
