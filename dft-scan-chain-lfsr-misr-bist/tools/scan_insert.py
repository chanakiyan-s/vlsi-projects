#!/usr/bin/env python3
"""Scan insertion: turn the synthesised netlist of core.v into a testable one.

  1. every flip-flop becomes a mux-D scan flip-flop
  2. every functional input gets a wrapper cell (control without the pin)
  3. every output that comes from logic gets an observation cell
  4. optional test points: --control NET (OR type, also observes) and --observe NET
  5. cells are stitched into N chains of equal length, padded if necessary

Writes  <out>.v        the scan netlist, module core_scan
        build/<name>_fault.v  the same netlist with one selectable stuck-at fault
        <out>_map.vh   functions that find a register inside a scan image
        <out>.json     the model for fault_sim.py
"""
import argparse, json
from dftlib import Design, Cell, FUNC, pins_of

def read_netlist(path):
    m = json.load(open(path))["modules"]["core"]
    name = {}
    def label(n, i, w): return f"{n}_{i}" if w > 1 else n
    ports = {k: v for k, v in m["ports"].items()}
    # flip-flops and named nets keep their RTL names, everything else is n<number>
    for n, v in m["netnames"].items():
        if not v["hide_name"] and n in ("half",):
            name[v["bits"][0]] = n
    ff_q = {c["connections"]["Q"][0] for c in m["cells"].values() if "DFF" in c["type"]}
    regs = {}
    for n, v in m["netnames"].items():
        if v["hide_name"]: continue
        for i, b in enumerate(v["bits"]):
            if b in ff_q and b not in regs:
                regs[b] = (n, i if len(v["bits"]) > 1 else -1)
                name[b] = label(n, i, len(v["bits"]))
    for n, p in ports.items():
        for i, b in enumerate(p["bits"]):
            if p["direction"] == "input": name[b] = label(n, i, len(p["bits"]))
    net = lambda b: name.get(b, f"n{b}") if not isinstance(b, str) else f"1'b{b}"
    gates, ffs = [], []
    for c in m["cells"].values():
        t, x = c["type"].strip("$_"), c["connections"]
        if t == "DFF_PN0":
            assert net(x["C"][0]) == "clk" and net(x["R"][0]) == "rst_n", "clock or reset is not a pin"
            ffs.append((*regs[x["Q"][0]], net(x["D"][0]), net(x["Q"][0])))
        else:
            assert t in FUNC, t
            gates.append([t, net(x["Y"][0]), [net(x[k][0]) for k in "AB" if k in x]])
    ins, outs = [], []
    for n, p in ports.items():
        w = len(p["bits"])
        if n in ("clk", "rst_n"): continue
        for i, b in enumerate(p["bits"]):
            (ins if p["direction"] == "input" else outs).append((n, i if w > 1 else -1, net(b)))
    return gates, ffs, ins, outs

def levelise(gates, known):
    known, todo, out = set(known), list(gates), []
    while todo:
        ready = [g for g in todo if all(n in known or n.startswith("1'b") for n in g[2])]
        assert ready, "combinational loop"
        out += ready
        known |= {g[1] for g in ready}
        ids = {id(g) for g in ready}
        todo = [g for g in todo if id(g) not in ids]
    return out

def insert(gates, ffs, ins, outs, control, observe, nchain, length):
    cells, qnets = [], {q for *_, q in ffs}
    lab = lambda n, i: f"{n}_{i}" if i >= 0 else n
    for n, i, net in ins:
        cells.append(Cell("WI", n, i, "pin:" + lab(n, i), "w_" + lab(n, i), core=net))
    for n, i, d, q in sorted(ffs):
        cells.append(Cell("FF", n, i, d, q))
    for n, i, net in outs:
        if net not in qnets: cells.append(Cell("WO", "po_" + n, i, net, "po_" + lab(n, i)))
    for net in control:
        # y = net | (test_mode & cell). The cell captures "net", so it observes too.
        new, en = net + "_tp", net + "_tpen"
        for g in gates: g[2] = [new if x == net else x for x in g[2]]
        for c in cells:
            if c.kind != "WI" and c.d == net: c.d = new
        gates.append(["AND", en, ["test_mode", f"cp_{net}"]])
        gates.append(["OR", new, [net, en]])
        cells.append(Cell("CP", f"cp_{net}", -1, net, f"cp_{net}"))
    for net in observe:
        cells.append(Cell("OP", f"op_{net}", -1, net, f"op_{net}"))
    total = nchain * length
    assert len(cells) <= total, f"{len(cells)} cells do not fit into {total}"
    for k in range(total - len(cells)):
        cells.append(Cell("PAD", f"pad{k}", -1, f"pad{k}", f"pad{k}"))
    for k, c in enumerate(cells): c.chain, c.pos = k % nchain, k // nchain
    known = {"test_mode"} | {c.q for c in cells} | {c.core for c in cells if c.core}
    pos = {lab(n, i): net for n, i, net in outs}
    return Design(levelise(gates, known), cells, pos, nchain, length)

