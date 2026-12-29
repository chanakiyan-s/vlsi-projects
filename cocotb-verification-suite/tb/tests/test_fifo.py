"""Block test: axis_pkt_fifo, with exact prediction of commits, drops and overflows."""
import random
from collections import deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

from env import TIMEOUT_MS, report
from model import FifoModel
from vip.axis import AxisMonitor, AxisSink, Packet

LIMIT = dict(timeout_time=TIMEOUT_MS, timeout_unit="ms")      # a design that hangs must fail


async def start(dut, ready):
    cocotb.start_soon(Clock(dut.clk, 10, "ns").start())
    rng = random.Random(cocotb.RANDOM_SEED)
    dut.wr_valid.value = 0
    dut.rst_n.value = 0
    sink = AxisSink(dut, "m_", dut.clk, rng, ready)
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)
    return rng, sink


async def run(dut, rng, packets, p_gap):
    """Send (Packet, drop) pairs; check data, events and level on every clock."""
    model, mon = FifoModel(1 << int(dut.AW.value), 0), AxisMonitor(dut, "m_")
    beats = deque((b, drop, p) for p, drop in packets for b in p.beats())
    expected, count, checks = deque(), {"commit": 0, "drop": 0, "ovf": 0}, 0
    event = None                                       # event due on the next edge
    current = None
    idle = 0
    while idle < 20:
        if beats and rng.random() >= p_gap:
            current = beats.popleft()
            (data, keep, last, _), drop, _ = current
            # wr_drop means something only with wr_last, so send junk before that
            drive = (1, data, keep, last, int(drop) if last else rng.getrandbits(1))
        else:
            current = None
            drive = (0, rng.getrandbits(32), rng.getrandbits(4), rng.getrandbits(1), rng.getrandbits(1))
        for sig, v in zip((dut.wr_valid, dut.wr_data, dut.wr_keep, dut.wr_last, dut.wr_drop), drive):
            sig.value = v
        await RisingEdge(dut.clk)
        assert int(dut.level.value) == model.occ, f"level {int(dut.level.value)}, model {model.occ}"
        got = {n for n in count if int(getattr(dut, f"evt_{n}").value)}
        assert got == ({event} if event else set()), f"events {got}, expected {event}"
        event = None
        out = mon.sample()
        if mon.fired:
            assert expected, "output without a committed packet"
        if out:
            assert out.data == expected.popleft(), "wrong packet"
        verdict = model.tick(current[0][2] if current else None, mon.fired)
        if verdict:
            event = "ovf" if verdict != "ok" else "drop" if current[1] else "commit"
            count[event] += 1
            model.resolve(event == "commit")
            if event == "commit":
                expected.append(current[2].data)
        checks += 2
        idle = 0 if beats or expected or event or model.occ else idle + 1
    return count, checks + mon.checks


@cocotb.test(**LIMIT)
@cocotb.parametrize(p_gap=[0.0, 0.5], p_ready=[0.15, 0.6, 1.0])
async def random_packets(dut, p_gap, p_ready):
    rng, _ = await start(dut, lambda r: r.random() < p_ready)
    depth = 1 << int(dut.AW.value)
    packets = [(Packet(rng.randbytes(rng.choice([1, 4, rng.randint(1, 40), rng.randint(1, 5 * depth)]))),
                rng.random() < 0.3) for _ in range(300)]
    count, checks = await run(dut, rng, packets, p_gap)
    assert sum(count.values()) == 300 and all(count.values()), count
    report(None, checks=checks, packets=300)


@cocotb.test(**LIMIT)
@cocotb.parametrize(extra=[-1, 0, 1, 2])
async def size_limit(dut, extra):
    """depth-1 and depth beats fit in an empty FIFO; depth+1 and depth+2 do not."""
    rng, _ = await start(dut, lambda r: True)
    n = (1 << int(dut.AW.value)) + extra
    count, checks = await run(dut, rng, [(Packet(rng.randbytes(4 * n)), False)], 0.0)
    assert count == {"commit": int(extra <= 0), "drop": 0, "ovf": int(extra > 0)}
    # the FIFO is empty again: a packet of the full depth must fit, whatever happened before
    count, more = await run(dut, rng, [(Packet(rng.randbytes(4 * (n - extra))), False)], 0.0)
    assert count == {"commit": 1, "drop": 0, "ovf": 0}
    report(None, checks=checks + more, packets=2)
