# Scan Chains and Logic BIST, with Fault Simulation and ATPG (Verilog)

Design for test (DFT) from start to finish on a small core: scan insertion on the synthesised netlist, a logic BIST with LFSR and MISR, fault simulation of every stuck-at fault, and test patterns made with a SAT solver for the faults that BIST misses.

| Item | Value |
|---|---|
| Core under test | Command-driven 8-bit ALU with a 14-bit timer, 337 gates after scan insertion |
| Scan | 56 cells in 4 chains of 14, with input wrapper cells and one test point |
| BIST | 24-bit LFSR, phase shifter, 16-bit MISR, 1024 patterns in 15,377 clocks |
| Verification | 953,719 checks, 0 errors |
| Fault simulation | All 2,534 stuck-at faults run through the complete BIST. Every signature equals the Python prediction |
| Coverage by BIST | 97.63 % of all faults, 95.81 % of the 1,408 collapsed faults |
| Final coverage | 1,402 of 1,408 collapsed faults. The other 6 are proved untestable |
| Formal proof | Scan insertion did not change the function (Yosys) |
| Bug injection | 29 deliberate bugs, all caught |
| Lint | Verilator `-Wall` (names and unused signals waived): clean |

## Why test logic exists
Verification asks "is the design right?" and is done once. **Test asks "was this chip made right?"** and is done on every chip. A particle can short a wire to ground. The usual model for this is the **stuck-at fault**: one gate pin is always 0 or always 1. To find it, you must

1. **control** the circuit so that the pin should have the opposite value, and
2. **observe** the difference at a place you can measure.

With flip-flops buried in the chip, both are hard. Scan and BIST make them easy.

## Block diagram
```mermaid
flowchart LR
    START[bist_start] --> CTRL[BIST controller]
    CTRL -->|seed, enable| LFSR[24-bit LFSR]
    LFSR --> PS[Phase shifter] --> SI{BIST or tester?}
    ATE[Tester pins scan_in] --> SI
    SI --> CH[4 scan chains x 14 cells<br/>around the core logic]
    CH --> MISR[16-bit MISR] --> CMP{= golden?} --> PASS[bist_pass]
    CH --> SO[Tester pins scan_out]
    CTRL -->|scan enable| CH
    CTRL -->|enable| MISR
    PIN[Functional pins] --> W[Input wrapper cells] --> CH
```

## How it works
### 1. Scan cell
A scan flip-flop has a multiplexer in front of it (`scan_dff.v`). With `scan_en = 1` all flip-flops form shift registers, the **scan chains**. With `scan_en = 0` they capture normal data. One test pattern is:

- **shift** 14 clocks: load any state you like
- **capture** 1 clock: the logic computes, the result goes into the flip-flops
- **shift** 14 clocks: read the result, while the next pattern goes in

A sequential circuit has become a combinational one. That is the whole idea.

### 2. Scan insertion
`rtl/core.v` contains no test logic. `tools/scan_insert.py` works on the synthesised netlist, as commercial tools do. It replaces the 39 flip-flops, stitches the chains, and adds:

- **13 input wrapper cells.** In test mode the core is driven from the chain and not from the pins.
- **2 output cells** for outputs that come from logic (`parity`, `irq`).
- **1 test point** (see below) and 1 dummy cell, so that all chains have the same length.

### 3. Pattern generator (LFSR and phase shifter)
The LFSR makes pseudo-random bits from a few XOR gates. With a primitive polynomial it visits all 2^24 - 1 non-zero states.

Neighbouring LFSR stages carry the same stream, one clock apart. The **phase shifter** XORs three stages for each chain. This gives the same sequence from a far-away starting point, at least 4,118,525 clocks apart here.

### 4. Response compaction (MISR)
Storing 1024 expected responses on the chip would be absurd. The MISR is an LFSR with data XORed in. It keeps the remainder of a polynomial division, like a CRC. After the run, 16 bits decide: equal to the golden signature or not.

### 5. Controller
`IDLE -> INIT -> SHIFT -> CAPTURE -> SHIFT ... -> CHECK -> CLEAN`. A run takes 15 x patterns + 17 clocks. Four details matter:

- **The first unload is not compacted.** The core state before BIST is unknown. A single X in a MISR destroys the signature.
- **The pins are blocked**, for the same reason.
- **Outputs are forced to 0**, so the rest of the chip does not see noise such as a false `irq`.
- **The core is reset afterwards**, because it is full of random data.

## Waveform
A BIST run with only two patterns. `misr_en` stays low in the first shift phase. The two gaps in `scan_shift` are the capture clocks. The last signature, 73E2, is the golden value for two patterns.

