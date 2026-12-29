# Branch Predictor: BHT, BTB and Return Address Stack, Tested in a RISC-V Pipeline (Verilog)

A pipelined CPU must fetch the next instruction before it knows whether the current one is a taken branch. This unit guesses the next address in the same clock, checks the guess a few clocks later, and repairs itself when it was wrong. It is connected to the [5-stage RV32I CPU](../riscv-rv32i-5stage-pipeline) of this repository, so its effect is measured in real clocks per instruction.

| Item | Value |
|---|---|
| Direction | Bimodal, gshare or tournament (`PRED` parameter), 2-bit counters |
| Target | Set-associative BTB, default 16 sets x 2 ways, full or shortened tags |
| Returns | Return address stack, default 8 entries, with repair |
| CPU result | CPI over six programs **1.547 → 1.138, 1.36x faster** in clocks ([cpu.log](sim/cpu.log)) |
| Predictor test | 8 configurations, **5,657,125 checks, 0 errors** against a reference model ([sim.log](sim/sim.log)) |
| CPU test | 6 programs and 200 random programs, **4,482,376 retired instructions** equal to an instruction set simulator |
| Bug injection | 31 deliberate bugs, all caught ([bugs.log](sim/bugs.log)) |
| Lint | Verilator `-Wall`: clean for 6 predictor configurations. CPU clean with `UNUSEDSIGNAL` off |
| Synthesis (Yosys) | 16,378 generic cells, of which 3,727 flip-flops (all tables are flip-flops) |

## The problem
In the 5-stage CPU, a branch is decided in EX. By then two younger instructions have been fetched. If the branch is taken, both are thrown away: **2 lost clocks**.

The original core always fetches `PC + 4`, which means "predict never taken". Loops are taken almost every time, so it is wrong most of the time.

A good guess needs answers to three questions, before the instruction has even been read:

| Question | Answered by |
|---|---|
| Is there a branch at this address, and where does it go? | **BTB**, branch target buffer |
| If it is conditional, will it be taken? | **BHT**, branch history table: bimodal, gshare or tournament |
| If it is a return, who called? | **RAS**, return address stack |

## Block diagram
```mermaid
flowchart LR
    PC[Fetch PC] --> BTB[(BTB<br/>tag, type, target)]
    PC --> BIM[(Bimodal<br/>counters)]
    PC --> XOR((XOR))
    GHR[Global history] --> XOR --> GSH[(gshare<br/>counters)]
    PC --> CHO[(Chooser<br/>counters)]
    BIM --> SEL{pick}
    GSH --> SEL
    CHO --> SEL
    RAS[(Return<br/>address stack)] --> NEXT{Next PC}
    BTB --> NEXT
    SEL -->|taken?| NEXT
    NEXT -->|predicted PC| PC
    NEXT -->|"prediction + snapshot<br/>travel down the pipeline"| EX[EX: real outcome]
    EX -->|wrong: redirect| PC
    EX -->|train| BTB & BIM & GSH & CHO
    EX -->|wrong: restore snapshot| GHR & RAS
```

| File | Job |
|---|---|
| `rtl/branch_predictor.v` | Top: next PC, global history, misprediction check |
| `rtl/bp_direction.v` | Bimodal, gshare, tournament |
| `rtl/bp_counter_table.v` | Table of 2-bit counters |
| `rtl/bp_btb.v` | Branch target buffer |
| `rtl/bp_ras.v` | Return address stack with repair |
| `rtl/bp_classify.v` | RV32I instruction → kind of branch |
| `cpu/riscv_core_bp.v` | The RV32I core, changed lines marked `BP` |
| `sw/` | Assembler, instruction set simulator, six programs |

## How it works, step by step

### 1. The 2-bit counter
Each counter has four states: 0 and 1 mean "not taken", 2 and 3 mean "taken". Taken counts up, not taken counts down, and it stops at the ends.

