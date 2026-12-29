#!/usr/bin/env python3
"""Bug injection: put one deliberate bug in a copy of the RTL, run the tests, expect a failure.

A testbench that cannot fail proves nothing. This script tests the testbench.
"""
import shutil
import sys
import tempfile
import time
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

from run import ROOT, run

F, P, R, C, T, S = ("axis_pkt_fifo.v", "ipv4_parser.v", "rule_match.v", "pkt_filter_csr.v",
                    "pkt_filter_top.v", "axis_skid_buffer.v")
BUGS = [
    # file, original text, buggy text, description
    (S, "main_v <= skid_v || s_fire;", "main_v <= s_fire;", "skid buffer loses the parked beat"),
    (S, "skid_v ? skid_d : s_data", "s_data", "skid buffer sends the wrong beat after a stall"),
    (S, "assign s_ready = !skid_v;", "assign s_ready = !main_v;", "skid buffer runs at half speed"),
    (F, "wire full  = level[AW];", "wire full  = level[AW] || (&level[AW-1:0]);", "FIFO full one word early"),
    (F, "wr_ptr     <= wr_ptr + ONE;\n                    commit_ptr <= wr_ptr + ONE;",
        "wr_ptr     <= wr_ptr + ONE;\n                    commit_ptr <= wr_ptr;", "commit leaves out the last beat"),
    (F, "if (lost || wr_drop)", "if (wr_drop)", "overflowed packet is committed"),
    (F, "wire lost  = full || bad;", "wire lost  = bad;", "overflow on the last beat is missed"),
    (F, "wire store = wr_valid && !full && !bad;", "wire store = wr_valid && !full;",
        "storing resumes in the middle of an overflowed packet"),
    (F, "assign level = wr_ptr - rel_ptr;", "assign level = wr_ptr - rd_ptr;", "memory freed at fetch, not at output"),
    (F, "(rd_ptr != commit_ptr)", "(rd_ptr != wr_ptr)", "reader sees packets before their verdict"),
    (P, "if (valid) in_pkt <= !last;", "if (valid) in_pkt <= 1'b1;", "parser never sees a second packet start"),
    (P, "(first ? 21'd0 : sum)", "((first && !done) ? 21'd0 : sum)",
        "checksum not cleared for back-to-back packets"),
    (P, "+ {12'd0, sum[20:16]}", "+ {13'd0, sum[19:16]}", "highest checksum carry is lost"),
    (P, "idx < {1'b0, ihl}", "idx < 5'd5", "options left out of the checksum"),
    (P, "idx == {1'b0, ihl}", "idx == 5'd5", "port read from the options"),
    (P, "frag0  <= (be[12:0] == 13'd0)", "frag0  <= (be[7:0] == 8'd0)", "fragment offset compared on 8 bits only"),
    (P, "frag0 && (proto", "(proto", "port taken from later fragments"),
    (P, "hdr_bytes + 17'd4", "hdr_bytes", "port taken from outside the packet"),
    (P, "(n_bytes < {1'b0, tot_len})", "(n_bytes + 17'd3 < {1'b0, tot_len})", "length checked in words, not bytes"),
    (P, "(ihl < 4'd5)", "(ihl < 4'd4)", "header length 4 accepted"),
    (P, "({1'b0, tot_len} < hdr_bytes)", "1'b0", "total length shorter than the header accepted"),
    (R, "(dst_ip ^ rule_ip)", "{dst_ip[31:1] ^ rule_ip[31:1], 1'b0}", "lowest address bit not compared"),
    (R, "dst_port == rule_cfg[15:0]", "dst_port[14:0] == rule_cfg[14:0]", "highest port bit not compared"),
    (R, "rule_cfg[31] && ip_ok", "ip_ok", "invalid rules still match"),
    (R, "((dst_ip ^ rule_ip) & rule_mask)", "((dst_ip & rule_mask) ^ rule_ip)", "rule address not masked"),
    (T, "c_hit & (~c_hit + {{(NRULES-1){1'b0}}, 1'b1})", "c_hit", "all matching rules act, not only the first"),
    (T, "c_csum && !c_malformed && !c_err", "c_csum && !c_err", "one packet counted for two reasons"),
    (T, "p_csum_bad && cfg_check_csum", "p_csum_bad", "checksum enable bit ignored"),
    (T, "cfg_enable || in_pkt", "cfg_enable", "disable cuts a packet in half"),
    (T, "wire beat = s_axis_tvalid && s_axis_tready;", "wire beat = s_axis_tvalid;", "READY ignored while disabled"),
    (T, "evt_hit(e_hit & {NRULES{e_commit || e_drop}})", "evt_hit(e_hit & {NRULES{e_commit || e_drop || e_ovf}})",
        "rule hits counted for overflowed packets"),
    (C, "irq_status <= (irq_status & ~((we_status && w_strb[0]) ? w_data[5:0] : 6'd0)) | evt;",
        "irq_status <= (irq_status | evt) & ~((we_status && w_strb[0]) ? w_data[5:0] : 6'd0);",
        "interrupt lost when cleared in the same cycle"),
    (C, "cnt[i+1] <= (cnt_clr ? C0 : cnt[i+1]) + {{(CNT_W-1){1'b0}}, evt[i]};",
        "cnt[i+1] <= cnt_clr ? C0 : cnt[i+1] + {{(CNT_W-1){1'b0}}, evt[i]};",
        "count lost when cleared in the same cycle"),
    (C, "&& w_strb[1] && w_data[8]", "&& w_data[8]", "counter clear ignores its byte strobe"),
    (C, "wire commit = aw_full && w_full && (!s_axil_bvalid || s_axil_bready);", "wire commit = aw_full;",
        "write does not wait for its data"),
    (C, "wire commit = aw_full && w_full && (!s_axil_bvalid || s_axil_bready);", "wire commit = aw_full && w_full;",
        "write response overwritten while waiting"),
    (C, "writable ? OKAY : SLVERR", "OKAY", "no error for a bad write address"),
    (C, "wr_rule && aw_word[1:0] != 2'd3", "wr_rule", "write to a hit counter reports OKAY"),
    (C, "32'hC3FFFFFF", "32'hFFFFFFFF", "reserved bits can be written"),
    (C, "assign s_axil_arready = !s_axil_rvalid;", "assign s_axil_arready = 1'b1;", "read data overwritten while waiting"),
]
PLAN = ("skid_w8", "fifo_d8", "top_small", "top_default")


