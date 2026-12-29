// Address of the next beat of a burst. Only the low 12 bits can change, because
// a burst never leaves its 4 KB block.
`timescale 1ns/1ps
module axi_burst_next (
    input  wire [11:0] addr,         // address of this beat
    input  wire [3:0]  len,          // low bits of AxLEN, only used by WRAP (at most 16 beats)
    input  wire [2:0]  size,         // AxSIZE: 2^size bytes per beat
    input  wire [1:0]  burst,        // AxBURST: 0 FIXED, 1 INCR, 2 WRAP
    output reg  [11:0] next
);
    // Example WRAP, 4 beats of 4 bytes: wmask = 0xF. Bits under the mask count and
    // roll over, bits above it stay.
    wire [11:0] smask = ~(12'hFFF << size);                      // bytes of one beat - 1
    wire [11:0] wmask = ({8'd0, len} << size) | smask;           // bytes of the burst - 1
    wire [11:0] inc   = (addr & ~smask) + smask + 12'd1;         // from beat 2 on: aligned

    always @* case (burst)
        2'b00:   next = addr;
        2'b10:   next = (addr & ~wmask) | (inc & wmask);
        default: next = inc;
    endcase
endmodule
