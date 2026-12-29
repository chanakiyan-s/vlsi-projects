// What kind of control transfer an instruction is. Shared by the RTL and the tests.
`ifndef BP_TYPES_VH
`define BP_TYPES_VH
`define BP_NONE    3'd0   // not a branch or jump
`define BP_COND    3'd1   // conditional branch (BEQ, BNE, ...)
`define BP_JUMP    3'd2   // direct jump without a link (JAL x0)
`define BP_CALL    3'd3   // jump that saves a return address: push
`define BP_RET     3'd4   // return: pop
`define BP_IND     3'd5   // other register-indirect jump (switch table, function pointer tail call)
`define BP_RETCALL 3'd6   // coroutine switch: pop, then push
`endif