def ports_text(ins, outs):
    def group(lst):
        w = {}
        for n, i, _ in lst: w[n] = max(w.get(n, -1), i)
        return w
    return group(ins), group(outs)

def rng(w): return f"[{w}:0] " if w >= 0 else ""

def write_verilog(d, ins, outs, path, fault):
    gi, go = ports_text(ins, outs)
    L = []
    P = L.append
    P(f"// Written by tools/scan_insert.py from the synthesised netlist of core.v. Do not edit.")
    P(f"// {len(d.gates)} gates, {len(d.cells)} scan cells in {d.nchain} chains of {d.length}.")
    if fault:
        P("// Fault simulation version: fault_id selects one stuck-at fault, 0 = no fault.")
        P("// fault_id = 2 * site + stuck value + 2")
    P("module core_scan (")
    P("    input  wire clk, input wire rst_n,")
    for n, w in gi.items(): P(f"    input  wire {rng(w)}{n},")
    for n, w in go.items(): P(f"    output wire {rng(w)}{n},")
    P("    input  wire test_mode, input wire pin_block, input wire scan_en,")
    P(f"    input  wire [{d.nchain-1}:0] scan_in,")
    P(f"    output wire [{d.nchain-1}:0] scan_out")
    P(");")
    if fault:
        ns = len(d.sites)
        P("    integer fault_id = -1;   // any later value, 0 included, is a change and sets f0 and f1")
        P(f"    reg [{ns-1}:0] f0, f1;   // one-hot: site stuck at 0, site stuck at 1")
        P("    integer k;")
        P("    always @(fault_id) begin")
        P(f"        f0 = {{{ns}{{1'b0}}}}; f1 = {{{ns}{{1'b0}}}};")
        P(f"        for (k = 0; k < {ns}; k = k + 1) begin")
        P("            if (fault_id == 2*k + 2) f0[k] = 1'b1;")
        P("            if (fault_id == 2*k + 3) f1[k] = 1'b1;")
        P("        end")
        P("    end")
    def F(site, x):
        if not fault: return x
        s = d.site_id[site]
        return f"((({x}) & ~f0[{s}]) | f1[{s}])"
    nets = sorted({c.q for c in d.cells} | {c.core for c in d.cells if c.core} | {g[1] for g in d.gates},
                  key=lambda s: (len(s), s))
    portbits = {n if w < 0 else None for n, w in list(gi.items()) + list(go.items())}
    # nets that share a name with a port get a trailing underscore
    v = lambda n: n if n.startswith("1'b") or n == "test_mode" else (n + "_" if n in portbits else n)
    for k in range(0, len(nets), 8): P("    wire " + ", ".join(v(n) for n in nets[k:k+8]) + ";")
    P("")
    for i, (t, y, a) in enumerate(d.gates):
        P(f"    assign {v(y)} = " + F(("g", i, "Y"), FUNC[t].format(*[F(("g", i, k), v(x)) for k, x in enumerate(a)])) + ";")
    P("")
    def pin(c): return c.name + (f"[{c.bit}]" if c.bit >= 0 else "")
    for i, c in enumerate(d.cells):
        si = f"scan_in[{c.chain}]" if c.pos == 0 else v(d.grid[c.chain, c.pos - 1].q)
        S = lambda p, x: F(("c", i, p), x)
        u = "u_" + c.label
        q, qo, co = v(c.q), v(c.q), v(c.core) if c.core else ""
        if fault:
            q = f"{u}_q"; P(f"    wire {q};")
        if c.kind == "WI":
            if fault: co = f"{u}_co"; P(f"    wire {co};")
            if fault:
                # the wrapper mux is written out so that the Q fault reaches it
                P(f"    wire {u}_unused;")
                P(f"    scan_wrap_in {u} (.clk(clk), .rst_n(rst_n), .pin({S('D', pin(c))}), .si({S('SI', si)}), "
                  f".se({S('SE', 'scan_en')}), .tm(1'b0), .hold({S('HOLD', 'pin_block')}), .q({q}), .to_core({u}_unused));")
                P(f"    assign {co} = {S('TM', 'test_mode')} ? {v(c.q)} : {S('D', pin(c))};")
                P(f"    assign {v(c.core)} = {S('CORE', co)};")
            else:
                P(f"    scan_wrap_in {u} (.clk(clk), .rst_n(rst_n), .pin({pin(c)}), .si({si}), .se(scan_en), "
                  f".tm(test_mode), .hold(pin_block), .q({q}), .to_core({co}));")
        else:
            P(f"    scan_dff {u} (.clk(clk), .rst_n(rst_n), .d({S('D', v(c.d))}), .si({S('SI', si)}), "
              f".se({S('SE', 'scan_en')}), .q({q}));")
        if fault: P(f"    assign {qo} = {S('Q', q)};")
    P("")
    for n, i, _ in outs:
        lab = f"{n}_{i}" if i >= 0 else n
        P(f"    assign {n + (f'[{i}]' if i >= 0 else '')} = {v(d.pos[lab])};")
    for c in range(d.nchain): P(f"    assign scan_out[{c}] = {v(d.grid[c, d.length - 1].q)};")
    P("endmodule")
    open(path, "w").write("\n".join(L) + "\n")

