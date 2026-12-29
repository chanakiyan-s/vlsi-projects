"""Second opinion: the RTL against the AXI master of cocotbext-axi, written by other
people. A wrong idea about AXI in my own testbench would show here. Two tasks work at the
same time in their own halves of the memory, with any address, length and beat size. The
library cuts the transfers into INCR bursts. The expected content is a plain bytearray."""
import itertools
import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Combine
from cocotbext.axi import AxiBus, AxiMaster, AxiResp


def stalls(p):
    return itertools.cycle([random.random() < p for _ in range(997)])


@cocotb.test()
async def random_bursts(dut):
    random.seed(1)
    count = int(os.environ.get("COUNT", "1500"))
    word = len(dut.s_axi_wdata) // 8
    size_max = word.bit_length() - 1
    mem = 1 << dut.MEM_AW.value.to_unsigned()
    cocotb.start_soon(Clock(dut.aclk, 10, unit="ns").start())
    axi = AxiMaster(AxiBus.from_prefix(dut, "s_axi"), dut.aclk, dut.aresetn, reset_active_level=False)
    dut.aresetn.value = 0
    await ClockCycles(dut.aclk, 5)
    dut.aresetn.value = 1
    await ClockCycles(dut.aclk, 5)
    model = bytearray(random.randbytes(mem))
    await axi.write(0, bytes(model))
    for ch in (axi.write_if.aw_channel, axi.write_if.w_channel, axi.write_if.b_channel,
               axi.read_if.ar_channel, axi.read_if.r_channel):
        ch.set_pause_generator(stalls(0.2))
    done = [0, 0]

    async def worker(half):
        base, room = half * mem // 2, mem // 2
        for _ in range(count):
            size = random.randint(0, size_max)
            n = random.choice([random.randint(1, 40), random.randint(1, 1500)])
            a = base + random.randrange(room - n)
            if random.random() < 0.5:
                data = random.randbytes(n)
                r = await axi.write(a, data, size=size)
                assert r.resp == AxiResp.OKAY
                model[a:a + n] = data
            else:
                r = await axi.read(a, n, size=size)
                assert r.resp == AxiResp.OKAY and r.data == bytes(model[a:a + n]), f"read {a:#x} {n}"
            done[half] += 1

    await Combine(cocotb.start_soon(worker(0)), cocotb.start_soon(worker(1)))
    assert (await axi.read(0, mem)).data == bytes(model), "memory at the end"
    # outside of the memory
    assert (await axi.read(mem, word)).resp == AxiResp.SLVERR
    assert (await axi.write(mem, bytes(word))).resp == AxiResp.SLVERR
    print(f"cocotbext-axi, {8 * word} bit: {sum(done)} transfers and the whole memory correct", flush=True)
