#!/usr/bin/env python3
"""Put one deliberate bug at a time into a temporary copy of the RTL.
The testbench has to fail for every one of them."""
import os
import shutil
import subprocess
import sys
import tempfile

# file, original text, buggy text, what it is, test runs that must catch it
#   0 1 2 = tb_fft ARCH, 3 = ARCH 0 with three multipliers, u = rounder unit test
BUGS = [
    ("round_sat", "(half && (rest || fl[0]))", "half", "round half up instead of half to even", "012"),
    ("round_sat", "assign rest = |al[F-1:0]", "assign rest = |al[F-1:1]", "lowest dropped bit ignored in tie test", "u"),
    ("round_sat", "scale ? {x[IW-1], x} : {x, 1'b0}", "scale ? {1'b0, x} : {x, 1'b0}", "scaling without sign extension", "012"),
    ("round_sat", "r[QW] ? {1'b1", "!r[QW] ? {1'b1", "clamps to the wrong end", "012"),
    ("round_sat", "wire [QW-OW+1:0] top = r[QW:OW-1]", "wire [QW-OW+1:0] top = {r[QW:OW], r[OW]}", "overflow test misses the sign bit", "012"),
    ("cmul", "re <= {ac[AW+BW-1], ac} - {bd", "re <= {ac[AW+BW-1], ac} + {bd", "4-mult: ac + bd", "012"),
    ("cmul", "im <= k1 + k2", "im <= k1 - k2", "3-mult: wrong sign", "3"),
    ("twiddle_rom", "s = -s;", "", "conjugated twiddles", "012"),
    ("twiddle_rom", "s = (s + (128'sd1 <<< (FR - TW + 1)))", "s = (s)", "sine truncated instead of rounded", "012"),
    ("sdf_stage", "out_ovf <= ovf4 | o_re | o_im", "out_ovf <= ovf4 | o_re", "overflow flag forgets im", "01"),
    ("sdf_stage", "(LG == 0 && v1) ? wd : mem[raddr]", "mem[raddr]", "no forwarding in the last stage", "01"),
    ("sdf_stage", "tag1   <= drn ? dtag : in_tag", "tag1   <= in_tag", "drained words use the next frame's settings", "01"),
    ("sdf_stage", "wire [AW-1:0] raddr = drn ? dcnt : addr", "wire [AW-1:0] raddr = addr", "drain waits for the next frame", "01"),
    ("sdf_stage", ".x(rot2 ? -e_re : e_im)", ".x(rot2 ? e_re : e_im)", "+j instead of -j", "01"),
    ("sdf_stage", "tw_re <= drn1 ? rom_re : ONE", "tw_re <= drn1 ? rom_re : ONE - 1'b1", "1.0 replaced by the largest value below 1.0", "01"),
    ("sdf_stage", "end else if (ce) begin\n            if (in_valid) cnt", "end else begin\n            if (in_valid) cnt", "counter ignores the stall", "01"),
    ("sdf_stage", "always @(posedge clk) if (ce) begin\n        if (v1) mem", "always @(posedge clk) begin\n        if (v1) mem", "memory ignores the stall", "01"),
    ("sdf_stage", "wire              bf_ovf = rd_ovf | x1_ovf", "wire              bf_ovf = x1_ovf", "overflow mark of word a lost", "01"),
    ("bitrev_buffer", "wire [LOGN-1:0] waddr = wflip ? rev(wcnt) : wcnt", "wire [LOGN-1:0] waddr = wcnt", "every frame written in the same order", "0"),
    ("bitrev_buffer", "out_valid <= reading;", "out_valid <= reading && !(&rcnt);", "last word dropped", "0"),
    ("fft_r2sdf", "(icnt == 0) ? {s_inverse, s_sched} : cfg_q", "{s_inverse, s_sched}", "settings read on every sample", "01"),
    ("fft_r2sdf", "wire ce = !m_valid || m_ready", "wire ce = 1'b1", "no back-pressure", "01"),
    ("fft_r2sdf", "assign re[0] = cfg[LOGN] ? s_im : s_re", "assign re[0] = s_re", "inverse: input half swapped", "01"),
    ("fft_r2sdf", "m_index[g] = ocnt[LOGN-1-g]", "m_index[g] = ocnt[g]", "bit-reversed index not reversed", "1"),
    ("fft_iter", "FLUSH = 3'd5", "FLUSH = 3'd4", "next stage starts one clock early", "2"),
    ("fft_iter", "wire            par_a = ^adr_a", "wire            par_a = adr_a[0]", "bank chosen by the lowest address bit", "2"),
    ("fft_iter", "wire          wpar   = ^pa[5]", "wire          wpar   = ^pb[5]", "results written to swapped banks", "2"),
    ("fft_iter", "low[LOGN-2:0]) << stage", "low[LOGN-2:0])", "twiddle index not scaled by the stage", "2"),
    ("fft_iter", "wire            rd_en = issue || fetch", "wire            rd_en = 1'b1", "output not held during a stall", "2"),
    ("fft_iter", "adr_u = rev(cnt)", "adr_u = cnt", "output not reordered", "2"),
    ("fft_iter", "wire   cur_inv  = (cnt == 0) ? s_inverse : inv", "wire   cur_inv  = inv", "first sample uses the last frame's direction", "2"),
    ("fft_iter", "ov[2]     <= a[2*W] | b[2*W]", "ov[2]     <= a[2*W]", "overflow mark of word b lost", "2"),
]


