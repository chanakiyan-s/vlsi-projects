"""AXI4-Lite agent: master with independent channels, and a protocol checker."""
import cocotb
from cocotb.triggers import Lock, RisingEdge

OKAY, SLVERR = 0, 2


class AxilMaster:
    """write() and read() may run at the same time; each kind is serialised."""

    def __init__(self, dut, prefix, clk, rng, max_delay=0):
        self.clk, self.rng, self.max_delay = clk, rng, max_delay
        self.sig = lambda n: getattr(dut, f"{prefix}_{n}")
        self.wlock, self.rlock = Lock(), Lock()
        self.w_cycle = None                    # simulator cycle helper for latency tests
        self.now = lambda: None
        for n in ("awvalid", "wvalid", "bready", "arvalid", "rready"):
            self.sig(n).value = 0

    def _delay(self, d):
        return self.rng.randint(0, self.max_delay) if d is None else d

    async def _send(self, valid, ready, payload, delay):
        edge = RisingEdge(self.clk)
        for _ in range(delay):
            await edge
        for name, value in payload.items():
            self.sig(name).value = value
        self.sig(valid).value = 1
        await edge
        while not int(self.sig(ready).value):
            await edge
        self.sig(valid).value = 0
        for name in payload:                   # junk after the handshake
            self.sig(name).value = self.rng.getrandbits(len(self.sig(name)))
        return self.now()

    async def _recv(self, valid, ready, names, delay):
        edge = RisingEdge(self.clk)
        if delay:                              # wait for VALID first, then take our time
            await edge
            while not int(self.sig(valid).value):
                await edge
            for _ in range(delay - 1):
                await edge
        self.sig(ready).value = 1
        await edge
        while not int(self.sig(valid).value):
            await edge
        out = [int(self.sig(n).value) for n in names]
        self.sig(ready).value = 0
        return out

    async def write(self, addr, data, strb=0xF, aw_delay=None, w_delay=None, b_delay=None):
        """Return the response code. Address and data are sent by separate tasks."""
        async with self.wlock:
            aw = cocotb.start_soon(self._send("awvalid", "awready", {"awaddr": addr}, self._delay(aw_delay)))
            w = cocotb.start_soon(self._send("wvalid", "wready", {"wdata": data, "wstrb": strb}, self._delay(w_delay)))
            b = cocotb.start_soon(self._recv("bvalid", "bready", ["bresp"], self._delay(b_delay)))
            t_aw, t_w = await aw, await w
            self.w_cycle = None if t_w is None else max(t_aw, t_w)
            return (await b)[0]

    async def read(self, addr, ar_delay=None, r_delay=None):
        """Return (data, response code)."""
        async with self.rlock:
            ar = cocotb.start_soon(self._send("arvalid", "arready", {"araddr": addr}, self._delay(ar_delay)))
            r = cocotb.start_soon(self._recv("rvalid", "rready", ["rdata", "rresp"], self._delay(r_delay)))
            await ar
            return tuple(await r)

    async def read_burst(self, addrs, stall=0):
        """Send requests as fast as possible while the responses are taken slowly."""
        async def requests():
            for a in addrs:
                await self._send("arvalid", "arready", {"araddr": a}, 0)
        async with self.rlock:
            req = cocotb.start_soon(requests())
            out = [tuple(await self._recv("rvalid", "rready", ["rdata", "rresp"], stall)) for _ in addrs]
            await req
            return out

    async def write_burst(self, writes, stall=0):
        """The same for (address, data) pairs. Return the response codes."""
        async def channel(valid, ready, payloads):
            for p in payloads:
                await self._send(valid, ready, p, 0)
        async with self.wlock:
            aw = cocotb.start_soon(channel("awvalid", "awready", [{"awaddr": a} for a, _ in writes]))
            w = cocotb.start_soon(channel("wvalid", "wready", [{"wdata": d, "wstrb": 0xF} for _, d in writes]))
            out = [(await self._recv("bvalid", "bready", ["bresp"], stall))[0] for _ in writes]
            await aw
            await w
            return out


class AxilChecker:
    """Passive protocol checker. Call sample() once per rising edge."""

    CHANNELS = {"aw": ["awaddr"], "w": ["wdata", "wstrb"], "b": ["bresp"],
                "ar": ["araddr"], "r": ["rdata", "rresp"]}

    def __init__(self, dut, prefix):
        g = lambda n: getattr(dut, f"{prefix}_{n}")
        self.ch = {c: (g(c + "valid"), g(c + "ready"), [g(p) for p in ps])
                   for c, ps in self.CHANNELS.items()}
        self.stalled = dict.fromkeys(self.ch)
        self.count = dict.fromkeys(self.ch, 0)
        self.checks = 0
        self.last_order = None                 # "aw", "w" or "both": who came first
        self.orders = set()

    def sample(self):
        fired = set()
        for c, (valid, ready, payload) in self.ch.items():
            v, r = int(valid.value), int(ready.value)
            if not v:
                assert self.stalled[c] is None, f"AXI-Lite {c}: VALID dropped before READY"
                continue
            now = [int(p.value) for p in payload]
            self.checks += 1
            assert self.stalled[c] in (None, now), f"AXI-Lite {c}: payload changed while waiting"
            if c == "b":                       # a response needs a finished request before it
                assert self.count["b"] < min(self.count["aw"], self.count["w"]), "B without AW and W"
            if c == "r":
                assert self.count["r"] < self.count["ar"], "R without AR"
            self.stalled[c] = None if r else now
            if r:
                fired.add(c)
        if {"aw", "w"} <= fired:
            self.orders.add("both")
        elif "aw" in fired and self.count["aw"] == self.count["w"]:
            self.orders.add("aw_first")
        elif "w" in fired and self.count["aw"] == self.count["w"]:
            self.orders.add("w_first")
        for c in fired:
            self.count[c] += 1
