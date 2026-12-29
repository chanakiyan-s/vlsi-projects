`timescale 1ns/1ps
`include "bp_types.vh"
// RV32I instruction -> kind of branch. x1 and x5 are the two link registers. The
// push and pop rules are the return-address-stack hints of the RISC-V manual.
module bp_classify (
    input  wire [31:0] instr,
    output reg  [2:0]  kind
);
    wire [4:0] rd  = instr[11:7];
    wire [4:0] rs1 = instr[19:15];
    wire rd_link   = (rd  == 5'd1) || (rd  == 5'd5);
    wire rs1_link  = (rs1 == 5'd1) || (rs1 == 5'd5);
    wire unused    = &{1'b0, instr[31:20], instr[14:12]};
    always @(*)
        case (instr[6:0])
            7'b1100011: kind = `BP_COND;
            7'b1101111: kind = rd_link ? `BP_CALL : `BP_JUMP;
            7'b1100111:
                if (rd_link) kind = (rs1_link && rs1 != rd) ? `BP_RETCALL : `BP_CALL;
                else         kind = rs1_link ? `BP_RET : `BP_IND;
            default:    kind = `BP_NONE;
        endcase
endmodule
