"""Three packets back to back for the waveform: good, bad checksum, good."""
import cocotb

from env import Env
from packets import ipv4
from vip.axis import Packet


@cocotb.test()
async def demo(dut):
    env = await Env(dut).start()
    await env.configure()
    while env.cycle < 100:
        await env.clocks()
    good = [ipv4(env.rng, proto=17, dport=53, payload=b"") for _ in range(2)]
    bad = good[0][:10] + bytes([good[0][10] ^ 1]) + good[0][11:]
    await env.send(Packet(good[0]), Packet(bad), Packet(good[1]))
    assert (env.count["PASS"], env.count["CSUM"]) == (2, 1)
    await env.check_registers()
