#!/usr/bin/env python3
"""
Split one hard proof into many easy ones.

Reads the and-inverter graph of the miter (ASCII AIGER), fixes both exponents to
constants, simplifies, and writes one smaller graph per exponent pair. Together the
2^EW * 2^EW files cover every input: nothing is left out, only divided.

Usage: split_aig.py miter.aag EW FW out_dir      prints the number of files
"""
import sys

src, ew, fw, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
lines = open(src).read().split("\n")
_, m, ni, nl, no, na = lines[0].split()
m, ni, nl, no, na = map(int, (m, ni, nl, no, na))
assert nl == 0 and no == 1, "expected a combinational circuit with one output"
inputs = [int(x) for x in lines[1:1 + ni]]
output = int(lines[1 + ni])
gates = [tuple(map(int, x.split())) for x in lines[2 + ni:2 + ni + na]]
name = {}
for x in lines[2 + ni + na:]:
    if x.startswith("i"):
        k, n = x.split(" ", 1)
        name[n.strip()] = inputs[int(k[1:])]
ea = [name[f"a[{fw + i}]"] for i in range(ew)]      # KeyError if a name is wrong
eb = [name[f"b[{fw + i}]"] for i in range(ew)]
free = [x for x in inputs if x not in ea + eb]
assert len(free) == ni - 2 * ew
gates.sort()                                        # yosys numbers gates after their inputs
assert all(g[0] > g[1] and g[0] > g[2] for g in gates)

def varint(x):
    b = bytearray()
    while x > 127:
        b.append(x & 127 | 128)
        x >>= 7
    b.append(x)
    return bytes(b)


count = 0
for va in range(1 << ew):
    for vb in range(1 << ew):
        lit = {0: 0}                                # old variable -> new literal
        for i in range(ew):
            lit[ea[i]] = va >> i & 1
            lit[eb[i]] = vb >> i & 1
        for i, x in enumerate(free):
            lit[x] = 2 * (i + 1)
        n, new, seen = len(free), [], {}
        for g, x, y in gates:
            p = lit[x & ~1] ^ (x & 1)
            q = lit[y & ~1] ^ (y & 1)
            if p < q:
                p, q = q, p
            if q == 0 or p == q ^ 1:
                r = 0
            elif q == 1 or p == q:
                r = p
            elif (p, q) in seen:
                r = seen[p, q]
            else:
                n += 1
                r = 2 * n
                seen[p, q] = r
                new.append((r, p, q))
            lit[g] = r
        o = lit[output & ~1] ^ (output & 1)
        with open(f"{out}/case_{va}_{vb}.aig", "wb") as f:      # binary AIGER for ABC
            f.write(f"aig {n} {len(free)} 0 1 {len(new)}\n{o}\n".encode())
            for r, p, q in new:
                f.write(varint(r - p) + varint(p - q))
        count += 1
print(count)
