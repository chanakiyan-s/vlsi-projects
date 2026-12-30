// Opcodes, internal ALU operations and trap causes
`ifndef RV_DEFS_VH
`define RV_DEFS_VH

`define OP_LUI     7'b0110111
`define OP_AUIPC   7'b0010111
`define OP_JAL     7'b1101111
`define OP_JALR    7'b1100111
`define OP_BRANCH  7'b1100011
`define OP_LOAD    7'b0000011
`define OP_STORE   7'b0100011
`define OP_IMM     7'b0010011
`define OP_REG     7'b0110011
`define OP_FENCE   7'b0001111
`define OP_SYSTEM  7'b1110011

`define ALU_ADD  4'd0
`define ALU_SUB  4'd1
`define ALU_SLL  4'd2
`define ALU_SLT  4'd3
`define ALU_SLTU 4'd4
`define ALU_XOR  4'd5
`define ALU_SRL  4'd6
`define ALU_SRA  4'd7
`define ALU_OR   4'd8
`define ALU_AND  4'd9

// mcause codes of the exceptions this core can raise
`define EXC_JUMP_ALIGN   4'd0
`define EXC_FETCH_FAULT  4'd1
`define EXC_ILLEGAL      4'd2
`define EXC_BREAK        4'd3
`define EXC_LOAD_ALIGN   4'd4
`define EXC_LOAD_FAULT   4'd5
`define EXC_STORE_ALIGN  4'd6
`define EXC_STORE_FAULT  4'd7
`define EXC_ECALL_M      4'd11
`define IRQ_TIMER        4'd7
`define IRQ_EXT          4'd11

`endif
