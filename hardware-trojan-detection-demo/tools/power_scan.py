#!/usr/bin/env python3
"""Power fingerprint: compares the power of a suspicious chip with the power of trusted chips.

Power model: every flip-flop that toggles costs one unit. Gates are left out, because Yosys
builds slightly different gates for every version of the core, and that is not the trojan.
  chip   : each flip-flop costs 1 unit +- 10 % (local mismatch), all of it times a chip factor
           +- 5 % (fast or slow silicon). Both are random but fixed for one chip.
  meter  : random noise with a standard deviation of 50 units in every clock of every block,
           reduced by averaging many blocks (same key, random plaintexts).
Test: scale the averaged curve of the chip to the trusted curve (this removes the chip factor)
and take the largest difference in any clock. The limit is the largest value among 1000
trusted chips. 1000 other trusted chips give the false alarm rate.

This is a simulation with an assumed noise model, not a measurement on silicon.
"""
import os, random, sys
import numpy as np
from gates import Netlist

LANES, BLOCKS, CHIPS, NOISE = 1024, 80, 1000, 50.0
KEYS = [0x0123456789ABCDEF1234, 0xC27C1A63FBFAE8187F48, 0x00000000000000000000]
rng = np.random.default_rng(5)
wrong = []


def toggles(t, key):
    """names of the flip-flops, and how often each toggles in every clock of a block (average)"""
    n = Netlist(t); M = (1 << LANES) - 1; k = len(n.q)
    kbits = [M if key >> i & 1 else 0 for i in range(80)]
    stim = lambda b, r: (kbits, [r.getrandbits(LANES) for _ in range(64)])
    rate = np.zeros((k, 34)); old = None
    for c, v in enumerate(n.run_blocks(BLOCKS + 1, LANES, stim, stalls=False)):
        if c >= 34:                                 # the first block only fills the registers
            rate[:, c % 34] += [(a ^ b).bit_count() for a, b in zip(v[:k], old)]
        old = v[:k]
    return [n.name[q] for q in n.q], rate / (LANES * BLOCKS)


def chips(rate, blocks):
    w = rng.normal(1, 0.10, (CHIPS, rate.shape[0])) * rng.normal(1, 0.05, (CHIPS, 1))
    return w @ rate + rng.normal(0, NOISE / blocks ** 0.5, (CHIPS, 34))


def score(curves, golden):
    scale = (curves @ golden / (curves ** 2).sum(1))[:, None]
    return np.abs(curves * scale - golden).max(1)


def round_key_bit0(key):
    """bit 0 of the round key register in rounds 1..31, from the published key schedule"""
    S, out = [0xC, 5, 6, 0xB, 9, 0, 0xA, 0xD, 3, 0xE, 0xF, 8, 4, 7, 1, 2], []
    for r in range(1, 32):
        out.append(key & 1)
        key = (key << 61 | key >> 19) & (1 << 80) - 1
        key = (key & (1 << 76) - 1 | S[key >> 76] << 76) ^ r << 15
    return out


print(f"{len(KEYS)} keys, {CHIPS} chips of each kind, meter noise {NOISE:.0f} units per clock and block")
hits = {}
for key in KEYS:
    clean = toggles(None, key)[1]; golden = clean.sum(0)
    data = {t: toggles(t, key) for t in range(1, 6)}
    if key == KEYS[0]:
        print(f"trusted core: {golden[1:32].mean():.1f} flip-flop toggles per clock in the rounds")
    for blocks in (1000, 100000):
        limit = score(chips(clean, blocks), golden).max()
        r = [100 * (score(chips(x, blocks), golden) > limit).mean() for x in [clean] + [data[t][1] for t in range(1, 6)]]
        hits.setdefault(blocks, []).append(r)
        print(f"key {key:020x}, {blocks:6d} blocks averaged: limit {limit:4.1f} units, false alarms {r[0]:.1f} %, detected "
              + ", ".join(f"trojan {t} {r[t]:.1f} %" for t in range(1, 6)))
    # what the extra power of trojan 5 says
    extra = data[5][1].sum(0) - golden
    same = sum((e > 16) == bool(b) for e, b in zip(extra[2:33], round_key_bit0(key)))
    print(f"{'':25s}trojan 5: extra power in {int((extra > 16).sum())} clocks, "
          f"{same} of 31 agree with bit 0 of the round key")
    if same != 31: wrong.append("trojan 5 pattern")
    if key == KEYS[0]:
        names, rate = data[5]; burn = np.array([x.startswith("g_t5") for x in names])
        line = []
        for size in (1, 2, 4, 8, 16, 32):
            keep = ~burn; keep[np.flatnonzero(burn)[:size]] = True
            line.append(f"{size}: {100 * (score(chips(rate[keep], 100000), golden) > limit).mean():.0f} %")
        print(f"{'':25s}trojan 5 made smaller, detected by number of flip-flops: " + ", ".join(line))

final = np.array(hits[100000])
for t in range(6):
    # a method counts as successful only if it finds at least 99 % of the chips with every key
    print(f"RESULT power {t} {'FOUND' if final[:, t].min() >= 99 else 'clean' if t == 0 else 'missed'}")
if final[:, 0].max() > 1 or final[:, 5].min() < 99: wrong.append("rates")
print("*** POWER SCAN FAILED *** " + str(wrong) if wrong else "*** POWER SCAN COMPLETE ***")
sys.exit(bool(wrong))
