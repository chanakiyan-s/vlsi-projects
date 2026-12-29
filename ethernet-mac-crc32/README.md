# Gigabit Ethernet MAC with CRC-32 and Flow Control (Verilog)

The block between a processor's network driver and the Ethernet PHY chip. It turns packets into frames on the wire, checks every frame that comes back, and never hands a damaged frame to the user. It runs at full gigabit speed, crosses three clocks, and can ask the other side to slow down.

| Item | Value |
|---|---|
| Interfaces | 8-bit AXI4-Stream (user), GMII (PHY), 1 Gbit/s full duplex |
| Transmit | Preamble, SFD, padding, FCS, 12-byte gap, pause frames |
| Receive | FCS, length, `RX_ER` and address checks, pause decode, whole-frame drop |
| Buffers | 4 KB transmit and 8 KB receive store-and-forward FIFOs, each across two clocks |
| Speed (measured) | 1,488,095 frames/s with 64-byte frames, the theoretical maximum |
| Verification | 7 test runs, **@CHECKS@ checks, 0 errors** |
| Outside judges | 485 wire frames accepted by Wireshark and `zlib`, with 401 real packets returned byte for byte |
| Proof | CRC logic proved equal to the textbook serial CRC for all 2^40 inputs (Yosys SAT) |
| Bug injection | @CAUGHT@ deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys) | Transmit 856 cells, receive 644 cells. Whole MAC on a Xilinx 7-series: 609 LUTs, 599 flip-flops, 3 block RAMs |

## Block diagram
```mermaid
flowchart LR
    subgraph U[User clock]
      SI[AXI-Stream in]
      SO[AXI-Stream out]
    end
    subgraph T[Transmit clock, 125 MHz]
      TX[eth_mac_tx<br/>preamble, pad, FCS, gap]
      CT[CRC-32]
      TX --- CT
    end
    subgraph R[Receive clock, from the cable]
      RX[eth_mac_rx<br/>find SFD, check, filter]
      CR[CRC-32]
      PC[pause_ctrl<br/>FIFO level to XOFF/XON]
      RX --- CR
    end
    SI --> TF[(TX frame FIFO 4 KB)] --> TX --> G1[GMII out]
    G2[GMII in] --> RX --> RF[(RX frame FIFO 8 KB)] --> SO
    RF -->|level| PC
    PC -->|send a pause frame| TX
    RX -->|pause received| TX
```

## A frame on the wire
| Part | Bytes | Who adds it |
|---|---|---|
| Preamble `55` x 7 | 7 | MAC |
| Start of frame delimiter `D5` | 1 | MAC |
| Destination, source, type | 14 | user |
| Payload | 46 to 1500 | user, padded by the MAC if shorter |
| FCS (CRC-32) | 4 | MAC |
| Gap (silence) | 12 | MAC |

The smallest frame is 64 bytes from destination to FCS. With preamble and gap it takes 84 byte times, so 125,000,000 / 84 = **1,488,095 frames per second**. This number is a classic interview question, and the testbench measures exactly this rate.

## How it works
**1. CRC-32 (`crc32_d8.v`).** A CRC is the remainder of a polynomial division where subtraction is XOR. The textbook circuit handles one bit per clock. At 125 MHz one *byte* arrives per clock, so the loop does eight steps in one clock. It is only XOR gates: 117 cells, 7 levels deep. Three details cause most real-life CRC bugs:
* The register starts at all ones. With zero, extra zero bytes at the start would go unnoticed.
* Bits go in lowest first, so the register is kept bit-reversed and uses `EDB88320` in place of `04C11DB7`.
* The result is inverted, then sent lowest byte first.

**2. Transmit (`eth_mac_tx.v`).** One state machine: `IDLE, PRE, DATA, PAD, FCS, GAP`. If data stops in the middle of a frame (underrun), the wire can't wait. The MAC raises `TX_ER` and sends a deliberately wrong FCS, so that no receiver accepts the piece.

