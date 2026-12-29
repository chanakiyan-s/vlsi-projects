#!/usr/bin/env python3
"""
gen_sbox.py - derive the AES S-box from its definition and print
  1. rtl/aes_sbox_table.v            (python3 tools/gen_sbox.py > rtl/aes_sbox_table.v)
  2. the basis-change constants used in rtl/aes_sbox_cf.v  (--field)

Definition (FIPS-197, 5.1.1): take the inverse in GF(2^8) mod x^8+x^4+x^3+x+1
(0 maps to 0), then apply an affine transform over GF(2).
"""
import sys


def mul8(a, b):
    r = 0
    while b:
        if b & 1:
            r ^= a
        a = (a << 1) ^ (0x11B if a & 0x80 else 0)
        b >>= 1
    return r


def rotl(x, n):
    return ((x << n) | (x >> (8 - n))) & 0xFF


inv8 = [0] + [next(y for y in range(1, 256) if mul8(x, y) == 1) for x in range(1, 256)]
SBOX = [b ^ rotl(b, 1) ^ rotl(b, 2) ^ rotl(b, 3) ^ rotl(b, 4) ^ 0x63 for b in inv8]
INVS = [SBOX.index(y) for y in range(256)]


def mul4(a, b):                       # GF(2^4) mod x^4 + x + 1
    r = 0
    for i in range(4):
        if b >> i & 1:
            r ^= a << i
    for i in (6, 5, 4):
        if r >> i & 1:
            r ^= 0x13 << (i - 4)
    return r


def field():
    """Find GF((2^4)^2) = GF(2^4)[y] / (y^2 + y + L) and the map from the AES field."""
    irreducible = [l for l in range(16) if all(mul4(t, t) ^ t ^ l for t in range(16))]
    best = None
    for lam in irreducible:
        def mul44(a, b):
            ah, al, bh, bl = a >> 4, a & 15, b >> 4, b & 15
            hh = mul4(ah, bh)
            return ((mul4(ah, bl) ^ mul4(al, bh) ^ hh) << 4) | (mul4(al, bl) ^ mul4(hh, lam))
        for g in range(2, 256):       # g must be a root of the AES polynomial
            p = [1]
            for _ in range(8):
                p.append(mul44(p[-1], g))
            if p[8] ^ p[4] ^ p[3] ^ p[1] ^ p[0]:
                continue
            fwd = [0] * 256
            for x in range(256):
                for i in range(8):
                    if x >> i & 1:
                        fwd[x] ^= p[i]
            back = [fwd.index(1 << i) for i in range(8)]
            assert all(fwd[mul8(a, b)] == mul44(fwd[a], fwd[b]) for a in range(256) for b in (2, 3, 0x53))
            ones = sum(bin(v).count("1") for v in p[:8] + back)
            if best is None or ones < best[0]:
                best = (ones, lam, p[:8], back)
    print("lambda = %X" % best[1])
    print("to_tower   (image of bit 0..7):", " ".join("%02x" % v for v in best[2]))
    print("from_tower (image of bit 0..7):", " ".join("%02x" % v for v in best[3]))
    print("gf4 inverse:", " ".join("%x" % next((y for y in range(16) if mul4(x, y) == 1), 0) for x in range(16)))


def table():
    print("// Table S-box. Written by tools/gen_sbox.py from the FIPS-197 definition.")
    print("// inv = 0: SubBytes (FIPS-197 figure 7),  inv = 1: InvSubBytes (figure 14)")
    print("// As in the standard: the high digit of x picks a row, the low digit a column.")
    print("module aes_sbox_table (\n    input  wire       inv,\n    input  wire [7:0] x,\n    output wire [7:0] y\n);")
    print("    reg [127:0] row;\n    always @(*)\n        case ({inv, x[7:4]})")
    for i, t in enumerate(SBOX + INVS):
        if i % 16 == 0:
            print("            5'h%02x: row = 128'h" % (i // 16), end="")
        print("%02x" % t, end=";\n" if i % 16 == 15 else "_" if i % 4 == 3 else "")
    print("            default: row = 128'h0;\n        endcase\n")
    print("    assign y = row[{~x[3:0], 3'b000} +: 8];     // column 0 is the leftmost byte\nendmodule")


if __name__ == "__main__":
    field() if "--field" in sys.argv else table()
