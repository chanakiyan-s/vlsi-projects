# Out-of-Order RISC-V Core: Tomasulo, Reorder Buffer, Speculation (Verilog)

An RV32IM processor that does not wait. While a division runs for 33 clocks, later instructions that do not need its result are executed, and guessed branches are followed. Still, the registers and the memory always change in program order, so the program sees a normal, simple CPU.

| Item | Value |
|---|---|
| Instruction set | RV32IM, CSR instructions, precise traps, MRET, FENCE.I |
| Width | 1 instruction per clock in dispatch and in commit |
| Window | Reorder buffer 16, stations 4 (integer) + 2 (multiply, divide), load/store queue 8, all parameters |
| Speculation | 64 two-bit counters, 4 rename checkpoints, recovery before the branch commits |
| Memory | Loads pass older stores, take data from them, and answers may return in any order |
| Speed | Up to **2.37x faster in clocks** than the same core with in-order issue (matrix product, 10-clock memory) |
| Test | 10 configurations, 15,328,878 checks against a reference model, **0 errors** ([sim.log](sim/sim.log)) |
| Inside checks | 29,855,842 clocks in which the rename table was rebuilt from scratch and compared |
| Other people's code | 1,000 random programs, same results as the QEMU-based emulator Unicorn ([emulator.log](sim/emulator.log)) |
| Bug injection | 43 deliberate bugs, all caught ([bugs.log](sim/bugs.log)) |
| Lint | Verilator `-Wall` with `DECLFILENAME` and `UNUSEDSIGNAL` off: clean for 4 configurations |
| Synthesis (Yosys) | 49,265 generic cells, of which 5,461 flip-flops |

## The problem
```
lw   x6, 0(x4)       # 6 clocks when memory is slow
div  x7, x1, x2      # 33 clocks
addi x10, x3, 1      # needs neither of them
```
An in-order pipeline lets the `addi` wait whenever something in front of it waits. Three questions must be answered before it may run early:

| Question | Answer |
|---|---|
| Where does each operand come from, if the producer has not finished? | **Tags and reservation stations** (Tomasulo, 1967) |
| Two instructions write the same register in the wrong order. Which value stays? | **Renaming**: every result has its own place |
| What if an older instruction traps, or a branch was guessed wrong? | **Reorder buffer**: results become official only in program order |

## Block diagram
```mermaid
flowchart LR
    F[Fetch<br/>branch history] --> D{Dispatch<br/>in order}
    RAT[(Rename table<br/>+ checkpoints)] <--> D
    RF[(Registers)] --> D
    D --> RSI[Integer<br/>stations x4] --> ALU[ALU, branches<br/>1 clock]
    D --> RSM[Mul/div<br/>stations x2] --> MUL[Multiplier<br/>3 clocks, pipelined]
    RSM --> DIV[Divider<br/>33 clocks]
    D --> LSQ[Load/store<br/>queue x8] <--> MEM[(Data memory)]
    D --> ROB[(Reorder buffer<br/>16 entries)]
    ALU & MUL & DIV & LSQ --> CDB[[Common data bus: tag + value]]
    CDB --> RSI & RSM & LSQ & ROB
    ROB -->|commit, in order| RF
    ROB -->|store may write now| LSQ
    ALU -->|wrong guess: squash younger| F & RAT
```

| File | Job |
|---|---|
| `rtl/ooo_core.v` | Dispatch, bus arbiter, connections. Start reading here |
| `rtl/rename_table.v` | Which reorder buffer entry makes the newest value of each register |
| `rtl/reservation_station.v` | Wait for operands, issue the oldest ready instruction |
| `rtl/reorder_buffer.v` | Program order, commit, traps |
| `rtl/load_store_queue.v` | Memory order, forwarding, squashed loads |
| `rtl/fetch_unit.v`, `decoder.v`, `alu.v`, `mul_unit.v`, `div_unit.v`, `csr_file.v`, `regfile.v` | The usual parts |

## How it works, step by step

### 1. Watch one program
`make trace` prints when each instruction passes each stage. Memory needs 3 clocks here.

