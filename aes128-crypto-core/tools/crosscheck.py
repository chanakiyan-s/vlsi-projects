#!/usr/bin/env python3
"""Recompute every block the simulation accepted with OpenSSL (through the Python
'cryptography' package) and compare. Reads sim/vectors.txt, written by 'make sim':
  mode decrypt key chain input expected     (chain = IV / counter for that one block)
The testbench has already compared the DUT output with the 'expected' column."""
import collections
import sys
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes

count, bad = collections.Counter(), 0
for line in open(sys.argv[1] if len(sys.argv) > 1 else "sim/vectors.txt"):
    f = line.split()
    mode, dec = int(f[0]), int(f[1])
    key, chain, data, want = (bytes.fromhex(x) for x in f[2:])
    m = {1: modes.CBC(chain), 2: modes.CTR(chain)}.get(mode, modes.ECB())
    c = Cipher(algorithms.AES(key), m)
    op = c.decryptor() if dec else c.encryptor()
    if op.update(data) + op.finalize() != want:
        bad += 1
        print("MISMATCH", line.strip())
    count[({1: "CBC", 2: "CTR"}.get(mode, "ECB"), "decrypt" if dec else "encrypt")] += 1
for k in sorted(count):
    print("  %s %s: %d blocks" % (*k, count[k]))
print("OpenSSL cross-check: %d blocks, %d mismatches" % (sum(count.values()), bad))
sys.exit(bad != 0 or not count)
