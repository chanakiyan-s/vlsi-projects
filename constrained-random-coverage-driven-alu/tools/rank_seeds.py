#!/usr/bin/env python3
"""Merge the coverage of many short runs and find a small set of seeds that keeps all of it.
This is what coverage tools call "merging" and "test ranking"."""
import os, subprocess
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
RUNS, N = 100, 2000
os.makedirs("sim/cov", exist_ok=True)
cov = {}
for s in range(1, RUNS + 1):
    f = f"sim/cov/s{s}.txt"
    out = subprocess.run(["./build/w32/Vtb_top", "+MODE=constrained", f"+N={N}", f"+COV={f}", f"+verilator+seed+{s}"],
                         capture_output=True, text=True, check=True).stdout
    assert "RESULT PASS" in out
    lines = [l.split() for l in open(f)]
    total = len(lines)
    cov[s] = {b for b, h in lines if int(h) > 0}
single = [100 * len(c) / total for c in cov.values()]
print(f"{RUNS} constrained-random runs with {N} operations each, W = 32, {total} bins")
print(f"one run alone: {min(single):.2f}% to {max(single):.2f}%")
merged = set()
for s in range(1, RUNS + 1):
    merged |= cov[s]
    if s in (1, 2, 5, 10, 20, 50, 100): print(f"merged after {s:>3} runs: {100*len(merged)/total:6.2f}%")
left, order = set(merged), []
while left:
    best = max(cov, key=lambda s: (len(cov[s] & left), -s))
    gain = len(cov[best] & left); left -= cov[best]; order.append((best, gain))
print(f"\nranked: {len(order)} of {RUNS} seeds give the same merged coverage")
print("seed (new bins): " + ", ".join(f"{s} ({g})" for s, g in order))
missing = sorted({b for b, _ in lines} - merged)
print(f"open bins after merging: {missing if missing else 'none'}")
