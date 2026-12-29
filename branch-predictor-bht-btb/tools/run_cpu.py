#!/usr/bin/env python3
"""Runs programs on the pipelined CPU with and without the predictor.

1. Benchmarks: known answers, CPI table.
2. Random programs with many branches, loops, calls and computed jumps.
Each run must retire exactly the instructions, in order and with the same register
values, that the instruction set simulator sw/iss.py executes. The CPU must announce
each fetch to the predictor exactly once (checked in tb/cpu_tb.v). The cycle count must
also be fully explained: instructions + load-use stalls + 2 per misprediction + start-up.

  python3 tools/run_cpu.py [random programs]
"""
import os
import random
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
os.chdir(ROOT)
sys.path.insert(0, "sw")
import iss      # noqa: E402
import rvasm    # noqa: E402

MODES = [("never", 0, 0), ("bimodal", 0, 1), ("gshare", 1, 1), ("tournament", 2, 1)]
N_RANDOM = int(sys.argv[1]) if len(sys.argv) > 1 and sys.argv[1].isdigit() else 100
W = tempfile.mkdtemp()
problems, compared = [], 0


def collatz(n):
    s = 0
    while n != 1:
        n, s = (3 * n + 1 if n & 1 else n // 2), s + 1
    return s


KNOWN = {"fib": 233, "sieve": sum(all(n % d for d in range(2, n)) for n in range(2, 512)), "sort": 39,
         "matmul": sum((i + k) * (2 * k + j) for i in range(6) for j in range(6) for k in range(6)),
         "collatz": sum(collatz(n) for n in range(1, 61)), "isa_test": None}


def assemble(src, name):
    items, labels = rvasm.parse(src)
    words = [rvasm.encode(pc, op, a, labels) for (pc, op, a, _, _) in items]
    assert len(words) <= 1024, name
    path = os.path.join(W, name + ".hex")
    with open(path, "w") as f:
        f.write("\n".join("%08x" % w for w in words) + "\n")
    return words, path


def random_program(seed):
    r = random.Random(seed)
    regs = ["a%d" % i for i in range(6)] + ["t1", "t2", "t3"]     # free to use
    out, lab = ["li sp, 0x3F0"] + ["li %s, %d" % (x, r.getrandbits(32)) for x in regs], [0]
    # reserved: s0..s2 loop counters, s10 data address, s11 computed jump, t0 alternative link

    def label():
        lab[0] += 1
        return "L%d" % lab[0]

    def simple():
        a, b, c = r.choice(regs), r.choice(regs), r.choice(regs)
        k = r.random()
        if k < .55: out.append("%s %s, %s, %s" % (r.choice("add sub xor or and slt sltu sll srl sra".split()), a, b, c))
        elif k < .75: out.append("addi %s, %s, %d" % (a, b, r.randint(-2048, 2047)))
        else:
            out.append("andi s10, %s, 0x1FC" % b)
            out.append(("lw %s, 0x600(s10)" if k < .9 else "sw %s, 0x600(s10)") % a)
            if k < .9 and r.random() < .5: out.append("add %s, %s, %s" % (c, a, c))     # load-use

    def block(depth, funcs):
        for _ in range(r.randint(2, 5)):
            k = r.random()
            if k < .35:
                simple()
            elif k < .65:                                   # if, or if-else
                e, z = label(), label()
                test = r.choice("beq bne blt bge bltu bgeu".split())
                if r.random() < .5:                         # often equal or not equal
                    out.append("andi t4, %s, %d" % (r.choice(regs), r.choice([1, 1, 3, 7])))
                    out.append("%s t4, x0, %s" % (r.choice(["beq", "bne"]), e))
                else:
                    out.append("%s %s, %s, %s" % (test, r.choice(regs), r.choice(regs), e))
                for _ in range(r.randint(0, 3)): simple()
                if r.random() < .5: out.append("j " + z)
                out.append(e + ":")
                for _ in range(r.randint(0, 2)): simple()
                out.append(z + ":")
            elif k < .8 and depth < 3:                      # counted loop
                c, top = "s%d" % depth, label()
                out.append("li %s, %d" % (c, r.randint(1, 9)))
                out.append(top + ":")
                block(depth + 1, funcs)
                out.append("addi %s, %s, -1" % (c, c))
                out.append("bnez %s, %s" % (c, top))
            elif k < .93 and funcs:
                f = r.choice(funcs)
                out.append("jal %s, %s" % ("t0" if f[1] else "ra", f[0]))
            else:                                           # switch: jump into 4 instructions
                out.append("andi t4, %s, 12" % r.choice(regs))
                out.append("auipc s11, 0")
                out.append("add s11, s11, t4")
                out.append("jalr x0, s11, 12")
                for _ in range(4): out.append("addi %s, %s, %d" % (r.choice(regs), r.choice(regs), r.randint(-99, 99)))

    # functions first (jumped over), each may call the earlier ones
    out.append("j main")
    funcs = []
    for n in range(r.randint(2, 4)):
        alt = n == 0 and r.random() < .5                    # a leaf that returns through t0 (x5)
        out.append("F%d:" % n)
        if alt:
            for _ in range(3): simple()
            out.append("jr t0")
        else:
            out += ["addi sp, sp, -8", "sw ra, 0(sp)", "sw s2, 4(sp)"]
            block(2, funcs)
            out += ["lw ra, 0(sp)", "lw s2, 4(sp)", "addi sp, sp, 8", "ret"]
        funcs.append(("F%d" % n, alt))
    out.append("main:")
    for _ in range(3): block(0, funcs)
    out += ["li t4, 1", "sw t4, 0x400(x0)", "E: j E"]
    return "\n".join(out)


def build():
    src = ["tb/cpu_tb.v"] + ["cpu/" + f for f in sorted(os.listdir("cpu")) if f.endswith(".v")] + \
          ["rtl/" + f for f in sorted(os.listdir("rtl")) if f.endswith(".v")]
    for p in (0, 1, 2):
        subprocess.run(["iverilog", "-g2012", "-Icpu", "-Irtl", "-Pcpu_tb.PRED=%d" % p, "-s", "cpu_tb",
                        "-o", W + "/p%d.vvp" % p] + src, check=True)


def run(job):
    name, path, mode = job
    label, pred, en = mode
    tr = os.path.join(W, name + "." + label)
    o = subprocess.run(["vvp", W + "/p%d.vvp" % pred, "+hex=" + path, "+trace=" + tr, "+en=%d" % en],
                       capture_output=True, text=True).stdout
    line = [x for x in o.splitlines() if x.startswith("done")]
    if not line:
        return name, label, None, []
    st = {k: int(v) for k, v in (w.split("=") for w in line[0].split()[1:])}
    with open(tr) as f:
        t = f.read().split("\n")[:-1]
    os.remove(tr)
    return name, label, st, t


def check(name, label, st, trace, ref):
    global compared
    if st is None:
        problems.append("%s/%s: program did not finish" % (name, label)); return
    if st["tohost"] != 1:
        problems.append("%s/%s: wrong end code %d" % (name, label, st["tohost"]))
    if st["protocol"]:
        problems.append("%s/%s: fetches announced to the predictor twice or not at all: %d" % (name, label, st["protocol"]))
    if trace != ref:
        k = next((i for i, (a, b) in enumerate(zip(trace, ref)) if a != b), min(len(trace), len(ref)))
        problems.append("%s/%s: differs from the simulator at instruction %d" % (name, label, k))
    compared += len(trace)
    extra = st["cycles"] - len(trace) - st["stalls"] - 2 * st["redirects"]
    if extra != START_UP:
        problems.append("%s/%s: %d cycles not explained" % (name, label, extra - START_UP))


START_UP = 3        # an instruction needs three clocks from IF to MEM


def main():
    build()
    pool = ThreadPoolExecutor(os.cpu_count())
    print("Benchmarks: clocks per instruction (CPI), predictor of 32 BTB entries, 256 counters per table, 8 return addresses")
    print("%-9s %12s | %6s %8s %7s %11s | %s" % ("program", "instructions", *[m[0] for m in MODES], "wrong branches: bimodal, gshare, tournament | returns wrong"))
    tot = {m[0]: [0, 0] for m in MODES}
    for name in ("sort", "sieve", "matmul", "fib", "collatz", "isa_test"):
        with open("sw/%s.S" % name) as f:
            words, path = assemble(f.read(), name)
        ref, code, mem = iss.run(words)
        ans = int.from_bytes(mem[0x404:0x408], "little")
        if code != 1 or (KNOWN[name] is not None and ans != KNOWN[name]):
            problems.append("%s: simulator gives %d, expected %s" % (name, ans, KNOWN[name]))
        res = {}
        for (n, label, st, t) in pool.map(run, [(name, path, m) for m in MODES]):
            check(n, label, st, t, ref)
            res[label] = st or {"cycles": 0, "conds": 1, "mis_cond": 0, "rets": 0, "mis_ret": 0}
            tot[label][0] += res[label]["cycles"]; tot[label][1] += len(ref)
        cpi = [res[m[0]]["cycles"] / len(ref) for m in MODES]
        mis = ["%4.1f%%" % (100 * res[m[0]]["mis_cond"] / max(1, res[m[0]]["conds"])) for m in MODES[1:]]
        print("%-9s %12d | %6.3f %8.3f %7.3f %11.3f | %s of %d | %d of %d" % (name, len(ref), *cpi, " ".join(mis),
              res["tournament"]["conds"], res["tournament"]["mis_ret"], res["tournament"]["rets"]))
    c = [tot[m[0]][0] / tot[m[0]][1] for m in MODES]
    print("%-9s %12d | %6.3f %8.3f %7.3f %11.3f | speed-up with tournament: %.2fx" % ("total", tot["never"][1], *c, c[0] / c[3]))

    n_ins = 0
    jobs, refs = [], {}
    for s in range(0 if problems else N_RANDOM):        # no point after a failed benchmark
        name = "r%d" % s
        words, path = assemble(random_program(s), name)
        ref, code, _ = iss.run(words)
        refs[name] = ref; n_ins += len(ref)
        jobs += [(name, path, m) for m in MODES]
    cyc = {m[0]: 0 for m in MODES}
    for (n, label, st, t) in pool.map(run, jobs):
        check(n, label, st, t, refs[n])
        if st: cyc[label] += st["cycles"]
    if n_ins:
        print("\n%d random programs, %d instructions. CPI: %s" % (N_RANDOM, n_ins, ", ".join("%s %.3f" % (k, v / n_ins) for k, v in cyc.items())))
    for p in problems[:8]: print("  [ERR]", p)
    if problems: print("\n*** CPU TEST FAILED : %d problems ***" % len(problems)); sys.exit(1)
    print("\n*** CPU TEST PASSED : %d retired instructions match the instruction set simulator ***" % compared)


if __name__ == "__main__":
    try:
        main()
    finally:
        subprocess.run(["rm", "-rf", W])
