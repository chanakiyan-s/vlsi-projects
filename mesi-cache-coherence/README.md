# MESI Cache Coherence: Snooping Caches for N Cores (Verilog)

Each core has its own cache, so the same memory line can be in several caches at once. When one core writes, the other copies are suddenly wrong. This design keeps all caches coherent: private write-back caches, a snooping bus, and the MESI protocol. One parameter switches to MSI or MOESI, so you can measure what each extra state is good for.

| Item | Value |
|---|---|
| Default size | 4 cores, each with a direct-mapped cache of 8 lines x 16 bytes |
| Parameters | cores, sets, words per line, word width, address width, protocol (MSI, MESI, MOESI) |
| Core operations | load, store with byte strobes, atomic fetch-and-add, atomic swap |
| Latency without waiting (measured) | hit 1 clock, upgrade 3, line from another cache 4, from memory 6, dirty miss 8 |
| Verification | 9 configurations, 2 to 8 cores, **1,658,713 memory operations, 66,797,930 checks, 0 errors** ([sim.log](sim/sim.log)) |
| Formal proof | coherence, no livelock and fair arbitration for 8 small configurations, no time limit (Yosys + Z3, [formal.log](sim/formal.log)) |
| Bug injection | 40 deliberate bugs, all caught ([bugs.log](sim/bugs.log)) |
| Lint | Verilator `-Wall` (only `DECLFILENAME` off): clean for all 9 configurations |
| Synthesis (Yosys) | 28,704 generic cells, 5,451 of them flip-flops (4,896 are cache data and tags) |

## The problem in one minute
1. Core 0 and core 1 both load `X = 5`. Both caches now hold 5.
2. Core 0 stores `X = 6` in its own cache.
3. Core 1 loads `X` again and hits in its own cache: 5. **Wrong, for as long as the line stays there.**

A coherent system follows two rules:
- **Single writer or many readers.** A line is either writable in exactly one cache, or readable in any number of them.
- **Data value.** A load returns the value of the last store.

## The states

| State | Number in RTL | Other caches may have it? | Main memory | May this core write? |
|---|---|---|---|---|
| **I** Invalid | 0 | yes | - | no |
| **S** Shared | 1 | yes | up to date (MSI, MESI) | only after an upgrade |
| **E** Exclusive | 2 | no | up to date | yes, silently |
| **M** Modified | 3 | no | **old** | yes |
| **O** Owned (MOESI only) | 4 | yes, in S | **old** | only after an upgrade |

```mermaid
stateDiagram-v2
    I --> E : load, nobody has it
    I --> S : load, somebody has it
    I --> M : store (BusRdX)
    E --> M : store, no bus access
    S --> M : store (BusUpgr)
    E --> S : other core loads
    M --> S : other core loads, write memory
    S --> I : other core stores
    E --> I : other core stores
    M --> I : other core stores, or eviction
```

## Block diagram
```mermaid
flowchart TB
    C0[Core 0] <--> K0[Cache 0<br/>state, tag, data]
    C1[Core 1] <--> K1[Cache 1]
    CN[Core N-1] <--> KN[Cache N-1]
    K0 & K1 & KN -->|request: RD, RDX, UPGR, WB| B[Snooping bus<br/>round-robin arbiter, one transaction at a time]
    B -->|snoop| K0 & K1 & KN
    K0 & K1 & KN -->|hit? dirty? line| B
    B <-->|one line per transfer| MEM[(Main memory)]
```

| File | Content |
|---|---|
| `rtl/coherent_cache.v` | cache of one core with its snoop port |
| `rtl/snoop_bus.v` | arbiter, bus sequence, choice of the new state |
| `rtl/mesi_system.v` | top level |
| `tb/mesi_env.v` | memory, core programs, two reference models, all tests |
| `tb/tb_mesi.v` | the 9 configurations |
| `formal/fv_mesi.v` | specification and properties for the proof |

## How it works, step by step

### 1. Four bus commands
| Code | Command | Meaning | What the other caches do |
|---|---|---|---|
| 0 | `BusRd` | I want to read | E, M, S go to S. An M owner supplies the data |
| 1 | `BusRdX` | I want to write and don't have the line | go to I. An M owner supplies the data |
| 2 | `BusUpgr` | I have the line in S and want to write | go to I. No data is needed |
| 3 | write-back | my dirty line has to leave | nothing |

