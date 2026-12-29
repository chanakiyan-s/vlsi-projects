"""A small register model, the same idea as the UVM register layer (RAL).

One table describes the registers. Tests use names instead of addresses, and the
generic reset and bit-bash tests are generated from the table.
Access types: RW, RO (value owned by hardware), W1C, W1P (write-1 pulse, reads 0).
"""
from dataclasses import dataclass, field

from .axil import OKAY


@dataclass
class Field:
    name: str
    lsb: int
    width: int
    access: str
    reset: int = 0

    @property
    def mask(self):
        return ((1 << self.width) - 1) << self.lsb


@dataclass
class Register:
    name: str
    addr: int
    fields: list
    value: int = field(default=0, init=False)     # mirror: what software expects to read

    def __post_init__(self):
        self.reset()

    def reset(self):
        self.value = sum(f.reset << f.lsb for f in self.fields)

    def mask(self, *access):
        return sum(f.mask for f in self.fields if f.access in access)

    @property
    def writable(self):
        return any(f.access != "RO" for f in self.fields)

    def predict_write(self, data, strb=0xF):
        lanes = sum(0xFF << (8 * i) for i in range(4) if strb >> i & 1)
        rw = self.mask("RW") & lanes
        self.value = (self.value & ~rw) | (data & rw)
        self.value &= ~(data & lanes & self.mask("W1C"))

    def __getitem__(self, name):
        f = next(f for f in self.fields if f.name == name)
        return (self.value & f.mask) >> f.lsb


class RegBlock:
    def __init__(self, master, regs):
        self.master = master
        self.regs = {r.name: r for r in regs}
        self.checks = 0

    def __getitem__(self, name):
        return self.regs[name]

    def __iter__(self):
        return iter(self.regs.values())

    def reset(self):
        for r in self:
            r.reset()

    async def write(self, name, data=None, strb=0xF, **fields):
        """write("CTRL", 5) sets the whole register, write("CTRL", enable=1) one field."""
        r = self[name]
        if data is None:
            data = r.value & r.mask("RW")
            for k, v in fields.items():
                f = next(f for f in r.fields if f.name == k)
                data = (data & ~f.mask) | (v << f.lsb)
        resp = await self.master.write(r.addr, data, strb)
        assert resp == OKAY, f"write {name}: response {resp}"
        r.predict_write(data, strb)

    async def read(self, name):
        data, resp = await self.master.read(self[name].addr)
        assert resp == OKAY, f"read {name}: response {resp}"
        return data

    async def check(self, name, expected=None):
        """Read a register and compare it with the mirror, or with `expected`."""
        exp = self[name].value if expected is None else expected
        got = await self.read(name)
        assert got == exp, f"{name}: read {got:#010x}, expected {exp:#010x}"
        self.checks += 1
        return got
