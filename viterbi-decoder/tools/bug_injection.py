#!/usr/bin/env python3
"""Put one deliberate bug at a time into a copy of the RTL and check that the
testbench fails. Writes sim/bugs.log."""
import glob, os, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor

RE = ["TRACE=0"]
B = [  # file, original text, buggy text, description, testbench parameters
 ("conv_encoder", "^(win & GA)", "^(win & {GA[K-1:1], 1'b0})", "encoder ignores the oldest bit in A", []),
 ("conv_encoder", "CW'(K - 1)", "CW'(K - 2)", "one tail bit too few", []),
 ("punct_pattern", "pa = 5'b01011", "pa = 5'b00111", "wrong 5/6 pattern", []),
 ("punct_pattern", "last_phase = 3'd2", "last_phase = 3'd3", "3/4 pattern one step too long", []),
 ("puncturer", "phase <= s_last ? 3'd0 : next_phase", "phase <= next_phase", "puncturing pattern not restarted for a new frame", []),
 ("puncturer", "first ? rate : rate_q", "rate", "transmit rate not held during the frame", []),
 ("depuncturer", "first ? rate : rate_q", "rate", "receive rate not held during the frame", []),
 ("depuncturer", "|| s_last;", ";", "frame that ends on a lone A value never finishes", []),
 ("depuncturer", "{is_a, !keep_a}", "{is_a, 1'b0}", "punctured A not marked as erased", []),
 ("branch_metric", "erase[1] ? {SW{1'b0}} : ~b", "~b", "erased B still costs something if 1 is expected", []),
 ("branch_metric", ": ~a", ": a", "wrong cost when A = 1", []),
 ("acs_array", "GB[K-1-i]", "GB[i]", "generator B read in the wrong bit order", []),
 ("acs_array", "assign dec[s]               = diff[MW-1]", "assign dec[s] = (c1 < c0)", "metrics compared without wrap-around", []),
 ("acs_array", "s / 2 + NS / 2", "s / 2 + NS / 2 - (s == NS-1)", "wrong wiring for one of 64 states", []),
 ("acs_array", "dec[s] ? c1 : c0", "c0", "select ignores the comparison", []),
 ("best_state", "d[MW-1] ? g_node[2*i+1].idx : g_node[2*i].idx", "(d[MW-1] && i != 2) ? g_node[2*i+1].idx : g_node[2*i].idx", "best-state tree wrong in one node", []),
 ("viterbi_decoder", "(K-1)*BMAX + 1) + 1;", "(K-1)*BMAX + 1) - 2;", "path metrics three bits too narrow", []),
 ("viterbi_decoder", "localparam START = K * BMAX", "localparam START = 1", "other start states hardly handicapped", []),
 ("viterbi_decoder", "(last1 || !real1) ? PM_INIT : pm_next", "!real1 ? PM_INIT : pm_next", "metrics not restarted between frames", []),
 ("viterbi_decoder", "&& !in_frame &&", "&&", "padding inserted in the middle of a frame", []),
 ("viterbi_decoder", "pad_left <= PW'(TAGN)", "pad_left <= PW'(TAGN-1)", "one padding step too few", []),
 ("viterbi_decoder", "win[K-2] && last2", "win[K-2] && last1", "last flag one step early", []),
 ("viterbi_decoder", "last2 ? {(K-1){1'b0}} : ", "", "tail bits not removed", []),
 ("viterbi_decoder", "win <= last2 ? {(K-1){1'b0}} : ", "win <= (last2 && win[K-2]) ? {(K-1){1'b0}} : ", "frames without data give output", []),
 ("viterbi_decoder", "wire ce = !m_valid || m_ready", "wire ce = 1'b1", "output ignores back-pressure", []),
 ("viterbi_decoder", "wire         en = ce && v2", "wire         en = v2", "survivor memory runs while the rest waits", []),
 ("smu_traceback", "if (ptr == TOP) start <= best", "if (ptr == 0) start <= best", "trace starts from a state one step off", []),
 ("smu_traceback", "first ? tstate : dstate", "first ? start : dstate", "decoding starts before the trace has settled", []),
 ("smu_traceback", "wbank + 2'd1;          //", "wbank + 2'd2;          //", "decodes the wrong bank", []),
 ("smu_traceback", "(ptr == 0) ? {AW{1'b0}} : TOP - ptr + 1'b1", "TOP - ptr", "reorder buffer address off by one", []),
 ("smu_traceback", "rev[!wsel]", "rev[wsel]", "reorder buffers swapped", []),
 ("smu_register_exchange", "path[best_q][D-1]", "path[best_q][D-2]", "register exchange gives the bit one step early", RE),
 ("smu_register_exchange", "path[best_q]", "path[0]", "register exchange always reads state 0", RE),
 ("smu_register_exchange", "(K-2)'(s >> 1)", "(K-2)'(s)", "register exchange copies from the wrong state", RE),
 ("tag_delay", "ok  <= wrapped", "ok  <= 1'b1", "tags used before the RAM is filled", []),
]


def run(b):
    f, old, new, what, par = b
    with tempfile.TemporaryDirectory() as t:
        shutil.copytree("rtl", f"{t}/rtl")
        p = f"{t}/rtl/{f}.v"
        s = open(p).read()
        assert s.count(old) >= 1, (f, old)
        open(p, "w").write(s.replace(old, new, 1))
        c = subprocess.run(["iverilog", "-g2012", "-o", f"{t}/x"]
                           + [f"-Ptb_viterbi.{x}" for x in ["SCALE=5"] + par]
                           + sorted(glob.glob(f"{t}/rtl/*.v")) + ["tb/ref_decoder.v", "tb/tb_viterbi.v"],
                           capture_output=True, text=True)
        if c.returncode:
            return what, "DID NOT COMPILE " + c.stderr[:200]
        try:
            o = subprocess.run(["vvp", f"{t}/x"], capture_output=True, text=True, timeout=400).stdout
        except subprocess.TimeoutExpired:
            return what, "NO RESULT (timeout)"
        if "RESULT: PASS" in o:
            return what, "MISSED"
        e = [l for l in o.splitlines() if l.startswith("ERROR")]
        return what, "caught   " + (e[0].split(": ", 1)[1].strip() if e else o.splitlines()[-1])


only = sys.argv[1:]
todo = [b for b in B if not only or any(x in b[3] for x in only)]
with ThreadPoolExecutor(os.cpu_count()) as ex:
    res = list(ex.map(run, todo))
lines = [f"{i:2d}. {w:55s} {r}" for i, (w, r) in enumerate(res, 1)]
caught = sum(r.startswith("caught") for _, r in res)
lines.append(f"{caught} of {len(res)} bugs caught")
print("\n".join(lines))
if not only:
    open("sim/bugs.log", "w").write("\n".join(lines) + "\n")
sys.exit(caught != len(res))
