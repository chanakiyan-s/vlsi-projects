# cocotb Verification Suite: IPv4 Packet Filter (Verilog + Python)

A complete verification environment written in Python with **cocotb**, for a small but realistic design: an IPv4 packet filter with AXI4-Stream data ports and AXI4-Lite control registers. The testbench is the main deliverable. Its drivers, monitors, register model and coverage classes can be reused for other blocks.

| Item | Value |
|---|---|
| Design | Checks each IPv4 header, applies up to 8 filter rules, drops or forwards whole packets |
| Speed | One 32-bit beat per clock: 36,000 beats in 36,015 clocks, measured |
| Latency | 6 clocks from the last beat in to the first beat out |
| Verification | 605 test runs over 7 configurations and 5 seeds, **1,956,210 checks, 0 errors** |
| Functional coverage | 104 of 104 bins |
| Independent reference | 10,799 packets filtered the same way by the real **tcpdump** program |
| Bug injection | 40 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 3 configurations |
| Synthesis (Yosys) | Xilinx 7-series: 1572 LUTs, 1121 flip-flops, 1 block RAM. No timing or place and route was run |

## What is cocotb?
In a normal testbench, Verilog or SystemVerilog drives the design. With cocotb, the simulator still runs the Verilog, but **Python coroutines** drive and watch the pins. `await RisingEdge(clk)` gives control back to the simulator until the next clock edge.

The reason to use it is Python itself. Here, `scapy` builds the packets, `tcpdump` checks the results, and JSON merges the coverage. Doing that in SystemVerilog would need a lot of C code.

If you know UVM, this table is the map:

| UVM | Here | File |
|---|---|---|
| `uvm_sequence_item` | `Packet` dataclass | `tb/vip/axis.py` |
| Driver and sequencer | `AxisSource` with a queue | `tb/vip/axis.py` |
| Monitor with analysis port | `AxisMonitor.sample()` | `tb/vip/axis.py` |
| Agent for the bus | `AxilMaster`, `AxilChecker` | `tb/vip/axil.py` |
| Register layer (RAL) | `Field`, `Register`, `RegBlock` | `tb/vip/ral.py` |
| Covergroup, cross, illegal bin | `Coverage` | `tb/vip/coverage.py` |
| Scoreboard and environment | `Env` | `tb/env.py` |
| Predictor | `judge()`, `FifoModel` | `tb/model.py` |
| Test | `@cocotb.test()` function | `tb/tests/` |
| Test variants | `@cocotb.parametrize` | `tb/tests/` |

## The design
```mermaid
flowchart LR
    IN[AXI4-Stream in] --> P[IPv4 parser<br/>checksum, lengths, ports]
    IN --> D[3-stage data delay]
    P --> R[Rule match x N] --> V[Verdict<br/>first match wins]
    D --> F[(Packet FIFO<br/>commit or rewind)]
    V --> F
    F --> S[Skid buffer] --> OUT[AXI4-Stream out]
    CSR[AXI4-Lite registers<br/>rules, counters, interrupt] --> R
    F -->|events| CSR --> IRQ[irq]
```

### The testbench around it
```mermaid
flowchart LR
    SC[scapy packets<br/>10 kinds] --> SRC[AxisSource] --> DUT[pkt_filter_top] --> SNK[AxisSink<br/>random stalls]
    SRC -. pins .-> SM[AxisMonitor] --> J[judge + FifoModel] --> SB{Scoreboard}
    DUT -. pins .-> MM[AxisMonitor] --> SB
    REG[RegBlock] --> AX[AxilMaster] <--> DUT
    J --> COV[Coverage]
    J --> REG
```

### How a packet moves
1. **Edge 0.** A beat is accepted. The parser captures header fields and adds the header to the checksum.
2. **Edge 1.** After the last beat, the header checks and all rule comparisons are registered.
3. **Edge 2.** The first matching rule wins, and one drop reason is chosen.
4. **Edge 3.** The data, delayed by three registers, reaches the FIFO together with its verdict. The last beat either **commits** the packet or **rewinds** the write pointer.
5. **Edge 4.** Counters and interrupt status change.

A packet can only be judged at its last beat, but by then its first beats are already in memory. That is why the FIFO writes speculatively and can take a packet back. The reader sees only committed packets.

### Rules of the filter
Exactly one outcome per packet. If several apply, the first in this list is reported:

| Outcome | When |
|---|---|
| Overflow | The FIFO was full at any beat of the packet |
| MAC error | `tuser` = 1 on the last beat |
| Malformed | Version is not 4, header under 20 bytes, total length shorter than the header or longer than the packet |
| Checksum | Header checksum is wrong and checking is on |
| Rule | The first matching rule says drop, or no rule matches and the default is drop |
| Pass | Everything else |