![waveform](docs/waveform.png)

## Results
### Which faults does BIST find?
Collapsed coverage in percent after N patterns (`sim/coverage.log`):

| Design | 1 | 4 | 16 | 64 | 256 | 1024 | Core faults missed |
|---|---|---|---|---|---|---|---|
| **Test point + phase shifter** | 31.61 | 51.85 | 78.62 | 90.48 | 95.24 | **95.81** | **6** |
| No test point | 31.24 | 50.57 | 76.03 | 87.73 | 92.15 | 93.65 | 37 |
| No phase shifter | 38.21 | 65.48 | 80.18 | 91.26 | 91.97 | 92.05 | 59 |
| Neither | 37.45 | 61.77 | 76.18 | 89.59 | 91.01 | 91.80 | 63 |

**One test point beats 16 times the patterns.** The upper half of the timer counts only when seven lower bits, `run` and `tmr_en` are all 1. Random data does this once in 512 patterns, and carries further up are rarer still. Such logic is called **random-pattern resistant**. Without the test point, even 16,384 patterns miss 11 core faults. An OR gate that forces this carry in test mode brings it to 6 with 1,024 patterns, and those 6 cannot be found by anyone.

**Without a phase shifter the coverage starts better but stops early.** The chains hold shifted copies of each other, so some combinations never appear, however long you wait.

### What about the faults that BIST misses?
59 collapsed faults remain. `tools/atpg.py` builds a good and a faulty copy of the circuit for each one and asks a SAT solver for an input that makes them differ:

| Group | Faults | Solution |
|---|---|---|
| Pin side of the input wrapper cells | 39 | 4 tester patterns, 74 clocks |
| Faults that keep a part of the chip in test mode | 14 | Functional test |
| Redundant logic | 6 | No test exists, proved by SAT |

Example of a **redundant** fault: with input B of NAND gate `n182` stuck at 1, the internal signal "this is XOR" (`n183`) also switches on for the OR instruction. Follow it in `netlist/core_scan.v`: it goes to two places, and in both of them another gate that recognises OR (`n193` and `n187`) already decides the result. The gate is broken, but the core can never give a wrong answer.

### BIST or tester patterns?
| | Logic BIST | Deterministic patterns |
|---|---|---|
| Patterns | 1,024 pseudo-random | 43 from SAT |
| Clocks | 15,377 | 659 |
| Tester memory | a 16-bit signature | 4,816 bits |
| Collapsed faults found | 1,349 | 1,375 |
| Works without a tester, in the field | Yes | No |

Real chips use both: BIST for self-test in the car or the server, compressed tester patterns in the factory.

### Can the MISR hide a fault?
Yes. A wrong response can leave the right signature by chance, called **aliasing**. Theory says the probability is about 2^-n for n bits. Measured with 20 LFSR seeds and 26,496 detected faults:

| MISR width | Aliased | Expected |
|---|---|---|
| 4 | 1,649 | 1,656 |
| 6 | 465 | 414 |
| 8 | 100 | 103.5 |
| 10 | 26 | 25.9 |
| 12 | 3 | 6.5 |
| 16 | 1 | 0.4 |

With the seed and pattern count of this design, no fault is hidden.

### Cost
| | Gates | Flip-flops |
|---|---|---|
| Core alone | 234 | 39 |
| With scan, wrapper cells, test point | 402 | 56 |
| With BIST | 663 | 128 |

This looks terrible because the core is tiny. The BIST part hardly grows with the core, so on a real block it almost disappears.

## Test plan
| Test | What it proves |
|---|---|
| Units | LFSR widths 2 to 16 in both forms visit every state once. The MISR equals polynomial long division |
| T1, T6 | Functional mode equals a reference model, before and directly after BIST |
| T2 | Every chain passes data unchanged, in order, in 14 clocks |
| T3 | 5,000 random states: load, capture, unload, all 56 bits compared with the reference model |
| T4 | The SAT patterns give the predicted responses |
| T5 | BIST with X on all pins, 11 lengths, signature and exact clock count |
| T7 | BIST from an unknown (X) core state gives the same signature |
| T8 | All 16 golden values with one wrong bit fail |
| T9 | 400 single wrong response bits all change the signature |
| T10 | Start in test mode, reset during BIST, `test_mode` during BIST |
| Fault simulation | All 2,534 faults, one after the other, in the complete chip |
| Equivalence | With `test_mode = 0`, original RTL = scan netlist, for all inputs |

