// One PRESENT-80 round as the paper describes it, for the proofs. The S-box and the key
// step come from tb/present_ref.vh (published table), not from the RTL.
`include "present_ref.vh"
function [63:0] spec_round(input [63:0] s, input [79:0] k); integer n; reg [63:0] x, t;
    begin
        x = s ^ k[79:16];
        for (n = 0; n < 64; n = n + 4) t[n +: 4] = ref_s(x[n +: 4]);
        for (n = 0; n < 64; n = n + 1) spec_round[(n % 4) * 16 + n / 4] = t[n];
    end
endfunction
function [79:0] spec_key(input [79:0] k, input [4:0] r); reg [79:0] t;
    begin
        t = {k[18:0], k[79:19]};
        t[79:76] = ref_s(t[79:76]);
        t[19:15] = t[19:15] ^ r;
        spec_key = t;
    end
endfunction
