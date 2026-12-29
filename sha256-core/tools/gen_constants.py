#!/usr/bin/env python3
"""Write rtl/sha256_k.v from the definition in FIPS 180-4, and print the IVs.

K[i] = first 32 bits of the fraction of the cube root of the i-th prime.
Integer arithmetic only, so there is no rounding error.
"""
import os
from math import isqrt


def icbrt(n):
    lo, hi = 0, 1 << (n.bit_length() // 3 + 1)
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if mid ** 3 <= n:
            lo = mid
        else:
            hi = mid - 1
    return lo


primes = [p for p in range(2, 312) if all(p % q for q in range(2, isqrt(p) + 1))]
MASK = 0xFFFFFFFF
K = [icbrt(p << 96) & MASK for p in primes[:64]]
IV256 = [isqrt(p << 64) & MASK for p in primes[:8]]
IV224 = [isqrt(p << 128) & MASK for p in primes[8:16]]

out = os.path.join(os.path.dirname(__file__), "..", "rtl", "sha256_k.v")
with open(out, "w") as f:
    f.write("// Round constants. Written by tools/gen_constants.py, do not edit by hand.\n"
            "// K[t] = first 32 bits of the fraction of the cube root of prime number t.\n"
            "module sha256_k (\n    input  wire [5:0]  t,\n    output reg  [31:0] k\n);\n"
            "    always @* begin\n        case (t)\n")
    for i, k in enumerate(K):
        f.write(f"            6'd{i:<2}: k = 32'h{k:08x};\n")
    f.write("        endcase\n    end\nendmodule\n")
print("IV SHA-256:", "_".join(f"{x:08x}" for x in IV256))
print("IV SHA-224:", "_".join(f"{x:08x}" for x in IV224))