The signatures are predicted by a separate Python model that simulates all faults in parallel: each wire is one large integer, and bit k belongs to the chip with fault k.

## Three things that went wrong, and what they teach
**The test point did more than I expected.** Test T3 failed on timer bit 6. The RTL uses the net `half` only for the upper half of the timer. Synthesis noticed that bit 6 also becomes 0 when `half` is 1 and used the net there too, so forcing it changes bit 6 as well. This is harmless, because it happens only in test mode, but the reference model had to know it. **A test point acts on the netlist, not on your RTL.**

**The fault simulation passed without checking anything.** It printed "0 mismatches", but also "0 of 21 signatures equal". An optimisation in Verilator 5.020 had dropped the updates of the counters. The flag `-fno-life` avoids it. `make faultsim` now first plants two wrong predictions and requires exactly two mismatches. **Always check that your checker can fail.**

**Two independent models found a mistake that one would have hidden.** In the first complete run, 2,531 of 2,535 signatures agreed. The other 4 belonged to the first cell of each chain with its scan enable stuck at 1. Such a cell takes `scan_in` in the capture clock. My Python model assumed 0 there, but in the hardware the LFSR still drives that wire. The RTL was right and the model was wrong. **Explain every mismatch, even when 99.8 % agree.**

## What is not covered
- Only stuck-at faults. Delay faults need two capture clocks at full speed (launch-on-capture or launch-on-shift).
- Faults in the BIST hardware itself, and on the clock and reset nets, are not in the fault list.
- In fault simulation the functional pins are held at 0.
- One clock domain. More domains need lock-up latches between chain segments and separate capture clocks.

## Run it
```bash
make sim        # unit tests and chip test, about 15 seconds
make lint
make synth
make dft        # the complete flow: synthesis, scan insertion, fault simulation, ATPG
make faultsim   # all faults in Verilog, some minutes, needs Verilator 5
make equiv
make bugs
```
`make dft` rewrites `netlist/`. `netlist/core_scan.v` is generated but readable, and worth opening.

## Interview questions
1. **What is the difference between verification and test?** Verification checks the design, once. Test checks each manufactured chip for defects.
2. **What are controllability and observability?** How easily you can set a node to 0 or 1, and how easily you can see its value at an output or scan cell.
3. **What happens in shift and in capture?** Shift (`scan_en = 1`): the chain moves by one cell per clock. Capture (`scan_en = 0`): one clock, and flip-flops take the outputs of the logic.
4. **How do you calculate scan test time?** About (patterns + 1) x chain length + patterns clocks. Here 1025 x 14 + 1024 = 15,374, plus 3 for control. More, shorter chains reduce it.
5. **What is fault collapsing?** Grouping faults that no test can tell apart. For an AND gate, any input stuck at 0 is the same as the output stuck at 0. Here 2,534 faults become 1,408.
6. **Fault coverage or test coverage?** Fault coverage = detected / all faults. Test coverage = detected / testable faults, without the ones proved untestable.
7. **Why must X values not reach the MISR?** One unknown bit spreads through the feedback and the signature is useless. Tester patterns can simply mask that bit.
8. **Why can't an LFSR start from zero?** The XOR of zeros is zero, so it would stay there. That is also why the period is 2^n - 1 and not 2^n.
9. **LFSR or MISR, what differs?** A MISR is an LFSR with one data input per stage. The LFSR makes patterns, the MISR compresses responses.
10. **What is a random-pattern-resistant fault, and what helps?** One that needs a rare input, like a wide AND or a counter carry. Test points, weighted patterns, reseeding or a few deterministic patterns help.
11. **What does a scan design rule check look for?** Clocks and asynchronous resets controllable from pins, no combinational loops, no latches or tri-state buses in unsafe states, all flip-flops in a chain.
12. **Why does scan shift often run slowly?** In shift nearly all flip-flops toggle, so power and IR drop are much higher than in normal use.
13. **What is a lock-up latch?** A latch between two chain segments with different clocks. It holds the data for half a cycle and prevents hold violations from skew.
14. **What does a redundant fault tell you?** The logic contains something that is not needed. It costs area and can hide other faults, though removing it isn't always worth it.
15. **How do you locate a fault after BIST fails?** Run with fewer patterns and compare the signature each time. A binary search finds the first failing pattern. `bist_npat` is an input for this reason.

## Extensions to try
Transition faults with two capture clocks, reseeding of the LFSR in place of the test point, a memory BIST with a March C- algorithm, a JTAG port to start the BIST, or your own PODEM in place of the SAT solver.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