### 2. One bus transaction

| Bus state | What happens |
|---|---|
| 0 `IDLE` | the arbiter chooses a core and stores its command |
| 1 `SNOOP` | all other caches look up the address, answer and change their state, in one clock |
| 2, 3 `MEMR`, `WAIT` | read memory, only if no cache is dirty |
| 4 `FILL` | the line goes to the cache that asked, with its new state |
| 5 `MEMW` | write memory: for a write-back, or when a dirty line becomes shared |

### 3. The cache has no state machine
The usual way is a controller with states like "waiting for upgrade". Here the cache only holds the request in a register and asks the same question on every clock: *do I have the permission I need?*

```verilog
wire allowed = match && (!is_wr || st == M || st == E);
assign bus_req = busy && !allowed;
assign bus_cmd = victim ? WB : match ? UPGR : is_wr ? RDX : RD;
```

This is not just shorter. It solves the two famous races:

**Upgrade race.** Two cores share a line and both want to write. Both ask for `BusUpgr`. Core 0 wins, and core 1's copy becomes invalid *while it is still waiting*. If core 1 now did its upgrade, it would get permission to write a line it no longer has. Here `match` goes low and the command turns into `BusRdX` by itself.

**Write-back race.** Core 0 waits to write back a dirty line, and core 1 asks for the same line first. Core 0 supplies the data from its cache, as for any other line. If the line is no longer dirty after that, `victim` goes low and the write-back disappears.

### 4. The one clock where things can go wrong
In the `SNOOP` clock, the bus reads the line from the owner. If the owner's core stores to the same line at the same clock edge, the bus takes the old data and the store is lost. One comparison prevents it: the store waits.

```verilog
wire clash = is_wr && snp_valid && (snp_addr == line_a);
```

Loads don't have to wait. They simply come before the other core's store.

### 5. Why there is no livelock
Could two cores steal a line from each other for ever, and neither ever finishes its store? No. After a fill, the bus needs at least one clock before its next snoop, and the waiting store finishes in exactly that clock. The proof checks this (`a_finish`). Together with round-robin arbitration, each request needs at most two bus transactions of its own, and at most N-1 other transactions come before each of them.

### 6. Atomic operations cost almost nothing
Fetch-and-add must read and write with nobody in between. A cache that has a line in M is the only one that can touch it, so the read and the write in one clock are atomic. There is no need to lock the bus.

### 7. Memory ordering
Each core sends one request at a time and waits for it, and a store finishes only when all other copies are gone. The result is **sequential consistency**, the strictest common model. Real cores put a store buffer between core and cache. This makes them faster, but then a load can overtake an older store, and software needs fences. **Coherence is about one address, consistency is about the order between different addresses.**

## Measurements
All with 4 cores, 8 sets, 16-byte lines, memory without wait states.

### What do E and O save?
| Test | MSI | MESI | MOESI |
|---|---|---|---|
| Load, then store 8 private lines | 16 transactions | **8** | 8 |
| 1 writer, 3 readers, 100 rounds: memory writes | 100 | 100 | **0** |
| Same test: memory reads | 200 | 200 | **0** |
| Same test: clocks | 2,621 | 2,621 | **2,121** |

- **E** helps data that only one core uses, which is most data in most programs. Load and then store costs one transaction instead of two.
- **O** helps data that moves between cores. The dirty line is shared directly, and memory is updated only when the owner evicts it.

### False sharing
Each core increments **its own** counter 200 times. No data is shared at all.

| Counters (MESI) | Clocks | Bus transactions |
|---|---|---|
| all four in one line | **5,005** | 1,400 |
| one line for each | **808** | 2 |

Six times slower, only because of the addresses. Coherence works on lines, not on variables. That is why programmers align data of different threads to a cache line.

### Two spin locks
80 critical sections, 4 cores. The lock is taken with an atomic swap.

| Lock | Bus transactions |
|---|---|
| test-and-set: swap until it works | 1,949 |
| test-and-test-and-set: wait with loads, then swap | **430** |

