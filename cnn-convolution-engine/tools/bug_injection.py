#!/usr/bin/env python3
"""Puts one deliberate bug at a time into a copy of the RTL. The testbench must report a failure for each."""
import os
import re
import shutil
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUGS = [  # description, file, old text, new text
    ("kernel mirrored left-right", "conv_engine", "bank1 + 2'(g) + 2'd2", "bank1 - 2'(g)"),
    ("top and bottom rows swapped", "conv_engine", "assign raw[8*g      +: 8] = cq[23:16]", "assign raw[8*g      +: 8] = cq[7:0]"),
    ("zero point not subtracted", "conv_engine", "- {zp_in[7], zp_in}", ""),
    ("zero point subtracted as unsigned", "conv_engine", "{zp_in[7], zp_in}", "{1'b0, zp_in}"),
    ("left padding not blanked", "conv_loader", "{x == 1,", "{1'b0,"),
    ("bottom padding not blanked", "conv_loader", "y == 1, vrow}", "y == 1, 1'b0}"),
    ("top padding blanked one row late", "conv_loader", "y == 1, vrow}", "y == 2, vrow}"),
    ("stride starts at the wrong column", "conv_loader", "x[0] == pad", "x[0] != pad"),
    ("last padding column missing for stride 1", "conv_loader", "pad && (!stride2 || w[0])", "pad && stride2 && w[0]"),
    ("line memory holds the wrong row", "conv_loader", "{above[7:0], ld1_pix}", "{above[15:8], ld1_pix}"),
    ("loader does not wait for the window", "conv_loader", "!win_valid || win_take;", "1'b1;"),
    ("s_last not checked", "conv_loader", "last_err <= 1'b1;", "last_err <= 1'b0;"),
    ("accumulator not cleared", "mac_lane", "acc_first ? {AW{1'b0}} : acc", "acc"),
    ("accumulator one bit too narrow", "conv_engine", "AW  = 20 + BA", "AW  = 19 + BA"),
    ("product one bit too narrow", "mac_lane", "p[i] <= 16'(", "p[i] <= 15'("),
    ("group too short for its results", "conv_seq", "(lanes_n1 > cin_m1) ? lanes_n1 : cin_m1", "cin_m1"),
    ("no credit check", "conv_seq", "room   <= (32'(credit_n) >= PO)", "room   <= 1'b1"),
    ("credits lost", "conv_seq", "+ FW'(fifo_pop)", "+ FW'(fifo_pop && !adv)"),
    ("last group always full", "conv_seq", "small_n ? NW'(left_n) : NW'(PO)", "NW'(PO)"),
    ("depthwise uses input channel 0", "conv_seq", "dw ? dw_ci[BA-1:0]", "dw ? {BA{1'b0}}"),
    ("weight address not restarted", "conv_seq", "wa    <= 0;", ""),
    ("rounds down instead of half up", "requant", "+ $signed({10'd0, r6[0]})", ""),
    ("multiplier treated as signed", "requant", "{1'b0, mult2}", "{mult2[15], mult2}"),
    ("shift is logical", "requant", "half >>> sh4", "half >> sh4"),
    ("no saturation of large results", "requant", "(t5 >  49'sd1023) ? 11'sd1023 :", ""),
    ("ReLU ignored", "requant", "(z < 11'(act_min)) ? act_min", "(z < -11'sd128) ? 8'h80"),
    ("result scaled with the next channel", "requant", "sh3   <= sh2;", "sh3   <= q[53:48];"),
    ("pooling without write-back forwarding", "maxpool2x2", "(cv && c_keep && c_addr == b_addr) ? mx :", ""),
    ("pooling without the second forwarding path", "maxpool2x2", "b_hit ? b_new : old", "old"),
    ("dropped column overwrites the pool memory", "maxpool2x2", "x[0] || !last_x", "1'b1"),
    ("dropped column is forwarded", "maxpool2x2", "cv && c_keep && (c_addr == addr)", "cv && (c_addr == addr)"),
    ("pooling compares unsigned", "maxpool2x2", "c_old > c_val", "$unsigned(c_old) > $unsigned(c_val)"),
    ("m_last too early when pooling odd sizes", "maxpool2x2", "{w[DIMW-1:1], 1'b0}", "w"),
    ("done before all input was read", "conv_engine", "drained && !ld_busy", "drained"),
    ("weights writable during a run", "conv_engine", "wt_we && !busy", "wt_we"),
    ("settings used without storing them", "conv_engine", ".zp_out(zp_out)", ".zp_out(cfg_zp_out)"),
    ("weight memory limit not checked", "conv_engine", "> WDEPTH) bad <= 1'b1", "> WDEPTH) bad <= bad"),
]


def one(k):
    what, name, old, new = BUGS[k]
    d = tempfile.mkdtemp(prefix="bug")
    try:
        shutil.copytree(f"{ROOT}/rtl", f"{d}/rtl")
        src = open(f"{d}/rtl/{name}.v").read()
        assert src.count(old) >= 1, f"text of bug '{what}' not found"
        open(f"{d}/rtl/{name}.v", "w").write(src.replace(old, new, 1))
        rtl = [f"{d}/rtl/{f}" for f in sorted(os.listdir(f"{d}/rtl"))]
        subprocess.run(["iverilog", "-g2012", "-DNR=12", "-s", "tb_conv", "-o", f"{d}/t", *rtl,
                        f"{ROOT}/tb/tb_conv.v", f"{ROOT}/tb/cnn_env.v"], check=True)
        out = subprocess.run(["vvp", f"{d}/t"], capture_output=True, text=True, timeout=900).stdout
        first = re.search(r"ERROR PO=\d+ t=\d+: (.*?) \(", out)
        ok = "TEST FAILED" in out and "ALL TESTS PASSED" not in out and first
        return ok, f"{'caught' if ok else 'MISSED'}  {what:45s} first sign: {first.group(1) if first else '-'}"
    finally:
        shutil.rmtree(d)


with ThreadPoolExecutor(os.cpu_count()) as ex:
    res = []
    for r in ex.map(one, range(len(BUGS))):
        res.append(r[0])
        print(r[1], flush=True)
print(f"{sum(map(bool, res))} of {len(BUGS)} deliberate bugs caught")
raise SystemExit(not all(res))
