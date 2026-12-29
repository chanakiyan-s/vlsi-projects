#!/usr/bin/env python3
"""Measure the bit error rate of the RTL decoder (Verilator) and draw it.

usage: ber.py <build_dir>      writes sim/ber.log and docs/ber.png
"""
import subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from math import erfc, sqrt

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

BUILD = sys.argv[1]
ERR, BITS = 1500, 40_000_000
log = open("sim/ber.log", "w")


def say(s=""):
    print(s, flush=True)
    print(s, file=log, flush=True)


def build(name, sw=3, **g):
    subprocess.run(["sh", "tools/build_harness.sh", f"{BUILD}/{name}", str(sw)]
                   + [f"-G{k}={v}" for k, v in g.items()], check=True)


def run(name, rate, db, err=ERR, bits=BITS):
    o = subprocess.run([f"{BUILD}/{name}/harness", "ber", str(rate), str(db), str(err), str(bits), "1"],
                       check=True, capture_output=True, text=True).stdout.split()
    return int(o[2]), int(o[3])


def q(x):
    return erfc(x / sqrt(2)) / 2


def spectrum(limit):
    """Information weight of all error events by code weight (rate 1/2)."""
    g = [0o133, 0o171]
    cur, total = {(0b100000, bin(0b1000000 & g[0]).count("1") + bin(0b1000000 & g[1]).count("1")): (1, 1)}, {}
    while cur:
        nxt = {}
        for (s, w), (n, info) in cur.items():
            for b in (0, 1):
                win = (b << 6) | s
                w2 = w + bin(win & g[0]).count("1") % 2 + bin(win & g[1]).count("1") % 2
                if w2 > limit:
                    continue
                s2 = win >> 1
                if s2 == 0:
                    total[w2] = total.get(w2, 0) + info
                else:
                    a, i = nxt.get((s2, w2), (0, 0))
                    nxt[(s2, w2)] = (a + n, i + info + b * n)
        cur = nxt
    return dict(sorted(total.items()))


pool = ThreadPoolExecutor(2)
builds = {"tb64": dict(), "hard": dict(sw=1), "soft5": dict(sw=5)}
for d in (16, 24, 32, 48, 96):
    builds[f"tb{d}"] = dict(D=d)
for d in (16, 32, 48, 64, 96):
    builds[f"tb{d}z"] = dict(D=d, BEST=0)
list(pool.map(lambda kv: build(kv[0], **kv[1]), builds.items()))

spec = spectrum(20)
say("Error events of the code by weight (information bits): " + ", ".join(f"{k}: {v}" for k, v in spec.items()))


def bound(db):
    return sum(v * q(sqrt(2 * 0.5 * k * 10 ** (db / 10))) for k, v in spec.items())


CURVES = [
    ("rate 1/2, 3-bit soft", "tb64", 0, [1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5]),
    ("rate 3/4, 3-bit soft", "tb64", 2, [2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6]),
    ("rate 1/2, 5-bit soft", "soft5", 0, [3, 3.5, 4, 4.5]),
    ("rate 1/2, hard", "hard", 0, [2, 3, 3.5, 4, 4.5, 5, 5.5, 6, 6.5]),
]
res = {}
for name, b, rate, pts in CURVES:
    say(f"\n{name}, D=64\n  Eb/N0  decoded bits  errors  BER")
    out = list(pool.map(lambda p: run(b, rate, p), pts))
    res[name] = [(p, e / n) for p, (n, e) in zip(pts, out) if e >= 20]
    for p, (n, e) in zip(pts, out):
        note = f"   theory for unquantised soft values, upper bound {bound(p):.2e}" if rate == 0 and b != "hard" and p >= 3 else ""
        say(f"  {p:4.1f}  {n:12d}  {e:6d}  {e / n:.2e}{note}")

say("\nSurvivor depth D (each decision looks D to 2D steps back), bit error rate")
say("              rate 1/2 at 3.5 dB            rate 3/4 at 4.5 dB")
say("  D       best state    state 0         best state    state 0")
for d in (16, 24, 32, 48, 64, 96):
    row = [f"  {d:<4d}"]
    for rate, db in ((0, 3.5), (2, 4.5)):
        for z in ("", "z"):
            if f"tb{d}{z}" in builds:
                n, e = run(f"tb{d}{z}", rate, db, 1000, 10_000_000)
                row.append(f"{e / n:14.2e}")
            else:
                row.append(f"{'-':>14s}")
    say("".join(row))

INK, MUTED = "#191919", "#666666"
fig, ax = plt.subplots(figsize=(8.6, 5.6))
xs = [i / 10 for i in range(10, 100)]
ax.semilogy(xs, [q(sqrt(2 * 10 ** (x / 10))) for x in xs], color=MUTED, lw=1.5, ls="--")
ax.text(7.55, 5.5e-4, "no coding\n(theory)", color=INK, fontsize=9)
shown = {k: v for k, v in res.items() if "5-bit" not in k}      # too close to 3-bit to draw
for (name, pts), col, mk in zip(shown.items(), ("#257de0", "#f47230", "#00b894"), "osD"):
    ax.semilogy(*zip(*pts), color=col, lw=2, marker=mk, ms=7, mec="white", mew=1, label=name)
ax.set_xlim(1, 9)
ax.set_ylim(1e-6, 0.2)
ax.set_xlabel("Eb/N0 (dB)", color=INK)
ax.set_ylabel("bit error rate after decoding", color=INK)
ax.set_title("Measured on the RTL, K = 7, D = 64", loc="left", color=INK, fontsize=11)
ax.grid(alpha=0.25, lw=0.6)
ax.tick_params(colors=MUTED)
for sp in ("top", "right"):
    ax.spines[sp].set_visible(False)
ax.legend(frameon=False, loc="lower left", labelcolor=INK)
plt.tight_layout()
plt.savefig("docs/ber.png", dpi=130)
