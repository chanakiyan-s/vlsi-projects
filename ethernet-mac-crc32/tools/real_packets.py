#!/usr/bin/env python3
"""Real packets through the MAC, judged by tools that know nothing about the RTL.

  real_packets.py gen     make ~400 ARP/ICMP/UDP/TCP/DNS/VLAN/IPv6 packets (scapy)
  real_packets.py check   compare the results; Wireshark (tshark) and zlib check the FCS

Needs: pip install scapy, apt-get install tshark
"""
import random, struct, subprocess, sys, zlib, collections

HEX, WIRE, OUT = "sim/packets.hex", "sim/wire.txt", "sim/delivered.txt"


def packets():
    from scapy.all import (Ether, ARP, IP, IPv6, ICMP, UDP, TCP, DNS, DNSQR, Dot1Q, Raw, raw)
    r = random.Random(2026)
    res = []
    for i in range(400):
        eth = Ether(src="02:aa:bb:cc:dd:ee", dst="02:00:00:00:00:%02x" % r.randrange(256))
        ip = IP(src="192.168.1.10", dst="192.168.1.%d" % r.randrange(1, 255), id=i)
        data = Raw(r.randbytes(r.choice([0, 1, 5, 17, 18, 19, 100, 512, 1400, r.randrange(1460)])))
        p = [lambda: Ether(src=eth.src, dst="ff:ff:ff:ff:ff:ff") / ARP(psrc="192.168.1.10", pdst=ip.dst),
             lambda: eth / ip / ICMP(seq=i) / data,
             lambda: eth / ip / UDP(sport=5000 + i, dport=9999) / data,
             lambda: eth / ip / TCP(sport=40000 + i, dport=80, flags="PA", seq=r.randrange(2**32)) / data,
             lambda: eth / ip / UDP(sport=1234, dport=53) / DNS(id=i, qd=DNSQR(qname="example.org")),
             lambda: eth / Dot1Q(vlan=r.randrange(1, 4095)) / ip / UDP(sport=7, dport=9998) / data,
             lambda: eth / IPv6(src="fe80::1", dst="fe80::2") / UDP(sport=8, dport=9997) / data][i % 7]()
        res.append(raw(p))
    # one of exactly the largest untagged size
    res.append(raw(Ether(src=eth.src, dst=eth.dst) / IP(src="10.0.0.1", dst="10.0.0.2") / UDP(sport=1, dport=9996) / Raw(b"x" * 1472)))
    return res


def write_pcap(path, frames):
    with open(path, "wb") as f:
        f.write(struct.pack("<IHHiIII", 0xA1B2C3D4, 2, 4, 0, 0, 65535, 1))
        for i, b in enumerate(frames):
            f.write(struct.pack("<IIII", 0, i, len(b), len(b)) + b)


def tshark(path):
    fields = ["eth.fcs.status", "ip.checksum.status", "udp.checksum.status", "tcp.checksum.status",
              "macc.opcode", "macc.pause_time", "_ws.malformed", "frame.protocols"]
    opts = ["eth.fcs:Always", "eth.check_fcs:TRUE", "ip.check_checksum:TRUE",
            "tcp.check_checksum:TRUE", "udp.check_checksum:TRUE"]
    cmd = ["tshark", "-r", path, "-T", "fields", "-E", "separator=;", "-E", "occurrence=a"]
    # the payload is random: stop tshark from guessing a protocol from the port
    # number, and stop its F5 plugin from claiming the last bytes of a frame
    cmd += ["-d", "udp.port==9996-9999,data", "-d", "tcp.port==80,data", "--disable-protocol", "f5ethtrailer"]
    for o in opts: cmd += ["-o", o]
    for x in fields: cmd += ["-e", x]
    out = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout
    return [dict(zip(fields, l.split(";"))) for l in out.splitlines()]


def main():
    if sys.argv[1] == "gen":
        with open(HEX, "w") as f:
            for p in packets():
                for i, b in enumerate(p):
                    f.write("%03x\n" % (b | (0x100 if i == len(p) - 1 else 0)))
        return
    sent = [p.ljust(60, b"\0") for p in packets()]
    wire = [bytes.fromhex(l) for l in open(WIRE)]
    out = [bytes.fromhex(l) for l in open(OUT)]
    ok = True

    def must(c, msg):
        nonlocal ok
        ok &= bool(c)
        print(("  ok    " if c else "  FAIL  ") + msg)

    data = [w for w in wire if w[12:14] != b"\x88\x08"]
    pause = [w for w in wire if w[12:14] == b"\x88\x08"]
    must([w[:-4] for w in data] == sent, f"{len(data)} data frames on the wire equal the scapy packets plus padding")
    must(out == sent, f"{len(out)} delivered frames equal the scapy packets plus padding, no pause frame among them")
    must(all(struct.unpack("<I", w[-4:])[0] == zlib.crc32(w[:-4]) for w in wire), f"FCS of all {len(wire)} frames equals zlib.crc32")
    write_pcap("sim/wire.pcap", wire)
    t = tshark("sim/wire.pcap")
    must(len(t) == len(wire) and all(x["eth.fcs.status"] == "1" for x in t), f"tshark: FCS good in {sum(x['eth.fcs.status'] == '1' for x in t)} of {len(t)} frames")
    for k in ("ip", "udp", "tcp"):
        v = [x[k + ".checksum.status"] for x in t if x[k + ".checksum.status"]]
        must(v and all(x == "1" for x in v), f"tshark: {k.upper()} checksum good in {len(v)} frames")
    must(all(not x["_ws.malformed"] for x in t), "tshark: no malformed frame")
    p = [x for x in t if x["macc.opcode"]]
    q = collections.Counter(x["macc.pause_time"] for x in p)
    must(len(p) == len(pause) > 0 and set(q) == {"0", "200"}, f"tshark: {len(p)} pause frames decoded, quanta {dict(q)}")
    # does the check itself work? flip one bit in every frame
    r = random.Random(1)
    broken = []
    for w in wire:
        b = bytearray(w); k = r.randrange(len(b) * 8); b[k // 8] ^= 1 << (k % 8); broken.append(bytes(b))
    write_pcap("sim/broken.pcap", broken)
    t = tshark("sim/broken.pcap")
    must(all(x["eth.fcs.status"] == "0" for x in t), f"control: with one bit flipped, tshark calls all {len(t)} frames bad")
    print("RESULT real packets:", "PASS" if ok else "FAIL")
    sys.exit(not ok)


main()
