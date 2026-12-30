#!/usr/bin/env python3
"""Plants one bug at a time in a temporary copy and asks two questions:
     simulation: in which clock does the self-checking testbench see it?
     formal:     which rules does PDR refute, and how short is the shortest counterexample?
   Your RTL is never touched. Usage: python3 formal/mutants.py   (make bugs, about 10 minutes)"""
import glob, os, re, subprocess, sys, tempfile
import fv

W = tempfile.mkdtemp()
F, A, M = "sync_fifo", "rr_arbiter", "stream_merge"
BUGS = [  # description | file | original | broken | device | sizes in formal
    ("full one word too early", F, "FULL  = DEPTH[LW-1:0]", "FULL  = LAST_I[LW-1:0]", "fifo", dict(DW=8, DEPTH=4)),
    ("full FIFO still accepts", F, "in_ready  = (count != FULL)", "in_ready  = 1'b1", "fifo", dict(DW=8, DEPTH=4)),
    ("empty FIFO still gives", F, "out_valid = (count != 0)", "out_valid = 1'b1", "fifo", dict(DW=8, DEPTH=4)),
    ("write pointer wraps at 8, not at DEPTH", F, "wptr <= (wptr == LAST) ? {PW{1'b0}} : wptr + 1'b1", "wptr <= wptr + 1'b1", "fifo", dict(DW=8, DEPTH=5)),
    ("read pointer wraps one too early", F, "rptr <= (rptr == LAST)", "rptr <= (rptr == LAST - 1'b1)", "fifo", dict(DW=8, DEPTH=4)),
    ("push and pop together counts as push", F, "if (push && !pop) count", "if (push) count", "fifo", dict(DW=8, DEPTH=4)),
    ("push and pop together counts as pop", F, "if (pop && !push) count", "if (pop) count", "fifo", dict(DW=8, DEPTH=4)),
    ("refused word overwrites memory", F, "if (push) mem", "if (in_valid) mem", "fifo", dict(DW=8, DEPTH=4)),
    ("reset forgets the read pointer", F, "wptr <= 0; rptr <= 0; count", "wptr <= 0; count", "fifo", dict(DW=8, DEPTH=4)),
    ("RARE: one data value of 2^32 is damaged", F, "mem[wptr] <= in_data;", "mem[wptr] <= in_data ^ {31'b0, in_data == 32'hC0FFEE42};", "fifo", dict(DW=32, DEPTH=2)),
    ("RARE: word lost after 100 full clocks in a row", F, "if (push && !pop) count <= count + 1'b1;",
     "if (push && !pop) count <= count + 1'b1;\n            stall <= (count == FULL) ? stall + 1'b1 : 7'd0;\n            if (stall == 7'd99 && !pop) count <= count - 1'b1;", "fifo", dict(DW=8, DEPTH=4)),
    ("turn moves on without a transfer", A, "gnt == 0 || accept", "1'b1", "arb", dict(N=4)),
    ("grant stays after its requester gave up", A, "keep   = held & req", "keep   = held", "arb", dict(N=4)),
    ("better request steals a stalled grant", A, "(keep != 0) ? keep : pick", "pick", "arb", dict(N=4)),
    ("winner keeps the best place", A, "~(gnt | (gnt - 1'b1))", "~(gnt - 1'b1)", "arb", dict(N=4)),
    ("no wrap-around", A, "(first != 0) ? first : req", "first", "arb", dict(N=4)),
    ("fixed priority instead of round robin", A, "if (gnt != 0) above <=", "if (1'b0) above <=", "arb", dict(N=4)),
    ("several grants at once", A, "pool & (~pool + 1'b1)", "pool", "arb", dict(N=4)),
    ("reset forgets the turn", A, "above <= 0; held <= 0;", "held <= 0;", "arb", dict(N=4)),
    ("every FIFO moves when one is read", M, "gnt[g] && out_ready", "out_ready", "merge", dict(N=2, DW=8, DEPTH=2)),
    ("FIFO moves although the output stalls", M, "gnt[g] && out_ready", "gnt[g]", "merge", dict(N=2, DW=8, DEPTH=2)),
    ("arbiter does not know about the stall", M, ".accept(out_ready)", ".accept(1'b1)", "merge", dict(N=2, DW=8, DEPTH=2)),
    ("arbiter believes there is always a stall", M, ".accept(out_ready)", ".accept(1'b0)", "merge", dict(N=2, DW=8, DEPTH=2)),
    ("data of all FIFOs mixed together", M, "if (gnt[i]) begin", "if (f_valid[i]) begin", "merge", dict(N=2, DW=8, DEPTH=2)),
    ("source number of the neighbour", M, "| i[SW-1:0]", "| ~i[SW-1:0]", "merge", dict(N=2, DW=8, DEPTH=2)),
    ("source number can be 3 with 3 inputs", M, "| i[SW-1:0]", "| (i[SW-1:0] + 1'b1)", "merge", dict(N=3, DW=1, DEPTH=2)),
]
RULES = "F1 F2 F3 F4 F5 A1 A2 A3 A4 A5 A6 M1 M2 M3 M4 M5 M6 M7".split()


