# Constrained-Random, Coverage-Driven Verification of an ALU (SystemVerilog)

The ALU is the small part. The project is about the question behind every verification job: **which tests do I need, and when may I stop?** Three kinds of random stimulus run against the same design, the same checkers and the same 33 injected bugs, and everything is measured.

| Item | Value |
|---|---|
| Design under test | 3-stage pipelined ALU, 29 operations, flags, saturation, accumulator with interlock, valid/ready handshakes, 8 to 64 bits |
| Regression | 121 runs, 18,857,901 operations, 241,731,162 checks, **0 errors** ([sim.log](sim/sim.log)) |
| 8-bit version | Every operand pair, for every operation code, with both carry values |
| Reference model | C++ through DPI-C, itself compared with a real x86-64 processor: 88,000,000 checks, 0 mismatches |
| Functional coverage | 100% of 2,743 bins at 32 bits. Every bin called impossible stayed at 0 hits |
| Operations needed for 100% (median, 32 bits) | Constrained random 134,615, **coverage-driven 7,510**. Uniform random: 60% after 200,000 |
| Code coverage | All lines and branches. All toggles except 179 bits that are constant by design |
| Bug injection | 33 deliberate bugs. Constrained and coverage-driven random find all of them with every seed, uniform random misses 4 ([bugs.log](sim/bugs.log)) |
| Lint | Verilator `-Wall`: clean for 8, 16, 32 and 64 bits |
| Synthesis (Yosys, 32 bits) | 9,983 generic cells, of which 261 flip-flops |

## The idea in one example
A signed less-than, a carry or a saturation goes wrong at the **edges**: 0, -1, the largest number, equal operands. How often does plain `$urandom` give a 32-bit adder two equal operands? Once in 4 billion operations. You will never see it.

| Stimulus | How an operand is chosen |
|---|---|
| **Uniform random** | All values equally likely |
| **Constrained random** | You describe *interesting* inputs: edge values, related operands, sums that land exactly on a limit. The weights stay fixed |
| **Coverage-driven** | The generator also looks at the coverage so far. Three times out of four it picks an open bin and builds an input for it |

![Coverage against number of operations](docs/coverage.png)

## Block diagram
```mermaid
flowchart LR
    G[Generator<br/>3 modes] --> D[Driver<br/>gaps, stalls, resets]
    D -->|valid/ready| DUT[[ALU, 3 stages<br/>design under test]]
    D --> M[C++ reference model<br/>DPI-C]
    M --> SH[Pipeline shadow<br/>what should be where]
    DUT --> CH{Compare<br/>every clock}
    SH --> CH
    M --> COV[(Coverage<br/>2,743 bins)]
    SH --> COV
    COV -.->|open bins<br/>feedback mode| G
```

| File | Job |
|---|---|
| `rtl/alu_pipe.v` | The ALU pipeline. `alu_shift.v` and `alu_count.v` are the shifter and the bit counters |
| `tb/alu_tb_pkg.sv` | **Start here.** Coverage model, constraints, and the function `aim` that closes the loop |
| `tb/cov_pkg.sv` | A small coverage class: bins, crosses, impossible bins |
| `tb/tb_top.sv` | Driver, checkers, pipeline shadow |
| `tb/alu_model.h`, `alu_dpi.cpp` | Reference model and its connection to SystemVerilog |
| `tools/` | Regression, bug injection, coverage curve, seed ranking, code coverage |

## The design
```
 in --> [R1 operands] --add, logic, shift, multiply--> [R2 raw result] --saturate, flags--> [R3] --> out
              ^                                                                              |
              +---------------------------- accumulator ------------------------------------+
```

| Operations | Notes |
|---|---|
| ADD ADC SUB SBC CMP | Carry is "no borrow" after a subtraction, as in Arm |
| SADD SSUB UADD USUB | Saturate at the limit and set the sticky flag `q` |
| AND OR XOR ANDN | |
| SLL SRL SRA ROR | The amount is 8 bits, so shifting by W or more is legal |
| SLT SLTU MIN MAX MINU MAXU | |
| CLZ POPC ABS | Leading zeros, number of ones, absolute value |
| MUL MULH MULHU | Low half with overflow flag, high halves |
| Codes 29 to 31 | Illegal: result 0, `out_err` = 1, flags and accumulator unchanged |

The result comes 3 clocks after the operation, one operation per clock. If an operation uses the accumulator while its new value is still in R2, it waits one clock (`hazard`).

These small rules are what make it a good target. ADC depends on the operation before it. CMP must not write the accumulator. A shift by 0 must not touch the carry. Such things break in real designs.