```
  Instruction          |Dispatch |   Issue |  Result |  Commit |
  lw   x6, 0(x4)       |       1 |       2 |       7 |       8 |
  div  x7, x1, x2      |       2 |       3 |      36 |      37 |
  add  x8, x6, x6      |       3 |       8 |       8 |      38 |   waits for the load
  addi x6, x0, 1       |       4 |       5 |       5 |      39 |   writes x6 BEFORE the load does
  add  x10, x6, x2     |       5 |       6 |       6 |      40 |   takes the new x6
  mul  x11, x10, x3    |       6 |       7 |      10 |      41 |
  sw   x7, 4(x4)       |       7 |       8 |      37 |      42 |   address early, data late
  lw   x12, 8(x4)      |       8 |       9 |      14 |      43 |   passes the store
  bne  x11, x0, L      |       9 |      11 |      11 |      44 |   guessed wrong
  addi x13, x0, 1      |      10 |       - |       - |       - | squashed
  L: addi x15, x11, 1  |      13 |      15 |      15 |      45 |   done 21 clocks before the div
```
Read the columns: **Dispatch** goes up, **Commit** goes up, **Issue** and **Result** are mixed. That is the whole idea: *in order, out of order, in order*.

### 2. Dispatch and renaming
Each instruction gets the next reorder buffer entry. The entry number is its **tag**. For every source register, dispatch looks in four places:

1. Register not busy in the rename table → read the register file.
2. Busy, but the producer has finished → read the value from the reorder buffer.
3. The result is on the bus in this very clock → take it from there.
4. Not computed yet → store the tag in the station and wait.

If you forget case 3, the instruction waits for a message that has already been sent. It waits forever.

Then the rename table notes: "the newest `rd` comes from my tag". So the two `x6` of the example are different things with different tags. Write-after-write and write-after-read conflicts are gone.

### 3. Issue and the common data bus
Every waiting operand compares its tag with the bus. On a match it takes the value. An ALU result wakes its consumer for the next clock, so a chain of dependent `addi` runs at full speed.

There is one bus, so there is one result per clock. Priority: load, divider, multiplier, ALU. Branches produce no value and do not need the bus.

### 4. Commit
Only the oldest instruction may leave. At commit the value goes to the register file, a store writes memory, and a trap is taken. A trap found early (an illegal instruction, for example) just waits in its entry. If an older branch squashes it, it never happened. This makes traps **precise**.

The busy bit in the rename table is cleared at commit, but **only if the table still holds this tag**. A younger instruction may have renamed the register since.

### 5. A wrong guess
At each branch the rename table is copied into a checkpoint. If the guess was wrong:

1. Copy the checkpoint back.
2. Remove everything younger than the branch: reorder buffer, stations, multiplier, divider, load/store queue.
3. Fetch the right path. It is dispatched 2 clocks after the branch was issued, even if a division in front of the branch is still running.

Three details make this hard, and each is one of the injected bugs:
- **"Younger" is not "larger tag".** Tags wrap around. Compare `tag - head`, the distance from the oldest instruction.
- **Commits must also update the checkpoints.** Otherwise an old copy says "wait for tag 5", while tag 5 now belongs to another instruction.
- **Loads on their way cannot be called back.** The answer will come. The request number stays reserved and is marked dead, so the late answer is dropped.

### 6. Loads and stores
A load may read memory early only if no older store writes the same bytes:

| Older stores in the queue | What the load does |
|---|---|
| An address is still unknown | Waits |
| None overlaps | Reads memory, passes them all |
| The youngest overlapping one has all bytes, and its data | Takes the data from the queue |
| It has only some of the bytes, or its data is late | Waits |

Addresses with bit 31 set are devices. Reading a device can have an effect (a UART removes the byte), so these loads wait until they are the oldest instruction.

## Waveform
The program from step 1. Tag 7 is the load, 8 the division, C the multiplication.

- `cdb_tag` shows results in the order **A, B, 7, 9, C**: not program order.
- **215 to 235 ns:** `u_mul.v3` puts 28h = 40 on the bus. One clock later the branch issues and `kill` rises. The entry number `new_tag` jumps from 1 back to 0.
- **325 ns:** the reorder buffer is full, because the division (tag 8) blocks the commit. Dispatch stops.
- **485 ns:** the division has finished. Now `commit_valid` stays high and one instruction leaves in every clock.

![waveform](docs/waveform.png)

## Measured results
Compiled C programs ([sw/](sw)), instructions per clock (IPC), from [bench.log](sim/bench.log). "In-order" is the same core, but an instruction waits in dispatch until its operands are there. The maximum is 1.