Two details that are easy to get wrong:
* **Padding is legal.** Ethernet pads short packets, so the packet may be longer than its total length field.
* **Only the first fragment has port numbers.** In later fragments those bytes are ordinary data, so a port rule must not match them.

### Register map
| Offset | Name | Access | Content |
|---|---|---|---|
| 0x00 | ID | RO | `0x50464C54`, "PFLT" |
| 0x04 | INFO | RO | [23:16] counter width, [15:8] rules, [7:0] FIFO address bits |
| 0x08 | CTRL | RW | [0] enable, [1] check checksum, [2] drop by default, [8] clear counters (write 1, reads 0) |
| 0x0C | IRQ_STATUS | W1C | [0] pass, [1] MAC error, [2] malformed, [3] checksum, [4] rule, [5] overflow |
| 0x10 | IRQ_ENABLE | RW | Same bits |
| 0x14 | STATUS | RO | [0] receiver busy, [1] FIFO not empty, [31:16] FIFO level |
| 0x20 + 16i | RULEi_IP, _MASK, _CFG, _HITS | RW, RW, RW, RO | CFG: [15:0] port, [23:16] protocol, [24] use port, [25] use protocol, [30] 1 = drop, [31] valid |
| 0xC0 to 0xDC | CNT_RX, PASS, MAC_ERR, MALFORMED, CSUM, RULE, OVF, BYTES | RO | Packet counters, and bytes passed |

Other addresses and writes to read-only registers answer `SLVERR`. To change rules safely: clear `enable`, wait for `STATUS[0]` = 0, write the rules, set `enable`.

**Limits.** IPv4 only, with the packet starting at the IP header (no Ethernet header). The input must use full `tkeep` on every beat except the last. TCP and UDP checksums are not checked. When the FIFO is full, packets are lost and counted, because a network receiver cannot stop the sender.

## How the testbench works
**One edge, one order.** Every component wakes on the rising edge, reads the signals (the values the flip-flops saw), then writes new ones. One coroutine samples all monitors, so all models see the same clock edge. This avoids races.

**Predicting overflow exactly.** Many testbenches just accept a loss when the FIFO is nearly full. Here the model predicts, clock by clock, which packet overflows. That works because of a design choice: memory is freed when a word leaves on `m_axis`, not when it is fetched from the RAM. The fill level can then be computed from the pins alone. This is *design for verification*.

**Junk on idle wires.** While VALID is low, the drivers put random values on data. A design that looks at data without VALID fails quickly.

**Three independent opinions:**
1. `judge()` in Python, written from the specification.
2. Directed packets with answers written by hand, which also test `judge()`.
3. `tcpdump`. The same capture file goes through the RTL and through tcpdump with an equivalent filter, and the two outputs must match packet by packet.

**Sliding a clear across an event.** What if software clears an interrupt in the same clock as a new event? The test moves the write one clock at a time past the event, and works out the right answer from the clock numbers of the two handshakes. Before, same clock and after are all coverage bins.

## Test plan
| Test | What it proves |
|---|---|
| `test_skid` | Order, no loss, full speed, READY and VALID exact on every clock |
| `test_fifo` | Level and events exact on every clock, packets of depth -1, 0, +1 and +2 |
| `reg_reset_values`, `reg_bit_bash`, `reg_unmapped` | Generated from the register table: reset, access type, byte strobes, all other addresses |
| `directed_verdicts` | 48 to 51 hand-made cases: every reason, priorities, padding, fragments, header lengths 20 to 60 |
| `header_bit_flips` | None of the 160 single-bit header errors gets through |
| `rule_bit_sensitivity` | A rule must not match if one bit of address, port, protocol or fragment offset differs |
| `overflow_limits` | Exact fit, one beat too many, and that a lost packet gives its space back |
| `dropped_packets_never_show` | Bad packets leave no beat on the output |
| `latency_and_line_rate` | 6 clocks, one beat per clock |
| `disable_mid_packet` | Disabling at 16 different moments never cuts a packet |
| `reg_pipelined`, `reg_counter_clear` | New requests while responses wait, counter clear with all 16 strobe patterns |
| `clear_vs_event`, `irq_enable_mask` | Simultaneous clear and event, each interrupt source alone |
| `reset_during_traffic` | Reset at random moments leaves nothing behind |
| `random_traffic`, `every_packet_kind` | 10 kinds of packets, random rules, gaps and stalls |
| `pcap_against_tcpdump` | Same result as tcpdump |

The protocol checks (VALID held, payload stable, `tkeep` legal, no X) run in every system test. The three system configurations use different numbers of rules, FIFO depths and counter widths; 4-bit counters make wrap-around happen often. The complete results are in [sim/sim.log](sim/sim.log).

## What the bug injection taught me
`make bugs` puts one bug at a time into a copy of the RTL. My first runs missed five, even though functional coverage was already at 100%. Four were holes in the tests:

