// Independent PRESENT-80 reference: published S-box table, whole key schedule first,
// data handled bit by bit. Nothing here is shared with the RTL.
localparam [63:0] SBOX_T = 64'h21748FE3DA09B65C;            // entry 0 in the lowest nibble
function [3:0] ref_s(input [3:0] v); ref_s = SBOX_T >> (4 * v); endfunction
function [3:0] ref_si(input [3:0] v); integer n;
    begin ref_si = 0; for (n = 0; n < 16; n = n + 1) if (ref_s(n[3:0]) == v) ref_si = n[3:0]; end
endfunction

function [79:0] ref_key_fwd(input [79:0] k, input integer r); integer n; reg [79:0] t;
    begin
        for (n = 0; n < 80; n = n + 1) t[(n + 61) % 80] = k[n];
        t[79:76] = ref_s(t[79:76]);
        ref_key_fwd = t ^ (r << 15);
    end
endfunction
function [79:0] ref_key_back(input [79:0] k, input integer r); integer n; reg [79:0] t;
    begin
        t = k ^ (r << 15);
        t[79:76] = ref_si(t[79:76]);
        for (n = 0; n < 80; n = n + 1) ref_key_back[n] = t[(n + 61) % 80];
    end
endfunction

// key register after `rounds` steps (31 gives the last round key)
function [79:0] ref_key_at(input [79:0] k, input integer rounds); integer r;
    begin ref_key_at = k; for (r = 1; r <= rounds; r = r + 1) ref_key_at = ref_key_fwd(ref_key_at, r); end
endfunction

function [63:0] ref_enc(input [63:0] p, input [79:0] k);
    integer r, n; reg [63:0] s, t; reg [79:0] rk;
    begin
        s = p; rk = k;
        for (r = 1; r <= 31; r = r + 1) begin
            s = s ^ (rk >> 16);
            for (n = 0; n < 64; n = n + 4) t[n +: 4] = ref_s(s[n +: 4]);
            for (n = 0; n < 64; n = n + 1) s[(n % 4) * 16 + n / 4] = t[n];
            rk = ref_key_fwd(rk, r);
        end
        ref_enc = s ^ (rk >> 16);
    end
endfunction

// plaintext that brings the cipher to `want` at the start of round `at` (1 = plaintext itself)
function [63:0] ref_pt_for(input [63:0] want, input integer at, input [79:0] k);
    integer r, n; reg [63:0] s, t;
    begin
        s = want;
        for (r = at - 1; r >= 1; r = r - 1) begin
            for (n = 0; n < 64; n = n + 1) t[n] = s[(n % 4) * 16 + n / 4];
            for (n = 0; n < 64; n = n + 4) s[n +: 4] = ref_si(t[n +: 4]);
            s = s ^ (ref_key_at(k, r - 1) >> 16);
        end
        ref_pt_for = s;
    end
endfunction
