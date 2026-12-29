"""Reference model. Written from the specification in the README, not from the RTL."""
import struct
from collections import deque
from dataclasses import dataclass

PASS, MAC_ERR, MALFORMED, CSUM, RULE, OVF = OUTCOMES = (
    "pass", "mac_err", "malformed", "csum", "rule", "overflow")


@dataclass(frozen=True)
class Rule:
    ip: int = 0
    mask: int = 0
    port: int = None                     # None: any
    proto: int = None                    # None: any
    drop: bool = False
    valid: bool = True

    def cfg_word(self):
        return ((self.port or 0) | (self.proto or 0) << 16 | (self.port is not None) << 24 |
                (self.proto is not None) << 25 | self.drop << 30 | self.valid << 31)

    def matches(self, dst, proto, port):
        return (self.valid and dst & self.mask == self.ip & self.mask and
                self.proto in (None, proto) and self.port in (None, port))


@dataclass(frozen=True)
class Config:
    check_csum: bool = True
    default_drop: bool = False
    rules: tuple = ()


def checksum_ok(header):
    """RFC 1071: the one's complement sum of a good header is 0xFFFF."""
    total = sum(struct.unpack(f"!{len(header) // 2}H", header))
    return total % 0xFFFF == 0 and total != 0


def judge(data, err, cfg):
    """Return (outcome, index of the deciding rule or None), ignoring FIFO space."""
    if err:
        return MAC_ERR, None
    if len(data) < 20:
        return MALFORMED, None
    ver_ihl, _, tot_len, _, frag, _, proto, _, _, dst = struct.unpack("!BBHHHBBHII", data[:20])
    hdr_len = (ver_ihl & 15) * 4
    if ver_ihl >> 4 != 4 or hdr_len < 20 or not hdr_len <= tot_len <= len(data):
        return MALFORMED, None
    if cfg.check_csum and not checksum_ok(data[:hdr_len]):
        return CSUM, None
    port = None
    if proto in (6, 17) and frag & 0x1FFF == 0 and tot_len >= hdr_len + 4:
        port = struct.unpack_from("!H", data, hdr_len + 2)[0]
    for i, rule in enumerate(cfg.rules):
        if rule.matches(dst, proto, port):
            return (RULE if rule.drop else PASS), i
    return (RULE if cfg.default_drop else PASS), None


class FifoModel:
    """Predicts, cycle by cycle, which packets overflow.

    It only looks at the pins: beats accepted on the input (written `delay` edges
    later) and beats leaving the output. This works because the design frees a word
    when it leaves on m_axis, not when it is fetched from the RAM.
    """

    def __init__(self, depth, delay):
        self.depth = depth
        self.pipe = deque([None] * delay)
        self.occ = self.spec = 0
        self.bad = False
        self.peak = 0

    def tick(self, beat, out_fire):
        """beat: None or `last`. Returns None, or "ok"/"mid"/"last" after a last beat."""
        self.pipe.append(beat)
        last, result = self.pipe.popleft(), None
        if last is not None:
            full = self.occ == self.depth
            if not full and not self.bad:
                self.occ += 1
                self.spec += 1
                self.peak = max(self.peak, self.occ)
            if last:
                result = "mid" if self.bad else "last" if full else "ok"
                self.bad = False
            else:
                self.bad = self.bad or full
        if out_fire:
            self.occ -= 1
        return result

    def resolve(self, keep):
        """Called after a last beat: keep the packet, or give its space back."""
        if not keep:
            self.occ -= self.spec
        self.spec = 0