## How the testbench works, step by step

### 1. Write the coverage plan first
Before any stimulus, list what must happen at least once. That is the **functional coverage model**:

| Coverage point | Bins | Question it answers |
|---|---|---|
| `cx_op_a_b` | 1,078 | Every two-operand operation with every pair of operand classes (0, 1, -1, largest, smallest, other positive, other negative)? |
| `cx_sequence` | 600 | Every group of operations after every other, with 0, 1 or 2+ idle clocks, with and without accumulator? |
| `cx_op_flags` | 331 | Every flag combination that each operation can give? |
| `cx_shift_exact_junk` | 264 | Every shift amount 0 to W, with and without garbage in the unused bits of b? |
| `cx_shift_a_amt` | 196 | Edge operands with amounts 0, 1, W-1, W, W+1 and larger? |
| `cx_op_relation` | 75 | Equal, inverted, negated and neighbouring operands? |
| `cx_saturation_limit` | 24 | Exact answer *on* the limit, one past it, far past it? |
| Others | 175 | Leading zeros, bit counts, carry chains, product size, stalls, hazards, resets with 0 to 3 operations inside |

**Impossible bins must be excluded, or 100% is out of reach.** SLT can never give a negative result, for example. I did not list these by hand. The model tries all inputs at 8 bits and reports which flags can occur. If a bin marked impossible is ever hit, the test fails, so a wrong exclusion cannot hide.

### 2. Describe the inputs: constraints
The generator makes one operation in a fixed order: operation, then operand *classes* or a *relation*, then values that fit. Two tricks matter:
- **Choose the answer, then calculate the operand.** To test saturation exactly at the limit, pick `a`, then set `b = limit - a`. Two independent random numbers would practically never hit it.
- **Random length, not only random bits.** A uniform 32-bit number has 8 or more leading zeros in only 1 of 256 cases.

With a commercial simulator you would write this as `rand` variables and `constraint` blocks. Here the solver is written by hand, because Verilator 5.020 supports neither constraints nor covergroups. That is good for learning, since nothing is hidden. The same idea in standard SystemVerilog (not run in this project):

```systemverilog
class alu_item;
  rand bit [4:0]  op;
  rand bit [31:0] a, b;
  constraint c_op  { op dist {[0:28] :/ 97, [29:31] :/ 3}; }
  constraint c_a   { a  dist {0 := 8, 1 := 8, '1 := 8, 32'h7fff_ffff := 8, 32'h8000_0000 := 8, [32'h2:32'hffff_fffe] :/ 60}; }
  constraint c_rel { (op == 5'd2) -> b dist {a := 1, a + 1 := 1, [0:32'hffff_ffff] :/ 6}; }
endclass

covergroup cg with function sample(alu_item t);
  cp_op: coverpoint t.op { bins legal[] = {[0:28]}; bins bad[] = {[29:31]}; }
  cp_a:  coverpoint t.a  { bins zero = {0}; bins ones = {'1}; bins smax = {32'h7fff_ffff}; bins other = {[1:32'h7fff_fffe], [32'h8000_0000:32'hffff_fffe]}; }
  cx:    cross cp_op, cp_a;
endgroup
```

### 3. Close the loop: feedback
`aim` picks one open bin at random and turns it into a goal, such as "SRA, amount W+1, a = -1". The generator treats the goal as a hard constraint and leaves everything else random. One operation in four ignores the goals, so that surprises are still possible.

Sequence bins need two operations in a row, so the second goal is stored for the next call.

### 4. Check everything, on every clock
- **The model** works with whole numbers of 128 bits and has no carry chain. Overflow means "the exact answer does not fit". It shares no idea with the RTL, so it will not share a mistake.
- **The shadow** knows which operation should be in which stage, and predicts `in_ready`, `out_valid` and `q`. So the test also notices a pipeline that gives right answers but waits one clock too many.
- **Results are compared during stalls too**, not only when they are accepted.
- **Coverage is taken from the model, not from the design.** A broken design must not be able to report good coverage.

### 5. Who checks the checker?
The model runs next to a real processor: `add`, `adc`, `sbb`, `imul`, shifts and their flags in x86-64 assembly, 58 million operations. Shifts by W or more and ROR by W cannot be compared this way, because x86 uses the amount modulo the width.

## Waveform
The 8-bit version with constrained-random traffic (`make png`).

