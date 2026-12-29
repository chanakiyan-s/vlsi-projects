"""Second opinion: the same RTL between bus models that other people wrote.
AHB-Lite master and monitor: cocotbext-ahb. APB slaves and monitors: cocotbext-apb.
A wrong idea about either protocol in the main testbench would show here.
"""
import logging
import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles
from cocotbext.ahb import AHBBus, AHBLiteMaster, AHBMonitor
from cocotbext.apb import Apb4Bus, ApbMonitor, ApbSlave, SparseMemoryRegion

PRIV_LO, PRIV_HI = 0xF00, 0x1000      # the slaves refuse unprivileged accesses here


class CountBad(logging.Handler):
    """The APB monitor reports protocol errors only in the log."""
    n = 0

    def emit(self, record):
        if record.levelno >= logging.ERROR:
            CountBad.n += 1


@cocotb.test()
async def random_transfers(dut):
    random.seed(7)
    count = int(os.environ.get("COUNT", "300"))
    cocotb.start_soon(Clock(dut.hclk, 10, unit="ns").start())
    dut.hresetn.value = 0
    dut.hprot.value = 3
    # Icarus does not pass on values that the library sets at time 0, so toggle
    # every master pin once during reset
    pins = (dut.hsel, dut.htrans, dut.haddr, dut.hwrite, dut.hsize, dut.hwdata)
    for level in (1, 0):
        for pin in pins:
            pin.value = level * (2 ** len(pin) - 1)
        await ClockCycles(dut.hclk, 2)
    logging.getLogger("cocotb").addHandler(CountBad(logging.ERROR))
    bus = AHBBus.from_entity(dut)
    master = AHBLiteMaster(bus, dut.hclk, dut.hresetn, def_val=0)
    AHBMonitor(bus, dut.hclk, dut.hresetn)     # raises an exception on a broken rule
    slaves, monitors = [], []
    for i in range(4):
        b = Apb4Bus.from_prefix(dut, f"s{i}")
        s = ApbSlave(b, dut.hclk, target=SparseMemoryRegion(1 << 32))
        s.privileged_addrs = [[i * 4096 + PRIV_LO, i * 4096 + PRIV_HI]]
        s.enable_backpressure()
        slaves.append(s)
        monitors.append(ApbMonitor(b, dut.hclk))
    await ClockCycles(dut.hclk, 5)
    dut.hresetn.value = 1
    await ClockCycles(dut.hclk, 5)

    model, reads, writes, errors, apb = {}, 0, 0, 0, 0
    for _ in range(count):
        priv, buf = random.random() < 0.5, random.random() < 0.5
        dut.hprot.value = 1 | (priv << 1) | (buf << 2)
        addr, size, val, mode = [], [], [], []
        for _ in range(random.randint(1, 24)):
            n = random.choice((1, 2, 4))
            a = random.randrange(5) * 4096 + random.choice((0x00, 0x10, 0xF00)) + random.randrange(0, 16, n)
            addr.append(a), size.append(n), val.append(random.getrandbits(8 * n)), mode.append(random.randint(0, 1))
        resp = await master.custom(addr, val, mode, size, pip=random.random() < 0.8, format_amba=True)
        assert len(resp) == len(addr), "lost or extra AHB response"
        for a, n, v, w, r in zip(addr, size, val, mode, resp):
            refused = a % 4096 >= PRIV_LO and not priv
            apb += a < 0x4000
            bad = a >= 0x4000 or (refused and not (w and buf))
            assert int(r["resp"]) == bad, f"response {r} for address {a:#x}"
            errors += bad
            if w:
                writes += 1
                if not refused and a < 0x4000:
                    for k in range(n):
                        model[a + k] = (v >> (8 * k)) & 255
            elif not bad:
                reads += 1
                got = int(r["data"], 16)
                for k in range(n):
                    assert (got >> (8 * ((a + k) % 4))) & 255 == model.get(a + k, 0), f"data at {a + k:#x}"
        await ClockCycles(dut.hclk, 40)
    for i, s in enumerate(slaves):         # did each byte land in the right slave?
        for a, v in model.items():
            if a // 4096 == i:
                assert (await s.target.read(a, 1))[0] == v
    done = sum(len(m.queue_txn) for m in monitors)
    assert done == apb, f"{done} APB transfers, expected {apb}"
    assert CountBad.n == 0, "protocol error reported by a monitor"
    print(f"COCOTB LOW_LATENCY={os.environ['LL']}: {reads} reads, {writes} writes, {errors} ERROR answers, "
          f"{done} APB transfers, no protocol error from any monitor")
