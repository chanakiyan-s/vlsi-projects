#!/usr/bin/env python3
"""Plant one bug at a time in a temporary copy of the RTL and run the tests on it.
For each bug: which checker saw it, and which tests saw it?"""
import os, re, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

CFG = {"d16_std": (8, 16, 14, 2, 0), "d16_fwft": (8, 16, 12, 4, 1), "d5_std": (32, 5, 4, 1, 0)}
TESTS = ["smoke", "fill_drain", "streaming", "boundary", "flush", "reset", "random", "override", "uniform"]
RST = "always @(posedge clk or negedge rst_n)\n        if (!rst_n) begin\n            wptr"
# name, configuration, old text, new text
BUGS = [
 ("full is raised one word too early", "d16_std", "(count == DEPTH_C)", "(count >= DEPTH_C - 1'b1)"),
 ("full is never raised", "d16_std", "(count == DEPTH_C)", "(count > DEPTH_C)"),
 ("empty is raised with one word left", "d16_std", "(count == {CW{1'b0}})", "(count <= CW'(1))"),
 ("almost_full uses > instead of >=", "d16_std", "(count >= AF_C)", "(count > AF_C)"),
 ("almost_empty uses < instead of <=", "d16_std", "(count <= AE_C)", "(count < AE_C)"),
 ("write to a full FIFO accepted if a read comes too", "d16_std", "wr_en && !full  && !flush;", "wr_en && (!full || rd_en) && !flush;"),
 ("read from an empty FIFO accepted if a write comes too", "d16_std", "rd_en && !empty && !flush;", "rd_en && (!empty || wr_en) && !flush;"),
 ("flush does not clear the read pointer", "d16_std", "rptr  <= {AW{1'b0}};\n                count", "count"),
 ("flush does not clear the write pointer", "d16_std", "wptr  <= {AW{1'b0}};\n                rptr  <=", "rptr  <="),
 ("flush is ignored during a write", "d16_std", "if (flush) begin", "if (flush && !wr_en) begin"),
 ("overflow is raised during a flush", "d16_std", "wr_en && full  && !flush;\n            under", "wr_en && full;\n            under"),
 ("overflow is not raised if a read comes too", "d16_std", "wr_en && full  && !flush;\n            under", "wr_en && full && !flush && !rd_en;\n            under"),
 ("overflow never goes away", "d16_std", "overflow  <= wr_en", "overflow  <= overflow || wr_en"),
 ("underflow is not raised if a write comes too", "d16_std", "underflow <= rd_en && empty", "underflow <= rd_en && !wr_en && empty"),
 ("read and write together count as one write", "d16_std", "2'b10:   count", "2'b10, 2'b11: count"),
 ("read pointer wraps at 8, not at 5", "d5_std", "(rptr == LAST) ? {AW{1'b0}} : rptr + 1'b1", "rptr + 1'b1"),
 ("both pointers wrap one word early", "d16_std", "AW'(DEPTH - 1)", "AW'(DEPTH - 2)"),
 ("one data bit is stuck at 0", "d16_std", "mem[wptr] <= wdata;", "mem[wptr] <= wdata & ~DW'(8);"),
 ("the last memory word is never written", "d16_std", "if (do_wr) mem", "if (do_wr && wptr != LAST) mem"),
 ("read data is the word being written, if both happen", "d16_std", "rdata_q <= mem[rptr];", "rdata_q <= do_wr ? wdata : mem[rptr];"),
 ("rdata does not hold its value between reads", "d16_std", "if (do_rd) rdata_q", "rdata_q"),
 ("rvalid also comes for a rejected read", "d16_std", "rvalid_q <= do_rd;", "rvalid_q <= rd_en;"),
 ("reset is synchronous, not asynchronous", "d16_std", RST, RST.replace(" or negedge rst_n", "")),
 ("reset does not clear the read pointer", "d16_std", "rptr      <= {AW{1'b0}};", ""),
 ("FWFT: rvalid comes one word late", "d16_fwft", "rvalid = !empty;", "rvalid = (count > CW'(1));"),
 ("FWFT: shows the next word during a read", "d16_fwft", "rdata  = mem[rptr];", "rdata  = mem[rptr + AW'(rd_en)];"),
]
work = tempfile.mkdtemp()


def run_all(exe):
    """Returns (checkers that reported errors, tests that failed)."""
    ids, bad = set(), []
    for t in TESTS:
        try:
            p = subprocess.run([exe, "+TEST=%s_test" % t, "+N=5000", "+TIMEOUT_US=600", "+verilator+seed+1", "+SILENT"],
                               capture_output=True, text=True, timeout=300)
            out = p.stdout + p.stderr
        except subprocess.TimeoutExpired:
            out = "TIMEOUT"
        if " PASSED errors=0 " in out:
            continue
        bad.append(t)
        ids |= set(re.findall(r"\[(\w+)\]=\d+", out))
        if "[TIMEOUT]" in out:
            ids.add("watchdog")
        elif not ids:
            ids.add("CRASH")
    return ids, bad


def one(job):
    i, (name, cfg, old, new) = job
    src = open("rtl/sync_fifo.v").read()
    assert src.count(old) == 1, "bug %d does not apply: %s" % (i, name)
    rtl = os.path.join(work, "bug%d.v" % i)
    open(rtl, "w").write(src.replace(old, new))
    out = os.path.join(work, "obj%d" % i)
    r = subprocess.run(["tools/build.sh", out, rtl] + [str(v) for v in CFG[cfg]] + ["0"], capture_output=True, text=True)
    if r.returncode:
        return name, cfg, None, r.stdout
    ids, bad = run_all(os.path.join(out, "Vtb_top"))
    shutil.rmtree(out)
    return name, cfg, ids, bad


# The unchanged design must pass, or "caught" means nothing.
jobs = [(-1 - k, ("none (original design)", c, "module sync_fifo", "module sync_fifo")) for k, c in enumerate(CFG)]
jobs += list(enumerate(BUGS, 1))
head = ("SCOREBOARD", "MODEL", "SVA")
print("%-54s %-9s %-6s %-6s %-6s %s" % ("bug", "config", "score", "model", "SVA", "tests that failed"))
caught = clean = 0
per = dict.fromkeys(head, 0)
per_test = dict.fromkeys(TESTS, 0)
with ThreadPoolExecutor(2) as ex:
    for (i, _), (name, cfg, ids, bad) in zip(jobs, ex.map(one, jobs)):
        if ids is None:
            print("%-54s BUILD FAILED\n%s" % (name, bad)); continue
        print("%-54s %-9s %-6s %-6s %-6s %d/9: %s" % (name, cfg, *["yes" if h in ids else "-" for h in head],
              len(bad), " ".join(bad) + "".join(" [%s]" % x for x in ids - set(head))), flush=True)
        if i < 0:
            clean += not bad
        else:
            caught += bool(bad)
            for h in head: per[h] += h in ids
            for t in bad: per_test[t] += 1
print("\nOriginal design passes in %d of %d configurations" % (clean, len(CFG)))
print("Caught: %d of %d bugs" % (caught, len(BUGS)))
print("By checker:", ", ".join("%s %d" % (h, per[h]) for h in head))
print("By test:", ", ".join("%s %d" % (t, per_test[t]) for t in TESTS))
shutil.rmtree(work)
sys.exit(0 if caught == len(BUGS) and clean == len(CFG) else 1)
