"""System test: pkt_filter_top."""
import os
import struct

import cocotb
from cocotb.triggers import RisingEdge

from env import EVENT, PIPE, TIMEOUT_MS, Env
from model import CSUM, MAC_ERR, MALFORMED, OUTCOMES, OVF, PASS, RULE, Rule
from packets import KINDS, fix_csum, ipv4, random_packet, random_rules
from vip.axil import SLVERR
from vip.axis import Packet

LIMIT = dict(timeout_time=TIMEOUT_MS, timeout_unit="ms")      # a design that hangs must fail
SCALE = float(os.environ.get("SCALE", "1"))
prob = lambda p: (lambda rng: rng.random() < p)
gaps = lambda p, n=6: (lambda rng: rng.randint(1, n) if rng.random() < p else 0)
FULL = 0xFFFFFFFF


# ------------------------------------------------------------------ registers
@cocotb.test(**LIMIT)
async def reg_reset_values(dut):
    env = await Env(dut).start()
    for r in env.regs:
        await env.regs.check(r.name)
    env.finish()


@cocotb.test(**LIMIT)
@cocotb.parametrize(delay=[0, 4])
async def reg_bit_bash(dut, delay):
    """Random data and byte strobes to every register, then read every register back.

    Reading all of them also catches a write that lands in the wrong place.
    """
    env = await Env(dut, axil_delay=delay).start()
    for _ in range(int(6 * SCALE) or 1):
        for r in env.regs:
            data, strb = env.rng.getrandbits(32), env.rng.choice([0xF, env.rng.getrandbits(4)])
            if r.writable:
                await env.regs.write(r.name, data, strb)
            else:
                assert await env.axil.write(r.addr, data, strb) == SLVERR, f"{r.name} is read only"
            await env.regs.check(r.name)
        for r in env.regs:
            await env.regs.check(r.name)
    for bit in range(32):                               # walking one, one register of each kind
        for name in ("CTRL", "IRQ_ENABLE", "RULE0_IP", "RULE0_MASK", "RULE0_CFG"):
            await env.regs.write(name, 1 << bit)
            await env.regs.check(name)
    env.finish()


@cocotb.test(**LIMIT)
async def reg_unmapped(dut):
    """Every address outside the map answers SLVERR and changes nothing."""
    env = await Env(dut).start()
    mapped = {r.addr for r in env.regs}
    for addr in range(0, 256, 4):
        if addr in mapped:
            continue
        assert await env.axil.write(addr, FULL) == SLVERR, hex(addr)
        assert await env.axil.read(addr) == (0, SLVERR), hex(addr)
        env.regs.checks += 2
    for r in env.regs:
        await env.regs.check(r.name)
    env.finish()


@cocotb.test(**LIMIT)
@cocotb.parametrize(stall=[0, 1, 5])
async def reg_pipelined(dut, stall):
    """New requests arrive while earlier responses are still waiting to be taken."""
    env = await Env(dut).start()
    bad = 0xFC                                          # unmapped, so the responses differ
    data = [env.rng.getrandbits(32) for _ in range(4)]
    writes = [(0x20, data[0]), (bad, 1), (0x24, data[1]), (0x20, data[2]), (0x00, 2), (0x24, data[3])]
    assert await env.axil.write_burst(writes, stall) == [0, SLVERR, 0, 0, SLVERR, 0]
    got = await env.axil.read_burst([0x00, 0x20, bad, 0x24, 0x00, bad, 0x20], stall)
    ident = (0x50464C54, 0)
    assert got == [ident, (data[2], 0), (0, SLVERR), (data[3], 0), ident, (0, SLVERR), (data[2], 0)]
    env.regs.checks += 13
    env.finish()


@cocotb.test(**LIMIT)
async def reg_counter_clear(dut):
    """The clear bit is in byte 1: it needs that strobe, and must not touch byte 0."""
    env = await Env(dut).start()
    await env.configure(rules=(Rule(),))
    for strb in range(16):
        await env.send(*(Packet(ipv4(env.rng)) for _ in range(3)))
        await env.check_registers()
        await env.regs.write("CTRL", 1 << 8 | env.regs["CTRL"].value, strb)
        if strb & 2:
            env.count.clear()
            env.hits.clear()
        await env.check_registers()
        await env.regs.check("CTRL")
    env.finish()


