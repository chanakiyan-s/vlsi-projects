"""Block test: axis_skid_buffer. The smallest cocotb testbench here, so read it first."""
import random
from collections import deque

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge

from env import TIMEOUT_MS, report

LIMIT = dict(timeout_time=TIMEOUT_MS, timeout_unit="ms")      # a design that hangs must fail


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 10, "ns").start())
    dut.s_valid.value = dut.m_ready.value = 0
    dut.rst_n.value = 0
    for _ in range(3):
        await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    await RisingEdge(dut.clk)
    return random.Random(cocotb.RANDOM_SEED)


@cocotb.test(**LIMIT)
@cocotb.parametrize(p_valid=[0.2, 0.5, 1.0], p_ready=[0.2, 0.5, 1.0])
async def random_flow(dut, p_valid, p_ready):
    """Order, no loss, no duplicates, stable payload, and exact READY behaviour."""
    rng = await start(dut)
    model, stalled, moved, checks = deque(), None, 0, 0
    valid = 0
    for cycle in range(1500):
        accepted = valid and int(dut.s_ready.value)
        if not valid or accepted:                    # AXI rule: hold VALID until READY
            valid = int(rng.random() < p_valid)
            dut.s_valid.value = valid
            word = rng.getrandbits(len(dut.s_data))
            dut.s_data.value = word
        dut.m_ready.value = int(rng.random() < p_ready)
        await RisingEdge(dut.clk)
        # the design holds at most two beats, and is ready exactly when it holds fewer
        assert int(dut.s_ready.value) == (len(model) < 2), f"READY wrong with {len(model)} beats held"
        assert int(dut.m_valid.value) == bool(model), "VALID wrong"
        checks += 2 + bool(model)
        if model:
            got = int(dut.m_data.value)
            assert got == model[0], "wrong data or order"
            assert stalled in (None, got), "payload changed while waiting"
            stalled = None if int(dut.m_ready.value) else got
        if int(dut.m_valid.value) and int(dut.m_ready.value):
            model.popleft()
            moved += 1
        if valid and int(dut.s_ready.value):
            model.append(word)
    assert moved > 1500 * min(p_valid, p_ready) * 0.5
    if p_valid == p_ready == 1.0:
        assert moved >= 1498, f"only {moved} beats in 1500 cycles"
    report(None, checks=checks, packets=0)


@cocotb.test(**LIMIT)
async def reset_empties(dut):
    await start(dut)
    dut.s_valid.value = 1
    for _ in range(4):
        await RisingEdge(dut.clk)
    assert int(dut.s_ready.value) == 0 and int(dut.m_valid.value) == 1
    dut.rst_n.value, dut.s_valid.value = 0, 0
    await RisingEdge(dut.clk)
    await RisingEdge(dut.clk)
    assert int(dut.s_ready.value) == 1 and int(dut.m_valid.value) == 0
    report(None, checks=4, packets=0)
