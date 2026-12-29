// Reference model. It shares nothing with the RTL:
//  - it works on whole messages held in a byte array, not on a stream
//  - it computes K and the initial hash values itself, from prime numbers
//  - it builds all 64 schedule words first, then does the rounds as written in
//    FIPS 180-4, with plain additions
module sha256_ref;
    parameter MAXB = 4096;                // longest message in bytes
    reg [7:0]  msg [0:MAXB+127];
    reg [31:0] K [0:63];
    reg [31:0] IV256 [0:7];
    reg [31:0] IV224 [0:7];

    // Largest r with r^3 <= p * 2^96. The low 32 bits are the fraction.
    function [31:0] cbrt_frac(input integer p);
        reg [127:0] target, r, c;  integer b;
        begin
            target = 128'd0 + p;  target = target << 96;  r = 0;
            for (b = 34; b >= 0; b = b - 1) begin
                c = r | (128'd1 << b);
                if (c * c * c <= target) r = c;
            end
            cbrt_frac = r[31:0];
        end
    endfunction
    // Largest r with r^2 <= p * 2^128: 64 bits of fraction
    function [63:0] sqrt_frac(input integer p);
        reg [159:0] target, r, c;  integer b;
        begin
            target = 160'd0 + p;  target = target << 128;  r = 0;
            for (b = 68; b >= 0; b = b - 1) begin
                c = r | (160'd1 << b);
                if (c * c <= target) r = c;
            end
            sqrt_frac = r[63:0];
        end
    endfunction

    integer n, q, found;
    reg isprime;
    reg [63:0] root;
    initial begin
        found = 0;
        for (n = 2; found < 64; n = n + 1) begin
            isprime = 1;
            for (q = 2; q * q <= n; q = q + 1) if (n % q == 0) isprime = 0;
            if (isprime) begin
                K[found] = cbrt_frac(n);
                if (found < 16) begin
                    root = sqrt_frac(n);
                    if (found < 8) IV256[found] = root[63:32];
                    else           IV224[found-8] = root[31:0];
                end
                found = found + 1;
            end
        end
    end

    function [31:0] rotr(input [31:0] x, input integer k);
        rotr = (x >> k) | (x << (32 - k));
    endfunction

    // Hash msg[0 .. len-1]. extra_bits is added to the length field only (used
    // to test lengths that are too long to simulate).
    reg [31:0] H [0:7];
    reg [31:0] W [0:63];
    reg [31:0] a, b, c, d, e, f, g, h, T1, T2;
    reg [63:0] bits;
    reg [7:0]  by;
    integer blk, nblk, t, j, pos;
    task hash(input integer len, input is224, input [63:0] extra_bits, output [255:0] dig);
        begin
            for (j = 0; j < 8; j = j + 1) H[j] = is224 ? IV224[j] : IV256[j];
            bits = len;  bits = bits * 8 + extra_bits;
            nblk = (len + 8) / 64 + 1;
            for (blk = 0; blk < nblk; blk = blk + 1) begin
                for (t = 0; t < 16; t = t + 1) begin
                    for (j = 0; j < 4; j = j + 1) begin
                        pos = blk * 64 + t * 4 + j;
                        if (pos < len)                  by = msg[pos];
                        else if (pos == len)            by = 8'h80;
                        else if (pos >= nblk * 64 - 8)  by = bits >> (8 * (nblk * 64 - 1 - pos));
                        else                            by = 8'h00;
                        W[t] = {W[t][23:0], by};
                    end
                end
                for (t = 16; t < 64; t = t + 1)
                    W[t] = (rotr(W[t-2], 17) ^ rotr(W[t-2], 19) ^ (W[t-2] >> 10)) + W[t-7]
                         + (rotr(W[t-15], 7) ^ rotr(W[t-15], 18) ^ (W[t-15] >> 3)) + W[t-16];
                a = H[0]; b = H[1]; c = H[2]; d = H[3]; e = H[4]; f = H[5]; g = H[6]; h = H[7];
                for (t = 0; t < 64; t = t + 1) begin
                    T1 = h + (rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25)) + ((e & f) ^ (~e & g)) + K[t] + W[t];
                    T2 = (rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22)) + ((a & b) ^ (a & c) ^ (b & c));
                    h = g; g = f; f = e; e = d + T1; d = c; c = b; b = a; a = T1 + T2;
                end
                H[0] = H[0] + a; H[1] = H[1] + b; H[2] = H[2] + c; H[3] = H[3] + d;
                H[4] = H[4] + e; H[5] = H[5] + f; H[6] = H[6] + g; H[7] = H[7] + h;
            end
            dig = {H[0], H[1], H[2], H[3], H[4], H[5], H[6], is224 ? 32'd0 : H[7]};
        end
    endtask
endmodule