# ------------------------------------------------------------------ verdicts
def with_port(rng, **kw):
    return ipv4(rng, proto=17, dport=53, dst=0x0A010203, **kw)


@cocotb.test(**LIMIT)
async def directed_verdicts(dut):
    """Hand-written packets with hand-written answers. These also check the model."""
    env = await Env(dut).start()
    rng = env.rng
    good = with_port(rng, payload=b"hello")
    n = len(good)
    set16 = lambda raw, at, v: raw[:at] + struct.pack("!H", v) + raw[at + 2:]
    tcp = ipv4(rng, proto=6, dport=53, dst=0x0A010203, payload=b"")
    port53 = (Rule(port=53, drop=True),)
    udp53 = (Rule(port=53, proto=17, drop=True),)
    csum = struct.unpack_from("!H", good, 10)[0]
    cases = [
        # name, bytes, MAC error, config, expected outcome, expected rule
        ("plain", good, 0, {}, PASS, None),
        ("mac error", good, 1, {}, MAC_ERR, None),
        ("mac error, 1 byte", b"\x45", 1, {}, MAC_ERR, None),
        ("mac error beats malformed", good[:7], 1, {}, MAC_ERR, None),
        ("header only", ipv4(rng, proto=47, payload=b""), 0, {}, PASS, None),
        ("1 byte", b"\x45", 0, {}, MALFORMED, None),
        ("4 bytes", good[:4], 0, {}, MALFORMED, None),
        ("19 bytes", good[:19], 0, {}, MALFORMED, None),
        ("version 6", fix_csum(b"\x65" + good[1:]), 0, {}, MALFORMED, None),
        ("version 0", fix_csum(b"\x05" + good[1:]), 0, {}, MALFORMED, None),
        ("header length 4", fix_csum(b"\x44" + good[1:], 5), 0, {}, MALFORMED, None),
        ("total length 19", fix_csum(set16(good, 2, 19)), 0, {}, MALFORMED, None),
        ("total length 20", fix_csum(set16(good, 2, 20)), 0, {}, PASS, None),
        ("total length 1 too long", fix_csum(set16(good, 2, n + 1)), 0, {}, MALFORMED, None),
        ("total length 65535", fix_csum(set16(good, 2, 65535)), 0, {}, MALFORMED, None),
        ("last byte missing", good[:-1], 0, {}, MALFORMED, None),
        ("Ethernet padding", good + bytes(13), 0, {}, PASS, None),
        ("checksum + 1", set16(good, 10, (csum + 1) & 0xFFFF), 0, {}, CSUM, None),
        ("checksum field 0", set16(good, 10, 0), 0, {}, CSUM, None),
        ("checksum off", set16(good, 10, (csum + 1) & 0xFFFF), 0, {"check_csum": False}, PASS, None),
        ("checksum bad and rule", set16(good, 10, csum ^ 1), 0, {"rules": udp53}, CSUM, None),
        ("default drop", good, 0, {"default_drop": True}, RULE, None),
        ("allow list", good, 0, {"default_drop": True, "rules": (Rule(0x0A010000, 0xFFFF0000),)}, PASS, 0),
        ("allow list miss", good, 0, {"default_drop": True, "rules": (Rule(0x0A020000, 0xFFFF0000),)}, RULE, None),
        ("host route", good, 0, {"rules": (Rule(0x0A010203, FULL, drop=True),)}, RULE, 0),
        ("host route, 1 bit off", good, 0, {"rules": (Rule(0x0A010202, FULL, drop=True),)}, PASS, None),
        ("invalid rule", good, 0, {"rules": (Rule(drop=True, valid=False),)}, PASS, None),
        ("port rule, UDP", good, 0, {"rules": port53}, RULE, 0),
        ("port rule, TCP", tcp, 0, {"rules": port53}, RULE, 0),
        ("UDP rule, TCP packet", tcp, 0, {"rules": udp53}, PASS, None),
        ("port rule, GRE", ipv4(rng, proto=47, payload=b"\0\x35\0\x35"), 0, {"rules": port53}, PASS, None),
        ("port rule, later fragment", ipv4(rng, proto=17, frag=1, payload=b"\0\x35\0\x35" * 3), 0,
         {"rules": port53}, PASS, None),
        ("port rule, first fragment", with_port(rng, mf=1, payload=b"x"), 0, {"rules": port53}, RULE, 0),
        ("port cut off by total length", fix_csum(set16(good, 2, 23)), 0, {"rules": port53}, PASS, None),
        ("port just inside", fix_csum(set16(good, 2, 24)), 0, {"rules": port53}, RULE, 0),
    ]
    cases += [(f"port with {4 * i}-byte header", with_port(rng, ihl=i, payload=b""), 0,
               {"rules": udp53}, RULE, 0) for i in range(5, 16)]
    big = with_port(rng, ihl=15, payload=b"", options="ones")
    cases += [("large checksum", big, 0, {}, PASS, None),
              ("large checksum, 1 bit wrong", big[:59] + b"\xfe" + big[60:], 0, {}, CSUM, None)]
    if env.nrules >= 2:
        a, b = Rule(0x0A000000, 0xFF000000), Rule(0x0A010000, 0xFFFF0000, drop=True)
        cases += [("first rule wins (pass)", good, 0, {"rules": (a, b)}, PASS, 0),
                  ("first rule wins (drop)", good, 0, {"rules": (b, a)}, RULE, 0),
                  ("second rule", good, 0, {"rules": (Rule(port=80), b)}, RULE, 1)]
    if (1 << env.aw) < 30:                              # the longest headers do not fit
        cases = [c for c in cases if len(c[1]) <= 4 << env.aw]
    for name, raw, err, cfg, outcome, rule in cases:
        await env.configure(**cfg)
        await env.send(Packet(raw, bool(err)))
        got = env.outcomes[-1][1:]
        assert got == (outcome, rule), f"{name}: model says {got}, expected {(outcome, rule)}"
        await env.check_registers()
    env.finish(cases=len(cases))


