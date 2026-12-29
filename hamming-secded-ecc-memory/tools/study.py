#!/usr/bin/env python3
"""
study.py - what a SECDED code does with 3 and 4 wrong bits.

Works on the H matrix only, read from rtl/ecc_tables.vh. All triples and all
quadruples are counted, not sampled.
  3 wrong bits: the syndrome is odd. If it equals a column, the decoder "corrects"
                an innocent bit, and the word is silently wrong.
  4 wrong bits: the syndrome is even. If it is 0, nobody notices anything.
"""
import os, re
import numpy as np

here = os.path.dirname(os.path.abspath(__file__))
text = open(os.path.join(here, "..", "rtl", "ecc_tables.vh")).read()

def hsiao(k, cw):
    body = re.search(r"HS%d = \{.*?\n(.*?)\};" % cw, text, re.S).group(1)
    return [int(x, 16) for x in re.findall(r"'h([0-9a-f]+)", body)][::-1][:k]

def hamming(k, cw):
    pos = [p for p in range(3, 1 << (cw - 1)) if p & (p - 1)][:k]
    return [p | ((bin(p).count("1") + 1) % 2) << (cw - 1) for p in pos]

def count(cols, cw):
    cols = np.array(cols + [1 << j for j in range(cw)])
    n = len(cols)
    is_col = np.zeros(1 << cw, bool); is_col[cols] = True
    i, j = np.triu_indices(n, 1)
    pairs = np.bincount(cols[i] ^ cols[j], minlength=1 << cw)
    bad3 = 0
    for a in range(n):                                   # a < b < c
        b, c = np.triu_indices(n - a - 1, 1)
        bad3 += int(is_col[cols[a] ^ cols[a+1:][b] ^ cols[a+1:][c]].sum())
    # Two disjoint pairs with the same XOR give a zero sum of four. Pairs with equal XOR
    # are always disjoint because all columns differ. Each quadruple has 3 such splits.
    bad4 = int((pairs * (pairs - 1) // 2).sum()) // 3
    return n * (n-1) * (n-2) // 6, bad3, n * (n-1) * (n-2) * (n-3) // 24, bad4

print("bits  code     | 3 wrong bits: miscorrected     | 4 wrong bits: not noticed")
for k, cw in [(8, 5), (16, 6), (32, 7), (64, 8), (128, 9)]:
    for name, f in (("Hamming", hamming), ("Hsiao", hsiao)):
        t3, b3, t4, b4 = count(f(k, cw), cw)
        assert b3 == 4 * b4, "every weight-4 code word must explain 4 triples"
        print(f"{k:<5d} {name:8s} | {b3:7d} of {t3:7d} = {100*b3/t3:5.1f}% | {b4:7d} of {t4:9d} = {100*b4/t4:5.2f}%")
print()
