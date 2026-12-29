`timescale 1ns/1ps
// Ethernet CRC-32, one byte per clock (combinational next-state logic).
// Bits enter least significant first, so the register is kept bit-reversed and
// shifts right. The loop unrolls into 8 XOR stages, which synthesis flattens.
//   start value : FFFFFFFF
//   to transmit : ~crc, lowest byte first
//   to check    : run it over data AND received FCS; a good frame leaves DEBB20E3
module crc32_d8 (
    input  wire [31:0] crc_in,
    input  wire [7:0]  data,
    output reg  [31:0] crc_out
);
    integer i;
    always @* begin
        crc_out = crc_in ^ {24'd0, data};
        for (i = 0; i < 8; i = i + 1)
            crc_out = crc_out[0] ? ((crc_out >> 1) ^ 32'hEDB88320) : (crc_out >> 1);
    end
endmodule