Why two bits? Take a loop with 10 passes. The branch is taken 9 times, then not taken once. A 1-bit memory is wrong **twice** per loop: at the exit, and again at the first pass of the next run. A 2-bit counter drops from 3 to 2 at the exit, still says "taken", and is wrong **once**. The testbench checks this exact number.

### 2. Bimodal, gshare, tournament
- **Bimodal** uses the branch address to choose a counter. It learns the habit of each branch.
- **gshare** keeps the last 8 outcomes in a shift register, the *global history*, and uses `address XOR history`. One branch now has many counters, one for each recent path. It can learn "taken every second time" or "the loop ends after 7 passes".
- **Tournament** runs both. A third table of 2-bit counters learns, for each branch, which one to trust. It is trained only when the two disagree, because otherwise there is nothing to learn.

### 3. The BTB
The BTB is a small cache looked up with the fetch address. Each entry holds a tag, the kind of branch and the target. Only **taken** branches are stored. A miss means "continue with PC + 4", which is already right for a branch that is never taken.

### 4. The return address stack
A function called from 7 places returns to 7 different addresses. The BTB remembers only the last one. In the test with 7 call sites, the BTB alone would be wrong on **every** return, and the stack is right on every return. A call pushes `PC + 4`, a return pops.

### 5. The hard part: repair
The history and the stack are updated at **fetch**, with the predicted direction. If they waited for EX, the next branch would see old values.

But some of those fetches are on the wrong path. So every instruction carries a snapshot down the pipeline: history, stack pointer, stack count and top entry. When a prediction was wrong:

1. Put the snapshot back.
2. Apply the *real* outcome of the resolved instruction: shift its direction, push or pop.
3. Fetch from the correct address. In this clock, repair wins over any new fetch.

**Why save the top entry too?** A wrong-path return followed by a wrong-path call moves the pointer down and up again, and overwrites the top entry. The pointer looks right but the address is gone.

### 6. Training
Counters and BTB learn only from resolved instructions, so wrong-path instructions never train them. gshare must update the counter it **read**, so the snapshot of the history is used again to compute the index.

## Waveform
Seven places call one function at `320`. The return sits at `328`.

- **40 ns:** the first call (`ex_type` 3) was unknown, so `mispredict` rises and fetch goes to `320`. The stack count becomes 1.
- **90 ns:** the first return (type 4) is unknown too.
- **170 ns:** the second return is found in the BTB. The BTB remembers target `4`, but the stack says `10`, and `10` is right. No clock is lost.

The short `4` after 175 ns is not an error. The stack has just been popped, and the testbench changes the address only at the falling edge.

![waveform](docs/waveform.png)

## Measured results

### In the CPU
Clocks per instruction. The best possible value is 1, plus load-use stalls.

| Program | Instructions | Never taken | Bimodal | gshare | Tournament |
|---|---|---|---|---|---|
| Bubble sort, random data | 6,379 | 1.514 | 1.243 | 1.228 | **1.211** |
| Sieve of Eratosthenes | 6,642 | 1.633 | **1.120** | 1.151 | **1.120** |
| 6x6 matrix product | 6,264 | 1.452 | 1.199 | **1.125** | 1.134 |
| Recursive Fibonacci | 7,152 | 1.632 | 1.214 | **1.132** | 1.137 |
| Collatz | 9,895 | 1.522 | 1.106 | 1.120 | **1.104** |
| ISA test, runs once | 693 | 1.361 | **1.170** | 1.257 | 1.179 |
| **All** | 37,025 | 1.547 | 1.170 | 1.150 | **1.138** |

What to learn from it:
- **No simple predictor wins everywhere.** gshare is best when branches depend on each other. Bimodal is best for plain habits and short programs, because gshare must fill many more counters first. The tournament is never far from the better one, and best in total.
- **Random data cannot be predicted.** The "swap or not" branch of the sort keeps 15.2% of its branches wrong.
- **The return stack nearly always works.** In Fibonacci the calls nest deeper than 8, and still only 9 of 753 returns are wrong.
- **The cycle count is fully explained.** In every run, cycles = instructions + load-use stalls + 2 x mispredictions + 3 clocks to start. The test checks this.

