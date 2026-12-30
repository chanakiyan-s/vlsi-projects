#!/usr/bin/env python3
"""Collects the logs of all detection methods into one table and compares it with the table
in the README. A changed result is an error, also when it is a better one."""
import re, sys

L = lambda f: open(f"sim/{f}").read()
got = {}
for f in ("formal_hunt.log", "netlist_scan.log", "power_scan.log"):
    for m, t, r in re.findall(r"^RESULT (\w+) (\d) (\w+)", L(f), re.M):
        got[m, int(t)] = r == "FOUND"
for t, w, late in re.findall(r"\[FUNC\] trojan (\d): \d+ random blocks, (\d+) wrong ciphertexts, (\d+) with", L("infected.log")):
    got["random", int(t)] = int(w) > 0
    got["latency", int(t)] = int(late) > 0
for t, r in re.findall(r"^trojan (\d): (.*)", L("long_test.log"), re.M):
    got["long", int(t)] = "no difference" not in r and "all ciphertexts correct" not in r
stopped = re.search(r"\[GUARD\] trojans ([\d, ]+) stopped", L("infected.log"))[1]
for t in range(6):
    got["guard", t] = str(t) in stopped.split(", ")
assert "TEST PASSED" in L("infected.log"), "tb_infected failed"

ROWS = [("random", "Random test, 200 blocks, ciphertext only", ""), ("latency", "The same test, clocks counted too", "4"),
        ("long", "Random test, 2 million blocks", "2"), ("silent", "Netlist: silent nets", "123"),
        ("control", "Netlist: nearly unused inputs", "123"), ("deadend", "Netlist: dead-end registers", "5"),
        ("bounded", "Formal: bounded search from reset", "134"), ("induction", "Formal: one inductive step", "1234"),
        ("timing", "Formal: timing independent of the key", "4"), ("power", "Power fingerprint", "5"),
        ("guard", "Runtime guard", "1234")]
bad = 0
print(f"{'method':42s} clean  T1 rare  T2 bomb  T3 seq  T4 time  T5 power")
for m, text, want in ROWS:
    r = [got[m, t] for t in range(6)]
    ok = r == [str(t) in want for t in range(6)]
    bad += not ok
    print(f"{text:42s} " + "    ".join(f"{'FOUND' if x else '.':5s}" for x in r) + ("" if ok else "   <- NOT AS DOCUMENTED"))
print("every trojan is found by at least one method, no false alarm on the clean core" if not bad else "*** SUMMARY FAILED ***")
sys.exit(bad > 0)
