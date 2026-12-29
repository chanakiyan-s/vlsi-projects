#!/usr/bin/env python3
"""Puts one deliberate bug at a time into a copy of the RTL and checks that a
testbench notices. A bug that survives means that the tests have a hole."""
import os, shutil, subprocess, sys, tempfile, glob
from concurrent.futures import ThreadPoolExecutor

C, T, R, F, S, P = ("tb_crc32", "tb_eth_mac_tx", "tb_eth_mac_rx", "tb_async_frame_fifo", "tb_eth_mac", "pause_ctrl.v")
STRESS, SMALL = ["-DSIM_CDC_STRESS"], ["-DSMALL_QUANTA"]
BUGS = [
 # description, file, old text, new text, testbench, flags
 ("CRC: one wrong polynomial bit", "crc32_d8.v", "EDB88320", "EDB88322", C, []),
 ("CRC: data enters highest bit first", "crc32_d8.v", "{24'd0, data}", "{24'd0, data[0],data[1],data[2],data[3],data[4],data[5],data[6],data[7]}", C, []),
 ("TX: FCS not inverted", "eth_mac_tx.v", "bad ? crc : ~crc", "crc", T, []),
 ("TX: FCS sent highest byte first", "eth_mac_tx.v", "fcs[8*cnt[1:0] +: 8]", "fcs[8*(2'd3-cnt[1:0]) +: 8]", T, []),
 ("TX: padding to 59 bytes", "eth_mac_tx.v", "if (cnt == MIN_BODY - 6'd1) begin state <= FCS; cnt <= 0; end\n                end\n                FCS", "if (cnt == MIN_BODY - 6'd2) begin state <= FCS; cnt <= 0; end\n                end\n                FCS", T, []),
 ("TX: padding left out of the CRC", "eth_mac_tx.v", "crc        <= crc_next;\n                    cnt        <= cnt + 1'b1;", "cnt        <= cnt + 1'b1;", T, []),
 ("TX: gap of 11 bytes", "eth_mac_tx.v", "cnt == 6'd10", "cnt == 6'd9", T, []),
 ("TX: cut frame gets a valid FCS", "eth_mac_tx.v", "bad ? crc : ~crc", "~crc", T, []),
 ("TX: rest of a cut frame not thrown away", "eth_mac_tx.v", "drain <= 1'b1;", "drain <= 1'b0;", T, []),
 ("TX: pause held 32 instead of 64 clocks per quantum", "eth_mac_tx.v", "{got_quanta, 6'd0}", "{1'b0, got_quanta, 5'd0}", T, []),
 ("TX: a pause also blocks our own pause frames", "eth_mac_tx.v", "if (pause_pend) begin", "if (pause_pend & (hold == 0)) begin", T, []),
 ("TX: running pause frame picks up new quanta", "eth_mac_tx.v", "pend_quanta <= send_quanta;", "begin pend_quanta <= send_quanta; frame_quanta <= send_quanta; end", T, []),
 ("RX: FCS result ignored", "eth_mac_rx.v", "(crc != 32'hDEBB20E3)", "1'b0", R, []),
 ("RX: idle flag resets to 0 (bug found while building)", "eth_mac_rx.v", "dv <= 1'b1; er", "dv <= 1'b0; er", R, []),
 ("RX: hunts again before the line is idle", "eth_mac_rx.v", "if (!dv) state <= HUNT;", "state <= HUNT;", R, []),
 ("RX: RX_ER on the last byte ignored", "eth_mac_rx.v", "if (er) err <= 1'b1;", "if (er) err <= gmii_rx_dv;", R, []),
 ("RX: 63 bytes accepted", "eth_mac_rx.v", "cnt < 14'd64", "cnt < 14'd63", R, []),
 ("RX: 1523 bytes accepted", "eth_mac_rx.v", "cnt > MAXF", "cnt > MAXF + 1", R, []),
 ("RX: byte counter wraps on endless frames", "eth_mac_rx.v", "if (cnt != 14'h3FFF) cnt", "cnt", R, []),
 ("RX: last address byte not compared", "eth_mac_rx.v", "(cnt < 14'd6)", "(cnt < 14'd5)", R, []),
 ("RX: broadcast treated as multicast only", "eth_mac_rx.v", "da_me | da_bc |", "da_me |", R, []),
 ("RX: damaged preamble accepted", "eth_mac_rx.v", "(er | (d != 8'h55 & d != 8'hD5))", "(er)", R, []),
 ("RX: pause obeyed although the FCS is wrong", "eth_mac_rx.v", "got_pause  <= pause & !broken;", "got_pause  <= pause;", R, []),
 ("RX: pause opcode not checked", "eth_mac_rx.v", "14'd15: if (d != 8'h01) is_ctrl <= 1'b0;", "", R, []),
 ("FIFO: bad frame not rolled back", "async_frame_fifo.v", "wptr <= wcommit;             // roll back", "begin wptr <= wptr + 1'b1; wcommit <= wptr + 1'b1; commit_v <= 1'b1; end", F, []),
 ("FIFO: full one byte too late", "async_frame_fifo.v", "full     = w_level[AW];", "full     = w_level[AW] & w_level[0];", F, []),
 ("FIFO: after an overflow the rest of the frame is stored", "async_frame_fifo.v", "dropping   <= !s_tlast;", "dropping   <= 1'b0;", F, []),
 ("FIFO: too long frame blocks for ever", "async_frame_fifo.v", "(wptr - wcommit) == MAXL", "1'b0", F, []),
 ("FIFO: binary read pointer, ordinary simulation", "async_frame_fifo.v", "rnext ^ (rnext >> 1)|rbin_w[i+1] ^ rgray_w[i]", "rnext|rgray_w[i]", F, []),
 ("FIFO: binary read pointer, CDC stress", "async_frame_fifo.v", "rnext ^ (rnext >> 1)|rbin_w[i+1] ^ rgray_w[i]", "rnext|rgray_w[i]", F, STRESS),
 ("FIFO: commit pointer in Gray code instead of a handshake", "async_frame_fifo.v", None, None, F, STRESS),
 ("CDC: data may change before it is acknowledged", "cdc_latest.v", "if (pend && !busy)", "if (pend)", F, STRESS),
 ("CDC: value arriving during a transfer is forgotten", "cdc_latest.v", "if (src_valid) begin", "if (src_valid && !busy) begin", F, []),
 ("Flow control: no refresh of a long pause", P, "& (timer == 0)", "& 1'b0", S, SMALL),
 ("Flow control: no XON when the FIFO is empty again", P, "quanta  <= 16'd0;", "quanta  <= QUANTA;", S, SMALL),
 ("Flow control: XOFF level never reached", P, "level >= XOFF_LEVEL[LW-1:0]", "level > {1'b0, {(LW-1){1'b1}}}", S, SMALL),
 ("Top: aborted frame is sent anyway", "eth_mac.v", ".s_tdrop(s_tuser)", ".s_tdrop(1'b0)", S, SMALL),
 ("Top: receive FIFO keeps bad frames", "eth_mac.v", ".s_tdrop(r_drop)", ".s_tdrop(1'b0)", S, SMALL),
]
EXPECT_MISS = {"FIFO: binary read pointer, ordinary simulation"}