A swap is a write, even if it writes the same 1 again. So waiting cores keep pulling the line from each other. A core that waits with loads hits in its own cache, and the bus stays free.

But look at the 2-core configuration with a single 1-byte line per cache in [sim.log](sim/sim.log). There both locks need 202 transactions. The lock and the data push each other out of the only line, so nobody can wait inside its own cache.

### More cores
| Cores | Flip-flops | Other cells | Gates on the longest path |
|---|---|---|---|
| 2 | 2,809 | 11,725 | 29 |
| 4 | 5,451 | 23,250 | 29 |
| 8 | 10,733 | 45,997 | 32 |

Area grows in step with the number of cores, and the logic depth hardly changes. The real limit is not visible in this table: **all cores share one bus**, and every transaction disturbs every cache. This is why large chips use a directory instead. (Generic Yosys gates, without wires. Use the numbers only to compare.)

## Waveform
Two cores and one line. States: 0 = I, 1 = S, 2 = E, 3 = M.

![waveform](docs/waveform.png)

1. Core 0 loads. Nobody has the line, so it gets **E** (2).
2. Core 1 loads the same line. In the snoop clock core 0 goes from E to **S**, and core 1 gets S too.
3. At 205 ns both cores do a fetch-and-add. Both ask for command 2, `BusUpgr`.
4. Core 0 wins and gets **M**. At the same edge core 1 loses its copy, and `cmd1` changes from **2 to 1**: the upgrade has become a `BusRdX`.
5. Core 0 reads `10` and writes `11`. Core 1 gets the line directly from core 0 (bus states 1 and 4, no memory), reads `11` and writes `12`. No increment is lost.

## Test plan
| Test | What it proves |
|---|---|
| T1 | Every arc of the state diagram with hand-written expected states, bus commands and memory accesses. All byte strobes. Exact latency |
| T2 | Upgrade race and write-back race, with 0 to 7 clocks between the two cores |
| T3 | Atomic counter: right total, and each core gets different numbers |
| T4 | Litmus tests for memory ordering (see below) |
| T5 | Both spin locks protect a normal, non-atomic counter |
| T6 | False sharing |
| T7 | Private data, and one writer with many readers |
| T8 | Random traffic from all cores to very few lines, with 0 to 75% memory stalls |
| T9 | 40 resets in the middle of random traffic |

### Two reference models
1. **A flat memory without any cache.** Every finished operation is applied to it at once, and every load must return its present value. This is stricter than most software needs, but it is what this design promises.
2. **A protocol table.** It follows the bus and predicts the state and tag of every line, the command of every transaction, and whether memory is read or written.

The second one is important. A cache that never gives E, or writes clean lines back, still returns correct data. It is only slow, so a data check can't find it.

In addition, the test looks into the caches: never a second copy next to E or M, no old data in any valid line, and memory is right whenever no cache is dirty. Seven kinds of rare events (such as "upgrade turned into BusRdX") must have happened, or the test fails.

### Litmus tests
These are small programs that show which reorderings a machine allows. `X` and `Y` start at 0.

| Test | Program | Forbidden here | Seen in 300 runs |
|---|---|---|---|
| Store buffering (SB) | core 0: `X=1; r0=Y`, core 1: `Y=1; r1=X` | `r0=0, r1=0` | 0 times |
| Message passing (MP) | core 0: `X=1; Y=1`, core 1: `r0=Y; r1=X` | `r0=1, r1=0` | 0 times |
| IRIW (4 cores) | two writers, two readers in opposite order | the readers disagree about the order | 0 times |

An x86 processor does show the first one, because of its store buffers.

### Formal proof
Simulation tries many cases, the proof covers all of them. `make formal` uses k-induction. One line address is left open and compared with a specification memory, so the result holds for every line. Proved for 2, 3 and 4 cores with small caches:

1. one writer or many readers, and never two owners
2. every valid copy, and every load, has the value of the specification
3. memory is up to date whenever no cache or bus register holds newer data
4. a line that arrives is used in the next clock (no livelock)
5. at most N-1 other transactions come first (fairness)

The proof needs helper properties about the bus, for example "the line in the bus register is the newest one". Without them, induction starts in states that can never happen. Finding them teaches a lot about why the design works.