"Faster" means fewer clocks. The clock frequency was not measured, and a predictor in the fetch path can lower it.

### On known patterns
Conditional branches predicted correctly, 5,000 per row. BTFN means "backward taken, forward not taken", a static rule that needs no memory.

| Pattern | Never | BTFN | Bimodal | gshare | Tournament |
|---|---|---|---|---|---|
| Loop with 7 passes | 14.3% | 85.7% | 85.7% | **100%** | **100%** |
| Taken every second time | 50.0% | 50.0% | **0.0%** | **100%** | **100%** |
| `if(a) if(b) if(a!=b)`, a and b random | 49.3% | 49.3% | 49.5% | **64.7%** | 64.4% |
| 24 branches, each 95% one way | 46.6% | 46.6% | **87.0%** | 77.6% | **87.0%** |
| All of these together | 37.7% | 61.6% | 80.8% | 81.0% | **87.6%** |

- **0.0% is not a typing error.** On a strictly alternating branch, a 2-bit counter can move between 1 and 2 and be wrong every single time.
- In the third row, the best possible is 66.7%: `a` and `b` are coin flips, but the third branch follows from them. gshare finds that.
- In the fourth row, gshare suffers: the rare 5% outcomes change the history, and each new history means an untrained counter.

### Size
From [compare.log](synth/compare.log), mapped to 2-input gates and 2:1 muxes. Depth is the longest chain of gates.

| Configuration | Gates | Flip-flops | Depth |
|---|---|---|---|
| Bimodal | 12,832 | 2,703 | 30 |
| gshare | 11,001 | 2,703 | 31 |
| Tournament (default) | 17,143 | 3,727 | 30 |
| Tournament, 8-bit BTB tags instead of 26 | 12,113 | 3,151 | 29 |
| Tournament, BTB 8 sets x 4 ways | 15,455 | 3,759 | 31 |
| Tournament, BTB 32 sets x 1 way | 15,492 | 3,679 | 31 |

Do not read too much into gate differences of 10 to 20%. gshare has the same tables as bimodal plus an XOR, yet it came out *smaller*, so that much is noise of the optimiser. The flip-flop counts are exact. Short tags save the most: a false hit costs 2 clocks but never correctness, because EX checks every instruction.

## Test plan
**Predictor alone** (`make sim`). The testbench is an imitation pipeline that follows the predictions, so it really fetches wrong-path instructions. An *oracle* walks the program correctly. A reference model, written as plain integer software, predicts every output in every clock.

| Test | What it proves |
|---|---|
| Counter sequence | The exact 2-bit behaviour on T T T T N T N N |
| Loop of 10 | Bimodal: exactly 1 miss per exit. gshare with 10 history bits: 0 |
| Never-taken branches | No BTB entry, no lost clock |
| N and N+1 jumps in one set | N ways hold N jumps without a miss, N+1 always miss |
| 7 call sites, deep recursion | Return stack exact while it fits, limited loss when it overflows |
| Enable off and on | Nothing is learned while disabled |
| Random programs | 100 per configuration, with random stalls. In half of them the code changes while it runs, so BTB entries become stale |
| Classifier | All 128 opcodes x 32 rd x 32 rs1 |
| Coverage | The test fails if a repair, eviction, stale entry, overflow or either chooser direction never happened |

The configurations include tiny tables, 3-bit tags and branches that resolve after 8 clocks.

**In the CPU** (`make cpu`). Every retired instruction, its address, register and value must match `sw/iss.py`, which has no pipeline. The simulator itself is checked with known answers, for example 97 primes below 512.

