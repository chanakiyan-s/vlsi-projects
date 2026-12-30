#!/usr/bin/env python3
"""Draws docs/waveform.png: the same three words through the three word crossings."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from vcd2png import parse_vcd, to_hex

T0, T1 = 15, 395
groups = [("", ["s_clk", "d_clk"]),
          ("cdc_hs4: two round trips per word", ["hs4.req", "hs4.req_d", "hs4.ack", "hs4.ack_s", "hs4.held_x", "hs4.d_valid", "hs4.d_data"]),
          ("cdc_hs2: every flip of req is a word", ["hs2.req", "hs2.req_d", "hs2.ack", "hs2.ack_s", "hs2.held_x", "hs2.d_valid", "hs2.d_data"]),
          ("cdc_fifo2: two words on the way at once", ["fifo2.wg", "fifo2.wg_d", "fifo2.rg", "fifo2.rg_s", "fifo2.c0", "fifo2.c1", "fifo2.d_valid", "fifo2.d_data"])]
ch, wd = parse_vcd("sim/wave.vcd", [s for _, g in groups for s in g])
rows = sum(len(g) + 1 for _, g in groups)
fig, ax = plt.subplots(figsize=(14, 0.36 * rows))
y, ticks = rows, []
SRC, DST = "#2a6fbb", "#c2571a"
for title, sigs in groups:
    y -= 1
    ax.text(T0, y + 0.25, title, fontsize=10, fontweight="bold")
    for s in sigs:
        y -= 1
        leaf = s.split(".")[-1]
        col = DST if leaf in ("d_clk", "req_d", "ack", "d_valid", "d_data", "wg_d", "rg") else SRC
        ticks.append((y + 0.4, s, col))
        ev = [e for e in ch[s] if e[0] <= T0][-1:] + [e for e in ch[s] if T0 < e[0] < T1]
        for i, (t, v) in enumerate(ev):
            a, b = max(t, T0), ev[i + 1][0] if i + 1 < len(ev) else T1
            if wd[s] == 1:
                lv = y + (0.75 if v == "1" else 0.08)
                ax.plot([a, b], [lv, lv], color=col, lw=1.4)
                if i: ax.plot([a, a], [y + 0.08, y + 0.75], color=col, lw=1.4)
            else:
                x = any(c in "xX" for c in v)
                ax.fill_between([a, b], y + 0.08, y + 0.75, color="#d9534f" if x else col, alpha=0.75 if x else 0.13, lw=0)
                ax.plot([a, a], [y + 0.08, y + 0.75], color=col, lw=1.2)
                if b - a > 8 and not x:
                    ax.text((a + b) / 2, y + 0.4, v.zfill(2) if wd[s] == 2 else to_hex(v), ha="center", va="center", fontsize=8)
ax.set_yticks([t[0] for t in ticks]); ax.set_yticklabels([t[1] for t in ticks], fontsize=8.5, family="monospace")
for lab, t in zip(ax.get_yticklabels(), ticks): lab.set_color(t[2])
ax.set_xlim(T0, T1); ax.set_ylim(-0.2, rows + 0.1); ax.set_xlabel("time (ns)      blue = source clock domain, orange = destination clock domain, red = data still moving on slow wires")
ax.grid(axis="x", alpha=0.25)
for sp in ("top", "right", "left"): ax.spines[sp].set_visible(False)
plt.tight_layout(); plt.savefig("docs/waveform.png", dpi=110); print("wrote docs/waveform.png")