- **45 ns:** operation E (SRL) with 1 and 2 is accepted. At 65 ns the result is 0 and the flags are 4 (Z).
- **85 ns:** operation 5 (SADD) calculates 4 + 4. The 8 appears at 105 ns.
- **165 ns:** operation 1B (MULH) calculates 37h x 38h = C08h. The next operation, 19 (ABS), wants the accumulator. The product is still in R2, so `hazard` rises and `in_ready` falls for one clock.
- **185 ns:** the high half, C, is ready. The lost clock appears as the gap in `out_valid` at 195 ns.
- **260 ns and later:** `out_ready` is low at times. `out_valid` stays high and the result 39 waits until it is taken at 275 ns.

![waveform](docs/waveform.png)

## Measured results

### How long until 100% coverage?
Median of 10 seeds, in operations ([sim.log](sim/sim.log)):

| Width | Uniform, coverage after 200,000 (worst seed) | Constrained | Coverage-driven | Factor |
|---|---|---|---|---|
| 8 | 83.91% | 87,498 | 6,691 | 13x |
| 16 | 60.90% | 111,704 | 7,738 | 14x |
| 32 | 59.86% | 134,615 | 7,510 | 18x |
| 64 | 59.19% | 89,722 | 7,970 | 11x |

Constrained random reaches 94% in the first 10,000 operations and spends more than 100,000 on the last 6%. That long tail is what the feedback removes.

### Which stimulus finds which bug?
Median number of operations until the first error, 10 seeds, at most 200,000 operations. The full table is in [bugs.log](sim/bugs.log).

| Bug | Uniform | Constrained | Coverage-driven |
|---|---|---|---|
| Carry-out forgets the carry-in | **never** | 296 | 345 |
| SLTU gives 1 for equal operands | **never** | 248 | 430 |
| UADD saturates when the sum is exactly the maximum | **never** | 210 | 216 |
| USUB saturates when the result is exactly 0 | **never** | 351 | 471 |
| MUL overflow flag, high half all ones | 19,840 | 879 | 585 |
| ABS of the most negative number: no overflow flag | 6,993 | 337 | 283 |
| Shift by exactly W: wrong carry | 4,117 | 322 | 377 |
| Accumulator is not cleared by reset | 4,118 | 3,650 | 3,030 |
| Interlock missing | 5 | 5 | 8 |
| Illegal operation 31 is not reported | 3 | 62 | 97 |

- **Four bugs are invisible to uniform random**, in all 10 seeds. Each needs two operands that fit together exactly.
- **Uniform random is not useless.** It sends illegal operations and strange gaps far more often, and finds such bugs sooner. Every weight that you raise lowers another one.
- **For most single bugs, coverage-driven is no faster than constrained random.** Its advantage is somewhere else: it reaches 100% about 18 times sooner, and in 660 runs that stopped there (33 bugs, 20 seeds) no bug was missed.

### Code coverage is not enough
The same RTL, the same number of operations ([code_coverage.log](sim/code_coverage.log)):

| 7,134 operations, 32 bits | Lines | Branches | Toggles | Functional coverage |
|---|---|---|---|---|
| Uniform random | 100% | 100% | 1,246 of 1,425 | **51%** |
| Coverage-driven | 100% | 100% | 1,246 of 1,425 | **100%** |

Code coverage cannot tell these two runs apart. It says that a line was executed, not that it was executed with a value that matters. The 179 open toggles are constants: a counter that never passes 32 does not use its upper bits.

### And 100% functional coverage is not enough either
My first coverage plan had no bin for the *size* of a product. I injected a bug: MUL does not report overflow if the high half is all ones, although the low half is positive. Then I let each run stop at 100% coverage, as a real project would.

| Coverage plan | Runs that reach 100% and miss the bug |
|---|---|
| First plan, 2,738 bins | **13 of 20** ([log](sim/coverage_gap_before.log)) |
| With `cp_mul_product_size`, 5 more bins | **0 of 20** |

Coverage can only measure what you thought of. So a bug that escapes is a message about the *plan*: add the missing bins, not only one more test.

Two more injected bugs show the limit. No bin describes their trigger:

| Bug | Uniform | Constrained | Coverage-driven | Missed at 100% coverage |
|---|---|---|---|---|
| XOR is wrong only for a = DEADBEEF | never | never | never | 20 of 20 |
| ADD is wrong after MULH, CLZ, ROR in this order | 2 of 10 seeds | 3 of 10 seeds | 3 of 10 seeds | 20 of 20 |

No reasonable random test finds the first one. That is work for formal verification, or for reading the code. (A hardware trojan looks exactly like this.)

