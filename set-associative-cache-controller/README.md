# Set-Associative Cache Controller (Verilog)

A write-back, write-allocate data cache that sits between a CPU and main memory. The number of ways, the number of sets, the line size and the replacement policy are parameters, so the same RTL gives a direct-mapped cache or an 8-way cache.

| Item | Value |
|---|---|
| Default size | 1 KB: 4 ways x 16 sets x 4 words (16-byte lines) |
| Policies | True LRU or tree pseudo-LRU; write-back with one dirty bit per line |
| Hit | Answer 1 clock after the request, **one hit per clock** (200 hits in 201 clocks, measured) |
| Miss (memory without wait states) | 8 clocks clean, 13 clocks dirty |
| Verification | 7 configurations, 227,741 requests, **739,590 checks, 0 errors** ([sim.log](sim/sim.log)) |
| Bug injection | 18 deliberate bugs, all caught ([bugs.log](sim/bugs.log)) |
| Lint | Verilator `-Wall`: clean for 4 parameter sets |
| Synthesis (Yosys) | About 2,960 generic cells, 368 flip-flops, plus 8 RAM macros |

## Cache in one minute
Main memory is slow. A cache keeps copies of recently used memory in a small fast RAM, in blocks called **lines**. An address is cut into fields:

```
 31                    8 7        4 3      2 1    0
+-----------------------+----------+--------+------+
|          tag          |   set    |  word  | byte |     default configuration
+-----------------------+----------+--------+------+
```

- The **set** bits choose one row. The line may be in any of the 4 **ways** of that row.
- The **tag** says which memory line is stored there. All 4 tags are compared at once.
- **Valid** means the way holds something. **Dirty** means it is newer than main memory.
- **Hit**: a valid way has the right tag. **Miss**: none has, so a line must be fetched, and an old one (the **victim**) may have to leave.

## Block diagram
```mermaid
flowchart LR
    CPU -->|"request"| S1[Stage 1 registers]
    CPU -->|"set, word"| TAG[(Tag RAM<br/>x WAYS)]
    CPU -->|"set, word"| DAT[(Data RAM<br/>x WAYS)]
    S1 --> CMP{Compare tags<br/>+ valid bits}
    TAG --> CMP
    CMP -->|way| MUX[Way mux]
    DAT --> MUX
    FWD[Forwarding register] --> MUX
    MUX -->|"read data"| CPU
    CMP -->|miss| FSM[Miss and flush FSM]
    LRU[LRU or pseudo-LRU<br/>+ valid, dirty bits] -->|victim| FSM
    CMP -->|hit way| LRU
    DAT -->|"dirty line"| MEM[(Main memory)]
    FSM --> MEM
    MEM -->|"new line"| DAT
```

| File | Job |
|---|---|
| `rtl/cache_controller.v` | Pipeline, hit logic, forwarding, miss and flush FSM |
| `rtl/repl_lru.v` | True LRU: one bit for each pair of ways |
| `rtl/repl_plru.v` | Tree pseudo-LRU: WAYS-1 bits |
| `rtl/cache_ram.v` | Synchronous RAM with byte enables; swap it for a macro |

## How it works, step by step

### A hit
1. **Clock 0.** The request is accepted. The set and word go to all tag and data RAMs, and the request is stored in stage 1.
2. **Clock 1.** The RAM outputs are ready. All tags are compared, the matching way is selected, and the answer goes out. For a write, the data RAM is updated at the end of this clock.
3. In the same clock 1, the next request can be accepted. That is why hits run at one per clock.

### The hazard: a read right behind a write
The write reaches the data RAM at the *end* of clock 1. The next request reads the RAM at that same clock edge, so it cannot see the new bytes. A small register remembers the written bytes, their byte enables and their **way**, and merges them into the read data one clock later.

The way matters. Two addresses with the same set and word but different tags sit in different ways, and the bytes must only go to the right one.

RAM macros give no firm promise about reading and writing one address at the same time. In simulation the RAM model returns `X` in that case, so the tests fail if the forwarding ever misses a byte.

### A miss
```mermaid
stateDiagram-v2
    RUN --> WB_CMD: miss, victim is dirty
    RUN --> RF_CMD: miss, victim is clean or empty
    WB_CMD --> WB_DATA: command taken
    WB_DATA --> RF_CMD: last word written
    RF_CMD --> RF_DATA: command taken
    RF_DATA --> REPLAY: last word received
    REPLAY --> RUN: look up again, now a hit
    RUN --> FL_READ: flush_req
    FL_READ --> FL_CHECK
    FL_CHECK --> WB_CMD: dirty line
    WB_DATA --> FL_CHECK: during a flush
    FL_CHECK --> FL_READ: next set
    FL_CHECK --> FL_DONE: all sets done
    FL_DONE --> RUN
```