1. **Fragment offset compared on 8 of 13 bits.** This fails only when the offset is a multiple of 256, and no test used one. Now `rule_bit_sensitivity` flips every single bit.
2. **Highest checksum carry lost.** All my option bytes were `0x01`, so the sum was never large. Now options are random, and one packet has 40 bytes of `0xFF`.
3. **Counter clear ignores its byte strobe.** The register test wrote every strobe pattern, but only while the counters were zero. Now `reg_counter_clear` does it after traffic.
4. **Read data overwritten while waiting.** My bus master waited for each response before the next request, so the situation never happened. Now `reg_pipelined` sends requests early.

The fifth was **not a bug at all.** Removing the second carry addition of the checksum changed nothing. The textbook adds the carries back twice, but for a *check* once is enough: a sum `high*65536 + low` is a non-zero multiple of 65535 exactly when `high + low = 65535`, which has no carry. I checked all 2^21 sums, then **removed the extra adder from the design**.

So a missed bug means one of two things: the test is weak, or the logic is not needed. And 100% functional coverage only means that you reached every situation *you thought of*.

Two mistakes were in my own testbench. The tcpdump test once overflowed the small FIFO, and tcpdump has no FIFO, so the results differed. And my random seed depended on how many tests had run before, so a failing test passed when run alone. Now each test has its own seed.

## Waveform
Three packets back to back: good, bad checksum, good (the picture starts inside the first one). Watch `level`: it climbs to 9 while the bad packet is written, then falls back to 2 when the packet is dropped (`e_drop`). Only the two good packets come out. `v_reason` counts only together with a last beat.

![waveform](docs/waveform.png)

## Area
Yosys, default size (4 rules, 512-beat FIFO, 32-bit counters), generic cells per module:

| Module | Cells | Flip-flops |
|---|---|---|
| `sdp_ram` | 38,985 | 18,981 |
| `pkt_filter_csr` | 4,453 | 847 |
| `axis_pkt_fifo` | 223 | 45 |
| `axis_skid_buffer` | 118 | 76 |
| `ipv4_parser` | 818 | 127 |
| `pkt_filter_top` | 236 | 188 |
| `rule_match` (4 copies) | 147 | 0 |

`sdp_ram` is the packet memory. In generic synthesis it becomes flip-flops, but on an FPGA it fits in one block RAM. Most of the logic is in the registers: 4 rules and 12 counters.

## Run it
```bash
pip install -r requirements.txt     # cocotb, scapy, matplotlib
make quick                          # 1 seed, about a minute
make sim                            # 5 seeds
make lint
make synth
make bugs                           # about 15 minutes on 2 cores
python3 tb/run.py --only top_small -t clear_vs_event -v     # one test, full log
```
Start reading with `tb/tests/test_skid.py` (short, no library), then `tb/env.py`, then `tb/tests/test_top.py`.

## Interview questions
1. **How does cocotb talk to the simulator?** Through VPI, VHPI or FLI, the standard C interfaces. The simulator calls back on an event, cocotb resumes the waiting coroutines, and simulation time stands still until they all wait again.
2. **cocotb or UVM?** cocotb: quick to write, all Python libraries, works with free simulators. UVM: the industry standard for large chips, with a constraint solver, built-in functional coverage and plenty of commercial verification IP. The architecture is the same.
3. **How do you avoid races in cocotb?** Read right after `RisingEdge`: you get the values from before the edge, like a flip-flop. Values you write then appear after the edge.
4. **Why does the FIFO need a commit pointer?** The verdict comes with the last beat. The writer runs ahead with `wr`, the reader stops at `commit`, and a drop sets `wr` back to `commit`.
5. **Store-and-forward or cut-through?** Store-and-forward waits for the whole packet, so it can drop bad ones, but latency grows with packet size. Cut-through forwards at once and cannot take beats back.
6. **Why must an event win over a clear in the same clock?** Software cleared the event it had seen. If the new one is lost too, an interrupt never arrives, and this shows up only once in a while.
7. **What is the difference between code coverage and functional coverage?** Code coverage says which lines ran. Functional coverage says which planned situations happened. Neither says that the result was checked; bug injection does.
8. **What is an equivalent mutant?** An injected change that does not alter behaviour. No test can catch it. It often points at redundant logic.
9. **How is the IP checksum checked in hardware?** Add all 16-bit words of the header, add the carries back in, and compare with `0xFFFF`.
10. **What does a skid buffer do?** It registers READY and VALID in both directions without losing speed. The second register catches the beat that is already on its way when READY falls.
11. **Why junk on data when VALID is low?** With zeros, a design that ignores VALID may still work by luck.

## Extensions to try
Add an Ethernet and VLAN header parser, IPv6, a source address match, or a token-bucket rate limit per rule. On the testbench side, run it on a second simulator (cocotb also supports recent Verilator versions), or reuse `tb/vip` for the AXI4-Lite project in this repository.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