@cocotb.test(**LIMIT)
async def header_bit_flips(dut):
    """Flip each of the 160 header bits in turn: no single-bit error may get through."""
    env = await Env(dut).start()
    good = with_port(env.rng, payload=b"")
    await env.configure()
    for bit in range(160):
        i = bit // 8
        env.src.send(Packet(good[:i] + bytes([good[i] ^ 1 << bit % 8]) + good[i + 1:]))
    await env.drain()
    assert env.count["PASS"] == 0 and env.count["RX"] == 160, env.count
    await env.check_registers()
    env.finish()


@cocotb.test(**LIMIT)
async def rule_bit_sensitivity(dut):
    """One exact rule. Packets that differ from it in a single bit must not match."""
    env = await Env(dut).start()
    dst, port = 0x0A010203, 53
    await env.configure(rules=(Rule(dst, FULL, port=port, proto=17, drop=True),))
    pkt = lambda **kw: Packet(ipv4(env.rng, **{**dict(dst=dst, dport=port, proto=17, payload=b""), **kw}))
    udp_like = struct.pack("!HHHH", 9, port, 8, 0)       # the same bytes under another protocol number
    near = [pkt(dst=dst ^ 1 << b) for b in range(32)] + [pkt(dport=port ^ 1 << b) for b in range(16)]
    near += [pkt(proto=17 ^ 1 << b, payload=udp_like) for b in range(8)]
    near += [pkt(frag=1 << b, payload=udp_like) for b in range(13)]
    for p in near:
        env.src.send(pkt(), p)
    await env.drain()
    assert [o[1] for o in env.outcomes] == [RULE, PASS] * len(near)
    await env.check_registers()
    for b in range(32):                                  # one mask bit at a time
        bit = 1 << b
        await env.configure(rules=(Rule(dst, bit, drop=True),))
        await env.send(pkt(dst=dst ^ FULL ^ bit), pkt(dst=dst ^ bit))
        assert [o[1] for o in env.outcomes[-2:]] == [RULE, PASS], f"mask bit {b}"
    await env.check_registers()
    env.finish()


