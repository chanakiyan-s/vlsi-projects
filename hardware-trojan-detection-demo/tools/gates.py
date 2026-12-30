"""Small gate-level tools: Yosys netlist loader and bit-parallel simulator.
Every net holds a Python integer, one bit per lane, so thousands of random tests run at once."""
import json, os, random, re, subprocess, tempfile

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
RTL = ["rtl/present_sbox.v", "rtl/present_round.v"]
EXPR = {"$_NOT_": "~{A}&M", "$_BUF_": "{A}", "$_AND_": "{A}&{B}", "$_OR_": "{A}|{B}", "$_XOR_": "{A}^{B}",
        "$_NAND_": "~({A}&{B})&M", "$_NOR_": "~({A}|{B})&M", "$_XNOR_": "~({A}^{B})&M",
        "$_ANDNOT_": "{A}&~{B}", "$_ORNOT_": "({A}|~{B})&M", "$_MUX_": "({A}&~{S})|({B}&{S})"}


class Netlist:
    def __init__(self, trojan=None):
        """trojan None: the clean core from rtl/. 0..5: the infected file."""
        top, extra, par = ("present80_core", "rtl/present80_core.v", "") if trojan is None else \
            ("present80_infected", "infected/present80_infected.v", f"-chparam TROJAN {trojan}")
        with tempfile.TemporaryDirectory() as d:
            subprocess.run(["yosys", "-q", "-p",
                f"read_verilog {' '.join(RTL)} {extra}; hierarchy -top {top} {par}; rename -top c; "
                f"synth -flatten -top c; dfflegalize -cell $_DFF_PN0_ 0; abc -g AND,OR,XOR,MUX,NAND,NOR,XNOR; "
                f"opt_clean; write_json {d}/n.json"], cwd=ROOT, check=True)
            m = json.load(open(f"{d}/n.json"))["modules"]["c"]
        self.ports = {n: p["bits"] for n, p in m["ports"].items()}
        self.outs = [b for p in m["ports"].values() if p["direction"] == "output" for b in p["bits"]]
        self.ins = [b for p in m["ports"].values() if p["direction"] == "input" for b in p["bits"]]
        self.name = {}
        for n, x in sorted(m["netnames"].items(), key=lambda t: (t[1]["hide_name"], len(t[0]))):
            for i, b in enumerate(x["bits"]):
                self.name.setdefault(b, f"{n}[{i}]" if len(x["bits"]) > 1 else n)
        self.ff, gates = [], {}
        for c in m["cells"].values():
            p = {k: v[0] for k, v in c["connections"].items()}
            if c["type"] == "$_DFF_PN0_":
                self.ff.append((p["Q"], p["D"]))
            else:
                gates[p["Y"]] = (c["type"], {k: v for k, v in p.items() if k != "Y"})
        self.gates = gates
        self.order, state = [], {}
        for root in gates:                          # topological order, no recursion
            stack = [root]
            while stack:
                y = stack[-1]
                if state.get(y) == 2 or y not in gates:
                    stack.pop(); continue
                if state.get(y) == 1:
                    state[y] = 2; self.order.append(y); stack.pop(); continue
                state[y] = 1
                stack += [x for x in gates[y][1].values() if x in gates and state.get(x) != 2]
        self.q = [q for q, _ in self.ff]
        self.nets = self.q + self.order             # everything that is driven by a cell

    def var(self, b):
        return "0" if b in ("0", "x") else "M" if b == "1" else f"n{b}"

    def code(self, ys):
        out = []
        for y in ys:
            t, p = self.gates[y]
            out.append(f"n{y}=" + EXPR[t].format(**{k: self.var(v) for k, v in p.items()}))
        return "\n ".join(out) or "pass"

    def compile_step(self):
        """f(state tuple, input dict, M) -> (values of self.nets, next state)"""
        src = "def f(st,i,M):\n (" + ",".join(f"n{q}" for q in self.q) + ",)=st\n "
        src += "\n ".join(f"n{b}=i.get({b},0)" for b in self.ins) + "\n " + self.code(self.order)
        src += "\n return (" + ",".join(f"n{n}" for n in self.nets) + ",),(" + ",".join(self.var(d) for _, d in self.ff) + ",)"
        g = {}; exec(src, g); return g["f"]

    def run_blocks(self, blocks, lanes, stimulus, stalls=True, seed=1):
        """Runs `blocks` blocks in every lane, one every 34 clocks. stimulus(b, rng) returns the
        key bits and the plaintext bits (lists of lane words). Yields the values of self.nets per
        clock. Blocks have idle clocks between them, and with `stalls` the receiver is sometimes
        slow. Without this the idle state is never used, and normal logic looks suspicious."""
        f, rng, M = self.compile_step(), random.Random(seed), (1 << lanes) - 1
        one = {n: b[0] for n, b in self.ports.items() if len(b) == 1}
        st = (0,) * len(self.ff)
        for b in range(blocks):
            key, pt = stimulus(b, rng)
            for c in range(34):
                i = {one["rst_n"]: M}
                # always ready in the last clock, so that the next block can enter
                i[one["out_ready"]] = rng.getrandbits(lanes) if stalls and c < 33 else M
                i[one["in_valid"]] = M if c == 0 else 0
                i.update(zip(self.ports["in_key"], key)); i.update(zip(self.ports["in_pt"], pt))
                v, st = f(st, i, M)
                yield v

    def cone(self, y):
        """gates (in order) and leaf nets that decide net y within one clock"""
        seen, stack, leaves = set(), [y], set()
        while stack:
            x = stack.pop()
            if x in seen or x in ("0", "1", "x"):
                continue
            seen.add(x)
            if x in self.gates:
                stack += self.gates[x][1].values()
            else:
                leaves.add(x)
        return [g for g in self.order if g in seen], sorted(leaves)


def random_stimulus(lanes):
    return lambda b, rng: ([rng.getrandbits(lanes) for _ in range(80)], [rng.getrandbits(lanes) for _ in range(64)])