def unit(rtl):
    """The exhaustive rounder test"""
    out = os.path.join(rtl, "u.vvp")
    subprocess.check_call(["iverilog", "-g2012", "-o", out, os.path.join(rtl, "round_sat.v"), "tb/tb_round_sat.sv"])
    log = subprocess.run(["vvp", "-n", out], capture_output=True, text=True).stdout
    return int(log.split("checks, ")[1].split()[0])


def run(rtl, arch, mul3):
    out = os.path.join(rtl, "t.vvp")
    src = [os.path.join(rtl, f) for f in sorted(os.listdir(rtl)) if f.endswith(".v")]
    par = dict(LOGN=4, W=10, TW=10, RND=2, MUL3=mul3, ARCH=arch, FRAMES=150, SEED=5)
    r = subprocess.run(["iverilog", "-g2012", "-o", out] + [f"-Ptb_fft.{k}={v}" for k, v in par.items()]
                       + src + ["tb/tb_fft.sv"], capture_output=True, text=True)
    if r.returncode:
        sys.exit("does not compile, so it proves nothing:\n" + r.stderr)
    log = subprocess.run(["vvp", "-n", out], capture_output=True, text=True, timeout=300).stdout
    res = [x for x in log.splitlines() if x.startswith("RESULT")]
    return int(res[0].split("checks, ")[1].split()[0]) if res else -1


missed = n = 0
with tempfile.TemporaryDirectory() as tmp:
    for a in "0123":
        good = os.path.join(tmp, "good")
        shutil.copytree("rtl", good, dirs_exist_ok=True)
        e = run(good, 0 if a == "3" else int(a), int(a == "3"))
        print(f"original, architecture {a}: {e} errors")
        missed += e != 0
    e = unit("rtl")
    os.remove("rtl/u.vvp")
    print(f"original, rounder unit test: {e} errors")
    missed += e != 0
    for name, old, new, what, archs in BUGS:
        for a in archs:
            d = os.path.join(tmp, "bad")
            shutil.rmtree(d, ignore_errors=True)
            shutil.copytree("rtl", d)
            f = os.path.join(d, name + ".v")
            s = open(f).read()
            if s.count(old) != 1:
                sys.exit(f"{name}: text found {s.count(old)} times: {old}")
            open(f, "w").write(s.replace(old, new))
            e = unit(d) if a == "u" else run(d, 0 if a == "3" else int(a), int(a == "3"))
            missed += e == 0
            print(f"{'CAUGHT' if e else 'MISSED'}  {name:13s} arch {a}  {e:5d} errors  {what}", flush=True)
        n += 1
print(f"{n} bugs in {sum(len(b[4]) for b in BUGS)} runs, {missed} missed")
sys.exit(missed != 0)
