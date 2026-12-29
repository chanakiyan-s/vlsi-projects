#!/usr/bin/env python3
"""Short area table from the two Yosys logs: cells and flip-flops per module, then FPGA use."""
import re
import sys


def modules(path):
    """The last statistics report in the log, as {module: {cell: count}}."""
    text = open(path).read().rsplit("Printing statistics.", 1)[1]
    out, cur = {}, None
    for line in text.splitlines():
        if m := re.match(r"=== (.+) ===", line):
            cur = out.setdefault(m[1], {})
        elif (m := re.match(r"\s{5,}(\S+)\s+(\d+)$", line)) and cur is not None:
            cur[m[1]] = int(m[2])
    out.pop("design hierarchy", None)
    return out


name = lambda m: re.sub(r"^\$paramod\S*?\\(\w+).*", r"\1", m)
print(f"{'module (one copy)':<22}{'cells':>8}{'flip-flops':>12}")
for mod, cells in modules(sys.argv[1]).items():
    prim = {c: n for c, n in cells.items() if c.startswith("$_")}
    print(f"{name(mod):<22}{sum(prim.values()):>8}{sum(n for c, n in prim.items() if 'DFF' in c):>12}")
cells = next(iter(modules(sys.argv[2]).values()))
total = lambda pat: sum(n for c, n in cells.items() if re.fullmatch(pat, c))
print(f"\nXilinx 7-series: {total(r'LUT[1-6]')} LUTs, {total(r'FD[RSCP]E(_1)?')} flip-flops, "
      f"{total(r'CARRY4')} CARRY4, {total(r'RAMB36E1')} RAMB36, {total(r'RAMB18E1')} RAMB18")
