#!/usr/bin/env python3
"""How many iterations and guard bits are enough? Tries all 65,536 angles for each choice.
Usage: python3 tools/study.py docs/accuracy.png"""
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from cordic_model import sincos, error

p = np.arange(65536)
Ns, Gs = [8, 10, 12, 13, 14, 15, 16, 17, 18], [0, 1, 2, 3, 4, 5, 6, 8]
worst = {}
print("Worst error over all 65,536 angles, in LSBs of a 16-bit result (0.50 is ideal rounding)")
print(" iterations |" + "".join(f"  G={g:<3d}" for g in Gs))
for n in Ns:
    row = []
    for g in Gs:
        s, c = sincos(p, n=n, g=g)
        es, ec = error(p, s, c)
        worst[n, g] = max(abs(es).max(), abs(ec).max())
        row.append(worst[n, g])
    print(f" {n:10d} |" + "".join(f"{v:7.2f}" for v in row))

fig, ax = plt.subplots(1, 2, figsize=(12, 4))
for g, col in zip([0, 2, 4, 6], ["#b0413e", "#d08c2f", "#3a7ca5", "#2f6b4f"]):
    ax[0].plot(Ns, [worst[n, g] for n in Ns], marker="o", color=col, label=f"{g} guard bits")
ax[0].axhline(0.5, color="gray", ls="--", lw=1)
ax[0].text(8, 0.41, "ideal rounding", color="gray", fontsize=9)
ax[0].set_yscale("log")
ax[0].set_yticks([0.5, 1, 2, 5, 10, 20, 50], ["0.5", "1", "2", "5", "10", "20", "50"])
ax[0].set_xlabel("iterations")
ax[0].set_ylabel("worst error (LSB)")
ax[0].set_title("Worst error over all 65,536 angles")
ax[0].legend(frameon=False)
s, c = sincos(p)
es, _ = error(p, s, c)
ax[1].plot(p * 360 / 65536, es, ",", color="#3a7ca5")
ax[1].set_xlim(0, 360)
ax[1].set_xticks(range(0, 361, 45))
ax[1].set_xlabel("angle (degrees)")
ax[1].set_ylabel("error of sin (LSB)")
ax[1].set_title("Default design: 16 iterations, 6 guard bits")
for a in ax:
    for sp in ("top", "right"):
        a.spines[sp].set_visible(False)
plt.tight_layout()
plt.savefig(sys.argv[1], dpi=130)