| Program | In-order, memory 1 clock | Out of order | In-order, memory 10 clocks | Out of order | Faster |
|---|---|---|---|---|---|
| Matrix product | 0.68 | 0.97 | 0.39 | 0.92 | **2.37x** |
| `a = b + 3c` | 0.88 | 1.00 | 0.51 | 0.82 | 1.60x |
| Sieve | 0.83 | 0.95 | 0.57 | 0.88 | 1.54x |
| Linked list | 0.85 | 1.00 | 0.48 | 0.73 | 1.52x |
| Quicksort | 0.85 | 0.86 | 0.52 | 0.67 | 1.29x |
| Fibonacci | 0.89 | 0.92 | 0.71 | 0.78 | 1.11x |
| Divisions | 0.65 | 0.66 | 0.65 | 0.66 | 1.01x |
| CRC-32, bit by bit | 0.97 | 0.97 | 0.97 | 0.97 | 1.00x |

- **Out of order hides latency. It does not create parallelism.** CRC is one long chain of dependent operations, and it gains nothing.
- **The slower the memory, the bigger the gain.** That is why large CPUs do it.
- **Quicksort is limited by wrong guesses**, since random data cannot be predicted.

**How large should the reorder buffer be?** IPC with 10-clock memory and generous stations:

| Entries | 4 | 8 | 16 | 32 | 64 |
|---|---|---|---|---|---|
| Matrix product | 0.40 | 0.61 | 0.89 | 0.97 | 0.97 |
| Linked list | 0.44 | 0.50 | 0.78 | 0.78 | 0.78 |
| Divisions | 0.56 | 0.59 | 0.66 | 0.85 | 0.92 |

The buffer must cover the latency. For 10-clock loads 16 entries are nearly enough. The division takes 33 clocks, so 16 entries fill up behind it and the core stops, as in the waveform.

**How many checkpoints?** 0 means "recover when the branch commits". Then a wrong branch behind a slow load stays unrepaired for longer.

| Checkpoints | 0 | 1 | 2 | 4 | 8 |
|---|---|---|---|---|---|
| Quicksort | 0.58 | 0.57 | 0.67 | 0.68 | 0.68 |
| Sieve | 0.87 | **0.63** | 0.83 | 0.88 | 0.88 |
| Divisions | 0.55 | 0.66 | 0.66 | 0.66 | 0.66 |

One checkpoint can be *worse* than none: the second branch must wait in dispatch for the first. And more checkpoints than integer stations are useless, because unresolved branches wait in those stations.

**One result that I cannot explain yet:** with 8 integer stations instead of 4, the matrix product gets *slower* (0.89 instead of 0.92), with the same 192 wrong guesses. Finding the reason is a good exercise.

### Size
From [compare.log](synth/compare.log), without the multiplier, mapped to 2-input gates and 2:1 multiplexers. Depth is the longest chain of gates.

| Configuration | Gates | Flip-flops | Depth |
|---|---|---|---|
| **Default:** ROB 16, 4 checkpoints | 51,603 | 5,282 | 117 |
| No checkpoints, recover at commit | 46,658 | 4,614 | 119 |
| 8 checkpoints | 55,564 | 5,946 | 115 |
| ROB 8 | 46,331 | 4,424 | 122 |
| ROB 32 | 63,535 | 6,788 | 128 |
| Load/store queue 4 | 40,053 | 4,876 | 116 |

A 16-entry load/store queue is tested in simulation, but it has no size here: Yosys 0.33 did not finish it in 28 minutes, and I stopped it.

**The longest path is the classic one:** find the oldest ready instruction (31 gates alone), calculate (62 alone, mostly the simple ripple-carry adder of this mapping), then send the result everywhere, all in one clock. Dependent instructions run back to back only because this loop closes in one clock, so it cannot simply be cut with a register. Real cores use fast adders and wake up the consumer *before* the result is ready. The load/store queue alone needs 88 gates.

**No clock frequency was measured.** An out-of-order core needs fewer clocks, but this logic also makes each clock longer. So "2.37x" is not the speed-up of a real chip.

## Test plan
| Part | What it does |
|---|---|
| Reference model `tb/iss.v` | Executes one instruction at each commit. Address, register, value, store, trap cause and trap value must be equal |
| Random programs | 1,000 per configuration. Few registers and 32 bytes of data, so nearly everything depends on something recent. Traps, misaligned jumps, illegal instructions, CSRs, MRET |
| Hostile memory | Random latency, answers in random order, random stalls, and a device register that counts how often it is read |
| Invariants `tb/invariants.v` | In every clock: rebuild the rename table by walking through the reorder buffer and compare. No station waits for an instruction that is gone. No checkpoint leaks |
| Exact timing | 37 clock counts worked out by hand, such as "consumer issues 1 clock after the result" |
| Coverage | The test fails if a listed situation never happened, such as a squash inside the divider, or a commit in the clock of a recovery |
| C programs | Result equal to the same program compiled for the PC. One program changes its own code |
| Emulator | 1,000 other random programs, results from Unicorn |

