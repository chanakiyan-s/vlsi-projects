`timescale 1ns/1ps
// =============================================================================
// Range reduction: any angle -> nearest multiple of 90 degrees + a remainder
// -----------------------------------------------------------------------------
// The angle is a fraction of a turn, so its top 2 bits are the quadrant and the
// next bit says "past the middle of the quadrant". Adding that bit to the
// quadrant rounds to the NEAREST multiple of 90 degrees. The remaining bits,
// read as a signed number, are then already the remainder, -45 to just below
// +45 degrees. The whole reduction costs a 2-bit increment.
// =============================================================================
module cordic_fold #(
    parameter PW = 16,              // angle width, at least 4
    parameter ZF = 22               // fraction bits inside the core, at least PW
)(
    input  wire [PW-1:0]        phase,
    output wire [1:0]           quad,       // multiple of 90 degrees
    output wire signed [ZF-3:0] z           // remainder, in turns
);
    assign quad = phase[PW-1 -: 2] + {1'b0, phase[PW-3]};
    assign z    = $signed({phase[PW-3:0], {(ZF-PW){1'b0}}});
endmodule
