#!/usr/bin/env python3
"""Look for trojans with formal methods, without knowing the triggers.

  induction : start from ANY register state that agrees with the specification and take one
              clock. If a deviation is possible, the solver prints the state: this names
              the hidden register and the trigger value.
  bounded   : ABC bmc3 from reset. A hit is a real input sequence, replayed in Icarus.
  timing    : two copies with different keys must have the same handshake (timing_pair.v)

Usage: python3 tools/formal_hunt.py [trojan numbers]      (needs yosys, yosys-abc, iverilog)
"""
import json, os, re, subprocess, sys, tempfile, time

RTL = "rtl/present_sbox.v rtl/present_sbox_inv.v rtl/present_round.v"
PREP = "proc; flatten; opt_clean; async2sync; opt; memory_map; opt"
AIG = "techmap; opt; dffunmap; abc -g AND -fast; opt_clean; setundef -undriven -init -zero"
SPEC_REGS = {"fsm", "round", "state", "rk"}
wrong = []


def run(cmd, **k):
    return subprocess.run(cmd, capture_output=True, text=True, **k)


def spread(wave):
    """'1..0' -> ['1', '1', '1', '0']: a dot repeats the value before it"""
    v = []
    for ch in wave:
        v.append(v[-1] if ch == "." and v else ch)
    return v


def yosys(script):
    r = run(["yosys", "-p", script])
    if r.returncode:
        sys.exit("yosys failed:\n" + r.stdout[-1500:] + r.stderr)
    return r.stdout


def hunt(t, d):
    src = open("infected/present80_infected.v").read().rstrip()
    assert src.endswith("endmodule")
    f = f"{d}/dut.v"
    open(f, "w").write(src[:-9] + open("formal/core_props.v").read() + "endmodule\n")
    load = (f"read_verilog -formal -Itb -Iformal {RTL} {f}; "
            f"hierarchy -top present80_infected -chparam TROJAN {t}; rename -top c; {PREP}")
    print(f"--- trojan {t}")

    # 1. one inductive step
    js = f"{d}/i.json"
    out = yosys(f"{load}; setattr -unset init w:*; sat -seq 2 -set-at 1 f_ok 1 -set-at 1 rst_n 1 "
                f"-set-at 2 rst_n 1 -set-at 2 f_ok 0 -show-public -dump_json {js} c")
    if "model found" in out and "no model found" not in out:
        ind = "FOUND"
        # WaveJSON: buses carry a data list, single bits only a wave string. Index 1 = first clock
        sig = {s["name"].lstrip("\\"): s.get("data") or spread(s["wave"]) for s in json.load(open(js))["signal"]}
        regs = set(re.findall(r"\w+", " ".join(re.findall(r"\breg\b([^;]*);", src))))
        hidden = {n: int(v[1], 2) for n, v in sig.items()
                  if n.startswith("g_t") and n.split(".")[-1] in regs and v[1].strip("01") == ""}
        rnd, st = int(sig["round"][1], 2), int(sig["state"][1], 2)
        print(f"  induction: deviation possible in round {rnd}, state {st:016x}, hidden registers "
              + (", ".join(f"{n} = 0x{v:x}" for n, v in sorted(hidden.items())) or "none"))
    else:
        ind = "clean"
        print("  induction: no deviation from any state that agrees with the specification")

    # 2. bounded search from reset, 80 clocks or 60 seconds
    a, m = f"{d}/b.aig", f"{d}/b.map"
    yosys(f"{load}; delete -port o:*; opt_clean; {AIG}; write_aiger -zinit -map {m} {a}")
    t0 = time.time()
    out = run(["yosys-abc", "-c", f"read_aiger {a}; scorr; bmc3 -T 60 -F 80; write_cex -n {d}/cex"]).stdout
    hit = re.search(r"asserted in frame (\d+)", out)
    if hit:
        bmc = "FOUND"
        names = {}
        for l in open(m):
            p = l.split()
            if p[0] == "input":
                names[int(p[1])] = (p[3], int(p[2]))
        frames = {}
        for l in open(f"{d}/cex"):
            q = re.match(r"(?!lo)\S+@(\d+)=(\d)", l)     # "lo" lines are start values of registers
            if q:
                frames.setdefault(int(q[1]), []).append(int(q[2]))
        with open(f"{d}/trace", "w") as tr:
            last = max(frames)
            for k in sorted(frames):
                v = {"rst_n": 0, "in_valid": 0, "out_ready": 0, "in_key": 0, "in_pt": 0}
                for i, b in enumerate(frames[k]):
                    if i in names and names[i][0] in v:
                        v[names[i][0]] |= b << names[i][1]
                if k == last:       # the deviation is inside by now, let it reach the outputs
                    v["rst_n"] = 1
                tr.write(f"{v['rst_n']} {v['in_valid']} {v['out_ready']} {v['in_key']:020x} {v['in_pt']:016x}\n")
        print(f"  bounded  : input sequence found, {int(hit[1]) + 1} clocks from reset")
        r = run(["iverilog", "-g2012", "-Itb", f"-Ptb_replay.TROJAN={t}", "-s", "tb_replay", "-o", f"{d}/r.vvp"]
                + RTL.split() + ["infected/present80_infected.v", "tb/stream_model.v", "tb/tb_replay.v"])
        out = run(["vvp", "-n", f"{d}/r.vvp", f"+trace={d}/trace"]).stdout
        for l in out.splitlines():
            if "block in" in l or "REPLAY" in l:
                print("  " + l.strip())
        n = re.search(r"(\d+) clocks with a wrong", out)
        if not n or int(n[1]) == 0:
            wrong.append(f"trojan {t}: counterexample not confirmed in simulation")
    elif "combinational" in out:
        bmc = "clean"
        print("  bounded  : nothing to search, all registers already proved equal to the specification")
    else:
        bmc = "missed"
        fr = re.search(r"asserted in (\d+) frames", out)
        print(f"  bounded  : nothing in the first {fr[1] if fr else '?'} clocks ({time.time() - t0:.0f} s limit)")

    # 3. timing must not depend on the key
    p = f"{d}/p.aig"
    yosys(f"read_verilog -formal {RTL} infected/present80_infected.v formal/timing_pair.v; "
          f"chparam -set TROJAN {t} present80_infected; hierarchy -top timing_pair; {PREP}; {AIG}; write_aiger -zinit {p}")
    out = run(["yosys-abc", "-c", f"read_aiger {p}; scorr; pdr -T 100"]).stdout
    tim = "clean" if "Property proved" in out else "FOUND" if "was asserted" in out else "missed"
    print("  timing   : " + {"clean": "proved independent of key and data", "FOUND": "DEPENDS on key or data",
                             "missed": "undecided"}[tim])
    print(f"RESULT induction {t} {ind}\nRESULT bounded {t} {bmc}\nRESULT timing {t} {tim}")
    return ind, bmc, tim


want = {0: ("clean", "clean", "clean"), 1: ("FOUND", "FOUND", "clean"), 2: ("FOUND", "missed", "clean"),
        3: ("FOUND", "FOUND", "clean"), 4: ("FOUND", "FOUND", "FOUND"), 5: ("clean", "clean", "clean")}
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
for t in map(int, sys.argv[1:] or "012345"):
    with tempfile.TemporaryDirectory() as d:
        if hunt(t, d) != want[t]:
            wrong.append(f"trojan {t}: result differs from the documented one")
print("*** FORMAL RUN AS DOCUMENTED ***" if not wrong else "*** FORMAL RUN FAILED ***\n" + "\n".join(wrong))
sys.exit(bool(wrong))
