#!/usr/bin/env python3
"""Regression runner: builds every configuration, runs the tests, merges coverage.

  python3 tb/run.py                    full regression (what "make sim" does)
  python3 tb/run.py --only top_small -t clear_vs_event -v     one configuration, one test
"""
import argparse
import json
import os
import shutil
import sys
import time
import xml.etree.ElementTree as ET
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path[:0] = [str(ROOT / "tb"), str(ROOT / "tb" / "tests")]

# name: (top module, test module, parameters)
CONFIGS = {
    "skid_w8": ("axis_skid_buffer", "test_skid", {"W": 8}),
    "skid_w37": ("axis_skid_buffer", "test_skid", {"W": 37}),
    "fifo_d8": ("axis_pkt_fifo", "test_fifo", {"AW": 3}),
    "fifo_d64": ("axis_pkt_fifo", "test_fifo", {"AW": 6}),
    "top_default": ("pkt_filter_top", "test_top", {"NRULES": 4, "AW": 9, "CNT_W": 32}),
    "top_small": ("pkt_filter_top", "test_top", {"NRULES": 8, "AW": 5, "CNT_W": 4}),
    "demo_waves": ("pkt_filter_top", "demo_waves", {}),          # not part of the regression
    "top_one_rule": ("pkt_filter_top", "test_top", {"NRULES": 1, "AW": 7, "CNT_W": 16}),
}


def run(name, seed, rtl=ROOT / "rtl", out=ROOT / "sim" / "build", tests=None, scale=1.0, verbose=False, vcd=False):
    """Build and simulate one configuration. Return (test results, reports, log path)."""
    from cocotb_tools.runner import Icarus

    class IcarusVcd(Icarus):
        """cocotb only offers FST waveforms; tools/vcd2png.py reads VCD."""
        def _test_command(self):
            return [["-vcd" if a == "-none" else a for a in c] for c in super()._test_command()]

    top, module, params = CONFIGS[name]
    build = Path(out) / f"{name}_s{seed}"
    shutil.rmtree(build, ignore_errors=True)
    build.mkdir(parents=True)
    report = build / "report.jsonl"
    env = {"REPORT_FILE": str(report), "SCALE": str(scale), "PYTHONDONTWRITEBYTECODE": "1",
           "PYTHONPATH": os.pathsep.join(sys.path[:2]), "COCOTB_LOG_LEVEL": "INFO" if verbose else "WARNING"}
    sources = sorted(Path(rtl).glob("*.v")) + ([ROOT / "tb" / "vcd_dump.v"] if vcd else [])
    runner = IcarusVcd() if vcd else Icarus()
    log = build / "sim.log"
    runner.build(sources=sources, hdl_toplevel=top, parameters=params, build_dir=build, always=True,
                 build_args=["-g2012"] + (["-s", "vcd_dump"] if vcd else []), timescale=("1ns", "1ps"),
                 log_file=build / "build.log")
    results = build / "results.xml"
    try:
        runner.test(hdl_toplevel=top, test_module=module, build_dir=build, test_dir=build, seed=seed,
                    test_filter=tests, extra_env=env, results_xml=str(results), log_file=None if verbose else log)
    except (SystemExit, RuntimeError):
        pass                                             # failures are read from the XML
    rows = []
    if results.exists():
        for tc in ET.parse(results).iter("testcase"):
            bad = tc.find("failure") if tc.find("failure") is not None else tc.find("error")
            if tc.find("skipped") is None:
                ns = [float(p.get("value")) for p in tc.iter("property") if p.get("name") == "sim_time_duration"]
                rows.append((tc.get("name"), bad is None, sum(ns)))
    reports = [json.loads(line) for line in report.read_text().splitlines()] if report.exists() else []
    return rows, reports, log


def job(args):
    t = time.time()
    return (*args, *run(*args[:2], scale=args[2], tests=args[3], verbose=args[4], vcd=args[0] == "demo_waves"), time.time() - t)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seeds", type=int, default=3)
    ap.add_argument("--first-seed", type=int, default=1)
    ap.add_argument("--only", choices=CONFIGS, action="append")
    ap.add_argument("-t", "--test", help="regular expression on the test name")
    ap.add_argument("--scale", type=float, default=1.0, help="amount of random traffic")
    ap.add_argument("-j", "--jobs", type=int, default=os.cpu_count())
    ap.add_argument("-v", "--verbose", action="store_true")
    a = ap.parse_args()

    import cocotb
    from vip.coverage import Coverage
    cov, lines, notes = Coverage(), [], {}
    say = lambda s: (print(s, flush=True), lines.append(s))
    say(f"cocotb {cocotb.__version__}, Icarus Verilog, {a.seeds} seeds per configuration")
    jobs = [(c, s, a.scale, a.test, a.verbose) for c in (a.only or [c for c in CONFIGS if c != "demo_waves"])
            for s in range(a.first_seed, a.first_seed + a.seeds)]
    n_pass = n_fail = checks = packets = 0
    with ProcessPoolExecutor(a.jobs) as pool:
        for name, seed, _, _, _, rows, reports, log, _ in pool.map(job, jobs):
            bad = [t for t, ok, _ in rows if not ok]
            c, p = sum(r["checks"] for r in reports), sum(r["packets"] for r in reports)
            n_pass, n_fail = n_pass + len(rows) - len(bad), n_fail + len(bad) + (not rows)
            checks, packets = checks + c, packets + p
            for r in reports:
                cov.merge(r["coverage"])
                for k, v in r["notes"].items():
                    notes.setdefault(k, []).append(v)
            cycles = sum(t for *_, t in rows) / 10
            say(f"{'PASS' if rows and not bad else 'FAIL'}  {name:<13} seed {seed}  {len(rows) - len(bad):>2}/{len(rows):<2} tests"
                f"  {c:>8,} checks  {p:>6,} packets  {cycles:>9,.0f} cycles")
            for t in bad or ([] if rows else ["no results"]):
                say(f"      failed: {t}   (log: {log.relative_to(ROOT)})")
    if cov.points:
        cover, hit, total = cov.summary()
        say("\nFunctional coverage, merged over all runs")
        for line in cover:
            say(line)
        say(f"  total {hit}/{total}")
    else:
        hit = total = 0
    if "tcpdump" in notes:
        say(f"\nPackets compared with tcpdump: {sum(notes['tcpdump']):,}")
    if "latency" in notes:
        say(f"Latency, last beat in to first beat out: {set(notes['latency'])} cycles")
        say(f"Line rate: {sum(notes['beats']):,} beats in {sum(notes['cycles']):,} cycles")
    full = not (a.only or a.test)
    ok = n_fail == 0 and (hit == total or not full)
    say(f"\n{n_pass} tests passed, {n_fail} failed, {checks:,} checks, {packets:,} packets")
    say("RESULT: PASS" if ok else "RESULT: FAIL" + ("" if n_fail else " (coverage holes)"))
    if full:
        (ROOT / "sim" / "sim.log").write_text("\n".join(lines) + "\n")
    sys.exit(not ok)


if __name__ == "__main__":
    main()
