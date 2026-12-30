    // RV32IM instruction encoders
    function [31:0] R(input [6:0] f7, input [4:0] rs2, rs1, input [2:0] f3, input [4:0] rd);
        R = {f7, rs2, rs1, f3, rd, 7'h33}; endfunction
    function [31:0] I(input [31:0] im, input [4:0] rs1, input [2:0] f3, input [4:0] rd);
        I = {im[11:0], rs1, f3, rd, 7'h13}; endfunction
    function [31:0] LD(input [2:0] f3, input [4:0] rd, rs1, input [31:0] im);
        LD = {im[11:0], rs1, f3, rd, 7'h03}; endfunction
    function [31:0] ST(input [2:0] f3, input [4:0] rs2, rs1, input [31:0] im);
        ST = {im[11:5], rs2, rs1, f3, im[4:0], 7'h23}; endfunction
    function [31:0] BR(input [2:0] f3, input [4:0] rs1, rs2, input [31:0] o);
        BR = {o[12], o[10:5], rs2, rs1, f3, o[4:1], o[11], 7'h63}; endfunction
    function [31:0] JAL(input [4:0] rd, input [31:0] o);
        JAL = {o[20], o[10:1], o[11], o[19:12], rd, 7'h6F}; endfunction
    function [31:0] JALR(input [4:0] rd, rs1, input [31:0] im);
        JALR = {im[11:0], rs1, 3'd0, rd, 7'h67}; endfunction
    function [31:0] LUI(input [4:0] rd, input [31:0] v); LUI = {v[31:12], rd, 7'h37}; endfunction
    function [31:0] AUIPC(input [4:0] rd, input [31:0] v); AUIPC = {v[31:12], rd, 7'h17}; endfunction
    function [31:0] CSR(input [2:0] f3, input [4:0] rd, input [11:0] a, input [4:0] rs1);
        CSR = {a, rs1, f3, rd, 7'h73}; endfunction
    function [31:0] ADDI(input [4:0] rd, rs1, input [31:0] im); ADDI = I(im, rs1, 3'd0, rd); endfunction
    function [31:0] ADD(input [4:0] rd, rs1, rs2); ADD = R(7'd0, rs2, rs1, 3'd0, rd); endfunction
    function [31:0] MUL(input [4:0] rd, rs1, rs2); MUL = R(7'd1, rs2, rs1, 3'd0, rd); endfunction
    function [31:0] DIV(input [4:0] rd, rs1, rs2); DIV = R(7'd1, rs2, rs1, 3'd4, rd); endfunction
    localparam [31:0] NOP = 32'h13, ECALL = 32'h73, EBREAK = 32'h100073, MRET = 32'h30200073,
                      FENCE = 32'h0FF0000F, FENCEI = 32'h100F, WFI = 32'h10500073;
