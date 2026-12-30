// RV32IM + Zicsr decoder. Every encoding that is not listed is reported as illegal.
`include "ooo_defs.vh"
module decoder (
    input  wire [31:0] instr,
    input  wire [31:0] pc,
    output reg  [2:0]  unit,
    output reg         wr_rd,      // writes a register (never set for x0)
    output reg         use_rs1,
    output reg         use_rs2,
    output reg  [31:0] imm,
    output reg  [3:0]  alu_op,     // {alternative, funct3}
    output reg         exc,        // exception already known at dispatch
    output reg  [3:0]  cause,
    output reg  [31:0] value,      // result of U_NONE, or mtval when exc = 1
    output reg         is_mret,
    output reg         is_fencei
);
    wire [6:0] op = instr[6:0];
    wire [2:0] f3 = instr[14:12];
    wire [6:0] f7 = instr[31:25];
    wire [31:0] imm_i = {{20{instr[31]}}, instr[31:20]};
    wire [31:0] imm_s = {{20{instr[31]}}, instr[31:25], instr[11:7]};
    wire [31:0] imm_b = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
    wire [31:0] imm_u = {instr[31:12], 12'b0};
    wire [31:0] imm_j = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
    wire [31:0] jtgt  = pc + imm_j;
    reg illegal;

    always @(*) begin
        unit = `U_NONE; wr_rd = 1'b0; use_rs1 = 1'b0; use_rs2 = 1'b0;
        imm = imm_i; alu_op = {1'b0, f3}; exc = 1'b0; cause = 4'd0; value = 32'd0;
        is_mret = 1'b0; is_fencei = 1'b0; illegal = 1'b0;
        case (op)
            7'b0110111: begin wr_rd = 1'b1; value = imm_u; end                    // LUI
            7'b0010111: begin wr_rd = 1'b1; value = pc + imm_u; end               // AUIPC
            7'b1101111: begin                                                    // JAL
                wr_rd = 1'b1; value = pc + 32'd4;
                if (jtgt[1]) begin exc = 1'b1; cause = `EXC_IALIGN; value = jtgt; end
            end
            7'b1100111: begin                                                    // JALR
                unit = `U_JALR; wr_rd = 1'b1; use_rs1 = 1'b1; illegal = (f3 != 3'd0);
            end
            7'b1100011: begin                                                    // branches
                unit = `U_BR; use_rs1 = 1'b1; use_rs2 = 1'b1; imm = imm_b;
                illegal = (f3[2:1] == 2'b01);
            end
            7'b0000011: begin                                                    // loads
                unit = `U_LOAD; wr_rd = 1'b1; use_rs1 = 1'b1;
                illegal = (f3 == 3'd3) | (f3[2:1] == 2'b11);
            end
            7'b0100011: begin                                                    // stores
                unit = `U_STORE; use_rs1 = 1'b1; use_rs2 = 1'b1; imm = imm_s;
                illegal = f3[2] | (f3 == 3'd3);
            end
            7'b0010011: begin                                                    // OP-IMM
                unit = `U_ALU; wr_rd = 1'b1; use_rs1 = 1'b1;
                if (f3 == 3'd1) illegal = (f7 != 7'd0);
                if (f3 == 3'd5) begin
                    illegal = (f7 != 7'd0) & (f7 != 7'h20);
                    alu_op[3] = f7[5];
                end
            end
            7'b0110011: begin                                                    // OP
                wr_rd = 1'b1; use_rs1 = 1'b1; use_rs2 = 1'b1;
                unit = (f7 == 7'd1) ? `U_MD : `U_ALU;
                alu_op[3] = f7[5];
                illegal = !((f7 == 7'd0) | (f7 == 7'd1) |
                            ((f7 == 7'h20) & ((f3 == 3'd0) | (f3 == 3'd5))));
            end
            7'b0001111: begin                                                    // FENCE, FENCE.I
                if (f3 == 3'd1) begin unit = `U_SYS; is_fencei = 1'b1; end
                else illegal = (f3 != 3'd0);
            end
            7'b1110011: begin                                                    // SYSTEM
                if (f3 == 3'd0) begin
                    case (instr)
                        32'h0000_0073: begin exc = 1'b1; cause = `EXC_ECALL; end
                        32'h0010_0073: begin exc = 1'b1; cause = `EXC_BREAK; value = pc; end
                        32'h3020_0073: begin unit = `U_SYS; is_mret = 1'b1; end
                        32'h1050_0073: ;                                         // WFI: does nothing
                        default: illegal = 1'b1;
                    endcase
                end else begin
                    unit = `U_SYS; wr_rd = 1'b1; use_rs1 = ~f3[2]; illegal = (f3 == 3'd4);
                end
            end
            default: illegal = 1'b1;
        endcase
        if (illegal) begin
            unit = `U_NONE; exc = 1'b1; cause = `EXC_ILLEGAL; value = instr;
            use_rs1 = 1'b0; use_rs2 = 1'b0; is_mret = 1'b0; is_fencei = 1'b0;
        end
        if (exc | (instr[11:7] == 5'd0)) wr_rd = 1'b0;
        if (instr[19:15] == 5'd0) use_rs1 = 1'b0;      // x0 is always zero, never wait for it
        if (instr[24:20] == 5'd0) use_rs2 = 1'b0;
    end
endmodule
