#!/usr/bin/env python3
"""Puts one deliberate bug at a time into a copy of the RTL. The testbench must report a failure for each.
Runs the two 4x4 configurations (both ways of weight loading) and stops at the first error."""
import os
import re
import shutil
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BUGS = [  # description, file, old text, new text
    ("weights swap one clock late", "pe", "if (swap_in) w_act", "if (swap_out) w_act"),
    ("shadow weights used directly", "pe", "a_out * w_act", "a_out * w_sh"),
    ("tagged: row number ignored", "pe", "wv_in && wr_in == ROW[RW-1:0]", "wv_in"),
    ("tagged: weights run down twice as fast", "pe", "assign w_out  = w_run;", "assign w_out  = w_in;"),
    ("product treated as unsigned", "pe", "{(SW-16){prod[15]}}", "{(SW-16){1'b0}}"),
    ("partial sum one bit too narrow", "tpu_top", "SW = 16 + RW;", "SW = 15 + RW;"),
    ("activation skew missing in one row", "ws_array", ".D(r))          u_a", ".D(r == 2 ? 1 : r)) u_a"),
    ("weight skew missing", "ws_array", ".W(8),  .D(c)", ".W(8),  .D(0)"),
    ("swap flag not delayed per row", "ws_array", ".W(1), .D(r)", ".W(1), .D(0)"),
    ("shift chain: rows loaded top first", "sched", "ROW_LAST - ld_row}", "ld_row}"),
    ("shift chain moves one clock too early", "sched", "RW'(N - 2)", "RW'(N - 3)"),
    ("shift chain moves one clock too late", "sched", "RW'(N - 2)", "RW'(N - 1)"),
    ("tagged: loader overwrites waiting weights", "sched", "((!ld_act && !sh_full) || iss_go)", "(!ld_act || iss_go)"),
    ("tagged: loader waits for a pause", "sched", "((!ld_act && !sh_full) || iss_go)", "(!ld_act && !sh_full)"),
    ("tile starts one clock before its weights", "sched", "(sh_full || ld_end) &&", "(sh_full || (ld_act && ld_row == ROW_LAST - 1'b1)) &&"),
    ("tile waits one clock too long", "sched", "(sh_full || ld_end) &&", "sh_full &&"),
    ("inputs not restarted for the next block", "sched", "iss_addr <= in_base;    //", "//"),
    ("scale address not advanced", "sched", "iss_q    <= iss_q + 1'b1;", ""),
    ("weight address not advanced", "sched", "if (ld_end) ld_base <= ld_base + N[WAW-1:0];", ""),
    ("bias added in every tile", "lane", "(n_first ? q[31:0] : stored)", "(n_first ? q[31:0] : stored + q[31:0])"),
    ("accumulator not restarted", "lane", "(n_first ? q[31:0] : stored)", "stored"),
    ("lane control not delayed", "lane", "n_m     <= c_m;", "n_m     <= c_m + 1'b1;"),
    ("bytes of the multiplier swapped", "lane", "mult  <= q[47:32];", "mult  <= {q[39:32], q[47:40]};"),
    ("shift one stage out of step", "lane", ".shift(sh2)", ".shift(sh1)"),
    ("product computed in 32 bits", "lane", "prod <= sum_x * mult_x;", "prod <= {{16{p32[31]}}, p32}; end wire [31:0] p32 = sum_x[31:0] * mult_x[31:0]; always @(posedge clk) begin"),
    ("multiplier treated as signed", "lane", "{32'd0, mult}", "{{32{mult[15]}}, mult}"),
    ("clamp compares unsigned", "round_clamp", "$signed({{3{lo[7]}}, lo})", "{{3{lo[7]}}, lo}"),
    ("halves rounded up, not to even", "round_clamp", "(sticky || flr[0])", "1'b1"),
    ("halves rounded down", "round_clamp", "(sticky || flr[0])", "sticky"),
    ("sticky includes the half bit", "round_clamp", "(mask >> 1)", "mask"),
    ("no saturation after the shift", "round_clamp", "wire               big    = (flr > 48'sd511) || (flr < -48'sd512);", "wire big = 1'b0;"),
    ("shift is logical", "round_clamp", ">>> shift", ">> shift"),
    ("zero point treated as unsigned", "round_clamp", "{{3{zp[7]}}, zp}", "{3'd0, zp}"),
    ("batch limit not checked", "tpu_top", "(32'(r_m) > (1 << MAW))", "1'b0"),
    ("input range not checked", "tpu_top", "(32'(r_in)  + 32'(in_words)  > (1 << UAW))", "1'b0"),
    ("output limit off by one", "tpu_top", "32'(out_words) > (1 << UAW)", "32'(out_words) >= (1 << UAW)"),
    ("weight range not checked", "tpu_top", "(32'(r_wt)  + 32'(tiles) * N > (1 << WAW))", "1'b0"),
    ("engine starts before the last result is stored", "tpu_top", "(res_left == 1)", "(res_left <= 2)"),
    ("host write wins against a result", "tpu_top", "res_we ? res_addr : ub_waddr", "ub_we ? ub_waddr : res_addr"),
    ("host read not held back", "tpu_top", "assign ub_rready = !iss_act;", "assign ub_rready = 1'b1;"),
    ("settings read after they left the queue", "tpu_top", ".zp(r_zp)", ".zp(cmd_zp)"),
    ("queue accepts a fifth command", "cmd_fifo", "(wp != {~rp[AW], rp[AW-1:0]})", "1'b1"),
    ("reset leaves results on their way", "tpu_top", ".W(1),  .D(N+1), .RST(1)", ".W(1),  .D(N+1), .RST(0)"),
]


def one(k):
    what, name, old, new = BUGS[k]
    d = tempfile.mkdtemp(prefix="bug")
    try:
        shutil.copytree(f"{ROOT}/rtl", f"{d}/rtl")
        src = open(f"{d}/rtl/{name}.v").read()
        assert src.count(old) == 1, f"text of bug '{what}' found {src.count(old)} times"
        open(f"{d}/rtl/{name}.v", "w").write(src.replace(old, new))
        rtl = [f"{d}/rtl/{f}" for f in sorted(os.listdir(f"{d}/rtl"))]
        subprocess.run(["iverilog", "-g2012", "-s", "tb_tpu", "-o", f"{d}/t", *rtl,
                        f"{ROOT}/tb/tb_tpu.v", f"{ROOT}/tb/tpu_env.v"], check=True)
        out = subprocess.run(["vvp", f"{d}/t", "+stop"], capture_output=True, text=True, timeout=900).stdout
        first = re.search(r"ERROR N=\d+ FAST=(\d) t=\d+: (.*?) \(", out)
        return bool(first), f"{'caught' if first else 'MISSED'}  {what:47s} first sign: {first.group(2) if first else '-'}"
    finally:
        shutil.rmtree(d)


with ThreadPoolExecutor(os.cpu_count()) as ex:
    res = []
    for r in ex.map(one, range(len(BUGS))):
        res.append(r[0])
        print(r[1], flush=True)
print(f"{sum(res)} of {len(BUGS)} deliberate bugs caught")
raise SystemExit(not all(res))
