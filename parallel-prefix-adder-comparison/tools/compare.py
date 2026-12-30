#!/usr/bin/env python3
"""Size and delay of complete adders (add/sub, all flags, no registers) as gates.

Yosys turns the Verilog into simple logic without changing its shape. ABC then maps it to the
textbook cell library (tools/make_lib.py), inserts buffers where the load is large, and makes
gates bigger or smaller for speed. Wires cost nothing here: see tools/structure.py for wires.
Every input comes from a size-2 inverter, every output drives a load of 4.
Usage: python3 tools/compare.py [widths ...]
"""
import re, subprocess, sys, tempfile, glob
from concurrent.futures import ThreadPoolExecutor

NAMES = ["ripple", "carry-skip", "carry-select", "Sklansky", "Kogge-Stone", "Brent-Kung",
         "Han-Carlson", "Ladner-Fischer", "Knowles", "a + b (Yosys)"]


def run(t, w, a):
    if a < 9:
        src, top = " ".join(glob.glob("rtl/*.v")), f"chparam -set W {w} -set ARCH {a} -set PIPE 0 prefix_adder; hierarchy -top prefix_adder"
    else:
        src, top = "tb/golden.v", f"chparam -set W {w} -set PIPE 0 golden; hierarchy -top golden"
    f = f"{t}/{w}_{a}"
    subprocess.run(["yosys", "-q", "-p", f"read_verilog -sv {src}; {top}; synth -noabc -flatten; aigmap; write_aiger {f}.aig"], check=True)
    out = subprocess.run(["yosys-abc", "-c", f"read_lib {t}/t.lib; read_constr {t}/c.txt; read {f}.aig; strash; &get -n; &nf; &put; "
                          "topo; buffer -c; upsize -c; dnsize -c; print_stats; stime -c; stime -p -c"], capture_output=True, text=True).stdout
    lev = re.findall(r"lev = *(\d+)", out)[-1]
    m = re.findall(r"Gates = *(\d+).*?Area = *([\d.]+).*?Delay = *([\d.]+)", out)
    if not m:
        sys.exit("cannot read the ABC output:\n" + out)
    g, area, d = m[-1]
    return int(g), float(area), float(d) / 5, int(lev)


def main():
    widths = [int(x) for x in sys.argv[1:]] or [8, 16, 32, 64, 128]
    with tempfile.TemporaryDirectory() as t:
        open(f"{t}/t.lib", "w").write(subprocess.run([sys.executable, "tools/make_lib.py"], capture_output=True, text=True, check=True).stdout)
        open(f"{t}/c.txt", "w").write("set_driving_cell INV_X2\nset_load 4.0 [all_outputs]\n")
        jobs = [(w, a) for w in widths for a in range(10)]
        with ThreadPoolExecutor(2) as ex:
            res = dict(zip(jobs, ex.map(lambda j: run(t, *j), jobs)))
    print("area: total transistor width, relative to ripple. delay: FO4 inverter delays. depth: gates on the longest path\n")
    print(f"{'W':>4s} {'architecture':15s}{'gates':>7s}{'area':>9s}{'rel.':>7s}{'depth':>7s}{'delay':>8s}{'area x delay':>14s}")
    for w in widths:
        for a in range(10):
            g, area, d, lev = res[w, a]
            print(f"{w:4d} {NAMES[a]:15s}{g:7d}{area:9.0f}{area / res[w, 0][1]:7.2f}{lev:7d}{d:8.1f}{area * d / 1000:14.0f}")
        print()


main()
