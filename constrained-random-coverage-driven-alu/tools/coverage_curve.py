#!/usr/bin/env python3
"""Coverage against the number of operations, average of 20 seeds, W = 32."""
import os, re, subprocess, collections
import matplotlib; matplotlib.use("Agg")
import matplotlib.pyplot as plt
os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SEEDS, N = 20, 300000
STYLE = {"uniform": ("#8a8f98", "Uniform random"), "constrained": ("#2f6fd0", "Constrained random"),
         "feedback": ("#d9601a", "Coverage-driven (feedback)")}
fig, ax = plt.subplots(figsize=(8.6, 4.6), dpi=150)
rows = {}
for mode, (color, label) in STYLE.items():
    acc = collections.defaultdict(list)
    for s in range(1, SEEDS + 1):
        out = subprocess.run(["./build/w32/Vtb_top", f"+MODE={mode}", f"+N={N}", "+CURVE", f"+verilator+seed+{s}"],
                             capture_output=True, text=True, check=True).stdout
        assert "RESULT PASS" in out
        for n, p in re.findall(r"CURVE (\d+) ([\d.]+)", out): acc[int(n)].append(float(p))
    xs = sorted(acc); ys = [sum(acc[x]) / len(acc[x]) for x in xs]
    rows[mode] = dict(zip(xs, ys))
    ax.plot(xs, ys, color=color, lw=2.2)
    at = {"uniform": -1, "constrained": 17, "feedback": 12}[mode]
    dy = {"uniform": 4, "constrained": -14, "feedback": 4}[mode]
    ax.annotate(label, (xs[at], ys[at]), textcoords="offset points", xytext=({"uniform": 0, "constrained": 8, "feedback": -10}[mode], dy),
                color=color, fontweight="bold", ha="right" if mode != "constrained" else "left")
ax.set_xscale("log"); ax.set_ylim(0, 105); ax.set_xlabel("Operations"); ax.set_ylabel("Functional coverage (%)")
ax.set_title(f"How fast does each kind of stimulus fill the coverage? (W = 32, {SEEDS} seeds)", fontsize=10.5, loc="left")
ax.grid(alpha=.25); [ax.spines[k].set_visible(False) for k in ("top", "right")]
fig.tight_layout(); fig.savefig("docs/coverage.png")
marks = sorted(rows["uniform"])
print("Average coverage in percent, W = 32, 20 seeds")
print(f"{'operations':>10}" + "".join(f"{m:>14}" for m in STYLE))
for x in marks: print(f"{x:>10}" + "".join(f"{rows[m][x]:>14.2f}" for m in STYLE))