**3. Receive (`eth_mac_rx.v`).** The receiver doesn't know which bytes are the FCS until the frame stops. So the newest five bytes wait in a small pipeline: when the line goes idle, four of them are the FCS and the fifth is the last data byte. To check, the CRC runs over the data *and* the FCS. A good frame always leaves the same constant, `DEBB20E3`, called the **residue**.

**4. Frame FIFO (`async_frame_fifo.v`).** The verdict on a frame comes with its last byte, but by then the rest is already stored. So there are two write pointers. The working pointer moves with every byte. The **commit** pointer moves only when a good frame is complete, and the reader sees only that one. To drop a frame, the working pointer jumps back.

**5. Two pointers, two kinds of clock crossing.** The read pointer moves one step at a time, so Gray code with a 2-flop synchroniser is right. The commit pointer jumps by a whole frame, so many Gray bits can change at once and Gray code no longer helps. It crosses with a request/acknowledge handshake (`cdc_latest.v`).

**6. Flow control (`pause_ctrl.v`).** When the receive FIFO passes 4096 bytes, the MAC sends a pause frame ("stop", XOFF). Below 2048 it sends another with time 0 ("go on", XON). While the FIFO stays high it repeats the request at half of the pause time.

Why stop at 4096 when there is room for 8192? Because data keeps coming after the decision. In the worst case our own longest frame must finish first (1542 byte times), then the pause frame goes out (72), then the other side may just have started its longest frame (1542), plus about 30 clocks of delays. That is about 3,190 bytes, and 4096 + 3190 = 7286 still fits.

## Results
Two complete MACs, joined by a cable, with all four of their clocks different:

| Situation | Result |
|---|---|
| Random traffic both ways | 800 of 800 frames delivered |
| 64-byte frames, full speed | 84 clocks each, 1,488,095 frames/s |
| 1518-byte frames, full speed | 1538 clocks each, 98.4% of the line carries frame data |
| Noisy cable | Damaged frames rejected, 0 delivered |
| Slow reader, flow control **off** | **@LOST@ of 300 frames lost** |
| Slow reader, flow control **on** | **0 of 300 lost**, FIFO peak @PEAK@ of 8192 bytes |
| Reader stopped for 50,000 clocks | 0 lost. With a short pause time, the request was refreshed |

## Test plan
| Testbench | What it proves |
|---|---|
| `tb_crc32` | Published check values (`123456789` gives `CBF43926`), 20,000 random steps, 400 messages against a serial model |
| `tb_eth_mac_tx` | Every length 1 to 200 with a gap of exactly 12, underrun after 1 to 90 bytes, pause sent and obeyed |
| `tb_eth_mac_rx` | Length limits, address filter in all 8 settings with every single-bit address error, damaged preambles, `RX_ER` in every position, 3,200 burst errors up to 32 bits, reset inside a frame |
| `tb_async_frame_fifo` | 6 clock ratios, both full-FIFO policies, exact capacity, frames invisible until complete, no torn pointer |
| `tb_eth_mac` | The table above, plus aborted and oversized frames and reset in full traffic |
| `gmii_monitor` | Attached to every transmitter: preamble, gap, length and FCS of every frame, with its own CRC model |

**Outside judges.** My testbench and my RTL could share the same misunderstanding of the standard. So `make packets` sends real ARP, ICMP, UDP, TCP, VLAN and IPv6 packets made by scapy through the MAC and writes the wire traffic as a capture file. Wireshark then checks the FCS and IP checksums and decodes the pause frames. As a control, one bit is flipped in every frame, and Wireshark rejects all 485.

## What went wrong, and what it teaches
1. **A reset bug.** The input register for "line is busy" reset to 0. For one clock after reset the line *looked* idle, and the receiver could start in the middle of a frame. The fix is one character: reset it to 1. A reset value is a statement about the world, so ask if it is true.
2. **"Almost certainly wrong" is not "wrong".** An injected bug survived because the bad FCS of a cut frame was wrong only by chance, in all but about one of 2^32 cases. Now the error byte is part of the CRC, so the inverted FCS is always wrong.
3. **Two holes in my own testbench.** A lost commit was hidden because the next frame repaired it. A torn pointer was hidden because the FIFO only tests for "not equal", so one bad clock did no visible harm. Both now have their own check.
4. **A wrong model of metastability.** My first CDC stress model let bits arrive a whole clock late. With a fast source clock that mixes several Gray steps, and even a correct design fails. The real rule: the delay difference between the bits must stay below one *source* clock period. That is exactly why Gray pointers need a max-delay constraint on real hardware.

