"""Test environment for pkt_filter_top: agents, model, scoreboard and coverage."""
import json
import os
import random
from collections import Counter, deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

from model import CSUM, OUTCOMES, OVF, PASS, RULE, Config, FifoModel, Rule, judge
from vip.axil import AxilChecker, AxilMaster
from vip.axis import AxisMonitor, AxisSink, AxisSource
from vip.coverage import Coverage
from vip.ral import Field, RegBlock, Register

CNT_NAMES = ("RX", "PASS", "MAC_ERR", "MALFORMED", "CSUM", "RULE", "OVF", "BYTES")
TIMEOUT_MS = max(0.6, 1.5 * float(os.environ.get("SCALE", "1")))
PIPE = 3            # edges from the s_axis handshake to the FIFO write
EVENT = 4           # edges from the s_axis handshake of the last beat to IRQ_STATUS


def register_map(nrules, aw, cnt_w):
    F, ro32 = Field, lambda n, v=0: [Field(n, 0, 32, "RO", v)]
    regs = [
        Register("ID", 0x00, ro32("id", 0x50464C54)),
        Register("INFO", 0x04, ro32("info", cnt_w << 16 | nrules << 8 | aw)),
        Register("CTRL", 0x08, [F("enable", 0, 1, "RW"), F("check_csum", 1, 1, "RW", 1),
                                F("default_drop", 2, 1, "RW"), F("cnt_clear", 8, 1, "W1P")]),
        Register("IRQ_STATUS", 0x0C, [F("events", 0, 6, "W1C")]),
        Register("IRQ_ENABLE", 0x10, [F("events", 0, 6, "RW")]),
        Register("STATUS", 0x14, [F("rx_busy", 0, 1, "RO"), F("not_empty", 1, 1, "RO"),
                                  F("level", 16, 16, "RO")]),
    ]
    for i in range(nrules):
        a = 0x20 + 16 * i
        regs += [Register(f"RULE{i}_IP", a, [F("ip", 0, 32, "RW")]),
                 Register(f"RULE{i}_MASK", a + 4, [F("mask", 0, 32, "RW")]),
                 Register(f"RULE{i}_CFG", a + 8, [F("port", 0, 16, "RW"), F("proto", 16, 8, "RW"),
                                                  F("use_port", 24, 1, "RW"), F("use_proto", 25, 1, "RW"),
                                                  F("action", 30, 1, "RW"), F("valid", 31, 1, "RW")]),
                 Register(f"RULE{i}_HITS", a + 12, ro32("hits"))]
    return regs + [Register(f"CNT_{n}", 0xC0 + 4 * i, ro32("count")) for i, n in enumerate(CNT_NAMES)]


def make_coverage():
    c = Coverage()
    c.point("outcome", OUTCOMES)
    c.cross("outcome_x_length", OUTCOMES, ["1beat", "2-4", "5", "6-16", "17+"],
            ignore={(o, l) for o in (PASS, CSUM, RULE) for l in ("1beat", "2-4")})   # under 20 bytes
    c.cross("outcome_x_next_gap", OUTCOMES, ["back_to_back", "gap"])
    c.point("header_words", range(5, 16))
    c.cross("tail_bytes", ["pass", "drop"], [1, 2, 3, 4])
    c.cross("rule_x_action", range(8), ["pass", "drop"])
    c.cross("no_rule_match", ["pass", "drop"])
    c.cross("fragment", ["first", "later"], ["port_rule", "other"])
    c.point("overflow_at", ["mid", "last", "exact_fit"])
    c.point("bad_csum_ignored", ["yes"])
    c.point("padded", ["yes"])
    c.cross("output", ["stalled", "flowing"], ["input_active", "input_idle"])
    c.point("axil_order", ["aw_first", "w_first", "both"])
    c.point("disable", ["mid_packet", "between_packets"])
    c.cross("clear_vs_event", ["irq", "counter"], ["before", "same_cycle", "after"])
    c.point("reset_during_traffic", ["yes"])
    return c