### What the tests taught me
**A scheduling bug is invisible in the results.** If the station issues the youngest instruction first, or a load waits for every older store, all programs still give correct answers. Only the exact timing tests see it.

**Check the structure, not only the result.** When a commit does not reach a checkpoint, the wrong value can appear thousands of clocks later, or never. The invariant reports it in the clock in which it happens.

**The reference model must describe the memory honestly.** My first runs showed 2 errors in 1.5 million instructions, in every configuration. The core was right. My memory model ignored writes to unmapped addresses, but the core had correctly passed the stored value to the next load.

**Check a claim before you write it.** I first blamed the load/store queue for the longest path. Then I halved the queue, and the depth went from 117 to 116. The blame was wrong.

**An injected bug that nobody catches may mean useless hardware.** I removed the refetch after `FENCE.I`, and no test failed. The reason: `FENCE.I` waits in dispatch until the core is empty, and nothing behind it has been fetched yet. The refetch did nothing, so I deleted it.

## Run it
```bash
make quick      # Icarus Verilog: 5 random programs and the timing tests
make trace      # the table of step 1
make sim        # Verilator: 10 configurations, about 5 minutes
make bench      # C programs on 12 different cores
make emulator   # needs: pip install unicorn
make bugs       # plant 43 bugs, about 15 minutes
make lint
make synth      # about 4 minutes
```
To run your own C program, put it in `sw/`, run `make programs` (needs `gcc-riscv64-unknown-elf`), then `bash tools/run_bench.sh`, or start the testbench with `+hex=sw/yours.hex +lat=10`. The start code calls `main_`, and its return value is the result.

## Limits
- One instruction per clock at most. Real out-of-order cores dispatch 4 to 8.
- `JALR` is not predicted. Fetch waits, and each return costs 2 clocks or more. That hurts programs with many calls, like Fibonacci.
- Loads never guess: they wait for all older store addresses.
- No interrupts, no caches, no virtual memory, one hart. The instruction memory answers in the same clock.
- Writes to `mcycle` and `minstret` are ignored.
- Checked by simulation and generic synthesis. There is no formal proof, no timing analysis and no FPGA run.

## Interview questions
1. **What does Tomasulo's algorithm do?** Instructions wait in reservation stations. Operands are named by the tag of their producer, not by a register. Results are broadcast with the tag, and all waiting instructions take them.
2. **Which hazards does renaming remove?** WAW and WAR, the false ones. RAW is a real data flow and stays.
3. **What does the reorder buffer add to the original Tomasulo?** Commit in program order. That gives precise traps and makes it possible to undo wrong-path work.
4. **Why can a store not write memory when it executes?** It may be on a wrong path, or behind an instruction that traps. Memory cannot be undone.
5. **When may a load pass an older store?** When the address of the store is known and does not overlap. Aggressive cores guess and repeat the load if they were wrong.
6. **What is store-to-load forwarding?** The load takes its data from the youngest older store to the same address, before that store has written memory.
7. **How do you compare ages when tags wrap around?** `tag - head`, modulo the buffer size.
8. **Why clear the busy bit only if the tag matches?** A younger instruction may already have renamed the register. Clearing would make readers take the old value from the register file.
9. **Checkpoint or recovery at commit?** A checkpoint costs a copy of the table for each open branch (here about 170 flip-flops each), but repairs at once. Recovery at commit is cheap and slow. A third way is to undo the renames by walking through the reorder buffer.
10. **Reorder buffer with values, or a physical register file?** This core stores values in the reorder buffer, so each value is copied to the register file. Larger cores keep values in one physical register file and move only pointers, which saves energy.
11. **What limits the IPC here?** The width of 1, wrong guesses, the size of the buffer behind long operations, and true dependencies.
12. **What stops you from making the window huge?** Wake-up compares every waiting tag with every result bus. The search in the load/store queue grows with loads times stores. Both sit in single-clock loops.
13. **What has Spectre to do with it?** A squashed load leaves no trace in the registers, but its request did reach the memory system. In this core you can see it: the answer comes back and is dropped. With a cache, the line would stay there, and its timing can be measured.

## Extensions to try
- A return address stack, like the one in my `branch-predictor-bht-btb` project.
- Dispatch and commit two instructions per clock, with two result buses.
- Let loads pass stores with unknown addresses, and repeat them if the guess was wrong.
- Interrupts: take them at commit, like a trap.
- Put a register between issue and execution. Dependent instructions then lose a clock: how much IPC does it cost?

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
