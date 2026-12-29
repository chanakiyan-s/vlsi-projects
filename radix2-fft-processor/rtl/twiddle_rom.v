`timescale 1ns/1ps
// =============================================================================
// Twiddle ROM: entry k = exp(-j*pi*k / 2^LD), k = 0 .. 2^LD - 1, 1 clock read
// -----------------------------------------------------------------------------
//  Format is Q2.(TW-2), so that 1.0 and -1.0 are exact.
//  The table is worked out at elaboration by an integer Taylor series, so there
//  are no hex files to keep in step with the parameters.
// =============================================================================
module twiddle_rom #(
    parameter LD = 7,
    parameter TW = 16
)(
    input  wire                 clk,
    input  wire                 ce,
    input  wire [LD-1:0]        addr,
    output reg  signed [TW-1:0] re, im
);
    localparam integer FR = 56;                             // series fraction bits
    localparam signed [127:0] PI = 128'h03243F6A8885A308;   // pi * 2^56, rounded down

    // Returns {im, re} for the angle -pi*k/2^LD
    function [2*TW-1:0] tw_val(input integer k);
        reg signed [127:0] x, term, c, s, div;
        integer n;
        begin
            x    = (PI * k) >>> LD;
            term = 128'sd1 <<< FR;
            c = 0;
            s = 0;
            div = 0;
            for (n = 0; n < 36; n = n + 1) begin            // term = x^n / n!
                case (n % 4)
                    0:       c = c + term;
                    1:       s = s + term;
                    2:       c = c - term;
                    default: s = s - term;
                endcase
                div  = div + 128'sd1;
                term = ((term * x) >>> FR) / div;
            end
            s = -s;
            c = (c + (128'sd1 <<< (FR - TW + 1))) >>> (FR - TW + 2);
            s = (s + (128'sd1 <<< (FR - TW + 1))) >>> (FR - TW + 2);
            tw_val = {s[TW-1:0], c[TW-1:0]};
        end
    endfunction

    reg [2*TW-1:0] rom [0:(1<<LD)-1];
    integer i;
    initial for (i = 0; i < (1 << LD); i = i + 1) rom[i] = tw_val(i);

    always @(posedge clk) if (ce) {im, re} <= rom[addr];
endmodule
