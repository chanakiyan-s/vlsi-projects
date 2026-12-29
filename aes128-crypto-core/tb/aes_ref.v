// Reference model of AES-128, written the way FIPS-197 describes it and with
// nothing shared with the RTL: the S-box comes from log tables, all 44 key words
// are expanded first, the state is a 4x4 byte array, and MixColumns uses general
// GF(2^8) multiplication with the published matrices.
`timescale 1ns/1ps
module aes_ref;
    reg [7:0]  sbox [0:255], inv_sbox [0:255], log_t [0:255], exp_t [0:255];
    reg [31:0] w [0:43];
    reg [7:0]  st [0:3][0:3], tmp [0:3][0:3];

    function [7:0] gmul(input [7:0] a, input [7:0] b);
        if (a == 0 || b == 0) gmul = 0;
        else gmul = exp_t[(log_t[a] + log_t[b]) % 255];
    endfunction

    integer i, k;
    reg [7:0] g, q, s;
    initial begin
        g = 1;                                  // powers of the generator 3
        for (i = 0; i < 255; i = i + 1) begin
            exp_t[i] = g;  log_t[g] = i[7:0];
            g = g ^ (g << 1) ^ (g[7] ? 8'h1B : 8'h00);
        end
        exp_t[255] = 1;  log_t[0] = 0;
        for (i = 0; i < 256; i = i + 1) begin
            q = (i == 0) ? 8'h00 : exp_t[(255 - log_t[i]) % 255];
            for (k = 0; k < 8; k = k + 1)       // FIPS-197 equation 5.1
                s[k] = q[k] ^ q[(k+4)%8] ^ q[(k+5)%8] ^ q[(k+6)%8] ^ q[(k+7)%8];
            s = s ^ 8'h63;
            sbox[i] = s;  inv_sbox[s] = i[7:0];
        end
    end

    task set_key(input [127:0] key);
        integer n;
        reg [31:0] t;
        reg [7:0]  rc;
        begin
            {w[0], w[1], w[2], w[3]} = key;
            rc = 1;
            for (n = 4; n < 44; n = n + 1) begin
                t = w[n-1];
                if (n % 4 == 0) begin
                    t = {sbox[t[23:16]], sbox[t[15:8]], sbox[t[7:0]], sbox[t[31:24]]};
                    t[31:24] = t[31:24] ^ rc;
                    rc = gmul(rc, 2);
                end
                w[n] = w[n-4] ^ t;
            end
        end
    endtask

    task add_key(input integer rnd);
        integer r, c;
        for (c = 0; c < 4; c = c + 1)
            for (r = 0; r < 4; r = r + 1)
                st[r][c] = st[r][c] ^ w[4*rnd + c][31 - 8*r -: 8];
    endtask

    task load(input [127:0] b);
        integer n;
        for (n = 0; n < 16; n = n + 1) st[n%4][n/4] = b[127 - 8*n -: 8];
    endtask

    task store(output [127:0] b);
        integer n;
        for (n = 0; n < 16; n = n + 1) b[127 - 8*n -: 8] = st[n%4][n/4];
    endtask

    task encrypt(input [127:0] pt, output [127:0] ct);
        integer n, r, c;
        begin
            load(pt);
            add_key(0);
            for (n = 1; n <= 10; n = n + 1) begin
                for (r = 0; r < 4; r = r + 1)
                    for (c = 0; c < 4; c = c + 1) tmp[r][c] = sbox[st[r][(c + r) % 4]];
                for (c = 0; c < 4; c = c + 1)
                    for (r = 0; r < 4; r = r + 1)
                        st[r][c] = (n == 10) ? tmp[r][c] :
                            gmul(2, tmp[r][c]) ^ gmul(3, tmp[(r+1)%4][c]) ^ tmp[(r+2)%4][c] ^ tmp[(r+3)%4][c];
                add_key(n);
            end
            store(ct);
        end
    endtask

    task decrypt(input [127:0] ct, output [127:0] pt);
        integer n, r, c;
        begin
            load(ct);
            add_key(10);
            for (n = 9; n >= 0; n = n - 1) begin
                for (r = 0; r < 4; r = r + 1)
                    for (c = 0; c < 4; c = c + 1) tmp[r][(c + r) % 4] = inv_sbox[st[r][c]];
                for (r = 0; r < 4; r = r + 1)
                    for (c = 0; c < 4; c = c + 1) st[r][c] = tmp[r][c];
                add_key(n);
                if (n != 0) begin
                    for (r = 0; r < 4; r = r + 1)
                        for (c = 0; c < 4; c = c + 1) tmp[r][c] = st[r][c];
                    for (c = 0; c < 4; c = c + 1)
                        for (r = 0; r < 4; r = r + 1)
                            st[r][c] = gmul(14, tmp[r][c]) ^ gmul(11, tmp[(r+1)%4][c])
                                     ^ gmul(13, tmp[(r+2)%4][c]) ^ gmul(9, tmp[(r+3)%4][c]);
                end
            end
            store(pt);
        end
    endtask
endmodule
