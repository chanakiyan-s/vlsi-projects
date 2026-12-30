#!/usr/bin/env python3
"""Three searches for suspicious logic in the gate-level netlist. None needs a golden design.

  silent  : nets that never change in many random blocks (idea of UCI, unused circuit identification)
            100 blocks per lane, because an honest counter of a core may need time to count
  control : for every net, how often does flipping one of its inputs change it? A trigger that
            compares many bits is almost never influenced by any single one (idea of FANCI)
  dead end: registers from which no path leads to an output
"""
import re, sys, random
from gates import Netlist, random_stimulus

LANES, BLOCKS, SAMPLES, LIMIT = 1024, 100, 4096, 1 / 256


def silent(n):
    ones = [0] * len(n.nets); zeros = [0] * len(n.nets); M = (1 << LANES) - 1
    for v in n.run_blocks(BLOCKS, LANES, random_stimulus(LANES)):
        for i, x in enumerate(v):
            if x: ones[i] = 1
            if x != M: zeros[i] = 1
    return [n.nets[i] for i in range(len(n.nets)) if not (ones[i] and zeros[i])]


def control(n):
    rng = random.Random(7); M = (1 << SAMPLES) - 1; bad = []; lowest = 1.0
    for y in n.order:
        gates, leaves = n.cone(y)
        g = {}
        exec("def f(M," + ",".join(f"n{l}" for l in leaves) + "):\n " + n.code(gates) + f"\n return n{y}", g)
        val = [rng.getrandbits(SAMPLES) for _ in leaves]
        base, best = g["f"](M, *val), 0
        for i in range(len(leaves)):
            val[i] ^= M; best = max(best, bin(base ^ g["f"](M, *val)).count("1")); val[i] ^= M
            if best > SAMPLES / 8: break            # clearly controllable
        lowest = min(lowest, best / SAMPLES)
        if best < LIMIT * SAMPLES: bad.append(y)
    return bad, lowest


def dead_end(n):
    d = dict(n.ff); live, stack = set(), list(n.outs)
    while stack:
        x = stack.pop()
        if x in live: continue
        live.add(x)
        if x in d: stack.append(d[x])
        elif x in n.gates: stack += n.gates[x][1].values()
    return [q for q in n.q if q not in live]


def names(n, bits):
    """register names that the suspicious nets belong to or are computed from"""
    s = set()
    for b in bits:
        for x in ([b] if b in n.q else n.cone(b)[1]):
            if x in n.q: s.add(re.sub(r"\[\d+\]$", "", n.name[x]))
    return ", ".join(sorted(s)) or "-"


print(f"{LANES * BLOCKS} random blocks, {SAMPLES} samples per net, control limit 1/{round(1 / LIMIT)}")
for t in [None, 1, 2, 3, 4, 5]:
    n = Netlist(t); k = t or 0
    s, (c, low), e = silent(n), control(n), dead_end(n)
    print(f"--- {'clean core' if t is None else f'trojan {t}'}: {len(n.order)} gates, {len(n.ff)} flip-flops")
    print(f"  silent  : {len(s):3d} nets          from {names(n, s)}")
    print(f"  control : {len(c):3d} nets          from {names(n, c)}   (lowest influence {low:.4f})")
    print(f"  dead end: {len(e):3d} registers     {names(n, e)}")
    for m, r in (("silent", s), ("control", c), ("deadend", e)):
        print(f"RESULT {m} {k} {'FOUND' if r else 'clean' if t is None else 'missed'}")
