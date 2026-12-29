"""The gate-level test model shared by scan_insert.py and fault_sim.py.

A Design holds
  gates : [type, output net, input nets]           in evaluation order
  cells : scan cells in chain order, see Cell
  pos   : functional outputs, name -> net
Nets are plain strings. Every pin of every gate and scan cell is a place where
a stuck-at fault can sit.
"""
import json
from dataclasses import dataclass, field

FUNC = {  # Verilog text for each gate type
    "AND": "{0} & {1}", "NAND": "~({0} & {1})", "OR": "{0} | {1}", "NOR": "~({0} | {1})",
    "XOR": "{0} ^ {1}", "XNOR": "~({0} ^ {1})", "NOT": "~{0}",
}

@dataclass
class Cell:
    kind: str         # FF, WI (input wrapper), WO (output wrapper), CP, OP (test points), PAD
    name: str         # the RTL signal this cell belongs to
    bit: int          # -1 for a scalar
    d: str            # data input net (the pin for WI)
    q: str            # flip-flop output net
    core: str = ""    # WI only: net driven into the core
    chain: int = 0
    pos: int = 0
    pins: tuple = field(default=())

    @property
    def label(self):
        return self.name + (f"_{self.bit}" if self.bit >= 0 else "")

def pins_of(cell):
    return ("D", "SI", "SE", "TM", "HOLD", "Q", "CORE") if cell.kind == "WI" else ("D", "SI", "SE", "Q")

class Design:
    def __init__(self, gates, cells, pos, nchain, length):
        self.gates, self.cells, self.pos = gates, cells, pos
        self.nchain, self.length = nchain, length
        self.grid = {(c.chain, c.pos): c for c in cells}
        # fault sites: ("g", gate index, pin) with pin = "Y" or input number,
        #              ("c", cell index, pin)
        self.sites = []
        for i, (t, y, ins) in enumerate(gates):
            self.sites += [("g", i, "Y")] + [("g", i, k) for k in range(len(ins))]
        for i, c in enumerate(cells):
            self.sites += [("c", i, p) for p in pins_of(c)]
        self.site_id = {s: i for i, s in enumerate(self.sites)}

    def describe(self, fault):
        """fault = 2 * site + stuck value"""
        k, i, p = self.sites[fault >> 1]
        sa = f"stuck-at-{fault & 1}"
        if k == "g":
            t, y, ins = self.gates[i]
            return f"{t} gate {y}, pin {'Y' if p == 'Y' else 'AB'[p] + ' (' + ins[p] + ')'} {sa}"
        return f"{self.cells[i].kind} cell {self.cells[i].label}, pin {p} {sa}"

    # Fault collapsing. Two faults are equivalent when no test can tell them
    # apart, for example any AND input stuck at 0 and its output stuck at 0.
    def collapse(self):
        n = 2 * len(self.sites)
        par = list(range(n))
        def root(x):
            while par[x] != x:
                par[x] = par[par[x]]; x = par[x]
            return x
        def join(a, b):
            a, b = sorted((root(a), root(b))); par[b] = a
        S = self.site_id
        f = lambda site, v: 2 * S[site] + v
        driver, loads, po = {}, {}, set(self.pos.values())
        for i, (t, y, ins) in enumerate(self.gates):
            driver[y] = ("g", i, "Y")
            for k, net in enumerate(ins):
                loads.setdefault(net, []).append(("g", i, k))
                if t == "NOT":
                    for v in (0, 1): join(f(("g", i, 0), v), f(("g", i, "Y"), 1 - v))
                elif t in ("AND", "NAND"):
                    join(f(("g", i, k), 0), f(("g", i, "Y"), int(t == "NAND")))
                elif t in ("OR", "NOR"):
                    join(f(("g", i, k), 1), f(("g", i, "Y"), int(t == "OR")))
        for i, c in enumerate(self.cells):
            driver[c.q] = ("c", i, "Q")
            if c.core: driver[c.core] = ("c", i, "CORE")
            if c.kind != "WI": loads.setdefault(c.d, []).append(("c", i, "D"))
            else: loads.setdefault(c.q, []).append(None)     # the wrapper mux
            nxt = self.grid.get((c.chain, c.pos + 1))
            loads.setdefault(c.q, []).append(("c", self.cells.index(nxt), "SI") if nxt else None)
        # a net with one load only: stem fault = branch fault
        for net, ls in loads.items():
            if len(ls) == 1 and ls[0] and net in driver and net not in po:
                for v in (0, 1): join(f(driver[net], v), f(ls[0], v))
        return [root(x) for x in range(n)]

    def save(self, path):
        json.dump(dict(gates=self.gates, cells=[c.__dict__ for c in self.cells], pos=self.pos,
                       nchain=self.nchain, length=self.length), open(path, "w"))

    @staticmethod
    def load(path):
        j = json.load(open(path))
        return Design(j["gates"], [Cell(**c) for c in j["cells"]], j["pos"], j["nchain"], j["length"])
