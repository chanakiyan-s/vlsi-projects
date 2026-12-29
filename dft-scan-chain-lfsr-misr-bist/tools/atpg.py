#!/usr/bin/env python3
"""Deterministic test patterns for the external scan mode, made with SAT.

For one fault, build a good and a faulty copy of the capture logic and ask
Yosys' SAT solver for an input that makes them differ.
  satisfiable   -> the input is a test pattern
  unsatisfiable -> no pattern exists: the fault is untestable (redundant logic)

Writes netlist/topup.hex  patterns for the faults that BIST misses
       netlist/full.hex   a stand-alone pattern set for all faults
Each line: pins[12:0], load image[55:0], expected image[55:0]."""
import json, random, re, subprocess, sys
from bistmodel import *
from dftlib import Design, FUNC
from fault_sim import classify

random.seed(2026)

def comb(d, name, fault):
    """Capture logic as Verilog: s = scan image in cell order, p = pins."""
    n = len(d.cells)
    site, v = (d.sites[fault >> 1], fault & 1) if fault is not None else (None, 0)
    F = lambda s, x: f"1'b{v}" if s == site else x
    ids = {}
    q = lambda net: net if net.startswith("1'b") else ids.setdefault(net, f"w{len(ids)}")
    L = [f"module {name}(input [{n-1}:0] s, input [{n-1}:0] p, output [{n-1}:0] o);"]
    body = [f"assign {q('test_mode')} = 1'b1;"]
    for i, c in enumerate(d.cells):
        body.append(f"assign {q(c.q)} = {F(('c', i, 'Q'), f's[{i}]')};")
        if c.kind == "WI":
            pin = F(("c", i, "D"), f"p[{i}]")
            body.append(f"assign {q(c.core)} = " + F(("c", i, "CORE"), f"{F(('c', i, 'TM'), chr(49) + chr(39) + 'b1')} ? {q(c.q)} : {pin}") + ";")
            hold = F(("c", i, "HOLD"), "1'b0")
            nxt = f"{hold} ? s[{i}] : {pin}"
        else:
            nxt = F(("c", i, "D"), q(c.d))
        if site == ("c", i, "SE") and v == 1:      # captures its neighbour instead of d
            nxt = "1'b0" if c.pos == 0 else q(d.grid[c.chain, c.pos - 1].q)
        body.append(f"assign o[{i}] = {F(('c', i, 'Q'), nxt)};")
    for i, (t, y, a) in enumerate(d.gates):
        body.append(f"assign {q(y)} = " + F(("g", i, "Y"), FUNC[t].format(*[F(("g", i, k), q(x)) for k, x in enumerate(a)])) + ";")
    return "\n".join(L + [f"wire {x};" for x in ids.values()] + body + ["endmodule"]) + "\n"

def solve(d, fault):
    k, i, pin = d.sites[fault >> 1]
    # Broken shifting is not a capture problem. The chain flush must find it.
    assert not (pin == "SI" or (pin == "SE" and not fault & 1)), "flush missed " + d.describe(fault)
    n = len(d.cells)
    v = comb(d, "good", None) + comb(d, "bad", fault) + f"""
module miter(input [{n-1}:0] s, input [{n-1}:0] p, output diff);
wire [{n-1}:0] a, b;
good g(s, p, a); bad f(s, p, b);
assign diff = a != b;
endmodule
"""
    open("build/miter.v", "w").write(v)
    r = subprocess.run(["yosys", "-p", "read_verilog build/miter.v; hierarchy -top miter; proc; flatten; opt -full; "
                        "sat -set diff 1 -show s -show p miter"], capture_output=True, text=True)
    if "SAT solving finished - no model found" in r.stdout: return None
    assert "SAT solving finished - model found" in r.stdout, r.stdout[-2000:] + r.stderr
    val = {m[1]: m[2] for m in re.finditer(r"^\s+\\(s|p)\s+.*?([01x]+)\s*$", r.stdout, re.M)}
    return [[int(c == "1") for c in reversed(val[k].zfill(n))] for k in "sp"]

class Session:
    """The tester's view, with overlapped shifting, all faults in parallel."""
    def __init__(self, d, faults):
        self.d, self.m = d, Machine(d, faults)
        self.S = [0] * len(d.cells)
        self.det, self.valid = 0, False
    def shift(self, S, image, pins, compare):
        m, d, diff = self.m, self.d, 0
        for k in range(d.length):
            if compare:
                for x in m.so(S): diff |= x ^ (m.all if x & 1 else 0)
            si = [m.all if image[c][d.length - 1 - k] else 0 for c in range(d.nchain)]
            S = m.step(S, si, m.all, m.all, 0, pins, m.all)
        return S, diff
    def apply(self, s, p):
        """s, p in cell order; returns the captured good response in cell order"""
        d, m = self.d, self.m
        image = [[0] * d.length for _ in range(d.nchain)]
        for i, c in enumerate(d.cells): image[c.chain][c.pos] = s[i]
        pins = [m.all if x else 0 for x in p]
        self.S, diff = self.shift(self.S, image, pins, self.valid)
        self.det |= diff
        self.S = m.step(self.S, [0] * d.nchain, 0, m.all, 0, pins, m.all)
        self.valid = True
        return [x & 1 for x in self.S]
    def peek(self):
        """what would be detected if the test stopped here"""
        _, diff = self.shift(self.S, [[0] * self.d.length] * self.d.nchain, [0] * len(self.d.cells), True)
        return self.det | diff

