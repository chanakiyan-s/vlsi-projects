#!/usr/bin/env python3
"""How fast does each kind of test reach functional coverage? Average of several seeds."""
import os, subprocess, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

CFGS = [("DEPTH = 16", "16", (8, 16, 14, 2, 0)), ("DEPTH = 64", "64", (16, 64, 60, 4, 0))]
DIRECTED = ["smoke", "fill_drain", "streaming", "boundary", "flush", "reset"]
SEEDS, LIMIT = 20, 100000
COL = {"Uniform random": "#c44e52", "Random with moods": "#4c72b0", "Directed tests": "#55a868"}


def run(exe, test, seed, n):
    """Returns the list of (clock, bin) first hits, the clocks used, and the number of bins."""
    f = "build/curve.cov"
    out = subprocess.run([exe, "+TEST=%s_test" % test, "+N=%d" % n, "+verilator+seed+%d" % seed, "+COVFILE=" + f],
                         capture_output=True, text=True).stdout
    assert " PASSED errors=0 " in out, out
    new, end = [], None
    for line in open(f):
        p = line.split()
        if p[0] == "new":
            new.append((int(p[1]), p[3]))
        if p[0] == "end":
            end = (int(p[1]), int(p[2]))
    return new, end[0], end[1]


def main():
    fig, axes = plt.subplots(1, 2, figsize=(11, 4.2), sharey=True)
    marks = [100, 300, 1000, 3000, 10000, 30000, 100000]
    grid = sorted({int(10 ** (1 + i * 0.05)) for i in range(81)} | set(marks))
    for ax, (title, tag, cfg) in zip(axes, CFGS):
        exe = "build/curve" + tag
        subprocess.run(["tools/build.sh", exe, "rtl/sync_fifo.v"] + [str(v) for v in cfg], check=True)
        exe += "/Vtb_top"
        curves = {}
        for label, test, n in (("Uniform random", "uniform", 100000), ("Random with moods", "random", 24000)):
            rows, full = [], []
            for s in range(1, SEEDS + 1):
                new, clocks, total = run(exe, test, s, n)
                assert clocks >= LIMIT * 0.95, (label, clocks)
                rows.append([sum(c <= g for c, _ in new) / total * 100 for g in grid])
                full.append(sum(c <= LIMIT for c, _ in new) == total)
            curves[label] = [sum(r[i] for r in rows) / SEEDS for i in range(len(grid))]
            print("%s, %-18s at 100%% within %d clocks in %d of %d seeds" % (title, label + ":", LIMIT, sum(full), SEEDS))
        seen, offset, events = set(), 0, []
        for t in DIRECTED:
            new, clocks, total = run(exe, t, 1, 0)
            for c, b in new:
                if b not in seen:
                    seen.add(b)
                    events.append(offset + c)
            offset += clocks
        curves["Directed tests"] = [sum(e <= g for e in events) / total * 100 for g in grid]
        print("%s, Directed tests:    %d of %d bins, last new bin at clock %d of %d" % (title, len(seen), total, max(events), offset))
        print("%s, coverage after     " % title + " ".join("%7d" % m for m in marks))
        for label, c in curves.items():
            print("    %-22s " % label + " ".join("%6.1f%%" % c[grid.index(m)] for m in marks))
            ax.plot(grid, c, label=label, color=COL[label], lw=2)
        ax.set_xscale("log"); ax.set_title(title); ax.set_xlabel("clock cycles"); ax.grid(alpha=0.3); ax.set_ylim(0, 103)
        for sp in ("top", "right"): ax.spines[sp].set_visible(False)
    axes[0].set_ylabel("functional coverage (%)")
    axes[1].legend(loc="lower right", frameon=False)
    plt.tight_layout(); plt.savefig("docs/coverage.png", dpi=130)


main()
