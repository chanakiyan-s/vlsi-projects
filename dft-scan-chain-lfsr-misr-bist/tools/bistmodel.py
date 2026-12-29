"""Python model of the BIST hardware and a parallel-fault simulator.

Fault simulation idea: every net is one big Python integer. Bit 0 is the good
machine and bit k is a machine that contains fault number k. One pass over the
gates therefore simulates the good circuit and more than a thousand broken
circuits together. The model is cycle-accurate: it also shifts, so faults in
the scan path itself are simulated correctly.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
from dftlib import Design, pins_of
from make_poly import find

LFSR_W, MISR_W, NPAT = 24, 16, 1024
SEED = 0xACE1B7
# phase shifter: each chain gets the XOR of three LFSR stages
PS = [0x000000] * 4
_ps = Path(__file__).parent.parent / "rtl" / "phase_shifter.v"
if _ps.exists():
    import re
    PS = [int(x, 16) for x in re.findall(r"24'h([0-9a-fA-F]+)", _ps.read_text())]

class Lfsr:
    """Fibonacci LFSR, bit 0 is the newest bit."""
    def __init__(self, w, seed):
        p = find(w) ^ (1 << w)
        self.w, self.s = w, seed
        self.t = sum(1 << (w - 1 - i) for i in range(w) if p >> i & 1)
    def step(self):
        self.s = (self.s << 1 | bin(self.s & self.t).count("1") & 1) & ((1 << self.w) - 1)

def parity(x): return bin(x).count("1") & 1

class Machine:
    """d: Design, faults: list of fault numbers (2 * site + stuck value)"""
    def __init__(self, d, faults):
        self.d, self.faults = d, faults
        self.all = (1 << (len(faults) + 1)) - 1
        m0, m1 = {}, {}
        for k, f in enumerate(faults, 1):
            m = m1 if f & 1 else m0
            m[f >> 1] = m.get(f >> 1, 0) | 1 << k
        src, V = [], {}
        A = src.append
        def var(n):
            if n == "1'b0": return "0"
            if n == "1'b1": return "ALL"
            return V.setdefault(n, f"v{len(V)}")
        def F(site, x):
            s = d.site_id[site]
            if s in m0: x = f"({x} & {self.all ^ m0[s]})"
            if s in m1: x = f"({x} | {m1[s]})"
            return x
        A("def step(S, si, se, tm, hold, pins, ALL):")
        A(f"    {var('test_mode')} = tm")
        for i, c in enumerate(d.cells):
            A(f"    {var(c.q)} = {F(('c', i, 'Q'), f'S[{i}]')}")
        for i, c in enumerate(d.cells):
            if c.kind == "WI":
                A(f"    p{i} = {F(('c', i, 'D'), f'pins[{i}]')}")
                A(f"    t = {F(('c', i, 'TM'), 'tm')}")
                A(f"    t = (t & {var(c.q)}) | (~t & p{i})")
                A(f"    {var(c.core)} = {F(('c', i, 'CORE'), 't')}")
        op = {"AND": "{} & {}", "OR": "{} | {}", "XOR": "{} ^ {}",
              "NAND": "ALL ^ ({} & {})", "NOR": "ALL ^ ({} | {})", "XNOR": "ALL ^ {} ^ {}", "NOT": "ALL ^ {}"}
        for i, (t, y, ins) in enumerate(d.gates):
            e = op[t].format(*[F(("g", i, k), var(n)) for k, n in enumerate(ins)])
            A(f"    {var(y)} = {F(('g', i, 'Y'), '(' + e + ')')}")
        out = []
        for i, c in enumerate(d.cells):
            prev = f"si[{c.chain}]" if c.pos == 0 else var(d.grid[c.chain, c.pos - 1].q)
            A(f"    e = {F(('c', i, 'SE'), 'se')}")
            if c.kind == "WI":
                A(f"    h = {F(('c', i, 'HOLD'), 'hold')}")
                # the flip-flop holds its own stored value
                dd = f"((h & S[{i}]) | (~h & p{i}))"
            else:
                dd = F(("c", i, "D"), var(c.d))
            A(f"    x{i} = (e & {F(('c', i, 'SI'), prev)}) | (~e & {dd})")
            out.append(f"x{i}")
        A(f"    return [{', '.join(out)}]")
        # scan_out is the last cell of each chain, after its Q fault
        A("def so(S):")
        A("    return [" + ", ".join(F(("c", d.cells.index(d.grid[k, d.length - 1]), "Q"),
                                       f"S[{d.cells.index(d.grid[k, d.length - 1])}]") for k in range(d.nchain)) + "]")
        ns = {}
        exec("\n".join(src), ns)
        self.step, self.so = ns["step"], ns["so"]

def run_bist(d, faults, npat=NPAT, ps=None, lfsr_w=LFSR_W, seed=SEED, keep=False, misr_w=MISR_W, snaps=()):
    """Run a complete BIST session. Returns a dict with
       first  : fault -> first pattern whose response differs, or None
       sig    : list of signatures, index 0 = good machine, k = faults[k-1]
       stream : scan_out words of every compacted shift cycle (keep=True)
       snap   : npat -> good signature for shorter runs"""
    ps = ps or PS
    m = Machine(d, faults)
    ALL, L = m.all, d.length
    S, pins = [0] * len(d.cells), [0] * len(d.cells)
    lf = Lfsr(lfsr_w, seed)
    first, seen, stream = {}, 0, []
    comp = Compactor(misr_w, len(faults) + 1)
    snap = {}
    for p in range(npat + 1):
        diff = 0
        for _ in range(L):
            if p:
                o = m.so(S)
                comp.step(o)
                if keep: stream.append(o)
                for x in o: diff |= x ^ (ALL if x & 1 else 0)
            si = [ALL if parity(lf.s & t) else 0 for t in ps]
            S = m.step(S, si, ALL, ALL, ALL, pins, ALL)
            lf.step()
        new = diff & ~seen
        while new:
            b = new & -new
            first[faults[b.bit_length() - 2]] = p - 1
            new ^= b
        seen |= diff
        if p in snaps: snap[p] = comp.sig(0)
        if p < npat:
            # The LFSR waits, but it still drives scan_in during the capture clock.
            # Only a first cell with its scan enable stuck at 1 looks at it.
            si = [ALL if parity(lf.s & t) else 0 for t in ps]
            S = m.step(S, si, 0, ALL, ALL, pins, ALL)
    return dict(first={f: first.get(f) for f in faults}, sig=comp.all(), stream=stream, snap=snap)

class Compactor:
    """MISR, all machines in parallel: one big integer per stage."""
    def __init__(self, w, n):
        self.w, self.n, self.p = w, n, find(w)
        self.r = [0] * w
    def step(self, ins):
        top = self.r[-1]
        r = [0] + self.r[:-1]
        for i in range(self.w):
            if self.p >> i & 1: r[i] ^= top
        for i, x in enumerate(ins): r[i] ^= x
        self.r = r
    def sig(self, k): return sum((self.r[i] >> k & 1) << i for i in range(self.w))
    def all(self): return [self.sig(k) for k in range(self.n)]
