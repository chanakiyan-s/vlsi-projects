#!/usr/bin/env python3
"""Runs every proof. Usage: python3 formal/prove.py   (make formal, about 4 minutes)"""
import sys, tempfile
import fv

W = tempfile.mkdtemp()
bad = 0


def verdict(ok):
    global bad
    bad += not ok
    return "ok" if ok else "NOT AS EXPECTED"


def show(p):
    return " ".join(f"{k}={v}" for k, v in p.items())


print("1. UNLIMITED TIME: engine PDR of ABC, no helper invariants")
total = 0
for top, p in [("f_fifo", dict(DW=8, DEPTH=1)), ("f_fifo", dict(DW=8, DEPTH=2)), ("f_fifo", dict(DW=8, DEPTH=3)),
               ("f_fifo", dict(DW=8, DEPTH=4)), ("f_fifo", dict(DW=8, DEPTH=5)), ("f_fifo", dict(DW=8, DEPTH=8)),
               ("f_fifo", dict(DW=1, DEPTH=12)), ("f_fifo", dict(DW=1, DEPTH=16)),
               ("f_arb", dict(N=1)), ("f_arb", dict(N=2)), ("f_arb", dict(N=3)), ("f_arb", dict(N=4)),
               ("f_arb", dict(N=5)), ("f_arb", dict(N=8)), ("f_arb", dict(N=12)),
               ("f_merge", dict(N=1, DW=8, DEPTH=2)), ("f_merge", dict(N=2, DW=8, DEPTH=2)),
               ("f_merge", dict(N=3, DW=8, DEPTH=2)), ("f_merge", dict(N=3, DW=1, DEPTH=3)),
               ("f_merge", dict(N=4, DW=8, DEPTH=2)), ("f_merge", dict(N=4, DW=8, DEPTH=4))]:
    names, gone = fv.build_aig(W + "/x.aig", top, p)
    r, s = fv.pdr(W + "/x.aig", names, 400)
    n = sum(v[0] == "PROVED" for v in r.values())
    total += n + gone
    extra = f" ({gone} already by simplification)" if gone else ""
    print(f"  {top:8}{show(p):20} {n + gone} of {len(names) + gone} rules proved{extra}, {s:.1f} s   {verdict(n == len(names))}", flush=True)
print(f"  total: {total} rules proved")

print("\n2. RULES THAT MUST FAIL: the bound is one too low. Both engines must refute exactly this rule")
for top, p, name in [("f_arb", dict(N=2, BOUND=0), "A5_wait"), ("f_arb", dict(N=4, BOUND=2), "A5_wait"),
                     ("f_arb", dict(N=8, BOUND=6), "A5_wait"), ("f_merge", dict(N=2, DW=1, DEPTH=2, TIGHT=1), "M7_wait"),
                     ("f_merge", dict(N=3, DW=1, DEPTH=2, TIGHT=1), "M7_wait")]:
    names, _ = fv.build_aig(W + "/x.aig", top, p)
    r, _ = fv.pdr(W + "/x.aig", names)
    f = [n for n in names if r[n][0] == "FAILS"]
    fv.build_smt2(W + "/x.smt2", top, p)
    clk, b, _ = fv.bmc(W + "/x.smt2", 25)
    ok = f == [name] and b == [name] and all(r[n][0] == "PROVED" for n in names if n != name)
    print(f"  {top:8}{show(p):28} PDR refutes {','.join(f)}; shortest counterexample (BMC) {clk} clocks   {verdict(ok)}", flush=True)

print("\n3. COVERAGE: situations that the inputs must be able to reach, or the proofs would be empty")
for top, p in [("f_fifo", dict(DW=1, DEPTH=4)), ("f_fifo", dict(DW=1, DEPTH=5)), ("f_arb", dict(N=4)), ("f_merge", dict(N=2, DW=1, DEPTH=2))]:
    names, _ = fv.build_aig(W + "/x.aig", top, p, defines=["COVERS"])
    r, _ = fv.pdr(W + "/x.aig", names)
    for n in names:
        if n.startswith("C"):
            print(f"  {top:8}{show(p):20} {n:28} {'reached' if r[n][0] == 'FAILS' else r[n][0]}   {verdict(r[n][0] == 'FAILS')}")
    ok = all(r[n][0] == "PROVED" for n in names if not n.startswith("C"))
    print(f"  {top:8}{show(p):20} all other rules still proved     {verdict(ok)}", flush=True)

print("\n4. K-INDUCTION: engine cvc5, k = 2")
for top, p, d in [("f_fifo", dict(DW=8, DEPTH=4), None), ("f_arb", dict(N=4), None),
                  ("f_fifo", dict(DW=8, DEPTH=1), "FIFO_LEMMAS"), ("f_fifo", dict(DW=8, DEPTH=4), "FIFO_LEMMAS"),
                  ("f_fifo", dict(DW=8, DEPTH=5), "FIFO_LEMMAS"), ("f_fifo", dict(DW=8, DEPTH=8), "FIFO_LEMMAS"),
                  ("f_arb", dict(N=2), "ARB_LEMMAS"), ("f_arb", dict(N=4), "ARB_LEMMAS"), ("f_arb", dict(N=5), "ARB_LEMMAS")]:
    fv.build_smt2(W + "/x.smt2", top, p, defines=[d] if d else [])
    res, names, s = fv.induction(W + "/x.smt2", 2)
    ok = res == ("PROVED" if d else "fails")
    print(f"  {top:8}{show(p):14} {'with lemmas   ' if d else 'without lemmas'} {res}{' at ' + ','.join(names) if names else ''}, {s:.1f} s   {verdict(ok)}", flush=True)
print("  A larger k does not help without lemmas (FIFO, DW=1, DEPTH=2):")
fv.build_smt2(W + "/x.smt2", "f_fifo", dict(DW=1, DEPTH=2))
for k in (2, 5, 10):
    res, names, s = fv.induction(W + "/x.smt2", k)
    print(f"    k={k:<3} {res} at {','.join(names)}   {verdict(res == 'fails')}", flush=True)

print("\nALL PROOFS AS EXPECTED" if bad == 0 else f"\n{bad} RESULTS NOT AS EXPECTED")
sys.exit(bad != 0)