def try_bug(n):
    file, old, new, what = BUGS[n]
    with tempfile.TemporaryDirectory() as d:
        rtl = Path(d) / "rtl"
        shutil.copytree(ROOT / "rtl", rtl)
        text = (rtl / file).read_text()
        assert text.count(old) == 1, f"bug {n + 1}: pattern found {text.count(old)} times"
        (rtl / file).write_text(text.replace(old, new))
        caught, total = [], 0
        for name in PLAN:
            rows, _, log = run(name, 1, rtl=rtl, out=Path(d) / "build", scale=0.5)
            assert rows, f"bug {n + 1} did not build or run: {log.read_text()[-500:] if log.exists() else ''}"
            total += len(rows)
            caught += [f"{name}:{t}" for t, ok, _ in rows if not ok]
        return n, what, file, caught, total


def main():
    t, missed = time.time(), 0
    pick = [int(a) - 1 for a in sys.argv[1:]] or range(len(BUGS))
    lines = []
    say = lambda s: (print(s, flush=True), lines.append(s))
    with ProcessPoolExecutor() as pool:
        for n, what, file, caught, total in pool.map(try_bug, pick):
            missed += not caught
            say(f"{n + 1:>2} {'CAUGHT' if caught else 'MISSED'} by {len(caught):>2} of {total} tests  {what}  [{file}]")
            if caught:
                say(f"            first: {caught[0]}")
    say(f"\n{len(pick) - missed} of {len(pick)} bugs caught, {missed} missed")
    if not sys.argv[1:]:
        (ROOT / "sim" / "bugs.log").write_text("\n".join(lines) + "\n")
    sys.exit(missed > 0)


if __name__ == "__main__":
    main()
