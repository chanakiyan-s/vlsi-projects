// Shared encodings of the out-of-order core
`ifndef OOO_DEFS_VH
`define OOO_DEFS_VH
// Which unit executes the instruction
`define U_NONE 3'd0   // result (or exception) is already known at dispatch
`define U_ALU  3'd1
`define U_BR   3'd2   // conditional branch
`define U_JALR 3'd3
`define U_MD   3'd4   // multiply or divide
`define U_LOAD 3'd5
`define U_STORE 3'd6
`define U_SYS  3'd7   // CSR access, MRET, FENCE.I: waits until it is alone
// mcause values
`define EXC_IALIGN 4'd0
`define EXC_ILLEGAL 4'd2
`define EXC_BREAK  4'd3
`define EXC_LALIGN 4'd4
`define EXC_SALIGN 4'd6
`define EXC_ECALL  4'd11
`endif
