#!/usr/bin/env python3
"""
cdc_check.py - a small structural clock-domain-crossing checker.

Commercial CDC tools start in the same way: find every path from a flip-flop on
one clock to a flip-flop on another, and decide whether its structure is safe.
Yosys turns the design into flip-flops and gates, and this script walks the wires.

Usage:
  python3 tools/cdc_check.py --top cdc_lib_top --clock s_clk --clock d_clk rtl/*.v
  python3 tools/cdc_check.py --top naive_bus ... --expect BUS     (must report BUS)

Verdict for every capturing bit:
  SYNC     one foreign flop, wired straight into a synchroniser chain       safe
  QUAL     data captured only when a synchronised signal enables it         safe
  GRAY     several bits of one register in synchronisers, and the register is
           on the --gray list. The structure cannot prove that only one bit
           changes at a time, so simulation or a proof has to.              review
Violations:
  NOSYNC   foreign data captured without a synchroniser or an enable
  LOGIC    gates between the last source flop and the synchroniser: glitches
  BUS      several bits of one register synchronised one by one, not listed
  TWICE    one source flop feeds two synchronisers, which can disagree
  RELATED  bits that are synchronised apart and come together again later
Reset pins and the distance between pulses are not checked.
"""
import argparse, collections, json, os, subprocess, sys, tempfile

ap = argparse.ArgumentParser()
ap.add_argument("--top", required=True)
ap.add_argument("--clock", action="append", required=True)
ap.add_argument("--gray", action="append", default=[], help="register known to be Gray coded")
ap.add_argument("--related-ok", action="append", default=[], help="register whose recombination was reviewed")
ap.add_argument("--expect", help="exit 0 only if exactly these violations appear")
ap.add_argument("--quiet", action="store_true")
ap.add_argument("files", nargs="+")
a = ap.parse_args()

with tempfile.TemporaryDirectory() as tmp:
    js = os.path.join(tmp, "n.json")
    subprocess.run(["yosys", "-q", "-p", f"read_verilog {' '.join(a.files)}; hierarchy -top {a.top}; "
                    "setattr -mod -unset keep_hierarchy *; proc; flatten; opt_expr; opt_clean; opt_dff; "
                    # no opt_merge: it would hide a signal that is synchronised twice
                    "techmap; opt_expr; opt_clean; "
                    f"splitnets; clean; write_json {js}"], check=True)
    mod = json.load(open(js))["modules"][a.top]

# ----------------------------------------------------------------- the netlist
names = {}                                     # net number -> readable name
alias = collections.defaultdict(set)           # net number -> all its register names
for n, d in mod["netnames"].items():
    for i, b in enumerate(d["bits"]):
        alias[b].add(n.split("[")[0])
        # prefer the register's own name to the port names (d, q, i, o) it is wired to
        rank = (d.get("hide_name", 0), n.split(".")[-1].split("[")[0] in ("d", "q", "i", "o"), -n.count("."), len(n))
        if b not in names or rank < names[b][1]:
            names[b] = (n if len(d["bits"]) == 1 else f"{n}[{i}]", rank)
nm = lambda b: names[b][0] if b in names else str(b)
def base(b):
    # a net can carry several names, and one that is listed as Gray wins
    hit = alias[b] & set(a.gray)
    return min(hit) if hit else nm(b).split("[")[0]
clk_of_net = {mod["ports"][c]["bits"][0]: c for c in a.clock}

ff, gate = {}, {}                              # output net -> cell
fan = collections.defaultdict(list)            # net -> cells that read it
for c in mod["cells"].values():
    p, dirs = c["connections"], c["port_directions"]
    isff = "DFF" in c["type"]
    for port, bits in p.items():
        if dirs[port] == "output":
            for b in bits:
                (ff if isff else gate)[b] = p
        else:
            for b in bits:
                fan[b].append((port, isff, p))
clock = lambda q: clk_of_net.get(ff[q]["C"][0], nm(ff[q]["C"][0]))