# ------------------------------------------------------------------ FIFO behaviour
@cocotb.test(**LIMIT)
async def overflow_limits(dut):
    """With the output blocked: exact fit, one beat too many, recovery."""
    env = await Env(dut).start()
    await env.configure()
    room = env.depth - 5                                # the first packet takes 5 beats
    size = lambda beats: ipv4(env.rng, proto=47, payload=bytes(4 * beats - 20))
    small = Packet(size(5))
    for beats, second in ((room, PASS), (room + 1, OVF), (room + 2, OVF)):
        env.sink.hold = True
        env.outcomes.clear()
        env.src.send(small, Packet(size(beats)), small)
        while len(env.outcomes) < 3:
            await env.clocks()
        # the third packet fits only if the second one gave its space back
        assert [o[1] for o in env.outcomes] == [PASS, second, OVF if second == PASS else PASS]
        assert env.fifo.occ == (env.depth if second == PASS else 10)
        if second == PASS:                              # full: even a 1-beat packet is lost, and
            env.src.send(Packet(b"\x45"), Packet(small.data[:9], err=True))    # overflow is the reason given
            while len(env.outcomes) < 5:
                await env.clocks()
            assert [o[1] for o in env.outcomes[3:]] == [OVF, OVF]
        await env.clocks(EVENT)
        await env.check_registers()
        env.sink.hold = False
        await env.drain()
        await env.check_registers()
    env.finish()


@cocotb.test(**LIMIT)
async def dropped_packets_never_show(dut):
    """The output must stay silent for a bad packet, whose first beats look fine."""
    env = await Env(dut).start()
    await env.configure()
    for _ in range(20):
        env.src.send(Packet(ipv4(env.rng), err=True))
    await env.drain()
    assert env.m_mon.n_beats == 0 and env.count["MAC_ERR"] == 20
    await env.check_registers()
    env.finish()


@cocotb.test(**LIMIT)
async def latency_and_line_rate(dut):
    """One beat per cycle in and out, and the documented latency."""
    env = await Env(dut).start()
    await env.configure()
    await env.send(Packet(ipv4(env.rng, proto=47, payload=b"")))
    # 5 beats out in a row, so the first one left 4 cycles before the last one
    latency = env.last_out_cycle - 4 - env.last_in_cycle
    assert latency == PIPE + 3, f"latency {latency}"
    pkts = [Packet(ipv4(env.rng, proto=47, payload=bytes(12))) for _ in range(int(300 * SCALE) or 50)]
    beats0, start = env.s_mon.n_beats, env.cycle
    env.src.send(*pkts)
    await env.drain()
    in_beats, cycles = env.s_mon.n_beats - beats0, env.last_in_cycle - start
    assert in_beats == 8 * len(pkts) and cycles <= in_beats + 2, f"{in_beats} beats in {cycles} cycles"
    assert env.last_out_cycle - env.last_in_cycle == latency + 7, "output fell behind the input"
    assert env.count["PASS"] == len(pkts) + 1
    env.finish(latency=latency, beats=in_beats, cycles=cycles)


# ------------------------------------------------------------------ control
@cocotb.test(**LIMIT)
async def disable_mid_packet(dut):
    """Disabling lets the current packet finish, then stops. Try every position."""
    env = await Env(dut).start()
    await env.configure()
    pkt = lambda: Packet(ipv4(env.rng, proto=47, payload=bytes(20)))    # 10 beats
    for offset in range(16):
        before = env.s_mon.n_packets
        env.src.send(pkt(), pkt(), pkt())
        await env.clocks(offset)
        await env.regs.write("CTRL", enable=0)
        env.cov.hit("disable", "mid_packet" if env.s_mon.buf else "between_packets")
        await env.clocks(40)
        assert int(dut.s_axis_tready.value) == 0 and not env.s_mon.buf, "stopped inside a packet"
        assert env.s_mon.n_packets - before < 3, "still accepting packets"
        await env.regs.write("CTRL", enable=1)
        await env.drain()
        await env.check_registers()
    env.finish()