class Env:
    def __init__(self, dut, gap=lambda rng: 0, ready=lambda rng: True, axil_delay=0):
        self.dut = dut
        self.nrules, self.aw, self.cnt_w = (int(getattr(dut, p).value) for p in ("NRULES", "AW", "CNT_W"))
        self.depth = 1 << self.aw
        # cocotb derives RANDOM_SEED from the regression seed and the test name, so a test
        # run alone sees the same traffic as in the full regression
        self.rng = random.Random(f"{cocotb.RANDOM_SEED}-{self.nrules}-{self.aw}")
        self.gap, self.ready, self.axil_delay = gap, ready, axil_delay
        self.cov = make_coverage()
        self.cycle = 0
        self.tasks = []

    async def start(self):
        cocotb.start_soon(Clock(self.dut.clk, 10, "ns").start())
        await self.reset()
        return self

    async def reset(self):
        """Reset the design and rebuild everything that has state. Usable at any time."""
        for t in self.tasks:
            t.cancel()
        d, clk = self.dut, self.dut.clk
        self.src = AxisSource(d, "s_axis_t", clk, self.rng, self.gap)
        self.sink = AxisSink(d, "m_axis_t", clk, self.rng, self.ready)
        self.axil = AxilMaster(d, "s_axil", clk, self.rng, self.axil_delay)
        self.axil.now = lambda: self.cycle
        self.regs = RegBlock(self.axil, register_map(self.nrules, self.aw, self.cnt_w))
        self.s_mon = AxisMonitor(d, "s_axis_t")
        self.m_mon = AxisMonitor(d, "m_axis_t")
        self.axil_chk = AxilChecker(d, "s_axil")
        self.fifo = FifoModel(self.depth, PIPE)
        self.cfg = Config()
        self.pending = deque()          # accepted, waiting for the FIFO decision
        self.expected = deque()         # should come out, in this order
        self.received = []
        self.outcomes = []              # (packet, outcome, rule index)
        self.count, self.hits = Counter(), Counter()
        self.irq_events = 0
        self.last_in_cycle = self.last_out_cycle = None
        self.compared = getattr(self, "compared", 0)
        d.rst_n.value = 0
        for _ in range(3):
            await RisingEdge(clk)
        d.rst_n.value = 1
        await RisingEdge(clk)
        self.tasks = [cocotb.start_soon(self._watch()), self.src.task, self.sink.task]

    async def _watch(self):
        """One coroutine samples everything, so all models see the same clock edge."""
        edge = RisingEdge(self.dut.clk)
        while True:
            await edge
            self.cycle += 1
            pkt_in, pkt_out = self.s_mon.sample(), self.m_mon.sample()
            self.axil_chk.sample()
            beat = self.s_mon.beat
            if self.last_in_cycle == self.cycle - 1:      # a packet ended one cycle ago
                self.next_gap[0] = "back_to_back" if beat else "gap"
            if pkt_in:
                self.next_gap = [None]                    # filled in on the next edge
                self.pending.append((pkt_in, *judge(pkt_in.data, pkt_in.err, self.cfg), self.next_gap))
                self.last_in_cycle = self.cycle
            if pkt_out:                 # before commit: a packet may not leave early
                assert self.expected, f"unexpected packet {pkt_out.data.hex()}"
                exp = self.expected.popleft()
                assert pkt_out.data == exp, f"got {pkt_out.data.hex()}\nexpected {exp.hex()}"
                self.received.append(pkt_out.data)
                self.last_out_cycle = self.cycle
                self.compared += 1
            elif self.m_mon.fired:
                assert self.expected, "beat of a packet that was never committed"
            verdict = self.fifo.tick(None if beat is None else beat[0], self.m_mon.fired)
            if verdict:
                self._decide(verdict)
            if self.m_mon.fired or self.m_mon.stalled:
                self.cov.hit("output", "stalled" if self.m_mon.stalled else "flowing",
                             "input_active" if beat else "input_idle")

    def _decide(self, verdict):
        pkt, outcome, rule, next_gap = self.pending.popleft()
        if verdict != "ok":
            outcome, rule = OVF, None
        self.fifo.resolve(outcome == PASS)
        self.outcomes.append((pkt, outcome, rule))
        self.count["RX"] += 1
        self.count[CNT_NAMES[1 + OUTCOMES.index(outcome)]] += 1
        self.irq_events |= 1 << OUTCOMES.index(outcome)
        if rule is not None:
            self.hits[rule] += 1
        if outcome == PASS:
            self.expected.append(pkt.data)
            self.count["BYTES"] += len(pkt.data)
        self._cover(pkt, outcome, rule, verdict, next_gap)

    def _cover(self, pkt, outcome, rule, verdict, next_gap):
        c, n, d = self.cov, pkt.n_beats(), pkt.data
        c.hit("outcome", outcome)
        c.hit("outcome_x_next_gap", outcome, next_gap[0])
        c.hit("outcome_x_length", outcome,
              "1beat" if n == 1 else "2-4" if n < 5 else "5" if n == 5 else "6-16" if n < 17 else "17+")
        c.hit("tail_bytes", "pass" if outcome == PASS else "drop", (len(d) - 1) % 4 + 1)
        if verdict != "ok":
            c.hit("overflow_at", verdict)
        elif self.fifo.occ == self.depth and outcome == PASS:
            c.hit("overflow_at", "exact_fit")
        if outcome not in (PASS, RULE):
            return
        action = "pass" if outcome == PASS else "drop"
        c.hit("header_words", d[0] & 15)
        c.hit("rule_x_action", rule, action) if rule is not None else c.hit("no_rule_match", action)
        if (d[2] << 8 | d[3]) < len(d):
            c.hit("padded", "yes")
        if not self.cfg.check_csum and judge(d, False, Config())[0] == CSUM:
            c.hit("bad_csum_ignored", "yes")
        frag = (d[6] & 0x1F) << 8 | d[7]
        if d[6] & 0x20 or frag:
            c.hit("fragment", "later" if frag else "first",
                  "port_rule" if any(r.port is not None and r.valid for r in self.cfg.rules) else "other")

    # ---- actions used by the tests ----
    async def clocks(self, n=1):
        for _ in range(n):
            await RisingEdge(self.dut.clk)

    async def configure(self, enable=1, **cfg):
        """The documented safe order: disable, wait until idle, change rules, enable."""
        await self.regs.write("CTRL", enable=0)
        while await self.regs.read("STATUS") & 1:
            pass
        cfg = Config(**cfg)
        for i in range(self.nrules):
            r = cfg.rules[i] if i < len(cfg.rules) else Rule(valid=False)
            await self.regs.write(f"RULE{i}_IP", r.ip)
            await self.regs.write(f"RULE{i}_MASK", r.mask)
            await self.regs.write(f"RULE{i}_CFG", r.cfg_word())
        self.cfg = cfg
        await self.regs.write("CTRL", enable=enable, check_csum=cfg.check_csum, default_drop=cfg.default_drop)

    async def drain(self, timeout=20_000):
        """Wait until every packet sent has been decided and every good one has left."""
        for _ in range(timeout):
            if self.src.idle and not self.pending and not self.expected and not self.fifo.occ:
                break
            await self.clocks()
        else:
            raise AssertionError(f"drain timeout: {len(self.pending)} pending, {len(self.expected)} expected")
        await self.clocks(EVENT + 4)

    async def send(self, *pkts):
        self.src.send(*pkts)
        await self.drain()

    async def check_registers(self):
        """Every counter, hit counter, status bit and the irq pin against the model."""
        m = (1 << self.cnt_w) - 1
        for n in CNT_NAMES:
            await self.regs.check(f"CNT_{n}", self.count[n] & m)
        for i in range(self.nrules):
            await self.regs.check(f"RULE{i}_HITS", self.hits[i] & m)
        self.regs["IRQ_STATUS"].value |= self.irq_events
        self.irq_events = 0
        st = await self.regs.check("IRQ_STATUS")
        await self.regs.check("STATUS", self.fifo.occ << 16 | bool(self.fifo.occ) << 1)
        assert int(self.dut.irq.value) == bool(st & self.regs["IRQ_ENABLE"].value), "irq pin"

    async def clear_irq(self, mask=0x3F):
        self.regs["IRQ_STATUS"].value |= self.irq_events
        self.irq_events = 0
        await self.regs.write("IRQ_STATUS", mask)

    async def clear_counters(self):
        r = self.regs["CTRL"]
        await self.regs.write("CTRL", r.value | 1 << 8)
        self.count.clear()
        self.hits.clear()

    def finish(self, **notes):
        """Report the number of checks and save coverage for the regression summary."""
        for o in self.axil_chk.orders:
            self.cov.hit("axil_order", o)
        report(self.cov, checks=self.compared + self.regs.checks + self.m_mon.checks +
               self.axil_chk.checks, packets=len(self.outcomes), notes=notes)


def report(cov, checks, packets, notes=None):
    """Append one JSON line per finished test; run.py collects them."""
    path = os.environ.get("REPORT_FILE")
    if path:
        with open(path, "a") as f:
            f.write(json.dumps(dict(checks=checks, packets=packets, notes=notes or {},
                                    coverage=cov.points if cov else {})) + "\n")
