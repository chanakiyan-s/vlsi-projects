#!/usr/bin/env python3
"""Merge coverage files (config.test.seed.cov) and print one table per run set."""
import glob, os, sys
from collections import defaultdict

DIRECTED = ["smoke_test", "fill_drain_test", "streaming_test", "boundary_test", "flush_test", "reset_test"]
RANDOM = ["random_test", "override_test", "uniform_test"]


def load(path):
    bins = {}
    for line in open(path):
        p = line.split()
        if p[0] == "bin":
            bins[p[1] + ":" + p[2]] = int(p[3])
    return bins


def main():
    cov = defaultdict(lambda: defaultdict(dict))   # cfg -> test -> bin -> hits
    for f in sorted(glob.glob(os.path.join(sys.argv[1], "*.cov"))):
        cfg, test, _, _ = os.path.basename(f).split(".")
        for b, h in load(f).items():
            cov[cfg][test][b] = cov[cfg][test].get(b, 0) + h
    ok = bool(cov)
    print("  %-10s %5s %s | %8s %8s" % ("config", "bins", " ".join("%9s" % t[:-5] for t in DIRECTED + RANDOM), "directed", "all"))
    for cfg, tests in cov.items():
        allb = set().union(*tests.values())
        hit = lambda names: {b for t in names if t in tests for b, h in tests[t].items() if h}
        pct = lambda s: "%.0f%%" % (100 * len(s) / len(allb))
        every = hit(tests)
        print("  %-10s %5d %s | %8s %8s" % (cfg, len(allb),
              " ".join("%9s" % pct(hit([t])) for t in DIRECTED + RANDOM), pct(hit(DIRECTED)), pct(every)))
        for b in sorted(allb - every):
            print("     never hit:", b)
            ok = False
    print("  coverage goal", "reached: 100% in every configuration" if ok else "NOT reached")
    return 0 if ok else 1


sys.exit(main())