1. Pick the victim: an empty way if there is one, otherwise the choice of the replacement policy.
2. If the victim is dirty, write it back. Its address is built from the **old** tag, not from the tag of the new request.
3. Read the new line and store it. The tag and valid bit are written only with the last word.
4. **Replay**: read the RAMs again and treat the waiting request as a normal hit. A write miss needs no special merge logic, because the replay does the write.

This is a *blocking* cache: the CPU waits until the miss is finished.

### The write-back address runs ahead
The RAM answers one clock after it gets an address. To send one word per clock, the read address must already be at the *next* word, and it may move only when memory takes the current one (`mem_wready`). If it moves without looking at ready, the data changes under a waiting memory. This is one of the injected bugs.

### Replacement
- **True LRU** stores the exact order of use: for each pair of ways, a bit says which one is newer. The victim is the way that loses every comparison.
- **Tree pseudo-LRU** stores one bit per tree node, pointing to the half used less recently. Follow the bits from the root to find the victim.

| Ways | True LRU bits per set | Pseudo-LRU bits per set |
|---|---|---|
| 2 | 1 | 1 |
| 4 | 6 | 3 |
| 8 | 28 | 7 |

### Flush
Before another device (a DMA engine, for example) reads memory, the dirty lines must be written back. `flush_req` walks over every set and way, writes back what is dirty, then clears all valid bits.

## Measured results
The first five configurations all hold 1 KB, so their hit rates can be compared. The numbers come from `sim/sim.log`.

| Ways x sets x words, policy | Clean / dirty miss (clocks) | WAYS+1 lines in a loop | `C[i] = A[i] + B[i]` | Local random |
|---|---|---|---|---|
| 1 x 64 x 4, direct mapped | 8 / 13 | 0.0% | **0.0%** | 72.8% |
| 2 x 32 x 4, LRU | 8 / 13 | 0.0% | **0.0%** | 74.1% |
| 4 x 16 x 4, LRU | 8 / 13 | 0.0% | **93.7%** | 74.5% |
| 4 x 16 x 4, pseudo-LRU | 8 / 13 | 0.1% | 93.7% | 74.0% |
| 8 x 8 x 4, pseudo-LRU | 8 / 13 | 0.4% | 93.7% | 73.8% |
| 2 x 8 x 8, 512 bytes | 12 / 21 | 0.0% | 0.0% | 43.6% |
| 8 x 4 x 2, LRU, 256 bytes | 6 / 9 | 0.0% | 50.0% | 23.2% |

What to learn from it:
- **Associativity removes conflict misses.** The three arrays are 1 KB apart, so `A[i]`, `B[i]` and `C[i]` always fall into the same set. With 1 or 2 ways they push each other out on every access. With 4 ways all three fit, and the *same 1 KB* goes from 0% to 93.7%.
- **LRU has a worst case.** Looping over one line more than the set can hold always throws out the line that is needed next.
- **Pseudo-LRU is nearly as good.** Here it loses 0.5 points at 4 ways. With 8 ways and 16 sets, Yosys counts 514 flip-flops for it and 850 for true LRU.
- **Miss cost** is LINE_WORDS + 4 clocks clean and 2 x LINE_WORDS + 5 dirty, if memory never waits. Real memory adds its own delay.

These are small synthetic patterns, not a processor benchmark.

## Waveform
One dirty miss in the 4-way cache. The request for `0x410` misses. State 1 and 2: the victim `0x010` is written back (`A0` is the value written earlier). State 3 and 4: line `0x410` is read. State 5: replay. State 0: the answer.

![waveform](docs/waveform.png)

## Test plan
The reference model has two parts. The first is a plain memory with **no cache**: every read must return its value. The second predicts hit or miss, the victim, and the exact order of memory commands. It works differently from the RTL (time stamps instead of pair bits), so the same mistake is unlikely in both.