def write_map(d, path):
    """A scan image is one vector: bit = chain * LENGTH + position (0 = next to scan_in)."""
    L = [f"// Written by tools/scan_insert.py. bit = chain * {d.length} + position, position 0 is next to scan_in.",
         f"localparam SCAN_CHAINS = {d.nchain}, SCAN_LEN = {d.length}, SCAN_BITS = {d.nchain * d.length};"]
    sig = {}
    for c in d.cells: sig.setdefault((c.kind == "WI", c.name), {})[max(c.bit, 0)] = c.chain * d.length + c.pos
    for (wi, n), b in sig.items():
        name, w = ("w_" if wi else "") + n, len(b)
        r = f"[{w-1}:0] " if w > 1 else ""
        L.append(f"function {r}get_{name}(input [{d.nchain*d.length-1}:0] s); get_{name} = {{" +
                 ", ".join(f"s[{b[i]}]" for i in reversed(range(w))) + "}; endfunction")
        L.append(f"task put_{name}(inout [{d.nchain*d.length-1}:0] s, input {r}x); begin " +
                 " ".join(f"s[{b[i]}] = x" + (f"[{i}];" if w > 1 else ";") for i in range(w)) + " end endtask")
    open(path, "w").write("\n".join(L) + "\n")

if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("netlist"); ap.add_argument("out")
    ap.add_argument("--chains", type=int, default=4); ap.add_argument("--length", type=int, default=14)
    ap.add_argument("--control", nargs="*", default=[]); ap.add_argument("--observe", nargs="*", default=[])
    a = ap.parse_args()
    gates, ffs, ins, outs = read_netlist(a.netlist)
    d = insert(gates, ffs, ins, outs, a.control, a.observe, a.chains, a.length)
    write_verilog(d, ins, outs, a.out + ".v", False)
    write_verilog(d, ins, outs, "build/" + a.out.split("/")[-1] + "_fault.v", True)
    write_map(d, a.out + "_map.vh")
    d.save(a.out + ".json")
    kinds = {}
    for c in d.cells: kinds[c.kind] = kinds.get(c.kind, 0) + 1
    print(f"{a.out}: {len(d.gates)} gates, {len(d.cells)} scan cells {kinds}, {2*len(d.sites)} stuck-at faults, "
          f"{len(set(d.collapse()))} after collapsing")