@cocotb.test(**LIMIT)
@cocotb.parametrize(what=["irq", "counter"])
async def clear_vs_event(dut, what):
    """Slide a software clear across a hardware event, one cycle at a time.

    An event in the same cycle as the clear must survive. The expected answer
    comes only from the cycle numbers of the two bus handshakes.
    """
    env = await Env(dut).start()
    await env.configure()
    await env.regs.write("IRQ_ENABLE", 1)
    seen = set()
    for old in (0, 1):                                  # was something there before?
        for offset in range(20):
            await env.clear_irq()
            await env.clear_counters()
            pkt = Packet(ipv4(env.rng, proto=47, payload=b""))
            if old:
                await env.send(pkt)
            assert int(dut.irq.value) == old
            env.src.send(pkt)
            await env.clocks(offset)
            if what == "irq":
                await env.regs.write("IRQ_STATUS", 1)
            else:
                await env.regs.write("CTRL", env.regs["CTRL"].value | 1 << 8)
            await env.drain()
            clear, event = env.axil.w_cycle + 1, env.last_in_cycle + EVENT
            survives = clear <= event
            seen.add("before" if clear < event else "same_cycle" if clear == event else "after")
            if what == "irq":
                assert int(dut.irq.value) == survives, f"clear {clear}, event {event}"
                env.regs["IRQ_STATUS"].value = int(survives)
                await env.regs.check("IRQ_STATUS")
            else:
                for name in ("CNT_RX", "CNT_PASS"):
                    await env.regs.check(name, int(survives))
                await env.regs.check("CNT_BYTES", 20 * survives & (1 << env.cnt_w) - 1)
            env.irq_events = 0
    assert seen == {"before", "same_cycle", "after"}, seen
    for s in seen:
        env.cov.hit("clear_vs_event", what, s)
    env.finish()


@cocotb.test(**LIMIT)
async def irq_enable_mask(dut):
    """Each event raises irq only through its own enable bit."""
    env = await Env(dut).start()
    good = with_port(env.rng, payload=b"")
    big = ipv4(env.rng, proto=47, payload=bytes(4 * env.depth))
    stim = {PASS: Packet(good), MAC_ERR: Packet(good, True), MALFORMED: Packet(good[:9]),
            CSUM: Packet(good[:10] + bytes([good[10] ^ 1]) + good[11:]), OVF: Packet(big),
            RULE: Packet(with_port(env.rng, payload=b"", ihl=6))}
    await env.configure(rules=(Rule(port=53, proto=17, drop=True),))
    stim[PASS] = Packet(ipv4(env.rng, proto=47, payload=b""))
    for i, o in enumerate(OUTCOMES):
        for enable in (1 << i, 0x3F ^ 1 << i):
            await env.clear_irq()
            await env.regs.write("IRQ_ENABLE", enable)
            await env.send(stim[o])
            assert env.outcomes[-1][1] == o
            assert int(dut.irq.value) == (enable >> i & 1)
            await env.check_registers()
    env.finish()


@cocotb.test(**LIMIT)
async def reset_during_traffic(dut):
    """Reset at random moments; afterwards the design must behave like new."""
    env = await Env(dut, ready=prob(0.5)).start()
    for _ in range(int(12 * SCALE) or 2):
        await env.configure(rules=random_rules(env.rng, env.nrules))
        env.src.send(*(random_packet(env.rng)[0] for _ in range(30)))
        await env.clocks(env.rng.randint(5, 150))
        await env.reset()
        env.cov.hit("reset_during_traffic", "yes")
        for r in env.regs:
            await env.regs.check(r.name)
    await env.configure()
    await env.send(*(random_packet(env.rng)[0] for _ in range(20)))
    await env.check_registers()
    env.finish()


