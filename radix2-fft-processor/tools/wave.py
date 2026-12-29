#!/usr/bin/env python3
"""Draws docs/waveform.png: the lone frame of test T7 and the start of the next frames."""
import subprocess
import sys

# The reset pulses of test T6 are the last ones; T7 follows the last frame after them.
clk_t, sv, t, vid, rid, starts, prev = [], [], 0, None, None, [], "0"
scope, last_rst = [], 0
for line in open("sim/fft.vcd"):
    s = line.split()
    if not s:
        continue
    if s[0] == "$scope":
        scope.append(s[2])
    elif s[0] == "$upscope":
        scope.pop()
    elif s[0] == "$var" and scope == ["tb_fft"]:
        vid = s[3] if s[4] == "s_valid" else vid
        rid = s[3] if s[4] == "rst_n" else rid
    elif s[0][0] == "#":
        t = int(s[0][1:])
    elif s[0] == "0" + (rid or "?"):
        last_rst = t
    elif s[0] == "1" + (vid or "?"):
        starts.append(t)
# after the last reset: one T6 frame (random gaps are off at pv = 100), then T7
after = [x for x in starts if x > last_rst]
t0 = after[1] / 1000 - 15
sig = ["clk", "s_valid", "s_ready", "s_re"]
for g in range(3):
    st = f"dut.g_st[{g}].u_stage"
    sig += [f"g_st[{g}].u_stage.cnt", f"g_st[{g}].u_stage.drn", f"g_st[{g}].u_stage.out_valid"]
sig += ["u_buf.reading", "m_valid", "m_index", "m_re", "m_last"]
subprocess.check_call([sys.executable, "tools/vcd2png.py", "sim/fft.vcd", "docs/waveform.png",
                       str(t0), str(t0 + 400)] + sig)
