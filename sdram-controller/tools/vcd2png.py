#!/usr/bin/env python3
"""
vcd2png.py - render selected signals from a VCD file as a timing-diagram PNG.

Usage:
  python3 tools/vcd2png.py <file.vcd> <out.png> <t_start_ns> <t_end_ns> sig1 sig2 ...

Signal names are matched against the hierarchical name's tail, e.g.
"dut.done" or just "done" (first match wins). Multi-bit signals are drawn
as bus "hexagons" with the hex value printed inside.
"""
import sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


def add(lst, t, v):
    # keep only the final value at a timestamp (drops zero-width delta glitches)
    if lst and lst[-1][0] == t:
        lst.pop()
    if lst and lst[-1][1] == v:
        return
    lst.append((t, v))


def parse_vcd(path, wanted):
    ids, widths, names = {}, {}, {}
    scope = []
    changes = {}
    tscale = 1.0  # in ns
    t = 0
    with open(path, "r", errors="ignore") as f:
        header = True
        for line in f:
            s = line.strip()
            if not s:
                continue
            if header:
                if s.startswith("$timescale"):
                    ts = s.replace("$timescale", "").replace("$end", "").strip()
                    if not ts:
                        ts = next(f).strip()
                    num = "".join(c for c in ts if c.isdigit()) or "1"
                    unit = ts.lstrip("0123456789 ").strip()
                    mult = {"s": 1e9, "ms": 1e6, "us": 1e3, "ns": 1, "ps": 1e-3, "fs": 1e-6}.get(unit, 1)
                    tscale = int(num) * mult
                elif s.startswith("$scope"):
                    scope.append(s.split()[2])
                elif s.startswith("$upscope"):
                    scope.pop()
                elif s.startswith("$var"):
                    p = s.split()
                    w, code, name = int(p[2]), p[3], p[4]
                    full = ".".join(scope + [name])
                    for wn in wanted:
                        if wn not in names.values() and (full == wn or full.endswith("." + wn)):
                            if code not in ids:
                                ids[code] = wn
                                widths[code] = w
                                names[code] = wn
                                changes[wn] = []
                elif s.startswith("$enddefinitions"):
                    header = False
                continue
            if s[0] == "#":
                t = int(s[1:]) * tscale
            elif s[0] in "01xzXZ" and len(s) > 1 and s[1:] in ids:
                add(changes[ids[s[1:]]], t, s[0])
            elif s[0] in "bB":
                val, code = s[1:].split()
                if code in ids:
                    add(changes[ids[code]], t, val)
    width_by_name = {names[c]: widths[c] for c in ids}
    return changes, width_by_name


def to_hex(v, name=""):
    if name.endswith("_text"):            # ASCII signal: print the letters
        v = v.zfill(32)
        return "".join(chr(int(v[i:i+8], 2)) for i in range(0, len(v), 8)).replace("\0", "").strip()
    if v.strip("zZ") == "":
        return ""
    if any(c in "xXzZ" for c in v):
        return "x"
    return format(int(v, 2), "X")


def main():
    vcd, out, t0, t1 = sys.argv[1], sys.argv[2], float(sys.argv[3]), float(sys.argv[4])
    sigs = sys.argv[5:]
    ch, wd = parse_vcd(vcd, sigs)
    sigs = [s for s in sigs if s in ch]
    fig, ax = plt.subplots(figsize=(14, 0.55 * len(sigs) + 1.0))
    for row, s in enumerate(sigs):
        y = len(sigs) - 1 - row
        ev = ch[s]
        # value at t0
        cur = None
        pts = []
        for (t, v) in ev:
            if t <= t0:
                cur = v
            elif t < t1:
                pts.append((t, v))
        seq = [(t0, cur if cur is not None else "x")] + pts + [(t1, None)]
        for (ta, va), (tb, _) in zip(seq[:-1], seq[1:]):
            if wd[s] == 1:
                lvl = y + (0.75 if va == "1" else 0.1)
                col = "red" if va in "xXzZ" else "tab:blue"
                ax.plot([ta, tb], [lvl, lvl], color=col, lw=1.5)
            else:
                d = min(0.15 * (t1 - t0) / 200, (tb - ta) / 3)
                xs = [ta, ta + d, tb - d, tb, tb - d, ta + d, ta]
                ys = [y + 0.42, y + 0.75, y + 0.75, y + 0.42, y + 0.1, y + 0.1, y + 0.42]
                ax.plot(xs, ys, color="tab:green", lw=1)
                if tb - ta > (t1 - t0) / 60:
                    ax.text((ta + tb) / 2, y + 0.42, to_hex(va, s), ha="center", va="center", fontsize=7)
        # vertical edges for 1-bit
        if wd[s] == 1:
            for (t, v) in pts:
                ax.plot([t, t], [y + 0.1, y + 0.75], color="tab:blue", lw=1.5)
    ax.set_yticks([len(sigs) - 1 - i + 0.42 for i in range(len(sigs))])
    ax.set_yticklabels(sigs, fontsize=9)
    ax.set_xlim(t0, t1)
    ax.set_xlabel("time (ns)")
    ax.grid(axis="x", alpha=0.3)
    for sp in ["top", "right"]:
        ax.spines[sp].set_visible(False)
    plt.tight_layout()
    plt.savefig(out, dpi=130)
    print("wrote", out)


if __name__ == "__main__":
    main()
