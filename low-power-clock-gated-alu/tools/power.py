#!/usr/bin/env python3
"""
Compare the switching activity of the ALU variants at gate level.

1. Yosys maps each variant to simple gates.
2. The netlist is rewritten as Verilog with one unit of delay per gate, so that
   glitches inside the adder and the multiplier are counted as well.
3. Icarus runs the same instruction stream on every variant. The results are
   checked against a Python model (gate-level simulation), and every change of
   every net is counted.
4. Switched capacitance = sum over all nets of (changes x load), where
   load = 1 for the net itself + 1 per gate input it drives + CK per flop clock
   pin. Dynamic power is proportional to this number.

The unit is arbitrary, so only ratios mean anything. There is no cell library,
no wire load and no leakage here: this is not a sign-off power report.
"""
import json, os, random, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

W, CYC, WARM = 32, 2000, 60
M = (1 << W) - 1
CK = 2          # load of a flop's clock pin, including its internal clock buffer
VARIANTS = [("Plain", 0, 0, 0), ("+ clock gating", 1, 0, 0), ("+ AND isolation", 1, 1, 0),
            ("+ operand banks", 1, 2, 0), ("+ power gating", 1, 2, 1)]
# workload: (share of cycles with an operation, weights of add/logic/shift/mul)
LOADS = [("idle", 0.0, (1, 1, 1, 1)), ("light, 20% busy", 0.2, (55, 25, 17, 3)),
         ("integer mix", 1.0, (55, 25, 17, 3)), ("add only", 1.0, (1, 0, 0, 0)),
         ("equal mix", 1.0, (1, 1, 1, 1)), ("multiply only", 1.0, (0, 0, 0, 1))]
PARTS = ["clock", "registers and control", "adder, logic, shifter", "multiplier"]
OUT = os.environ.get("OUT", "docs")


def sgn(x): return x - (1 << W) if x >> (W - 1) else x


def model(op, a, b):
    u, f, s, c, v = op >> 2, op & 3, b % W, 0, 0
    if u == 0:
        if f == 0: r = a + b; c = r >> W; v = sgn(a) + sgn(b) != sgn(r & M)
        if f == 1: r = a - b; c = a >= b; v = sgn(a) - sgn(b) != sgn(r & M)
        if f == 2: r = sgn(a) < sgn(b)
        if f == 3: r = a < b
    if u == 1: r = [a & b, a | b, a ^ b, ~(a | b)][f]
    if u == 2: r = [a << s, a >> s, sgn(a) >> s, (a >> s) | (a << (W - s))][f]
    if u == 3: r = [a * b, (a * b) >> W, (sgn(a) * sgn(b)) >> W, (sgn(a) * b) >> W][f]
    r = int(r) & M
    return (r >> (W - 1)) << (W + 3) | (r == 0) << (W + 2) | int(c) << (W + 1) | int(v) << W | r


def operand(rng):       # half full-width, half small numbers as in real programs
    return rng.getrandbits(W) if rng.random() < 0.5 else (rng.randint(-256, 255) & M)


def make_stream(path, busy, weights, seed):
    rng = random.Random(seed)
    op = a = b = 0
    exp = []
    with open(path + "/stim.hex", "w") as f:
        for i in range(CYC + WARM):
            val = rng.random() < busy or i < 8          # a few ops first, to load every register
            if val:
                u = i % 4 if i < 8 else rng.choices(range(4), weights)[0]
                op, a, b = u << 2 | rng.randrange(4), operand(rng), operand(rng)
                exp.append(model(op, a, b))
            f.write("%x\n" % (int(val) << 68 | op << 64 | a << 32 | b))
    with open(path + "/exp.hex", "w") as f:
        f.write("".join("%09x\n" % e for e in exp))
    return len(exp)


def synth(tmp, g, i, p):
    js = f"{tmp}/n.json"
    subprocess.run(["yosys", "-q", "-p",
        "read_verilog " + " ".join("rtl/" + f for f in sorted(os.listdir("rtl"))) +
        f"; chparam -set W {W} -set GATE {g} -set ISO {i} -set PG {p} lp_alu; synth -top lp_alu;"
        + (" setattr -mod -unset keep_hierarchy *mul_island*;" if p else "") + " flatten; opt_clean -purge; cd lp_alu;"
        " dfflegalize -cell $_DFF_P_ x -cell $_DFF_PN0_ x -cell $_DFF_PN1_ x; simplemap; opt_clean -purge; cd ..;"
        f" write_json {js}"], check=True)
    return json.load(open(js))["modules"]["lp_alu"]