A binary read pointer passes the ordinary simulation and fails with the stress model. That is the only injected bug with an expected miss, and it is kept in the list to show the point.

## Waveform
The end of one frame and the start of the next. On `gmii_txd`: the last padding byte `00`, the FCS `C4 98 B8 F7`, 12 idle clocks, the preamble `55`, the delimiter `D5`, then the destination address. `m_tlast` and the status pulse appear once the line is idle. The first data byte comes out of the receiver only after five more bytes have arrived. The old FCS seen on `m_tdata` before that is harmless, because `m_tvalid` is low.

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # all tests, about 7 minutes
make quick     # CRC, transmit and FIFO, about 1 minute
make packets   # Wireshark check (apt-get install tshark, pip install scapy)
make formal    # CRC proof
make bugs      # bug injection, about 15 minutes
make lint
make synth
```

## Limits
* Gigabit full duplex only. No 10/100 MII, no half duplex (CSMA/CD).
* The user clock must be at least 125 MHz to keep up with full line rate, because the user side is one byte wide.
* `MAX_FRAME` is 1522, so that a VLAN-tagged frame fits. An untagged frame of 1519 to 1522 bytes is also accepted.
* The `cfg_*` inputs are not synchronised. Set them before traffic starts, and constrain them as false paths.
* The status pulses belong to different clocks (see the comments in `eth_mac.v`). Synchronise them before counting.
* FPGA numbers are from synthesis only. Nothing was placed, routed or timed.

## Interview questions
1. **How many 64-byte frames per second fit on gigabit Ethernet?** 1,488,095. Each takes 64 + 8 + 12 = 84 bytes = 672 ns.
2. **Why is there a minimum frame size?** From half-duplex days: a sender had to be still sending when a collision came back from the far end. The size stayed for compatibility.
3. **Why start the CRC at all ones and invert the result?** Starting at ones detects extra or missing zero bytes at the front. Inverting detects extra zeros at the end.
4. **What does CRC-32 guarantee?** Every single burst error of up to 32 bits is caught. Longer random errors slip through with a chance of about 1 in 2^32. It gives no protection against an attacker, because anyone can compute it.
5. **What is the residue?** The fixed register value after running the CRC over data plus a correct FCS. The receiver compares with one constant and doesn't need to know where the FCS begins.
6. **Why store and forward?** On transmit, an underrun becomes impossible. On receive, a bad frame can be dropped before anyone sees it. The price is delay: one frame time. Cut-through switches choose the opposite.
7. **Why has the receive side no backpressure?** The wire can't stop. When the FIFO is full, the only choices are to drop a frame or to have asked for a pause earlier.
8. **Why not Gray code for the commit pointer?** Gray code helps only if the value moves by one step. This pointer jumps, so several bits change and can arrive in different clocks.
9. **How do you size the FIFO space above the XOFF level?** Add everything that can still arrive: own frame in progress, the pause frame, the partner's frame in progress, and the delays of cable and logic.
10. **What is the danger of pause frames?** They stop *all* traffic on the link, also the traffic that is not the problem, and the jam can spread through a network. Priority flow control (802.1Qbb) pauses single traffic classes.
11. **What is the gap for?** It gives a receiver time to recover, and lets it add or remove idle bytes to make up for the small clock difference between the two ends.

## Extensions to try
Add 10/100 Mbit/s with a clock enable, an RGMII interface, statistics counters readable over APB (see [apb-slave-timer-gpio](../apb-slave-timer-gpio)), a check of the length field, or a 10-gigabit version with 64 bits per clock, where the CRC must handle a last word with 1 to 8 valid bytes.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
