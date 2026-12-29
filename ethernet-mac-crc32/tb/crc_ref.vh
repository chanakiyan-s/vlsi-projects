// Reference CRC-32, written the way the standard describes it and not the way
// the RTL does it: a serial, left-shifting register with polynomial 04C11DB7.
// Bits enter lowest first; the result is bit-reversed and inverted at the end.
reg [31:0] ref_lfsr;
task ref_start; ref_lfsr = 32'hFFFFFFFF; endtask
task ref_byte(input [7:0] b);
    integer k; reg fb;
    for (k = 0; k < 8; k = k + 1) begin
        fb = ref_lfsr[31] ^ b[k];
        ref_lfsr = {ref_lfsr[30:0], 1'b0};
        if (fb) ref_lfsr = ref_lfsr ^ 32'h04C11DB7;
    end
endtask
function [31:0] ref_result(input dummy);
    integer k;
    for (k = 0; k < 32; k = k + 1) ref_result[k] = ~ref_lfsr[31-k];
endfunction
