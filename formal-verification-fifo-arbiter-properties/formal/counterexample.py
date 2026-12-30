#!/usr/bin/env python3
"""1. docs/counterexample.png: the trace that the solver finds for the rare data bug.
   2. Prints the start state that breaks k-induction when the lemmas are missing."""
import os, re, subprocess, tempfile
import fv

W = tempfile.mkdtemp()


def values(vcd):
    """{signal name without hierarchy: [value at each clock]}, sampled at the rising edges."""
    ids, now, out, t = {}, {}, {}, None
    def sample():
        if now.get("clk") == 1:
            for n, v in now.items():
                out.setdefault(n, []).append(v)
    for l in open(vcd):
        l = l.strip()
        if m := re.match(r"\$var \S+ \d+ (\S+) (\S+)", l):
            ids.setdefault(m.group(1), []).append(m.group(2).split(".")[-1])
        elif l.startswith("#"):
            sample()
        elif l and l[0] in "01bx" and not l.startswith("$"):
            v, i = (l[1:].split() if l[0] == "b" else (l[0], l[1:].strip()))
            for n in ids.get(i, []):
                now[n] = int(v.replace("x", "0"), 2)
    sample()
    return out


# 1. the bug: one of 2^32 data values is damaged
src = open(f"{fv.ROOT}/rtl/sync_fifo.v").read()
bad = src.replace("mem[wptr] <= in_data;", "mem[wptr] <= in_data ^ {31'b0, in_data == 32'hC0FFEE42};")
assert bad != src
open(W + "/sync_fifo.v", "w").write(bad)
rtl = [W + "/sync_fifo.v"] + [f for f in fv.RTL if not f.endswith("sync_fifo.v")]
fv.build_smt2(W + "/x.smt2", "f_fifo", dict(DW=32, DEPTH=2), rtl=rtl)
clk, names, _ = fv.bmc(W + "/x.smt2", 10, "--dump-vcd", W + "/cex.vcd")
print(f"rare data bug: {names} fails in clock {clk}")
subprocess.run(["python3", f"{fv.ROOT}/tools/vcd2png.py", W + "/cex.vcd", f"{fv.ROOT}/docs/counterexample.png", "0", str(10 * clk),
                "clk", "rst_n", "in_valid", "in_ready", "in_data", "track", "out_valid", "out_ready", "out_data", "t_on", "t_data"], check=True)

# 2. induction without lemmas starts in a state that the FIFO can never reach
fv.build_smt2(W + "/y.smt2", "f_fifo", dict(DW=8, DEPTH=4))
res, names, _ = fv.induction(W + "/y.smt2", 2, "--dump-vcd", W + "/ind.vcd")
v = values(W + "/ind.vcd")
print(f"induction without lemmas: {res} at {names}")
for n in "rst_n in_valid out_ready wptr rptr count m_level t_on t_ahead t_data out_valid out_data".split():
    print(f"  {n:10}", *(f"{x:4}" for x in v[n]))
