#!/usr/bin/env python3
"""Measure the 8x8 mesh: latency against load, saturation, and the deadlock test.
Writes sim/load.csv and docs/latency.png, prints a summary."""
import csv, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

CLOCKS = 20000
def run(v, o, pat, load, order, seed=1):
    out = subprocess.run([f"obj_dir/load_{v}_5_{o}/Vnoc_mesh", pat, str(load), order, str(seed), str(CLOCKS)],
                         capture_output=True, text=True)
    if out.returncode:
        sys.exit("flit check failed: " + out.stdout)
    return out.stdout.strip().split(",")

LOADS = [0.02, 0.05, 0.1, 0.12, 0.15, 0.17, 0.2, 0.22, 0.25, 0.28, 0.3, 0.33, 0.36, 0.4, 0.45, 0.5, 0.6, 0.9]
CONF = [(1, 0, "xy", "1 VC, XY"), (2, 0, "xy", "2 VCs, XY"), (4, 0, "xy", "4 VCs, XY"),
        (2, 1, "mix", "2 VCs, O1TURN"), (4, 1, "mix", "4 VCs, O1TURN")]
PATS = ["uniform", "transpose", "tornado", "hotspot"]
jobs = [(v, o, p, l, r) for v, o, r, _ in CONF for p in PATS for l in LOADS]
pool = ThreadPoolExecutor(os.cpu_count())
res = dict(zip(jobs, pool.map(lambda j: run(*j), jobs)))
with open("sim/load.csv", "w", newline="") as f:
    w = csv.writer(f)
    w.writerow("pattern,vcs,depth,o1turn,order,offered,accepted,mean_latency,p99_latency,packets,errors".split(","))
    w.writerows(res[j] for j in jobs)
if any(r[6] == "LOCKED" for r in res.values()):
    sys.exit("a safe configuration locked up")

print(f"8x8 mesh, 4-flit packets, 5 flits per VC, {CLOCKS} clocks per point")
print("Highest accepted load (flits per node per clock):")
print(f"{'':18s}" + "".join(f"{p:>11s}" for p in PATS))
for v, o, r, name in CONF:
    print(f"{name:18s}" + "".join(f"{max(float(res[v, o, p, l, r][6]) for l in LOADS):11.3f}" for p in PATS))
print("Mean latency at 2 % load, uniform traffic: " +
      ", ".join(f"{name} {res[v, o, 'uniform', 0.02, r][7]}" for v, o, r, name in CONF))

print("\nDeadlock test: XY and YX packets mixed, uniform traffic, 10 seeds each")
for v, o, load, name in ((1, 0, 0.1, "1 VC, shared"), (1, 0, 0.6, "1 VC, shared"),
                         (2, 0, 0.1, "2 VCs, shared"), (2, 0, 0.6, "2 VCs, shared"),
                         (4, 0, 0.1, "4 VCs, shared"), (4, 0, 0.6, "4 VCs, shared"),
                         (2, 1, 0.6, "2 VCs, separate"), (4, 1, 0.6, "4 VCs, separate")):
    r = list(pool.map(lambda s: run(v, o, "uniform", load, "mix", s), range(1, 11)))
    dead = sorted(int(x[7]) for x in r if x[6] == "LOCKED")
    print(f"  {name:16s} load {load}: " + (f"{len(dead)} of 10 runs locked up, at clock {dead[0]} to {dead[-1]}"
                                          if dead else f"0 of 10 locked up in {CLOCKS} clocks"))
    if o and dead: sys.exit("O1TURN locked up")

INK, SOFT = "#191919", "#666666"
fig, axes = plt.subplots(1, 2, figsize=(12, 4.8), sharey=True)
for ax, pat in zip(axes, ("uniform", "transpose")):
    for (v, o, r, name), col in zip(((1, 0, "xy", "1 VC, XY"), (2, 0, "xy", "2 VCs, XY"),
                                     (4, 0, "xy", "4 VCs, XY"), (4, 1, "mix", "4 VCs, O1TURN")),
                                    ("#257de0", "#f47230", "#00b894", "#f2a600")):
        # Above saturation the queues grow without end and the latency depends only
        # on the length of the run. So the line stops at the first such point, which
        # is off the top of the chart.
        pts = []
        for l in LOADS:
            pts.append((l, float(res[v, o, pat, l, r][7])))
            if pts[-1][1] > 200: break
        ax.plot(*zip(*pts), color=col, lw=2, marker="o", ms=6, label=name)
    ax.set_title({"uniform": "Uniform random destinations", "transpose": "Transpose: (x, y) sends to (y, x)"}[pat],
                 color=INK, fontsize=11, loc="left")
    ax.set_xlabel("Offered load (flits per node per clock)", color=SOFT)
    ax.grid(color="#e8e8e8", lw=0.8); ax.set_axisbelow(True)
    ax.tick_params(colors=SOFT); ax.set_xlim(0, 0.5); ax.set_ylim(0, 200)
    for s in ax.spines.values(): s.set_visible(False)
axes[0].set_ylabel("Mean packet latency (clocks)", color=SOFT)
axes[0].legend(frameon=False, labelcolor=INK, loc="upper left")
plt.tight_layout(); plt.savefig("docs/latency.png", dpi=130)
