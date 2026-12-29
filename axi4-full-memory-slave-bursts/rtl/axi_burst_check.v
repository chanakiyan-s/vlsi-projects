// Looks at one address request: can this slave serve it, and may it be exclusive?
`timescale 1ns/1ps
module axi_burst_check #(
    parameter ADDR_W = 32,
    parameter MEM_AW = 14,           // memory size: 2^MEM_AW bytes
    parameter SIZE_M = 3             // log2 of the bus width in bytes
)(
    input  wire [ADDR_W-1:0] addr,
    input  wire [7:0]        len,
    input  wire [2:0]        size,
    input  wire [1:0]        burst,
    output wire              bad,    // answer SLVERR and touch nothing
    output wire              ex_ok,  // follows the rules for exclusive access
    output wire [6:0]        ex_mask // bytes of the burst - 1 (only valid with ex_ok)
);
    wire [14:0] smask = ~(15'h7FFF << size);
    wire [14:0] tmask = ({7'd0, len} << size) | smask;           // bytes of the burst - 1
    wire        pow2  = (len[3:0] == 4'd0) || (len[3:0] == 4'd1) || (len[3:0] == 4'd3) ||
                        (len[3:0] == 4'd7) || (len[3:0] == 4'd15);
    wire        len16 = (len[7:4] == 4'd0);
    wire [15:0] last  = {4'd0, addr[11:0] & ~smask[11:0]} + {1'b0, tmask};  // last byte

    wire outside  = |(addr >> MEM_AW);
    /* verilator lint_off CMPCONST */         // never true on a 1024-bit bus
    wire too_wide = (size > SIZE_M[2:0]);
    /* verilator lint_on CMPCONST */
    wire bad_type = (burst == 2'b11);
    wire bad_fix  = (burst == 2'b00) && !len16;
    wire bad_wrap = (burst == 2'b10) && (!len16 || !pow2 || len == 8'd0 ||
                                         (addr[6:0] & smask[6:0]) != 7'd0);
    wire bad_4k   = (burst == 2'b01) && (last[15:12] != 4'd0);

    assign bad     = outside || too_wide || bad_type || bad_fix || bad_wrap || bad_4k;
    // Exclusive: 1 to 128 bytes, a power of two, aligned to its own size, at most 16 beats
    assign ex_ok   = !bad && (burst != 2'b00) && len16 && pow2 &&
                     (tmask[14:7] == 8'd0) && ((addr[6:0] & tmask[6:0]) == 7'd0);
    assign ex_mask = tmask[6:0];
endmodule
