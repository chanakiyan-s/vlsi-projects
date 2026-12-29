"""Second opinion: the same RTL against the AXI models of cocotbext-axi, which
other people wrote. Memory, AXI4-Lite master, stream source and sink all come
from that library, so a wrong idea about AXI in my own testbench would show here.
"""
import itertools
import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge
from cocotbext.axi import (AxiBus, AxiLiteBus, AxiLiteMaster, AxiRam, AxiStreamBus,
                           AxiStreamFrame, AxiStreamSink, AxiStreamSource)

SIZE = 1 << 20
CTRL, STAT, ADDR, LEN, CPL, S2MM = 0x00, 0x04, 0x08, 0x0C, 0x10, 0x20


def stalls(p):
    return itertools.cycle([random.random() < p for _ in range(997)])


@cocotb.test()
async def random_transfers(dut):
    random.seed(1)
    count = int(os.environ.get("COUNT", "400"))
    word = len(dut.m_axis_tdata) // 8
    cocotb.start_soon(Clock(dut.aclk, 10, unit="ns").start())
    dut.aresetn.value = 0
    reset = dict(reset=dut.aresetn, reset_active_level=False)
    cpu = AxiLiteMaster(AxiLiteBus.from_prefix(dut, "s_axil"), dut.aclk, **reset)
    ram = AxiRam(AxiBus.from_prefix(dut, "m_axi"), dut.aclk, size=SIZE, **reset)
    source = AxiStreamSource(AxiStreamBus.from_prefix(dut, "s_axis"), dut.aclk, **reset)
    sink = AxiStreamSink(AxiStreamBus.from_prefix(dut, "m_axis"), dut.aclk, **reset)
    for ch in (ram.write_if.aw_channel, ram.write_if.w_channel, ram.write_if.b_channel,
               ram.read_if.ar_channel, ram.read_if.r_channel, source, sink):
        ch.set_pause_generator(stalls(0.25))
    await ClockCycles(dut.aclk, 5)
    dut.aresetn.value = 1
    await ClockCycles(dut.aclk, 5)
    await cpu.write_dword(CTRL, 1)
    await cpu.write_dword(S2MM + CTRL, 1)

    async def completion(base):
        while True:
            c = await cpu.read_dword(base + CPL)
            if c & (1 << 24):
                return c

    total = 0
    for k in range(count):
        n = random.randint(1, 60) if k % 2 else random.randint(1, 9000)
        # memory to stream
        src, data = random.randrange(SIZE // 2 - n), random.randbytes(n)
        ram.write(src, data)
        await cpu.write_dword(ADDR, src)
        await cpu.write_dword(LEN, n | 1 << 31)
        # stream to memory, at the same time, with guard bytes around the buffer
        room = -(-n // word) * word
        dst, pkt = SIZE // 2 + 16 + random.randrange(SIZE // 2 - room - 32), random.randbytes(n)
        ram.write(dst - 16, b"\xA5" * (room + 32))
        await source.send(AxiStreamFrame(pkt))
        await cpu.write_dword(S2MM + ADDR, dst)
        await cpu.write_dword(S2MM + LEN, room)
        frame = await sink.recv()
        assert bytes(frame.tdata) == data, f"MM2S data, transfer {k}"
        assert await completion(0) == n | 1 << 24 | 1 << 25
        assert await completion(S2MM) == n | 1 << 24 | 1 << 25
        assert ram.read(dst, n) == pkt, f"S2MM data, transfer {k}"
        assert ram.read(dst - 16, 16) == b"\xA5" * 16, "bytes before the buffer"
        assert ram.read(dst + n, room - n + 16) == b"\xA5" * (room - n + 16), "bytes after the packet"
        total += 2 * n
    await RisingEdge(dut.aclk)
    assert sink.empty()
    print(f"cocotbext-axi, {8 * word} bit: {2 * count} transfers, {total} bytes, all correct")