def random_fill(d, fault, s, p, tries=60):
    """Most bits of a SAT pattern do not matter for its own fault. Randomise as
    many as possible, so that the pattern also finds other faults by luck."""
    ok = lambda s, p: (lambda q: (q.apply(s, p), q.peek())[1] >> 1 & 1)(Session(d, [fault]))
    assert ok(s, p), "SAT pattern does not detect its own fault: " + d.describe(fault)
    for t in range(tries):
        rate = random.choice((0.5, 0.3, 0.1, 0.03))
        flip = lambda v: [x ^ (random.random() < rate) for x in v]
        a, b = flip(s), flip(p)
        if ok(a, b): s, p = a, b
    return s, p

def flush_pattern(d):
    """0011 repeated along every chain: tests the shift path and all transitions"""
    return [int(c.pos % 4 >= 2) for c in d.cells], [0] * len(d.cells)

def line(d, s, p, o):
    img = lambda b: sum(b[i] << (c.chain * d.length + c.pos) for i, c in enumerate(d.cells))
    pin = sum(p[i] << i for i, c in enumerate(d.cells) if c.kind == "WI")
    return f"{pin:04x} {img(s):014x} {img(o):014x}"

def generate(d, targets, path):
    pats = [flush_pattern(d)]
    ses = Session(d, targets)
    ses.apply(*pats[0])
    untest = []
    todo = list(targets)
    idx = {f: k for k, f in enumerate(targets, 1)}
    while True:
        seen = ses.peek()
        todo = [f for f in todo if not seen >> idx[f] & 1]
        if not todo: break
        f = todo[-1]
        r = solve(d, f)
        if r is None:
            untest.append(f); todo.remove(f); continue
        r = random_fill(d, f, *r)
        pats.append(r); ses.apply(*r)
    # static compaction: drop any pattern that is not needed
    want = ses.peek()
    def run(ps):
        s = Session(d, targets)
        out = [s.apply(*q) for q in ps]
        return s.peek(), out
    k = 1
    while k < len(pats):
        t = pats[:k] + pats[k + 1:]
        if run(t)[0] & want == want: pats = t
        else: k += 1
    det, out = run(pats)
    with open(path, "w") as fo:
        for (s, p), o in zip(pats, out): fo.write(line(d, s, p, o) + "\n")
    return pats, [f for f in targets if det >> idx[f] & 1], untest

if __name__ == "__main__":
    d = Design.load("netlist/core_scan.json")
    miss = json.load(open("build/missed.json"))
    L = d.length
    pats, det, un = generate(d, miss, "netlist/topup.hex")
    print(f"faults missed by BIST (collapsed): {len(miss)}")
    print(f"  {len(det)} detected by {len(pats)} external scan patterns, {len(pats) * (L + 1) + L} tester clocks")
    print(f"  {len(un)} proved untestable through the scan chains:")
    json.dump(dict(ate=det, untestable=un), open("build/topup.json", "w"))
    func = [f for f in un if classify(d, f) != "core logic"]
    red = [f for f in un if classify(d, f) == "core logic"]
    print(f"     {len(func)} make the chip stay in test mode, so only a functional test can see them")
    print(f"     {len(red)} are redundant, no test of any kind exists:")
    for f in red: print(f"        {d.describe(f)}")
    reps = sorted(set(d.collapse()))
    n = len(reps)
    print(f"  final stuck-at coverage, collapsed: {n - len(un)} of {n} by scan, {n - len(red)} of {n} with the functional test, "
          f"{len(red)} redundant")
    pats, det, un2 = generate(d, reps, "netlist/full.hex")
    # The blocking of the pins is active only during BIST, so only BIST can test it.
    only_bist = set(un2) - set(un)
    assert set(un) <= set(un2)
    assert all(d.sites[f >> 1][2] == "HOLD" and not f & 1 for f in only_bist), only_bist
    print(f"\nstand-alone pattern set: {len(pats)} deterministic patterns detect {len(det)} of {n} faults "
          f"(all that the external scan mode can test; {len(only_bist)} pin-blocking faults show only in BIST), {len(pats) * (L + 1) + L} clocks, {len(pats) * d.nchain * L * 2} bits of tester memory")
    rep, hit = d.collapse(), set(det)
    with open("build/full_det.hex", "w") as fo:
        for r in rep: fo.write(f"{int(r in hit)}\n")
    with open("build/ate_faults.hex", "w") as fo:
        for f in miss: fo.write(f"{f + 2:04x}{int(f in un):02x}{int(f in red):02x}\n")
