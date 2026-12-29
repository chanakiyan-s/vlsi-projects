#!/usr/bin/env python3
"""Stuck-at fault simulation of the logic BIST. Prints the coverage report and
writes  netlist/golden.vh   good signatures for several pattern counts
        build/faults.hex    every fault with its predicted signature, for tb_fault.v"""
import json, sys
from bistmodel import *

SNAPS = [0, 1, 2, 3, 7, 16, 64, 100, 256, 512, 1024]

def classify(d, f):
    k, i, p = d.sites[f >> 1]
    if k == "c" and p in ("D", "HOLD", "TM") and d.cells[i].kind == "WI":
        return "input pin side of a wrapper cell"
    if k == "g" and d.gates[i][2][p if p != "Y" else 0] == "test_mode" and p != "Y":
        return "test_mode input of a test point"
    return "core logic"

def main():
    d = Design.load("netlist/core_scan.json")
    n = 2 * len(d.sites)
    rep = d.collapse()
    reps = sorted(set(rep))

    # 1. all faults, uncollapsed. This also checks the collapsing rules:
    #    equivalent faults must give the same signature and first pattern.
    r = run_bist(d, list(range(n)), snaps=SNAPS)
    sig = dict(zip(range(n), r["sig"][1:]))
    good = r["sig"][0]
    for f in range(n):
        assert sig[f] == sig[rep[f]] and r["first"][f] == r["first"][rep[f]], d.describe(f)
    print(f"collapsing check: {n} faults fall into {len(reps)} classes, and all members of a class agree")

    miss = [f for f in range(n) if r["first"][f] is None]
    missc = [f for f in reps if r["first"][f] is None]
    alias = [f for f in range(n) if r["first"][f] is not None and sig[f] == good]
    print(f"golden signature after {NPAT} patterns: {good:04x}")
    print(f"faults detected: {n - len(miss)} of {n} ({100 * (n - len(miss)) / n:.2f} %), "
          f"collapsed: {len(reps) - len(missc)} of {len(reps)} ({100 * (len(reps) - len(missc)) / len(reps):.2f} %)")
    print(f"detected at the scan outputs but hidden by the MISR (aliasing): {len(alias)}")
    groups = {}
    for f in miss: groups.setdefault(classify(d, f), []).append(f)
    print("not detected by BIST:")
    for g, fs in groups.items():
        print(f"  {len(fs):3d}  {g}")
        if g != "input pin side of a wrapper cell":
            for f in fs: print(f"         {d.describe(f)}")
    with open("netlist/golden.vh", "w") as fo:
        fo.write("// Written by tools/fault_sim.py from the Python model.\n")
        fo.write(f"localparam [15:0] GOLDEN = 16'h{good:04x};   // {NPAT} patterns\n")
        fo.write("function [15:0] golden_for(input integer npat);\n    case (npat)\n")
        for k in SNAPS: fo.write(f"        {k}: golden_for = 16'h{r['snap'][k]:04x};\n")
        fo.write("        default: golden_for = 16'hxxxx;\n    endcase\nendfunction\n")
    with open("build/faults.hex", "w") as fo:
        for f in range(n): fo.write(f"{f + 2:04x}{sig[f]:04x}\n")
    json.dump([f for f in reps if r["first"][f] is None], open("build/missed.json", "w"))

    # 2. experiments
    print("\ncoverage of collapsed faults after N patterns, in %")
    marks = [1, 4, 16, 64, 256, 1024]
    print(f"  {'':44s}" + "".join(f"{m:>8d}" for m in marks) + "   missed in core logic")
    d0 = Design.load("build/core_scan_notp.json")
    # without a phase shifter, chain k is fed from LFSR stage k
    none = [1, 2, 4, 8]
    for text, dd, kw in (("test point + phase shifter (this design)", d, {}),
                         ("no test point", d0, {}),
                         ("no phase shifter", d, dict(ps=none)),
                         ("neither", d0, dict(ps=none)),
                         ("neither, and only an 8-bit LFSR", d0, dict(ps=none, lfsr_w=8, seed=0xB7))):
        rp = sorted(set(dd.collapse()))
        x = run_bist(dd, rp, **kw)["first"]
        core = sum(1 for f in rp if x[f] is None and classify(dd, f) == "core logic")
        print(f"  {text:44s}" + "".join(f"{100 * sum(1 for f in rp if x[f] is not None and x[f] < m) / len(rp):8.2f}" for m in marks)
              + f"   {core}")

    print("\nno test point, more patterns (collapsed core-logic faults missed)")
    rp = [f for f in sorted(set(d0.collapse())) if classify(d0, f) == "core logic"]
    x = run_bist(d0, rp, npat=16384)["first"]
    for m in (1024, 2048, 4096, 8192, 16384):
        print(f"  {m:6d} patterns: {sum(1 for f in rp if x[f] is None or x[f] >= m)}")

    print("\naliasing: faults that reach the scan outputs but leave a good signature")
    print("  MISR width   20 seeds x detected faults   aliased   expected (count / 2^width)")
    tot = {w: [0, 0] for w in (4, 6, 8, 10, 12, 16)}
    for k in range(20):
        q = run_bist(d, reps, npat=128, seed=(SEED * (2 * k + 1)) & 0xFFFFFF, keep=True)
        det = [i for i, f in enumerate(reps, 1) if q["first"][f] is not None]
        for w in tot:
            c = Compactor(w, len(reps) + 1)
            for o in q["stream"]: c.step(o)
            s = c.all()
            tot[w][0] += len(det)
            tot[w][1] += sum(1 for i in det if s[i] == s[0])
    for w, (n1, a) in tot.items(): print(f"  {w:10d}   {n1:26d}   {a:7d}   {n1 / 2**w:.2f}")

if __name__ == "__main__":
    main()
