#!/usr/bin/env python3
"""Measures the shape of the prefix networks, read from the real netlist (Yosys JSON).

For every architecture: levels, number of cells, largest fan-out, longest wire, wiring tracks,
and the delay in a simple logical-effort model with wires.

The model (all cells one fixed size, no buffers; 1 unit of load = input of a small inverter):
  prefix cell = AOI21 or NAND2, followed by an inverter of size 2
  delay of a gate = parasitic delay + load / size        (unit: tau, 5 tau = one FO4 inverter)
  load = inputs of all driven cells + WIRE x (columns that the wire crosses)
Usage: python3 tools/structure.py [widths ...]
"""
import glob, json, os, re, subprocess, sys, tempfile

NAMES = {3: "Sklansky", 4: "Kogge-Stone", 5: "Brent-Kung", 6: "Han-Carlson", 7: "Ladner-Fischer", 8: "Knowles"}
WIRES = [0, 0.25, 0.5, 1, 2]

# textbook logical effort: input load of size-1 gates and parasitic delay
AOI_AND, AOI_OR, AOI_P = 2.0, 5 / 3, 7 / 3      # G = ~(~(g_hi + p_hi g_lo))
NAND_IN, NAND_P = 4 / 3, 2.0                    # P = ~(~(p_hi p_lo))
INV2_IN, INV_P, SIZE = 2.0, 1.0, 2.0
XOR_IN = 4.0                                    # the sum gate at the end


def netlist(w, arch):
    with tempfile.TemporaryDirectory() as t:
        out = os.path.join(t, "n.json")
        subprocess.run(["yosys", "-q", "-p", f"read_verilog -sv {' '.join(glob.glob('rtl/*.v'))}; "
                        f"chparam -set W {w} -set ARCH {arch} prefix_net; hierarchy -top prefix_net; proc; opt_clean; "
                        f"write_json {out}"], check=True)
        mods = json.load(open(out))["modules"]
    top = next(m for m in mods.values() if int(m["attributes"].get("top", "0"), 2))
    cells = []
    for name, c in top["cells"].items():
        l, i = map(int, re.match(r"lv\[(\d+)\]\.col\[(\d+)\]", name).groups())
        con = {k: v[0] for k, v in c["connections"].items()}
        gray = con["p"] == "0" or int(mods[c["type"]]["parameter_default_values"]["GRAY"], 2) == 1
        cells.append(dict(l=l, i=i, gray=gray, **con))
    cells.sort(key=lambda c: (c["l"], c["i"]))
    return cells, {k: v["bits"] for k, v in top["ports"].items()}


def measure(w, arch):
    cells, port = netlist(w, arch)
    home = {b: i for n in "gp" for i, b in enumerate(port[n])}       # net -> column of its driver
    for c in cells:
        home[c["g"]] = c["i"]
        if not c["gray"]:
            home[c["p"]] = c["i"]
    sinks = {}                                                       # net -> [(column, level, load)]
    for c in cells:
        sinks.setdefault(c["g_hi"], []).append((c["i"], c["l"], AOI_OR))
        sinks.setdefault(c["g_lo"], []).append((c["i"], c["l"], AOI_AND))
        sinks.setdefault(c["p_hi"], []).append((c["i"], c["l"], AOI_AND + (0 if c["gray"] else NAND_IN)))
        if not c["gray"]:
            sinks.setdefault(c["p_lo"], []).append((c["i"], c["l"], NAND_IN))
    for i, b in enumerate(port["c"]):
        sinks.setdefault(b, []).append((min(i + 1, w - 1), 99, XOR_IN))

    nl = max((c["l"] for c in cells), default=0)
    fan = max(len(sinks.get(c["g"], [])) for c in cells)
    length = max(i - home[n] for n, s in sinks.items() for i, l, _ in s if l != 99)
    tracks = 0
    for l in range(1, nl + 1):
        cross = [0] * w
        for n, s in sinks.items():
            far = max((i for i, k, _ in s if k == l), default=home[n])
            for x in range(home[n], far):
                cross[x] += 1
        tracks = max(tracks, max(cross))                             # g and p wires counted one by one

    delay = []
    for wire in WIRES:
        at = {b: 0.0 for n in "gp" for b in port[n]}
        def load(net):
            s = sinks.get(net, [])
            return sum(x[2] for x in s) + wire * (max((x[0] for x in s), default=home[net]) - home[net])
        for c in cells:
            at[c["g"]] = max(at[c[k]] for k in ("g_hi", "p_hi", "g_lo")) + AOI_P + INV2_IN + INV_P + load(c["g"]) / SIZE
            if not c["gray"]:
                at[c["p"]] = max(at[c["p_hi"]], at[c["p_lo"]]) + NAND_P + INV2_IN + INV_P + load(c["p"]) / SIZE
        delay.append(max(at[b] for b in port["c"]) / 5)
    gray = sum(c["gray"] for c in cells)
    return nl, len(cells) - gray, gray, fan, length, tracks, delay


def main():
    widths = [int(x) for x in sys.argv[1:]] or [8, 16, 32, 64, 128]
    print(f"{'':42s}{'longest':>8s}{'':8s}  delay in FO4, wire load per column =")
    print(f"{'W':>4s} {'network':15s}{'levels':>7s}{'cells':>7s}{'fan-out':>9s}{'wire':>8s}{'tracks':>8s}  " +
          "".join(f"{x:>7g}" for x in WIRES))
    for w in widths:
        for a, n in NAMES.items():
            nl, black, gray, fan, length, tracks, d = measure(w, a)
            print(f"{w:4d} {n:15s}{nl:7d}{black + gray:7d}{fan:9d}{length:8d}{tracks:8d}  " + "".join(f"{x:7.1f}" for x in d))
        print()


main()
