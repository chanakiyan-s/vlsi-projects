`timescale 1ns/1ps
// =============================================================================
// Reference encoder, written differently from the RTL.
//   HSIAO = 0  textbook extended Hamming: put the bits in numbered positions,
//              make every group even, then add one parity bit over everything
//   HSIAO = 1  no textbook table exists, any matrix with the right properties is a
//              Hsiao code. So the columns are measured on a separate encoder and
//              codec_env checks the properties. The memory test only reuses them.
// =============================================================================
module ecc_ref #(parameter K = 32, CW = 7, HSIAO = 1);
    reg  [CW-1:0] col [0:K-1];
    reg  [K-1:0]  pd = 0;
    wire [CW-1:0] pc;
    ecc_enc #(.K(K), .CW(CW), .HSIAO(HSIAO)) u_probe (.d(pd), .c(pc));

    // independent textbook version, bit by bit
    function [CW-1:0] textbook(input [K-1:0] d);
        reg [255:0] w; integer p, i, g; reg x;
        begin
            w = 0; i = 0;
            for (p = 1; i < K; p = p + 1)
                if (p != 1 && p != 2 && p != 4 && p != 8 && p != 16 && p != 32 && p != 64 && p != 128) begin
                    w[p] = d[i]; i = i + 1;
                end
            textbook = 0;
            for (g = 0; g < CW-1; g = g + 1) begin
                x = 0;
                for (p = 1; p < 256; p = p + 1) if ((p >> g) & 1) x = x ^ w[p];
                textbook[g] = x;
            end
            textbook[CW-1] = ^d ^ ^textbook[CW-2:0];
        end
    endfunction

    // same code, one table look-up per data bit
    function [CW-1:0] enc(input [K-1:0] d);
        integer i;
        begin
            enc = 0;
            for (i = 0; i < K; i = i + 1) if (d[i]) enc = enc ^ col[i];
        end
    endfunction

    integer n;
    reg ready = 0;
    initial begin
        for (n = 0; n < K; n = n + 1) begin
            pd = 0; pd[n] = 1'b1; #1;
            col[n] = HSIAO ? pc : textbook(pd);
        end
        ready = 1;
    end
endmodule
