# AXI Stream DMA Engine (Verilog)

A processor that copies data itself spends all its time on loads and stores. A **DMA engine** (direct memory access) does the copying. Software only says "take these bytes from this address", and gets an interrupt at the end. This one connects an AXI4 memory with AXI4-Streams, the usual way to feed an accelerator, a network port or a camera.

| Item | Value |
|---|---|
| Channels | MM2S (memory to stream) and S2MM (stream to memory), working at the same time |
| Control | AXI4-Lite registers, command and completion queues, 2 interrupts |
| Transfers | Any start address, any packet length, just under 16 MB each |
| Adjustable | Bus width, burst length, buffer size, open bursts, queue depth |
| Speed | One word per clock, also for unaligned addresses (measured below) |
| Simulation | **38,135,586 checks, 0 errors**, 8 configurations, 32 to 256 bits |
| Second opinion | 2,400 transfers against the AXI models of [cocotbext-axi](https://github.com/alexforencich/cocotbext-axi), all correct |
| Formal proof | The read buffer can never overflow, no read burst crosses 4 KB (4 configurations) |
| Bug injection | 34 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 8 configurations (unused bits and open pins are allowed) |
| Synthesis (Yosys) | Xilinx 7-series cells: 855 flip-flops, buffers in 94 LUT-RAM cells |

The memory comparisons count one check for each byte, which is why the number of checks is so high.

## Block diagram
```mermaid
flowchart LR
    CPU[CPU] <-->|AXI4-Lite| R[dma_regs<br/>command queues<br/>completion queues]
    R -->|command| A
    R -->|command| W
    subgraph MM2S[dma_mm2s]
      A[address<br/>generator] -.->|reserves space| F1[(read buffer)]
      F1 --> AL1[realigner]
    end
    subgraph S2MM[dma_s2mm]
      W[realigner] --> F2[(write buffer)]
      W -->|finished bursts| Q[burst queue]
    end
    A -->|AR| MEM[(AXI4 memory)]
    MEM -->|R| F1
    AL1 --> SO[stream out]
    SI[stream in] --> W
    F2 -->|W| MEM
    Q -->|AW| MEM
    MEM -->|B| C[completion]
    C --> R
```

| File | What it is |
|---|---|
| `rtl/axi_dma.v` | Top: connects the parts, checks the parameters |
| `rtl/dma_regs.v` | Registers, queues, interrupts |
| `rtl/dma_mm2s.v` | Memory to stream, with the formal properties at the end |
| `rtl/dma_s2mm.v` | Stream to memory |
| `rtl/sync_fifo.v` | Small FIFO, used 10 times |

## AXI in one minute
AXI has five independent channels: **AR** (read address), **R** (read data), **AW** (write address), **W** (write data), **B** (write response). Data moves on a channel when `valid` and `ready` are both 1. One address asks for a **burst** of up to 256 words.

Rules that shape this design:
- Once `valid` is 1, it must stay 1, with the same data, until `ready` comes.
- A burst must not cross a **4 KB** boundary, because the next 4 KB may belong to another slave.
- A burst can't be cancelled. Whatever was requested must be taken.

AXI-Stream has only one channel. `tlast` marks the end of a packet and `tkeep` marks the bytes that exist.

## How it works, step by step

### Memory to stream
1. **Cut into bursts.** Every burst ends at a multiple of `MAX_BURST` words. Since 4096 is a multiple of that size, the 4 KB rule is kept *without ever looking at it*. The price is at most one extra burst per transfer.
2. **Reserve space first.** A burst is requested only if the buffer has room for all of it, counting words that are still on the way. So `rready` can stay 1 for ever, and a slow stream never blocks the memory bus for others.
3. **Keep several bursts open.** The next request goes out while the memory still works on the last one. This hides the latency.
4. **Realign.** With start address 0x...3, the first stream word needs bytes from two memory words. The realigner keeps the previous word and shifts the pair.
5. **Complete** when the stream has taken the last beat.

### Stream to memory
1. **Realign** in the other direction. Bytes that spill over into the next word are kept. After the last beat they may need one extra word.
2. **Collect a whole burst, then request it.** The length of a packet is unknown until `tlast` arrives. Requesting early would mean guessing, and a slow stream would then block the write bus.
3. **Finish** at `tlast` or when the memory buffer is full. In the second case the rest of the packet goes to the buffer of the next command.
4. **Complete only after the last B response.** Earlier the data may still be on its way, and software would read old bytes.

### Queues instead of one start bit
Software may queue several commands (4 by default) and gets one completion for each. The next transfer starts without waiting for software. A command keeps its place until its completion has been *read*, so the completion queue can never overflow.

## Registers
| Offset | Name | Bits |
|---|---|---|
| 0x00 | CTRL | 0 run, 1 interrupt on completion, 2 interrupt on error, 11:8 completions to collect before the interrupt |
| 0x04 | STATUS | 0 idle, 1 bus quiet, 2 completion waiting, 3 command refused, 4 transfer error, 12:8 free places, 20:16 completions waiting. Write 1 to clear bits 3 and 4 |
| 0x08 | ADDR | Byte address |
| 0x0C | LEN | 23:0 bytes, 31 end of packet (MM2S). **Writing it starts the command** |
| 0x10 | CPL | Reading takes one completion: 23:0 bytes, 24 valid, 25 end of packet, 26 bus error, 27 bad `tkeep`, 28 `tuser` |

These are for MM2S. Add 0x20 for S2MM. CONFIG is at 0x40.

Copy memory to memory, with the stream output connected to the stream input:
```c
dma[0x20/4] = 1;  dma[0x00/4] = 1;                      // run both channels
dma[0x28/4] = dst;  dma[0x2C/4] = (n + W-1) / W * W;    // buffer: whole words of W bytes
dma[0x08/4] = src;  dma[0x0C/4] = n | 1u << 31;         // the packet
while (!((c = dma[0x30/4]) & 1 << 24)) ;                // wait for the completion
if (c & (1 << 26 | 1 << 28)) error();                   // write or read went wrong
```

What it refuses (STATUS bit 3, nothing else happens): length 0, a full queue, a transfer past the last address, an S2MM buffer that isn't a whole number of words, and an MM2S piece *inside* a packet that isn't a whole number of words.

**Errors.** If the memory reports an error, the transfer still runs to its end, because AXI can't cancel it. The completion says that it failed. For MM2S, `tuser` is also 1 at `tlast`, so the receiver can drop the packet.

**Stopping.** With `run` = 0 no new burst starts. Bursts that are already open finish, and then "bus quiet" becomes 1. The transfer continues later when `run` is 1 again.

## Measured speed
`make perf`, 64-bit bus, percent of one word per clock, MM2S / S2MM. Latency is the time from the request to the first word (or from the last word to the response).

| Burst | Open bursts | Latency 2 | Latency 20 | Latency 50 | Latency 100 |
|---|---|---|---|---|---|
| 16 | 1 | 80 / 80 | 42 / 42 | 24 / 24 | 14 / 14 |
| 16 | 2 | 100 / 100 | 84 / 84 | 47 / 47 | 27 / 27 |
| 16 | 4 | 100 / 100 | 100 / 99 | 94 / 93 | 55 / 54 |
| 16 | 8 | 100 / 100 | 100 / 99 | 100 / 98 | 100 / 97 |
| 64 | 1 | 94 / 93 | 75 / 74 | 56 / 55 | 39 / 38 |
| 64 | 2 | 100 / 98 | 100 / 98 | 100 / 97 | 77 / 75 |
| 4 | 8 | 100 / 100 | 100 / 99 | 57 / 57 | 30 / 30 |

- **One open burst pays the full latency each time.** By hand: 16 words per 16 + 4 + latency clocks gives 40% at latency 20. The simulation says 42%.
- **You need open words >= latency.** The bus must be kept busy while the first answer is on its way. At latency 100, 4 x 16 = 64 words are not enough (55%), 8 x 16 = 128 words are (100%).
- **Longer bursts or more bursts?** 1 x 64 words is worse than 4 x 16 words, although both ask for 64 words. A single burst leaves nothing open while the next request travels.

Short packets, 8 commands in the queue, latency 20:

| Bytes | Aligned | Address 3 bytes further |
|---|---|---|
| 8 | 30 / 16 | 26 / 14 |
| 64 | 100 / 68 | 90 / 62 |
| 65 | 90 / 63 | 82 / 63 |
| 256 | 100 / 87 | 97 / 85 |
| 1500 | 100 / 97 | 99 / 97 |
| 4000 | 100 / 99 | 100 / 99 |

The percentages count bytes, so a half-empty last beat costs a little too (65 bytes need 9 beats). An unaligned MM2S packet costs one more clock, because the realigner first loads one word without any output. The S2MM numbers include the wait for the last response, which weighs more on short packets. The 8-byte rows show the limit of 4 open bursts: each packet needs a burst of its own, for a single word.

## Test plan
The reference model works on single bytes and has no words, shifts or bursts in it. The bus checker is a separate module that knows only the AXI rules. The memory model stores write data as late as allowed, when it sends the response, so a completion that comes too early is caught.

| Test | What it proves |
|---|---|
| Registers | Reset values, all 128 addresses, AW and W in any order, partial writes refused |
| Alignment | Every start offset with every length up to 3 words, both directions, also packets of 0 bytes |
| 4 KB edges | Every position around the boundary, the last bytes of the address space |
| Refused commands | 9 kinds, no effect on the bus. Unread completions keep their places |
| Interrupts | Exactly after the chosen number of completions |
| Errors | The word before and after the bad one, first, middle and last burst, packets made of three pieces |
| Pause | Stop in the middle, bus becomes quiet, continue |
| Stuck partners | Each channel frozen in turn, nothing is lost, the read bus stays free |
| Full speed | Exact number of clocks: no gap between beats or between transfers |
| Copy | Memory to memory through both channels, a read error travels along |
| Random | Both channels at once, 7 traffic types, error regions, illegal `tkeep` |
| Reset | At a random moment in traffic, 6 times |
| Always on | Stable signals, burst rules, `wlast`, open bursts, no gap in write data, number of bursts and written bytes |

The test **fails** if a hard case never happened, for example write data that arrives before its address.

### What the proof says
Simulation tries many memories, a proof covers *all* of them. `make formal` shows by induction that `used` = words in the buffer + words on the way, and that it never exceeds the buffer size. The first attempt failed after 4 clocks: with a command of length 0, the burst length becomes 0 - 1 = 255. The registers refuse such a command, so the design was right, but the proof made this hidden **assumption** visible. It is now written down in the code.

The proof covers the request side of MM2S. S2MM is checked by simulation only.

### Why a second testbench?
I wrote both the design and the testbench. If I misunderstand AXI, both are wrong in the same way and everything passes. `make cocotb` uses models from somebody else.

## Waveform
Copy of 22 bytes from 0x0FF6 to 0x8001 (32 bits, bursts of 4). Each memory byte holds the low part of its own address, so you can follow every byte:
- Two reads: 0x0FF4 with 3 words up to the 4 KB edge, then 0x1000 with 3 words.
- `rdata` starts with F4, F5, which weren't asked for. `tdata` starts with F6: realigned. The last beat has `tkeep` = 3, only 2 bytes.
- `wstrb` = E: address 0x8000 is not written. The data is shifted by one byte again. The last word shows X, because its fourth byte is unused.
- `awvalid` rises one clock after the first 4 words are complete, and `wvalid` then has no gap.
- `irq_s2mm` comes after the *second* `bvalid`.

![waveform](docs/waveform.png)

## Good to know on real hardware
- The buffers use memory with an unregistered read, which becomes LUT-RAM on an FPGA. Large buffers should use block RAM, which needs an output register.
- The shifters get large on wide buses. For high clock rates add a pipeline register before them.
- The DMA works on memory, not on the caches. Software must clean the cache before MM2S and invalidate it for S2MM, or the bus must be coherent.

## Run it
```bash
make sim       # 8 configurations, some minutes
make quick     # only the default one
make lint
make synth     # generic cells, buffers as flip-flops
make fpga      # Xilinx cells
make perf      # the speed tables
make bugs      # 34 injected bugs
make formal    # needs: pip install z3-solver
make cocotb    # needs: pip install cocotb cocotbext-axi
```

## Interview questions
1. **What does a DMA do, and when is it not worth it?** It moves data without the CPU. For a few bytes, writing the registers and taking the interrupt costs more than the copy.
2. **Why must a burst not cross 4 KB?** Slaves are mapped in blocks of at least 4 KB. A burst has one address, so it is sent to one slave only. This DMA ends each burst at a multiple of the burst size, which divides 4096.
3. **What are outstanding transactions good for?** They hide latency. Open words must be at least the latency in clocks times words per clock (bandwidth-delay product).
4. **Why reserve buffer space before the read request?** Requested data must be accepted. Without space, `rready` goes low and blocks the bus for other masters. It can even deadlock.
5. **Why does S2MM wait for a whole burst?** The packet length is unknown, and a slow stream would hold the write channel. The cost is latency: one burst has to be collected first.
6. **When is a write finished?** At the B response, not at `wlast`.
7. **How can you start at an odd address?** Read whole words and shift pairs of them. For writes, use `wstrb` so that the neighbouring bytes stay untouched.
8. **May W data come before AW?** Yes, in AXI4 the channels are independent, and a slave must cope with it. A master must not wait for `awready` before it raises `wvalid`: the slave is allowed to wait for the data first, and then both would wait for ever.
9. **How do you stop a DMA safely?** Stop new bursts, let the open ones finish, wait until the bus is quiet, then reset. Resetting in the middle of a burst can hang the interconnect.
10. **Interrupt for each packet?** At high rates that overloads the CPU. Collect several completions for each interrupt. A real design also has a timeout, so that the last packets don't wait for ever.
11. **What is scatter-gather?** A list of buffers in memory that the DMA reads by itself. Here software writes the list into the queue: several pieces can form one packet, and one packet can fill several buffers.
12. **How would you verify a DMA?** Byte-level reference model, comparison of the *whole* memory to find stray writes, protocol checker, random stalls on every channel, errors, and reset in traffic.

## Extensions to try
Read descriptors from memory (real scatter-gather), a timeout for collected interrupts, an abort command that throws away a transfer, 2D transfers with a line stride for images, or more than one stream with `tdest`.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