### Coverage without checks is worth nothing
With bug 4 in the design and all checkers switched off:
```
COVERAGE 2743 of 2743 bins = 100.00%
RESULT PASS ... checks=0 errors=0
```
Full coverage, no complaint, broken ABS. Coverage tells you that a situation *happened*. Only a checker tells you that it was *right*.

### Which seeds are worth keeping?
100 short runs of 2,000 constrained-random operations each ([rank.log](sim/rank.log)). One run alone covers 63 to 66%. Merged, they reach 100%, and **16 of the 100 seeds** are enough for that. Commercial tools call this *merging* and *test ranking*: the small set runs after every change, the big set at night.

## Run it
Needs Verilator 5, g++, Yosys and Python 3 with matplotlib.
```bash
make sim        # build 4 widths, full regression, about 2 minutes
make run MODE=feedback SEED=3 N=20000 W=32
make lint
make synth
make bugs       # 35 broken designs x 50 runs, about 12 minutes
make curve      # the coverage plot
make rank       # merging and ranking
make codecov    # line, branch and toggle coverage
```
Icarus Verilog cannot run this testbench, because it needs classes, queues and DPI-C.

**Try this:** remove the line with `cp_mul` from `aim` in `tb/alu_tb_pkg.sv`, then run with `+CLOSE`. How much longer does it take to reach 100%?

## Limits
- The constraint "solver" goes in one direction. It cannot handle any set of constraints, as a real one can.
- The feedback needs a rule for each coverage point. That works for operand bins. For deep states, such as "FIFO full while an error arrives", you often cannot say which input leads there.
- Stalls, resets and `q` have fixed random weights. Of these, only the reset bins use feedback.
- The exhaustive 8-bit run covers all single operations with both carries, but not all *sequences*.
- One clock domain, simulation and generic synthesis only. No formal proof, no timing analysis, no FPGA run.

## Interview questions
1. **Directed or constrained-random tests?** Directed tests find the bugs you thought of. Random tests find the ones you did not. In practice: a few directed tests to bring the design up, then random, then directed again for the last holes.
2. **What does "constrained" mean?** The inputs stay random but legal and interesting. Without constraints most of the effort is wasted on inputs that all look the same.
3. **Functional or code coverage?** Code coverage comes from the RTL automatically and shows what was executed. Functional coverage is written by hand from the specification and shows which *situations* occurred. You need both. High code and low functional coverage: tests are missing. High functional and low code coverage: the plan is missing something, or the code is dead.
4. **Can code coverage find a missing feature?** No. Code that nobody wrote has no lines to cover. Functional coverage can.
5. **What is a cross?** All combinations of two or more coverage points. It grows fast (22 x 7 x 7 = 1,078 bins here), so cross only what interacts.
6. **`ignore_bins` or `illegal_bins`?** Ignored bins do not count. Illegal bins raise an error when hit. This testbench does both at once.
7. **Coverage is stuck at 97%. What do you do?** Look at the holes one by one. Is the bin possible at all? If not, exclude it and write down why. Is it blocked by a constraint? Loosen it. Is it only rare? Change the weights or write a directed test.
8. **All tests pass and coverage is 100%. Are you finished?** Not yet. Are the checkers active? Is the plan complete? Is the rate of new bugs near zero? Bug injection answers the first question.
9. **Why give every random run a seed?** To repeat a failure exactly. A random failure that cannot be repeated cannot be fixed.
10. **How do you check the reference model?** With a second independent source: published vectors, another model, or here a real processor. And write it in a different style from the RTL.
11. **Why predict `in_ready` as well?** A needless stall gives correct data. Only a cycle-accurate check sees it. Two of the injected bugs are of this kind.
12. **What is DPI-C?** A standard way to call C functions from SystemVerilog. Models are often written in C or C++, because that is fast and the software team can share them.
13. **What does `dist` do, and `:=` against `:/`?** It gives weights. `[1:4] := 10` gives each value the weight 10. `[1:4] :/ 10` shares the 10 between them.
14. **Why does `solve a before b` exist?** It changes the probabilities, not the legal solutions. Here the operation is chosen first, so rare operand rules do not make an operation rare.

## Extensions to try
- Let the weights learn: give more weight to choices that recently opened new bins.
- Add a coverage point for three operations in a row, and look again at bug 102.
- Port the testbench to UVM. The parts have the same names there: sequence, driver, monitor, scoreboard, subscriber.
- Prove the 8-bit datapath equal to the model with a formal tool, and compare the effort.
- Add a divider with a variable number of clocks, which makes the shadow much more interesting.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
