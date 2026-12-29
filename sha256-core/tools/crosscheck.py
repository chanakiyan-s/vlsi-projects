#!/usr/bin/env python3
"""Recompute every digest of a "+vec" simulation with hashlib (OpenSSL).

"M" lines hold a message sent to the design, "D" lines a digest that came out.
Messages dropped by a clear or reset have no D line. Digests without an M line
belong to the length-counter, clear/reset and million-byte tests. They are
checked in the testbench only, and this script skips them.
"""
import glob
import hashlib
import sys

messages = digests = checked = skipped = bad = total_bytes = 0
for name in sorted(glob.glob("sim/vec_*.txt")):
    sent = {}
    for line in open(name):
        p = line.split()
        if p[0] == "M":
            messages += 1
            data = bytes.fromhex(p[4]) if len(p) > 4 else b""
            assert len(data) == int(p[3])
            sent[p[1]] = (p[2], data)
        else:
            digests += 1
            if p[1] not in sent:
                skipped += 1
                continue
            mode, data = sent[p[1]]
            want = hashlib.new("sha" + mode, data).hexdigest()
            got = p[2] if mode == "256" else p[2][:56]
            if mode == "224" and p[2][56:] != "00000000":
                bad += 1
            checked += 1
            total_bytes += len(data)
            if got != want:
                bad += 1
                if bad < 5:
                    print("MISMATCH", name, p[1], mode, len(data), "bytes")
print(f"{digests} digests from the simulation, {checked} recomputed with hashlib "
      f"({total_bytes} message bytes), {skipped} without a stored message, {bad} mismatches")
sys.exit(bad != 0 or checked == 0)