def gray_commit(s):
    """The tempting mistake: Gray code for a pointer that jumps."""
    a = s.index("    wire        unused_v;"); b = s.index("    // ---------------- read side")
    return s[:a] + """    wire [AW:0] cg; reg [AW:0] cgr, cb; integer j;
    always @(posedge wclk or negedge wrst_n) if (!wrst_n) cgr <= 0; else cgr <= wcommit ^ (wcommit >> 1);
    sync_2ff #(.W(AW+1)) u_c (.clk(rclk), .rst_n(rrst_n), .d(cgr), .q(cg));
    always @* begin cb[AW] = cg[AW]; for (j = AW-1; j >= 0; j = j - 1) cb[j] = cb[j+1] ^ cg[j]; end
    assign rcommit = cb;
""" + s[b:]

def run(bug):
    name, f, old, new, tb, flags = bug
    d = tempfile.mkdtemp()
    try:
        shutil.copytree("rtl", d + "/rtl")
        s = t = open(f"{d}/rtl/{f}").read()
        if old is None: t = gray_commit(s)
        else:
            for o, n in zip(old.split("|") if "rnext ^" in old else [old], new.split("|") if "rnext ^" in old else [new]):
                assert t.count(o) == 1, f"{name}: text found {t.count(o)} times: {o}"
                t = t.replace(o, n)
        open(f"{d}/rtl/{f}", "w").write(t)
        subprocess.run(["iverilog", "-g2012", "-Itb", *flags, "-s", tb, "-o", d + "/t.vvp", *glob.glob(d + "/rtl/*.v"),
                        "tb/gmii_monitor.v", f"tb/{tb}.v"], check=True, capture_output=True)
        p = subprocess.Popen(["stdbuf", "-oL", "vvp", "-n", d + "/t.vvp"], stdout=subprocess.PIPE, text=True)
        why, passed = None, False
        for l in p.stdout:
            if "FAIL" in l or "violation" in l: why = l.strip(); break
            if "PASS" in l: passed = True
        p.kill(); p.wait()
        if why is None and not passed: why = "simulation ended without a result"
        return name, tb, bool(flags == STRESS), why
    finally:
        shutil.rmtree(d)

only = sys.argv[1] if len(sys.argv) > 1 else ""
todo = [b for b in BUGS if only in b[0]]
caught = bad = 0
with ThreadPoolExecutor(os.cpu_count()) as ex:
    for name, tb, stress, why in ex.map(run, todo):
        miss_ok = name in EXPECT_MISS
        if why: caught += 1
        if bool(why) == miss_ok: bad += 1
        print(f"{'caught ' if why else 'MISSED '} {name}\n         {tb}{' with CDC stress' if stress else ''}: {why or 'passes' + (' (expected: this is why the stress mode exists)' if miss_ok else '')}", flush=True)
print(f"RESULT bug injection: {'PASS' if not bad else 'FAIL'}, {caught} of {len(todo)} runs caught the bug, {len([b for b in todo if b[0] in EXPECT_MISS])} expected miss")
sys.exit(bad != 0)
