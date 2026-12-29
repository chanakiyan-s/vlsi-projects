#!/usr/bin/env python3
"""Find a low-weight primitive polynomial for every degree 2..32 and write
rtl/poly.vh. A polynomial of degree n is primitive when x has order exactly
2^n - 1, which is tested here with the prime factors of 2^n - 1."""
import itertools, sys

def mulmod(a, b, p, n):
    r = 0
    while b:
        if b & 1: r ^= a
        b >>= 1
        a <<= 1
        if a >> n & 1: a ^= p
    return r

def powx(e, p, n):
    r, b = 1, 2 if n > 1 else 1
    if b >> n & 1: b ^= p
    while e:
        if e & 1: r = mulmod(r, b, p, n)
        b = mulmod(b, b, p, n)
        e >>= 1
    return r

def primes(m):
    f, d = set(), 2
    while d * d <= m:
        while m % d == 0: f.add(d); m //= d
        d += 1
    if m > 1: f.add(m)
    return f

def primitive(p, n):
    o = 2**n - 1
    return powx(o, p, n) == 1 and all(powx(o // q, p, n) != 1 for q in primes(o) if q != o)

def find(n):
    for k in (1, 3, 5):
        for mid in itertools.combinations(range(1, n), k):
            p = 1 << n | 1 | sum(1 << i for i in mid)
            if primitive(p, n): return p
    raise SystemExit(f"nothing for {n}")

if __name__ == "__main__":
    out = ["// Written by tools/make_poly.py. Primitive polynomials without the top term:",
           "// bit i set means x^i is present.",
           "function [31:0] prim_poly(input integer w);",
           "    case (w)"]
    for n in range(2, 33):
        p = find(n)
        t = " + ".join(f"x^{i}" if i > 1 else "x" if i else "1" for i in range(n, -1, -1) if p >> i & 1)
        out.append(f"        {n:2d}: prim_poly = 32'h{p ^ (1 << n):08x}; // {t}")
    out += ["        default: prim_poly = 32'd0;", "    endcase", "endfunction"]
    open(sys.argv[1], "w").write("\n".join(out) + "\n")