def cone(net):
    """flip-flop outputs that reach this net through gates, and: is there a gate?"""
    todo, src, seen = [net], set(), set()
    gates = False
    while todo:
        b = todo.pop()
        if b in seen or not isinstance(b, int):
            continue
        seen.add(b)
        if b in ff:
            src.add(b)
        elif b in gate:
            gates = True
            todo += [x for port, bits in gate[b].items() if port != "Y" for x in bits]
    return src, gates

def is_chain(q):
    """the flop feeds exactly one thing: the D pin of a flop on the same clock"""
    f = fan[q]
    return len(f) == 1 and f[0][0] == "D" and f[0][1] and clock(f[0][2]["Q"][0]) == clock(q)

def chain_end(q):
    while is_chain(q):
        q = fan[q][0][2]["Q"][0]
    return q

# ------------------------------------------------------------ classify each flop
found, sync_out = [], {}                       # (verdict, from, to), end of chain -> source
heads = {}
for q, p in ff.items():
    src, gates = cone(p["D"][0])
    foreign = {s for s in src if clock(s) != clock(q)}
    if foreign and is_chain(q):
        end = chain_end(q)
        for s in foreign:
            sync_out[end] = s
            heads.setdefault(s, []).append(q)
        found.append(("LOGIC" if gates or len(src) > 1 else "SYNC", foreign, q))
for q, p in ff.items():
    if any(q == t for _, _, t in found):
        continue
    en = p.get("E", [None])[0]
    src = cone(p["D"][0])[0] | (cone(en)[0] if en is not None else set())
    foreign = {s for s in src if clock(s) != clock(q)}
    if not foreign:
        continue
    good = en is not None and any(s in sync_out for s in cone(en)[0]) and all(clock(s) == clock(q) for s in cone(en)[0])
    found.append(("QUAL" if good else "NOSYNC", foreign, q))

rows = collections.OrderedDict()
def add(v, src, dst):
    k = (v, src, dst); rows[k] = rows.get(k, 0) + 1
bits = collections.defaultdict(set)
for v, foreign, q in found:
    if v == "SYNC":
        s = next(iter(foreign)); bits[base(s)].add(s)
for v, foreign, q in found:
    f = sorted({base(s) for s in foreign})
    if v == "SYNC" and len(bits[f[0]]) > 1:
        v = "GRAY" if f[0] in a.gray else "BUS"
    add(v, " + ".join(f), base(q))
for s, qs in heads.items():
    if len(qs) > 1:
        add("TWICE", nm(s), ", ".join(sorted(base(q) for q in qs)))
# bits of different registers, synchronised apart, that meet in one gate cone
for net, what in [(p[pin][0], base(q)) for q, p in ff.items() for pin in ("D", "E") if pin in p] + \
                 [(b, n) for n, d in mod["ports"].items() if d["direction"] == "output" for b in d["bits"]]:
    regs = {base(sync_out[s]) for s in cone(net)[0] if s in sync_out} - set(a.related_ok)
    if len(regs) > 1:
        add("RELATED", " + ".join(sorted(regs)), what)

BAD = ("NOSYNC", "LOGIC", "BUS", "TWICE", "RELATED")
seen_bad = sorted({k[0] for k in rows if k[0] in BAD})
if not a.quiet:
    print(f"{a.top}: {len(ff)} flip-flops, {sum(n for k, n in rows.items() if k[0] not in ('TWICE', 'RELATED'))} capture another clock's data")
    for (v, s, d), n in sorted(rows.items(), key=lambda x: (x[0][0] in BAD, x[0])):
        print(f"  {v:8s}{n:3d} bit  {s:32s} -> {d}")
other = sorted({clock(q) for q in ff} - set(a.clock))
if other:
    print("  unknown clocks:", ", ".join(other)); sys.exit(1)
if a.expect:
    ok = seen_bad == sorted(a.expect.split(","))
    print(f"  {a.top}: expected {a.expect}, found {','.join(seen_bad) or 'nothing'}: {'ok' if ok else 'WRONG'}")
    sys.exit(0 if ok else 1)
print(f"  {a.top}: {'violations: ' + ', '.join(seen_bad) if seen_bad else 'no violations'}")
sys.exit(1 if seen_bad else 0)