EXPR = {"$_NOT_": "~{A}", "$_BUF_": "{A}", "$_AND_": "{A}&{B}", "$_NAND_": "~({A}&{B})", "$_OR_": "{A}|{B}",
        "$_NOR_": "~({A}|{B})", "$_XOR_": "{A}^{B}", "$_XNOR_": "~({A}^{B})", "$_ANDNOT_": "{A}&~{B}",
        "$_ORNOT_": "{A}|~{B}", "$_MUX_": "{S}?{B}:{A}"}


def build(mod, tmp):
    """Write the netlist as Verilog; return load and part of every net."""
    n = lambda b: f"n{b}" if isinstance(b, int) else f"1'b{b}"
    top = max(b for w in mod["netnames"].values() for b in w["bits"] if isinstance(b, int)) + 1
    load, ckload, part, body, flops, gates = [1] * top, [0] * top, {}, [], 0, 0
    clocks = {mod["ports"]["clk"]["bits"][0]}
    for name, c in mod["cells"].items():
        t, k = c["type"], {p: b[0] for p, b in c["connections"].items()}
        where = PARTS[3] if ("u_mul" in name or "u_isl" in name) else \
            PARTS[2] if any(u in name for u in ("u_add", "u_logic", "u_shift")) else PARTS[1]
        if t == "icg":
            body.append("icg i%d (.clk(%s), .en(%s), .test_en(%s), .gclk(%s));" %
                        ((len(body),) + tuple(n(k[p]) for p in ("clk", "en", "test_en", "gclk"))))
            ckload[k["clk"]] += CK + 1          # latch and AND gate
            clocks.add(k["gclk"])
            load[k["en"]] += 1
            continue
        if t.startswith("$_DFF"):
            flops += 1
            where = PARTS[1]
            rst = {"$_DFF_P_": None, "$_DFF_PN0_": 0, "$_DFF_PN1_": 1}[t]
            body.append(f"reg r{k['Q']}; always @(posedge {n(k['C'])}" + ("" if rst is None else f" or negedge {n(k['R'])}") + ") " +
                        ("" if rst is None else f"if (!{n(k['R'])}) r{k['Q']} <= #1 {rst}; else ") +
                        f"r{k['Q']} <= #1 {n(k['D'])}; assign {n(k['Q'])} = r{k['Q']};")
            ckload[k["C"]] += CK
            clocks.add(k["C"])
            pins, out = [k["D"]], k["Q"]
        else:
            gates += 1
            body.append(f"assign #1 {n(k['Y'])} = " + EXPR[t].format(**{p: n(b) for p, b in k.items()}) + ";")
            pins, out = [b for p, b in k.items() if p != "Y"], k["Y"]
        part[out] = where
        for b in pins:
            if isinstance(b, int): load[b] += 1
    ports = mod["ports"]
    with open(f"{tmp}/net.v", "w") as f:
        f.write("`timescale 1ns/1ps\nmodule net (" + ", ".join(
            f"{'input' if p['direction'] == 'input' else 'output'} wire [{len(p['bits'])-1}:0] {q}" for q, p in ports.items()) + ");\n")
        f.write(f"integer cnt [0:{top-1}]; integer i;\n")
        nets = sorted({b for w in mod["netnames"].values() for b in w["bits"] if isinstance(b, int)})
        f.write("".join(f"wire n{b};\n" for b in nets))
        for q, p in ports.items():
            for j, b in enumerate(p["bits"]):
                f.write(f"assign {n(b)} = {q}[{j}];\n" if p["direction"] == "input" else f"assign {q}[{j}] = {n(b)};\n")
        f.write("\n".join(body) + "\n")
        used = sorted(set(part) | clocks | {b for p in ports.values() if p["direction"] == "input" for b in p["bits"]})
        for b in used:
            f.write(f"always @(n{b}) cnt[{b}] = cnt[{b}] + 1;\n")
        f.write("task clear; for (i = 0; i < %d; i = i + 1) cnt[i] = 0; endtask\n" % top)
        f.write("task dump; for (i = 0; i < %d; i = i + 1) if (cnt[i] > 0) $display(\"T %%0d %%0d\", i, cnt[i]); endtask\nendmodule\n" % top)
    return load, ckload, part, clocks, flops, gates