To test the proof, four bugs are planted, and it must find each.

### Three bugs that were not bugs
In the first round of bug injection, 3 of 38 bugs were not caught. The reason was not a weak test. These changes have no effect:

| Change | Why it does nothing |
|---|---|
| a write-back also overwrites the tag | the line becomes I, so nobody looks at the tag |
| the bus also snoops the core that asked | the new state is written later in the same clock and wins |
| a victim is dropped before memory has taken it | the bus holds the data and stays locked until memory is done |

They are called *equivalent mutants*. The solver also found no visible difference in the first 16 clocks (2 cores, any inputs). I replaced them with real bugs. **When a planted bug is missed, find out why before you change the test.**

## Run it
```bash
make sim      # all 9 configurations, several minutes
make quick    # only the default one
make lint
make synth
make bugs     # 40 planted bugs
make formal   # needs: pip install z3-solver
make scaling  # 2, 4 and 8 cores
```

## Limits
- One transaction at a time on the bus. Real buses split request and answer, so that many can be open. This needs extra "transient" states, and that is where most real coherence bugs are.
- Direct mapped, one open request per core, no store buffer.
- The arrays are read in the same clock (small register-file style). A large cache would use SRAM and one more clock.
- The reset empties the caches without writing dirty lines back.
- The proof covers small sizes only. The larger ones are covered by simulation.
- Checked with simulation, proof and generic synthesis. No FPGA run and no timing analysis.

## Interview questions
1. **What is cache coherence?** All cores agree on the value of each memory location. Formally: single writer or many readers, and a read returns the last write.
2. **Coherence or consistency?** Coherence is about one address. Consistency defines the order in which accesses to *different* addresses become visible. A coherent machine can still reorder a store and a later load.
3. **What does E add to MSI?** A core that is alone with a clean line can write without a bus access. Here, private data needs half as many transactions.
4. **What does O add to MESI?** A dirty line can be shared without writing memory. One cache stays responsible for the write-back.
5. **BusRdX or BusUpgr?** Both invalidate the other copies. `BusRdX` also brings the data. `BusUpgr` is for a core that already has it in S.
6. **What if a core loses its S copy while its upgrade waits?** The upgrade must become a `BusRdX`. Otherwise the core writes into a line it no longer has.
7. **Who supplies the data if one cache has M?** That cache, because memory is old. In MESI, memory is updated at the same time if the line becomes shared.
8. **What is false sharing, and how do you fix it?** Different variables of different cores in one line. The line moves on every write. Align or pad the data to the line size.
9. **Why does S not tell you that another cache has the line?** The others may have evicted their clean copies silently. S only means "somebody may have it".
10. **Snooping or directory?** Snooping asks everyone, which is simple and fast for a few cores. A directory remembers who has each line and sends messages only to those, so it scales to many cores but needs memory and an extra step.
11. **How do you build an atomic operation?** Get the line in M, then read, change and write before you answer the next snoop.
12. **Why test-and-test-and-set?** Waiting with loads hits in the own cache. Waiting with swaps takes the line away from the others each time.
13. **How would you verify coherence?** Few addresses and many cores, so that collisions are frequent. A flat reference memory, the single-writer rule on every clock, litmus tests, coverage of the races, and a formal proof for a small size.
14. **Why does the L2 cache often include all L1 lines?** An inclusive L2 can answer "nobody above me has it", so most snoops never disturb the L1.

The single-writer rule as SVA, to practise (an example, not run here):
```systemverilog
// if one cache may write the line, no other cache has a valid copy
assert property (@(posedge clk) disable iff (!rst_n)
    (state[i] inside {M, E}) |-> (state[j] == I));   // same line, i != j
```

## Extensions to try
- Add a store buffer and watch the SB litmus test fail. Then add a fence instruction.
- Start the memory read during the snoop, and cancel it if a cache is dirty. How many clocks does a miss save?
- Replace the bus with a directory. The [network-on-chip](../network-on-chip-router) could carry the messages.
- Add load-reserved and store-conditional, and connect two [RISC-V cores](../riscv-rv32i-5stage-pipeline).
- Use [set-associative caches](../set-associative-cache-controller) instead of direct-mapped ones.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