def simulate(rtl, dev, p, clocks, seed=1):
    par = [f"-Ptb_{dev}.{k}={v}" for k, v in dict(p, CLOCKS=clocks, SEED=seed).items()]
    subprocess.run(["iverilog", "-g2012", f"-I{fv.ROOT}/formal", "-s", "tb_" + dev, "-o", W + "/t.vvp", *par, *rtl,
                    f"{fv.ROOT}/formal/{dev}_checker.v", f"{fv.ROOT}/tb/tb_{dev}.v"], check=True)
    o = subprocess.run(["vvp", W + "/t.vvp", "+stop"], capture_output=True, text=True).stdout
    if "TB PASSED" in o:
        return None, "PROPERTY FAILED" in o
    m = re.search(r"TB FAILED at clock (\d+)", o)
    return (int(m.group(1)) if m else "end of test"), "PROPERTY FAILED" in o


def formal(rtl, dev, p):
    names, _ = fv.build_aig(W + "/m.aig", "f_" + dev, p, rtl=rtl)
    r, sec = fv.pdr(W + "/m.aig", names, 300)
    return sorted(n[:2] for n in names if r[n][0] == "FAILS"), max((v[1] for v in r.values() if v[1]), default=0), sec


SIM = 20000
for dev, p in (("fifo", dict(DW=8, DEPTH=4)), ("arb", dict(N=4)), ("merge", dict(N=2, DW=8, DEPTH=2))):
    if simulate(fv.RTL, dev, p, SIM) != (None, False) or formal(fv.RTL, dev, p)[0]:
        sys.exit("the original design does not pass")

print(f"Simulation: {SIM} clocks. Column BMC: length of the shortest counterexample. The reset clocks are counted.\n")
print(f"{'bug':48} {'simulation':>12} {'BMC':>8}  rules refuted by PDR")
broken, by_sim, by_formal = set(), 0, 0
for name, f, a, b, dev, p in BUGS:
    d = tempfile.mkdtemp(dir=W)
    rtl = []
    for src in fv.RTL:
        s = open(src).read()
        if os.path.basename(src) == f + ".v":
            if s.count(a) != 1:
                sys.exit("pattern not found: " + name)
            s = s.replace(a, b)
            if "stall" in b:
                s = s.replace("reg [LW-1:0] count;", "reg [LW-1:0] count;\n    reg [6:0] stall = 0;")
        rtl.append(f"{d}/{os.path.basename(src)}")
        open(rtl[-1], "w").write(s)
    clk, _ = simulate(rtl, dev, p, SIM)
    rules, length, sec = formal(rtl, dev, p)
    broken |= set(rules)
    fv.build_smt2(W + "/m.smt2", "f_" + dev, p, rtl=rtl)
    n, bn, bsec = fv.bmc(W + "/m.smt2", 20, timeout=60)
    if bn and not set(x[:2] for x in bn) <= set(rules):
        sys.exit(f"the two engines disagree: {name}: {bn} {rules}")
    by_sim += clk is not None
    by_formal += bool(rules)
    print(f"{name:48} {'MISSED' if clk is None else clk:>12} {'> 20' if n is None else n:>8}  {' '.join(rules) or 'none'}", flush=True)
    if "RARE" in name:
        c2 = [simulate(rtl, dev, p, 1000000, s)[0] for s in (2, 3, 4)]
        print(f"{'   3 more simulations of 1,000,000 clocks each':48} {', '.join('MISSED' if c is None else 'clock ' + str(c) for c in c2)}; PDR: {sec:.1f} s, trace of {length} clocks", flush=True)
print(f"\n{len(BUGS)} bugs: simulation caught {by_sim}, formal caught {by_formal}")
never = [r for r in RULES if r not in broken]
print("Rules that no bug has broken: " + (" ".join(never) or "none"))
print("TEST PASSED" if by_formal == len(BUGS) else "TEST FAILED")
sys.exit(by_formal != len(BUGS))