def simulate(tmp, exe, info, nexp):
    load, ckload, part, clocks, _, _ = info
    out = subprocess.run(["vvp", exe, f"+dir={tmp}", f"+nexp={nexp}"], capture_output=True, text=True).stdout
    if "GLS OK" not in out:
        sys.exit("gate-level simulation failed:\n" + out[:2000])
    e, ck2, cyc = dict.fromkeys(PARTS, 0), 0, 0
    for l in out.splitlines():
        if l.startswith("C "): cyc = int(l.split()[1])
        if l.startswith("T "):
            b, c = map(int, l.split()[1:])
            e[PARTS[0] if b in clocks else part.get(b, PARTS[1])] += c * (load[b] + ckload[b])
            ck2 += c * ckload[b]
    # per cycle of the instruction stream, not of the run: a variant that has to
    # wait must not look better because the same work is spread over more cycles
    return {k: v / CYC for k, v in e.items()}, ck2 / CYC, cyc


def main():
    rows = {}
    with tempfile.TemporaryDirectory() as tmp:
        print(f"Switched capacitance for the same work, divided by {CYC} cycles. W={W}, clock pin load {CK}\n")
        def work(v):
            vn, g, i, p = v
            d = f"{tmp}/{g}{i}{p}"
            os.mkdir(d)
            info = build(synth(d, g, i, p), d)
            subprocess.run(["iverilog", "-g2012", "-o", f"{d}/s.vvp", f"{d}/net.v", "rtl/icg.v", "tools/tb_power.v"], check=True)
            for s, (ln, busy, wt) in enumerate(LOADS):
                rows[vn, ln] = simulate(d, f"{d}/s.vvp", info, make_stream(d, busy, wt, 100 + s))
            return f"{vn:16s} {info[5]:6d} gates {info[4]:4d} flops"
        with ThreadPoolExecutor(os.cpu_count()) as pool:
            print("\n".join(pool.map(work, VARIANTS)))
    base = VARIANTS[0][0]
    for ln, _, _ in LOADS:
        print(f"\n{ln}\n  {'variant':16s}{'clock':>8s}{'regs':>8s}{'a/l/s':>8s}{'mul':>8s}{'total':>9s}{'% of plain':>12s}   % if clock pin = 1 / 4   cycles")
        for vn, *_ in VARIANTS:
            e, ck, cyc = rows[vn, ln]
            t, t0 = sum(e.values()), sum(rows[base, ln][0].values())
            sens = [100 * (t + ck * (k / CK - 1)) / (t0 + rows[base, ln][1] * (k / CK - 1)) for k in (1, 4)]
            print(f"  {vn:16s}" + "".join(f"{e[p]:8.0f}" for p in PARTS) + f"{t:9.0f}{100*t/t0:11.1f}%   {sens[0]:5.1f}% / {sens[1]:5.1f}%{cyc:14d}")
    print("\nEvery result of every gate-level run matched the Python model.")
    json.dump([[v, l, rows[v, l][0]] for v, l in rows], open("synth/power.json", "w"), indent=0)
    plot(rows)


def plot(rows):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    colors = ["#257de0", "#f47230", "#00b894", "#f2a600"]
    ink, muted = "#191919", "#666666"
    fig, axs = plt.subplots(2, 3, figsize=(13, 6.2), facecolor="#ffffff")
    names = [v[0] for v in VARIANTS]
    for ax, (ln, _, _) in zip(axs.flat, LOADS):
        ax.set_facecolor("#ffffff")
        t0 = sum(rows[names[0], ln][0].values())
        for y, vn in enumerate(names):
            x = 0
            for p, c in zip(PARTS, colors):
                w = 100 * rows[vn, ln][0][p] / t0
                ax.barh(y, w, left=x, height=0.55, color=c, edgecolor="#ffffff", linewidth=1.5)
                x += w
            ax.text(x + 1.5, y, f"{x:.0f}", va="center", fontsize=9, color=ink)
        ax.set_yticks(range(len(names)), names if ax in axs[:, 0] else [""] * len(names), color=ink, fontsize=9)
        ax.invert_yaxis()
        ax.set_xlim(0, 118)
        ax.set_title(ln, loc="left", fontsize=10, color=ink)
        ax.tick_params(length=0, colors=muted, labelsize=8)
        ax.tick_params(axis="y", labelsize=9, labelcolor=ink)
        ax.grid(axis="x", color="#e1e0d9", lw=0.6)
        ax.set_axisbelow(True)
        for s in ax.spines.values(): s.set_visible(False)
    fig.suptitle("Switched capacitance for the same work, plain ALU = 100 (lower is better)", x=0.01, ha="left", fontsize=12, color=ink)
    fig.legend([plt.Rectangle((0, 0), 1, 1, color=c) for c in colors], PARTS, loc="lower left", ncol=4, frameon=False, fontsize=9)
    fig.tight_layout(rect=(0, 0.05, 1, 0.97))
    fig.savefig(f"{OUT}/power.png", dpi=130)


if __name__ == "__main__":
    main()