### Two things the tests taught me
**A performance bug is invisible to normal tests.** I made the CPU announce a fetch twice to the predictor during a load-use stall. That shifts the history twice. All programs still ran correctly, and the first version of the test **missed the bug**. A wrong prediction never gives a wrong result, only a slower one. The fix was a new check: each instruction that reaches EX must have been announced exactly once.

**A full return stack is weaker than it looks.** With 8 nested calls and 8 entries, the bimodal version still missed 20 of 160 returns, one per round. At the end of the recursion it guessed one more call. That wrong-path push overwrote the *oldest* entry, and only the top entry is repaired. So 8 entries are safe for 7 levels.

## Run it
```bash
make sim      # predictor against the reference model, about 2 minutes
make cpu      # programs on the CPU, a few minutes
make bugs     # plant 31 bugs, about 4 minutes on 2 cores
make lint
make synth
make compare  # size table
```
To try your own program, change one of the files in `sw/` and run `make cpu`. It must end by writing 1 to address `0x400`.

## Limits
- One prediction and one resolved instruction per clock. The tables are read without a clock (asynchronously), which suits flip-flops or FPGA LUT RAM, not block RAM or SRAM macros.
- Only the top of the return stack is repaired. That is enough for this pipeline, which executes at most one wrong-path push or pop. A deeper pipeline can lose an older entry. This costs clocks, never correctness.
- Indirect jumps are predicted to go where they went last time.
- Instructions are 4 bytes. Compressed instructions are not supported.
- Checked by simulation and generic synthesis, with no timing analysis and no FPGA run. The six programs are small and not a standard benchmark.

## Interview questions
1. **Why do deep pipelines need better predictors?** Cost per instruction = branch share x misprediction rate x penalty. With 20% branches, 5% wrong and a penalty of 2, that is 0.02 clocks. With a penalty of 15 it is 0.15.
2. **BHT or BTB?** The BHT gives the direction. The BTB gives the target and says that there is a branch at all. A taken branch loses no clock only if both are right.
3. **Why 2-bit counters and not 1-bit?** One unusual outcome does not change the prediction. A loop costs one miss per run instead of two. More than 2 bits brings little.
4. **What is aliasing?** Two branches share a counter because their index is equal. It hurts if they behave differently. The counters have no tags, so nobody notices.
5. **Why XOR in gshare?** It mixes address and history in the same number of index bits. Placing them side by side would leave fewer bits for each.
6. **Why update the history at fetch and not in EX?** In a tight loop the next branch is fetched before this one resolves. It would use old history. The price is the snapshot and the repair.
7. **Can a wrong prediction give a wrong result?** No, if EX compares the *whole* next address: direction and target. The wrong path must be flushed before it writes a register or memory.
8. **Why compare the target and not only the direction?** Returns and indirect jumps can be "taken", as predicted, but go somewhere else. Removing this check is one of the injected bugs.
9. **What if the BTB hits on an instruction that is not a branch?** It happens with short tags or changed code. EX sees "predicted taken, but not a branch", redirects to PC + 4, and the entry is dropped.
10. **How does hardware recognise a call or return in RISC-V?** By register numbers. `JAL`/`JALR` that writes x1 or x5 is a call. `JALR` that reads x1 or x5 without writing one is a return. These are hints in the RISC-V manual.
11. **How do modern CPUs do it?** Many use TAGE: several tagged tables with different history lengths, where the longest match wins. A fast small predictor often answers first and a larger one corrects it.
12. **What has Spectre to do with this?** Wrong-path instructions leave traces, for example in the cache. If an attacker trains the predictor, he can choose which wrong path the victim runs. Countermeasures include flushing or tagging predictor state between programs.

## Extensions to try
- A loop predictor that counts passes, or a small TAGE.
- Read the tables with a clock, as for real SRAM. The prediction then comes one clock later: how much CPI does that cost?
- Resolve unconditional `JAL` in ID, so that a BTB miss costs 1 clock instead of 2.
- An indirect-target table indexed with the history.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