| Test | What it proves |
|---|---|
| T1 | Exact latency of a hit, a clean miss and a dirty miss |
| T2 | All 16 byte-strobe patterns with a read in the next clock; same set and word in another way |
| T3 | Replacement order after random touches; a write with no strobes does not make a line dirty |
| T4 | Flush directly behind a request; memory then equals the program's view; next access misses |
| T5 | 200 back-to-back hits in 201 clocks |
| T6 | 20,000 random requests with memory stalls of 0, 10, 30, 50 and 80%, plus random flushes |
| T7 | 60 resets at random moments, usually in the middle of a miss |
| T8 | Hit rates of three access patterns |

The memory model also checks the bus: commands and data stay stable until ready, addresses are line aligned, and `mem_wlast` is on the right word. Read data is `X` whenever `mem_rvalid` is low.

Finally, the test fails if a corner was never reached: forwarding, stalled write-backs, clean victims, a hit and an eviction in every way.

**Why check hits and commands, not only data?** A cache with a broken LRU still returns correct data. It is only slow. Comparing data alone cannot find that bug.

### The same rules as SystemVerilog assertions
Icarus does not support concurrent assertions, so the checks above are plain Verilog. In SVA they would be:

```systemverilog
// a line can never be in two ways at once
assert property (@(posedge clk) disable iff (!rst_n)
    cpu_resp_valid |-> $onehot(hit_1h));
// write data holds until memory takes it
assert property (@(posedge clk) disable iff (!rst_n)
    mem_wvalid && !mem_wready |=> mem_wvalid && $stable(mem_wdata));
```

These two are examples and were not run.

## Run it
```bash
make sim      # all tests, about 1.5 minutes
make bugs     # plant 18 bugs and check that each is caught
make lint
make synth
make png      # redraw the waveform (after make sim)
```

Synthesis keeps the RAMs as black boxes, because on a chip they are SRAM macros. The reported cells are the controller only.

## Limits
- Blocking: one miss at a time, and no hits while it is being served.
- The CPU cannot stall a response, and a request cannot be cancelled.
- Accesses are aligned 32-bit words with byte strobes. There is no uncached region and no memory error signal.
- `cpu_req_ready` depends on the tag comparison in the same clock. This gives one hit per clock but is likely to be the critical path.
- Reset empties the cache without writing back. Dirty data is lost, so flush first.
- Checked by simulation and generic synthesis. It has not been run on an FPGA or through timing analysis.

## Interview questions
1. **Write-back or write-through?** Write-through sends every store to memory: simple, but heavy traffic. Write-back stores only in the cache and writes the line when it leaves: less traffic, but it needs dirty bits and a write-back step.
2. **What is write-allocate?** On a write miss, the line is fetched first and then written. It pairs well with write-back, because later writes to that line will hit.
3. **Name the three Cs.** *Compulsory*: first access ever. *Capacity*: the cache is too small. *Conflict*: too many lines compete for one set. Only the last one is fixed by more ways.
4. **Work out the fields for a 32 KB, 4-way cache with 64-byte lines and 32-bit addresses.** Sets = 32768 / (4 x 64) = 128. Offset 6 bits, index 7 bits, tag 32 - 13 = 19 bits.
5. **Compute AMAT for a 1-clock hit, 5% miss rate and 20-clock penalty.** 1 + 0.05 x 20 = 2 clocks.
6. **Why keep valid bits in flip-flops and tags in RAM?** Reset must clear all valid bits at once, and a RAM cannot do that. Tags do not matter while valid is 0.
7. **Why write the tag and valid bit last during a refill?** So a line that is only partly loaded can never look valid. This matters even more in a non-blocking cache, where other requests look at the set during the refill.
8. **How many bits does true LRU need?** At least log2(N!) rounded up: 5 bits for 4 ways. The pair-bit method uses N(N-1)/2 = 6, with much simpler logic. Tree pseudo-LRU uses N-1 = 3.
9. **Why read the tag and data RAMs in parallel?** It saves a clock but reads every way and uses only one. L2 caches often read tags first, then one data way, to save power.
10. **What is a non-blocking cache?** It continues to serve hits during a miss. Open misses are tracked in MSHRs (miss status holding registers).
11. **How could you make a dirty miss faster?** Copy the victim into a write buffer, fetch the new line first and write the old one later. Later reads must then check the buffer too.

## Extensions to try
- Critical word first: fetch the requested word first and answer early.
- A victim write buffer, or a small victim cache.
- An AXI4 burst master on the memory port.
- Connect it to the [RV32I pipeline](../riscv-rv32i-5stage-pipeline), which must then learn to stall on a miss.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
