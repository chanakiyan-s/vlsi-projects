"""AXI4-Stream agent: packet class, source (driver), sink (ready driver), monitor.

Timing rule used everywhere in this library: wake on the rising edge, read the
signals (these are the values the flip-flops saw at that edge), then write new
values (these appear after the edge).

`prefix` is everything before the signal role: "s_axis_t" for s_axis_tvalid, "m_" for m_valid.
"""
from collections import deque
from dataclasses import dataclass

import cocotb
from cocotb.triggers import Event, RisingEdge


@dataclass(frozen=True)
class Packet:
    data: bytes
    err: bool = False

    def beats(self, width=4):
        """Yield (data word, keep, last, user). Byte 0 goes in the lowest lane."""
        n = len(self.data)
        assert n > 0
        for i in range(0, n, width):
            chunk = self.data[i:i + width]
            last = i + width >= n
            yield (int.from_bytes(chunk, "little"), (1 << len(chunk)) - 1,
                   int(last), int(last and self.err))

    def n_beats(self, width=4):
        return (len(self.data) + width - 1) // width


class AxisSource:
    """Drives packets. `gap(rng)` returns the idle cycles to insert before a beat."""

    def __init__(self, dut, prefix, clk, rng, gap=lambda rng: 0):
        self.clk, self.rng, self.gap = clk, rng, gap
        self.s = {k: getattr(dut, f"{prefix}{k}") for k in ("valid", "ready", "data", "keep", "last")}
        self.user = getattr(dut, f"{prefix}user", None)
        self.width = len(self.s["keep"])
        self.queue, self.wake = deque(), Event()
        self.busy = False
        self.s["valid"].value = 0
        self.task = cocotb.start_soon(self._run())

    def send(self, *pkts):
        self.queue.extend(pkts)
        self.wake.set()

    @property
    def idle(self):
        return not self.queue and not self.busy

    def _drive(self, valid, data, keep, last, user):
        self.s["valid"].value = valid
        self.s["data"].value = data
        self.s["keep"].value = keep
        self.s["last"].value = last
        if self.user is not None:
            self.user.value = user

    def _drive_idle(self):
        # random junk while VALID is low: a design that looks at it will fail
        r = self.rng
        self._drive(0, r.getrandbits(8 * self.width), r.getrandbits(self.width),
                    r.getrandbits(1), r.getrandbits(1))

    async def _run(self):
        edge = RisingEdge(self.clk)
        while True:
            if not self.queue:
                self.busy = False
                self._drive_idle()
                self.wake.clear()
                await self.wake.wait()
                await edge
            self.busy = True
            for data, keep, last, user in self.queue.popleft().beats(self.width):
                for _ in range(self.gap(self.rng)):
                    self._drive_idle()
                    await edge
                # TUSER only means something with TLAST, so send junk before that
                self._drive(1, data, keep, last, user if last else self.rng.getrandbits(1))
                await edge
                while not int(self.s["ready"].value):
                    await edge


class AxisSink:
    """Drives READY from `ready(rng) -> bool`, asked once per cycle. Set `.hold` to stall."""

    def __init__(self, dut, prefix, clk, rng, ready=lambda rng: True):
        self.sig = getattr(dut, f"{prefix}ready")
        self.clk, self.rng, self.ready, self.hold = clk, rng, ready, False
        self.sig.value = 0
        self.task = cocotb.start_soon(self._run())

    async def _run(self):
        edge = RisingEdge(self.clk)
        while True:
            await edge
            self.sig.value = int(not self.hold and self.ready(self.rng))


class AxisMonitor:
    """Watches one stream. Call sample() once per rising edge.

    Checks: VALID stays high until READY, payload is stable while waiting, TKEEP
    is full except on the last beat and has no holes, no X or Z on any signal.
    """

    def __init__(self, dut, prefix, name=None):
        self.name = name or prefix
        self.s = [getattr(dut, f"{prefix}{k}") for k in ("data", "keep", "last")]
        self.valid, self.ready = getattr(dut, f"{prefix}valid"), getattr(dut, f"{prefix}ready")
        self.user = getattr(dut, f"{prefix}user", None)
        self.width = len(self.s[1])
        self.full = (1 << self.width) - 1
        self.stalled = None
        self.buf = bytearray()
        self.packets = deque()
        self.n_beats = self.n_packets = self.n_stalls = self.checks = 0
        self.fired = False
        self.beat = None

    def sample(self):
        """Return the finished Packet if its last beat was transferred on this edge."""
        self.fired, self.beat = False, None
        v, r = int(self.valid.value), int(self.ready.value)   # int() raises on X or Z
        if not v:
            assert self.stalled is None, f"{self.name}: VALID dropped before READY"
            return None
        beat = tuple(int(x.value) for x in self.s)
        self.checks += 1
        assert self.stalled in (None, beat), f"{self.name}: payload changed while waiting"
        if not r:
            self.stalled = beat
            self.n_stalls += 1
            return None
        self.stalled = None
        self.fired = True
        self.n_beats += 1
        data, keep, last = beat
        assert keep and (keep & (keep + 1)) == 0, f"{self.name}: TKEEP {keep:#x} has holes"
        assert last or keep == self.full, f"{self.name}: partial TKEEP before TLAST"
        self.buf += data.to_bytes(self.width, "little")[:keep.bit_length()]
        err = bool(last and self.user is not None and int(self.user.value))
        self.beat = (last, err)
        if not last:
            return None
        pkt = Packet(bytes(self.buf), err)
        self.buf.clear()
        self.n_packets += 1
        return pkt
