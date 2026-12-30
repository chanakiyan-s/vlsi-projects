#!/usr/bin/env python3
"""Small library around the open formal tools. The other scripts use it.

  build_aig()  Verilog -> Yosys -> one and-inverter graph (AIGER file)
  pdr()        proves or refutes every assertion for unlimited time (ABC, PDR = IC3)
  build_smt2() Verilog -> Yosys -> SMT-LIB 2
  smtbmc()     bounded check, k-induction or cover search (yosys-smtbmc + cvc5)
"""
import glob, os, re, signal, subprocess, time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RTL = sorted(glob.glob(f"{ROOT}/rtl/*.v"))
FORMAL = sorted(glob.glob(f"{ROOT}/formal/*.v"))


def run(cmd, timeout=600):
    """Returns (output, seconds). The output is None after a timeout."""
    t = time.time()
    p = subprocess.Popen(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, start_new_session=True)
    try:
        return p.communicate(timeout=timeout)[0], time.time() - t
    except subprocess.TimeoutExpired:
        os.killpg(p.pid, signal.SIGKILL)      # also stops the solver, a child of yosys-smtbmc
        p.communicate()
        return None, time.time() - t


def yosys(script, result, timeout=600):
    """Runs Yosys, which must write the file `result`. An old file is deleted first, so
    a failed build can never pass as a proof of yesterday's design."""
    if os.path.exists(result):
        os.remove(result)
    p = subprocess.run(["yosys", "-q", "-p", script], capture_output=True, text=True, timeout=timeout)
    if p.returncode != 0 or not os.path.exists(result):
        raise RuntimeError("yosys failed:\n" + (p.stdout + p.stderr)[-1500:])


def front(top, params=None, rtl=None, defines=()):
    d = " ".join("-D" + x for x in defines)
    p = " ".join(f"-chparam {k} {v}" for k, v in (params or {}).items())
    return (f"read_verilog -sv -formal {d} -I{ROOT}/formal {' '.join(rtl or RTL)} {' '.join(FORMAL)}; "
            f"hierarchy -check -top {top} {p}; proc; flatten; opt -full; ")


# Undefined values (x) become free inputs (setundef -anyseq), so a proof covers
# every value they could have. Registers without a reset start with any value.
TO_AIG = ("memory_map; opt -full; async2sync; techmap; opt -fast; dffunmap; "
          "setundef -anyseq; abc -g AND -fast; opt_clean; ")


def build_aig(aig, top, params=None, rtl=None, defines=(), ascii=False):
    """Returns the names of the assertions in the order of the AIGER file, and how many
    were deleted. Yosys deletes an assertion when it becomes the constant 1 while it
    simplifies the logic. Such an assertion holds, so it needs no engine."""
    names = aig + ".names"
    d, p = front(top, params, rtl, defines).split("flatten; ", 1)
    yosys(d + f"flatten; tee -q -o {aig}.all select -list t:$assert; " + p + TO_AIG +
          f"tee -q -o {names} select -list t:$assert; "
          f"write_aiger {'-ascii' if ascii else ''} -zinit -symbols {aig}", aig)
    left, before = ([l.strip().split("/")[-1].split(".")[-1] for l in open(f) if "/" in l]
                    for f in (names, aig + ".all"))
    return left, len(before) - len(left)


def pdr(aig, names, timeout=300):
    """Returns ({assertion: "PROVED" or "FAILS" or "UNKNOWN"}, seconds).
    With several outputs ABC prints only the frame in which PDR worked when it found the
    counterexample. That is NOT the length of the trace. For the length, use trace_length()."""
    out, sec = run(["yosys-abc", "-c", f"read_aiger {aig}; pdr -a -T {timeout}"], timeout + 30)
    res = {n: "UNKNOWN" for n in names}
    if out is None:
        return res, sec
    m = re.search(r"All = (\d+)\. Proved = (\d+)\. Disproved = (\d+)\. Undecided = (\d+)", out)
    if not m:
        # a circuit that ABC finds trivial, or a single output
        if "Property proved" in out:
            return {n: "PROVED" for n in names}, sec
        f = re.search(r"Output +(\d+) was asserted in frame +(\d+)", out)
        if f and len(names) == 1:
            return {names[0]: "FAILS"}, sec
        raise RuntimeError("cannot read the answer of ABC:\n" + out[-800:])
    if int(m.group(1)) != len(names):
        raise RuntimeError(f"{m.group(1)} outputs but {len(names)} names")
    for f in re.finditer(r"Output +(\d+) was asserted in frame +(\d+)", out):
        res[names[int(f.group(1))]] = "FAILS"
    nfail = sum(v == "FAILS" for v in res.values())
    if nfail != int(m.group(3)):
        raise RuntimeError("count of failed outputs does not match:\n" + out[-800:])
    if int(m.group(4)) == 0:
        res = {n: ("FAILS" if v == "FAILS" else "PROVED") for n, v in res.items()}
    return res, sec


def trace_length(aig, timeout=300):
    """PDR for all rules together. Returns (clocks of its counterexample, seconds)."""
    out, sec = run(["yosys-abc", "-c", f"read_aiger {aig}; pdr -T {timeout}; print_status"], timeout + 30)
    return int(re.search(r"CEX: Po = +\d+ +Frame = +(\d+)", out).group(1)) + 1, sec


def build_smt2(smt2, top, params=None, rtl=None, defines=()):
    yosys(front(top, params, rtl, defines) +
          f"memory_map; opt -full; async2sync; dffunmap; setundef -anyseq; opt_clean; write_smt2 -wires {smt2}", smt2)


def smtbmc(smt2, *args, timeout=600):
    return run(["yosys-smtbmc", "-s", "cvc5", *map(str, args), smt2], timeout)


def bmc(smt2, clocks, *args, timeout=600):
    """Bounded check. Returns (first failing clock or None, names of failed assertions, seconds)."""
    out, sec = smtbmc(smt2, "-t", clocks, *args, timeout=timeout)
    if out is None:
        return "timeout", [], sec
    names = [n.split(".")[-1] for n in re.findall(r"Assert failed in \S+: (\S+)", out)]
    if "Status: PASSED" in out:
        return None, [], sec
    steps = [int(x) for x in re.findall(r"Checking assertions in step (\d+)", out)]
    if not names or not steps:
        raise RuntimeError("cannot read the answer of yosys-smtbmc:\n" + out[-800:])
    return steps[-1] + 1, names, sec


def induction(smt2, k, *args, timeout=600):
    """Returns ("PROVED" | "fails" | "timeout", names, seconds). Base case and step, both with k clocks."""
    first, names, s1 = bmc(smt2, k + 1, timeout=timeout)
    if first is not None:
        return "base case fails", names, s1
    out, s2 = smtbmc(smt2, "-i", "-t", k, *args, timeout=timeout)
    if out is None:
        return "timeout", [], s1 + s2
    if "Temporal induction successful" in out and "Status: PASSED" in out:
        return "PROVED", [], s1 + s2
    return "fails", [n.split(".")[-1] for n in re.findall(r"Assert failed in \S+: (\S+)", out)], s1 + s2
