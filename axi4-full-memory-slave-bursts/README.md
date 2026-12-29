# AXI4 Memory Slave with Bursts and Exclusive Access (Verilog)

AXI4 is the bus between processors, DMA engines and memories in most SoCs. This is a memory with a full AXI4 slave port: all burst types, narrow and unaligned transfers, IDs, and **exclusive access**, which processors need for locks and atomic counters. It is the big brother of the [AXI4-Lite register file](../axi4-lite-slave-regfile).

| Item | Value |
|---|---|
| Bus | AXI4, 8 to 1024 data bits, `FIXED`, `INCR` (1 to 256 beats) and `WRAP` bursts |
| Speed | One read beat **and** one write beat per clock, no gap between bursts (checked by exact clock count) |
| Latency | 4 clocks from AR to the first data (5 with the output register), 1 clock from the last data to B |
| Exclusive access | Adjustable number of reservations, `EXOKAY` and `OKAY` as the specification asks |
| Errors | `SLVERR` for addresses outside of the memory and for illegal bursts, nothing is written |
| Simulation | **2,546,440 checks, 0 errors**, 8 configurations, 8 to 1024 bits |
| Second opinion | 12,000 transfers with the AXI master of [cocotbext-axi](https://github.com/alexforencich/cocotbext-axi), all correct |
| Formal proof | Burst addresses for *all* legal bursts, exclusive monitor, no queue can overflow |
| Bug injection | 47 deliberate bugs, all caught (46 by simulation, 1 by the proof) |
| Lint | Verilator `-Wall`: clean in 8 configurations (unused bits are allowed) |
| Synthesis (Yosys) | 64 bit, 16 KB: 2645 generic cells with 901 flip-flops, plus the memory. Xilinx 7-series: 193 flip-flops, 31 LUT-RAM cells, 4 block RAMs |

## Block diagram
```mermaid
flowchart LR
    AW[AW] --> Q1[AW queue] --> C1[check burst] --> E1[write engine<br/>next address]
    W[W] --> E1
    E1 -->|address, data, strobes| RAM[(memory<br/>1 write port<br/>1 read port)]
    E1 --> Q2[B queue] --> BB[B]
    AR[AR] --> Q3[AR queue] --> C2[check burst] --> E2[read engine<br/>next address]
    E2 -->|address| RAM
    RAM --> Q4[R queue] --> R[R]
    C2 -->|exclusive read: reserve| MON[exclusive<br/>monitor]
    E1 -->|every write: cancel| MON
    MON -->|exclusive write: go or not| E1
```

| File | What it is |
|---|---|
| `rtl/axi4_mem_slave.v` | Top: connects the parts, checks the parameters |
| `rtl/axi_rd_ch.v`, `rtl/axi_wr_ch.v` | Read half and write half, with their formal properties at the end |
| `rtl/axi_burst_next.v` | Address of the next beat |
| `rtl/axi_burst_check.v` | Is this burst legal? May it be exclusive? |
| `rtl/axi_excl_monitor.v` | Who has reserved which bytes |
| `rtl/sdp_ram.v`, `rtl/sync_fifo.v` | Memory in the shape of a block RAM, small queue |

## Bursts in one minute
The master sends **one** address and gets many words (beats). Three fields describe the burst: `AxLEN` = beats - 1, `AxSIZE` = log2 of the bytes in a beat, and `AxBURST`:

| Type | Addresses of 4 beats of 4 bytes, start 0x108 | Used for |
|---|---|---|
| `FIXED` | 108, 108, 108, 108 | FIFO behind one address |
| `INCR` | 108, 10C, 110, 114 | normal memory traffic |
| `WRAP` | 108, 10C, **100, 104** | cache lines: the word the CPU waits for comes first |

- **Unaligned start.** Only the first beat is unaligned. `INCR` from 0x103 with 4 bytes goes 103, 104, 108. The first beat has only 1 useful byte.
- **Narrow transfer.** The beat is smaller than the bus. The bytes move to another lane with each beat: byte address modulo bus width is the lane.
- **4 KB rule.** A burst must stay in its 4 KB block. This is why only the low 12 address bits need a counter here.

## How it works, step by step
1. **Queue.** AR and AW go into small queues, so the master can send the next addresses early. This is what removes the gap between bursts.
2. **Check.** Before a burst starts, `axi_burst_check` tests address, type, length, size and the 4 KB rule. A bad burst still runs with its full length, because AXI can't cancel a burst. It only touches nothing and answers `SLVERR`.
3. **Next address.** `WRAP` needs no comparison and no subtraction. For a wrap size of 16 bytes, the mask is 0xF: the bits under the mask count and roll over, the others stay.
4. **Read with credits.** A block RAM answers one clock later (two with `OUT_REG`) and can't be stopped. When the master lowers `RREADY`, data may already be on the way. So a read starts only if a place in the output queue is reserved for it. The counter of free places is called a **credit counter**.
5. **Write.** Data goes straight into the memory, with a byte enable per strobe. A burst starts only if the B queue has a place for its response.
6. **Response.** B is sent after the last beat is stored. A read that is requested after B always sees the new data.

Reads and writes never wait for each other. AXI gives no order between a read and a write that are open at the same time: the read may return old or new data.

## Exclusive access: a lock without locking the bus
Two CPUs want to add 1 to the same counter. If both read 5 and both write 6, one increment is lost. With exclusive access:

1. The CPU reads with `ARLOCK` = 1. The slave **reserves** these bytes for this ID and answers `EXOKAY`.
2. The CPU computes 5 + 1.
3. It writes with `AWLOCK` = 1. If nobody wrote to these bytes in between, the data is stored and the answer is `EXOKAY`. Otherwise **nothing is stored**, the answer is `OKAY`, and the CPU starts again with step 1.

The bus is free for others all the time. ARM's `LDREX`/`STREX` and RISC-V's `lr`/`sc` can work like this.

Details that matter:
- **Reserve before reading, not after.** Otherwise a write between the read and the reservation is not noticed. One of the injected bugs does exactly this.
- **The decision is made with the first beat of the write** and then holds for the whole burst. Checking each beat again fails, because the first beat cancels its own reservation.
- **Whole words are watched.** A write to another byte of the same bus word also cancels. That is allowed: an exclusive write may fail without a real conflict, but it must never succeed after one.
- **Few places.** If more IDs reserve than there are places (`EX_N`), old ones are given up in turn. The loser just tries again.
- Limits from the specification: at most 128 bytes and 16 beats, a power of two, and aligned to its own size.

## Parameters
| Name | Default | Meaning |
|---|---|---|
| `DATA_W` | 64 | Data bits, 8 to 1024 |
| `ADDR_W`, `ID_W` | 32, 4 | Address and ID bits |
| `MEM_AW` | 14 | Memory of 2^`MEM_AW` bytes, at least 4 KB |
| `Q_AW` | 2 | 2^`Q_AW` waiting bursts in each direction |
| `OUT_REG` | 0 | 1: extra register after the memory. One clock more latency, but a shorter critical path |
| `EX_N` | 2 | Reservations. 0: `AxLOCK` is ignored, all answers are `OKAY` |

Not connected: `AxCACHE`, `AxPROT`, `AxQOS`, `AxREGION`. A simple memory may ignore them.

## Measured speed
`make perf`, 64-bit bus, read / write in percent of one word per clock:

| Beats per burst | 1 burst open | 2 open | 4 open |
|---|---|---|---|
| 1 | 16 / 20 | 33 / 40 | 66 / 80 |
| 4 | 44 / 50 | 88 / 100 | 99 / 100 |
| 16 | 76 / 80 | 99 / 100 | 99 / 100 |
| 64 | 92 / 94 | 99 / 100 | 99 / 100 |
| 256 | 98 / 98 | 99 / 100 | 99 / 100 |

- With one open burst, the master waits for the answer before it sends the next address. By hand for writes: 4 words need 4 clocks + 4 clocks of waiting = 50%.
- **Two open bursts of 4 beats are better than one burst of 16.** The slave needs no change for this, only the master must send early.
- 4 single beats are not enough to fill the bus: about 6 would be needed. The reads show 99% and not 100% because the first latency is counted.

## Test plan
The reference model works on single bytes. It uses the closed formula of the specification (start + n x size), not "last address + size" as in the RTL.

**How do you check a read that races with a write?** Old and new data are both correct, so a simple copy of the memory would give false errors. Here every byte has a *history* of values with times. A read may return a value only if it can have been in the memory between the AR and the R handshake. This happened for 176,682 beats.

| Test | What it proves |
|---|---|
| Shapes | Every size and type, many start offsets, 7 lengths, every start of every wrap, last byte of the memory |
| Refused bursts | 14 kinds, each followed by a good burst. `WLAST` missing, too early, or both |
| Exclusive | All legal shapes, each byte written by others, neighbours, wrong address, length or size, too many readers |
| Speed | Exact number of clocks for 40 bursts in a row, both directions together |
| Stuck partner | Each channel frozen in turn: the other direction goes on, nothing is lost |
| Random | Up to 12 open bursts in each direction, 5 traffic styles, exclusive masters in between |
| Atomic counter | Up to 4 masters add 1 to the same counter. The end value must be the number of `EXOKAY` answers |
| Reset | At a random moment in traffic, 6 times. No reservation survives |
| Always on | Stable signals while `VALID` waits, order, IDs, `RLAST`, whole memory compared after each run |
| No shortcut | All inputs are shaken in the middle of a clock and no output may move. AXI forbids logic from input to output |

In the default configuration the counter got 558 tries, 202 were `EXOKAY`, and the counter went up by exactly 202.

The test **fails** if a hard case never happened, for example a full response queue.

### What the proofs say
- **Burst addresses.** For every legal start, length, size, type and beat, the next address in the RTL is the one from the specification. And `axi_burst_check` accepts exactly the legal bursts. Z3 needs about a second for this; simulation could never try them all.
- **Exclusive monitor.** The solver picks any ID and any traffic. The monitor never says yes after somebody wrote to the reserved bytes.
- **Queues.** Free places + beats on the way + filled places is always 4, so nothing can overflow.

One injected bug, an address that stays unaligned after the first beat, **can't be seen in simulation**: the wrong byte address is still inside the right bus word, and the memory only uses the word. The proof finds it. So "the test did not catch it" can also mean that the bug is harmless here. You have to find out which one it is.

## Waveform
32-bit bus. The words at 0x100, 0x104, 0x108... contain A0, A4, A8...
- **WRAP read** from 0x108: A8, AC, then back to A0, A4.
- **Exclusive reads** of 0x110 by ID 1 and ID 2: both get B0 with `rresp` = 1 (`EXOKAY`), and `reserved` goes to 3 (two places used).
- **Exclusive writes:** ID 2 is first and gets `bresp` = 1. In the same clock both reservations disappear. ID 1 gets `bresp` = 0: too late, not stored.
- The last read returns B2, the value of ID 2.

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # 8 configurations, about 4 minutes
make quick     # only the default one, 10 seconds
make lint
make synth     # control logic in generic cells
make fpga      # everything in Xilinx cells
make perf      # speed table
make bugs      # 47 injected bugs, about 5 minutes
make formal    # needs: pip install z3-solver
make cocotb    # needs: pip install cocotb cocotbext-axi
```

## Interview questions
1. **How many bytes does a burst move?** (`AxLEN` + 1) x 2^`AxSIZE`, less for an unaligned start. The most is 256 x 128 bytes on paper, but the 4 KB rule cuts it to 4096.
2. **Why does WRAP exist?** On a cache miss the CPU waits for one word of the line. WRAP brings this word first and the rest of the line after it.
3. **Calculate the addresses: WRAP, start 0x34, size 4 bytes, 4 beats.** The block is 16 bytes, from 0x30 to 0x3F. So 34, 38, 3C, 30.
4. **Why the 4 KB rule?** Slaves are mapped in blocks of at least 4 KB. A burst has one address and goes to one slave, so it must not reach the next one.
5. **Narrow transfer: 32-bit beats on a 64-bit bus, start 0x4. Which lanes?** 7:4, then 3:0, then 7:4 and so on.
6. **What is the difference between a narrow and an unaligned transfer?** Narrow: `AxSIZE` is smaller than the bus. Unaligned: the start address is not a multiple of the beat size. Both can happen together.
7. **The memory needs one clock to answer and `RREADY` falls. What now?** The word that is already on its way needs a place. Reserve it before the read (credits), or use a skid buffer.
8. **Which responses exist?** `OKAY`, `EXOKAY`, `SLVERR` (the slave was reached but has a problem), and `DECERR` (the interconnect found no slave at this address).
9. **How does a write burst report an error of one beat?** There is only one B for the whole burst, so one error marks all of it. Reads have a response for each beat.
10. **Exclusive access or a locked bus?** AXI3 could lock the bus and stop everybody else. AXI4 removed that. Exclusive access stops nobody, but the master must be ready to try again.
11. **May an exclusive write fail without a reason?** Yes, for example if the slave gave up the reservation. Software always has a loop. It must never succeed after somebody else has written.
12. **What does `OKAY` for an exclusive read mean?** The slave does not support exclusive access here. Software must not use it for locks.
13. **Is there an order between reads and writes?** No. If a read must see a write, the master waits for B first. Bursts with the same ID in the same direction stay in order.
14. **What can a slave do with IDs?** Send answers with different IDs in another order, for example a fast one before a slow one. This memory has the same latency for all, so it keeps the order and only returns the ID.
15. **How would you verify an AXI slave?** Independent drivers for all five channels, a byte model that accepts races, a protocol checker, illegal bursts, backpressure, reset in traffic, and coverage for type x size x length.

## Extensions to try
Read answers out of order with two memory banks, an ECC code on each word (see the [SECDED memory](../hamming-secded-ecc-memory)), one shared memory port with an arbiter to save area, a second AXI port, or the atomic operations of AXI5 (`AWATOP`), which add in the memory itself.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
