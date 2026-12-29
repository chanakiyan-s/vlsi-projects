"""Constrained-random IPv4 packets built with scapy, plus ways to break them."""
import struct

from scapy.layers.inet import ICMP, IP, TCP, UDP, IPOption
from scapy.packet import Raw
from scapy.utils import checksum as scapy_checksum

from vip.axis import Packet

SUBNETS = [0x0A000000, 0x0A010000, 0x0A010200, 0xC0A80100, 0xE0000000]   # shared with the rules
PORTS = [53, 80, 443, 5000]
KINDS = ("good", "bad_csum", "bad_version", "short_ihl", "ihl_too_long", "len_too_long",
         "len_too_short", "runt", "mac_err", "junk")


def ipv4(rng, payload=None, proto=None, ihl=5, dst=None, dport=None, frag=0, mf=0, pad=0, options=None):
    """A correct packet. scapy fills in lengths and checksums.

    options: "nop", "ones" (0xFF bytes) or None (random bytes)."""
    if dst is None:
        dst = rng.choice(SUBNETS) | rng.getrandbits(rng.choice([2, 8, 16]))
    proto = rng.choice([17, 17, 6, 6, 1, 47]) if proto is None else proto
    dport = rng.choice(PORTS + [rng.getrandbits(16)]) if dport is None else dport
    payload = rng.randbytes(rng.choice([0, 1, 2, 3, 4, 5, rng.randint(6, 60)])) if payload is None else payload
    opts = [IPOption(b"\x01")] * ((ihl - 5) * 4)                       # no-operation options first
    p = IP(dst=".".join(str(b) for b in dst.to_bytes(4, "big")), src="172.16.0.%d" % rng.randint(1, 254),
           ttl=rng.randint(1, 255), id=rng.getrandbits(16), tos=rng.getrandbits(8),
           flags=mf, frag=frag, proto=proto, options=opts)
    if frag == 0 and proto == 17:
        p = p / UDP(sport=rng.getrandbits(16), dport=dport)
    elif frag == 0 and proto == 6:
        p = p / TCP(sport=rng.getrandbits(16), dport=dport)
    elif frag == 0 and proto == 1:
        p = p / ICMP()
    if payload:
        p = p / Raw(payload)
    raw = bytes(p)
    if ihl > 5 and options != "nop":                               # large values make large checksums
        n = 4 * (ihl - 5)
        raw = fix_csum(raw[:20] + (b"\xff" * n if options == "ones" else rng.randbytes(n)) + raw[20 + n:])
    assert raw[0] == 0x40 | ihl
    assert scapy_checksum(raw[:4 * ihl]) == 0
    return raw + rng.randbytes(pad)


def fix_csum(raw, ihl=None):
    """Recompute the header checksum after an edit, so only the edit is wrong."""
    n = 4 * ((raw[0] & 15) if ihl is None else ihl)
    raw = raw[:10] + b"\0\0" + raw[12:]
    return raw[:10] + struct.pack("!H", scapy_checksum(raw[:n])) + raw[12:]


def random_packet(rng, kind=None, max_payload=None):
    """Return (Packet, kind)."""
    kind = kind or rng.choices(KINDS, [60, 6, 3, 3, 3, 3, 3, 5, 6, 3])[0]
    ihl = rng.choice([5, 5, 5, 5, rng.randint(6, 15)])
    frag = rng.choice([0] * 7 + [rng.randint(1, 8191), 1 << rng.randrange(13)])
    pad = rng.choice([0] * 5 + [rng.randint(1, 20)])
    payload = rng.randbytes(rng.randint(0, max_payload)) if max_payload else None
    raw = ipv4(rng, ihl=ihl, frag=frag, mf=rng.randint(0, 1), pad=pad, payload=payload)
    n, tot = len(raw), struct.unpack_from("!H", raw, 2)[0]
    set_len = lambda v: fix_csum(raw[:2] + struct.pack("!H", v) + raw[4:])
    if kind == "bad_csum":
        bit = rng.randrange(16)
        i = 10 + bit // 8
        raw = raw[:i] + bytes([raw[i] ^ 1 << bit % 8]) + raw[i + 1:]
    elif kind == "bad_version":
        raw = fix_csum(bytes([rng.choice([v for v in range(16) if v != 4]) << 4 | ihl]) + raw[1:], ihl)
    elif kind == "short_ihl":
        raw = fix_csum(bytes([0x40 | rng.randint(0, 4)]) + raw[1:], 5)
    elif kind == "ihl_too_long":                                   # header longer than the packet
        raw = ipv4(rng, ihl=5, payload=b"", proto=47)
        raw = fix_csum(bytes([0x40 | rng.randint(6, 15)]) + raw[1:], 5)
    elif kind == "len_too_long":
        raw = set_len(rng.choice([n + 1, n + rng.randint(1, 1000), 0xFFFF]))
    elif kind == "len_too_short":
        raw = set_len(rng.choice([4 * ihl - 1, rng.randint(0, 4 * ihl - 1)]))
    elif kind == "runt":
        raw = raw[:rng.choice([1, 4, 19, rng.randint(1, 4 * ihl - 1)])]
    elif kind == "junk":
        raw = rng.randbytes(rng.randint(1, 80))
    return Packet(raw, kind == "mac_err"), kind


def random_rules(rng, n):
    from model import Rule
    prefix = lambda b: (0xFFFFFFFF << (32 - b)) & 0xFFFFFFFF
    rules = []
    for _ in range(n):
        ip = rng.choice(SUBNETS) | rng.getrandbits(2)
        rules.append(Rule(ip=ip, mask=prefix(rng.choice([0, 1, 8, 16, 24, 30, 31, 32])),
                          port=rng.choice([None, None] + PORTS), proto=rng.choice([None, None, 6, 17, 1]),
                          drop=rng.random() < 0.5, valid=rng.random() < 0.85))
    return tuple(rules)