# ------------------------------------------------------------------ random
@cocotb.test(**LIMIT)
@cocotb.parametrize(p_gap=[0.0, 0.3], p_ready=[0.4, 0.8, 1.0])
async def random_traffic(dut, p_gap, p_ready):
    """Random packets, rules, gaps and stalls, with register reads during traffic."""
    env = await Env(dut, gap=gaps(p_gap), ready=prob(p_ready), axil_delay=3).start()
    for _ in range(int(10 * SCALE) or 1):
        await env.configure(rules=random_rules(env.rng, env.rng.randint(0, env.nrules)),
                            check_csum=env.rng.random() < 0.8, default_drop=env.rng.random() < 0.3)
        await env.regs.write("IRQ_ENABLE", env.rng.getrandbits(6))
        long = env.rng.choice([None, None, 6 << env.aw])        # long packets cause overflows
        env.src.send(*(random_packet(env.rng, max_payload=long)[0] for _ in range(50 if not long else 12)))
        for _ in range(4):                                      # reads must not disturb the traffic
            assert await env.regs.read("ID") == 0x50464C54
        await env.drain()
        await env.check_registers()
        if env.rng.random() < 0.5:
            await env.clear_irq(env.rng.getrandbits(6))
            await env.clear_counters()
            await env.check_registers()
    env.finish()


@cocotb.test(**LIMIT)
async def every_packet_kind(dut):
    """Each kind of broken packet next to a good one, in both orders."""
    env = await Env(dut, ready=prob(0.9)).start()
    await env.configure(rules=(Rule(0x0A000000, 0xFF000000, port=53, drop=True),))
    for kind in KINDS:
        for _ in range(int(6 * SCALE) or 1):
            env.src.send(random_packet(env.rng, kind)[0], random_packet(env.rng, "good")[0])
        await env.drain()
    await env.check_registers()
    env.finish()


# ------------------------------------------------------------------ against a real tool
def to_bpf(rules, default_drop):
    """The rule list as a tcpdump filter expression. First match wins."""
    expr = "ip" if not default_drop else "less 0"
    for r in reversed(rules):
        if not r.valid:
            continue
        m = [f"(ip[16:4] & {r.mask:#x} = {r.ip & r.mask:#x})"]
        if r.proto is not None:
            m.append(f"(ip proto {r.proto})")
        if r.port is not None:
            m.append(f"(tcp dst port {r.port} or udp dst port {r.port})")
        m = " and ".join(m)
        expr = f"(not ({m}) and ({expr}))" if r.drop else f"(({m}) or ({expr}))"
    return expr


@cocotb.test(**LIMIT)
async def pcap_against_tcpdump(dut):
    """Filter the same capture file with the RTL and with tcpdump; compare the results."""
    import shutil
    import subprocess
    from scapy.utils import RawPcapReader, RawPcapWriter

    env = await Env(dut, ready=prob(0.95)).start()
    if not shutil.which("tcpdump"):
        dut._log.warning("tcpdump is not installed: comparison skipped")
        env.finish(tcpdump=0)
        return
    total = 0
    for i in range(int(12 * SCALE) or 1):
        rules, dd = random_rules(env.rng, env.nrules), env.rng.random() < 0.4
        pkts = [random_packet(env.rng, "good")[0] for _ in range(60)]
        pkts = [p for p in pkts if p.n_beats() <= env.depth]
        src, ref = f"in_{i}.pcap", f"ref_{i}.pcap"
        with RawPcapWriter(src, linktype=101) as w:             # 101: raw IP packets
            for p in pkts:
                w.write(p.data)
        await env.configure(rules=rules, default_drop=dd)
        env.received.clear()
        for raw, _ in RawPcapReader(src):
            pkt = Packet(raw)                                   # send only what surely fits
            while not env.src.idle or env.pending or env.fifo.occ + pkt.n_beats() > env.depth:
                await env.clocks()
            env.src.send(pkt)
        await env.drain()
        assert env.count["OVF"] == 0, "the stimulus must not overflow the FIFO: tcpdump has none"
        subprocess.run(["tcpdump", "-r", src, "-w", ref, to_bpf(rules, dd)], check=True, capture_output=True)
        golden = [raw for raw, _ in RawPcapReader(ref)]
        assert env.received == golden, f"RTL passed {len(env.received)}, tcpdump {len(golden)}: {to_bpf(rules, dd)}"
        total += len(pkts)
    env.finish(tcpdump=total)
