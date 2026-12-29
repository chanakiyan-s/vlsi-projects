# Booth-Wallace Multiplier (Verilog)

A fast integer multiplier built by hand: radix-4 **Booth** recoding halves the rows to add, a **Wallace** or **Dadda** tree squeezes them down to two, and one ordinary adder finishes. Every piece can be swapped by a parameter, so six architectures can be compared on equal terms. It can also add a third number for free (multiply-accumulate).

| Item | Value |
|---|---|
| Default size | 16 x 16 bits, 32-bit result (`W` parameter, any width from 4) |
| Signs | Signed or unsigned, chosen per operand and per operation: RISC-V `MUL`, `MULH`, `MULHSU`, `MULHU` in one core |
| Speed | One result per clock, latency 0 to 3 clocks (`PIPE`) |
| Simulation | **1,909,048 checks, 0 errors**: 72 configurations, widths 4 to 64. W = 4, 5 and 8 with **every** input |
| Against a real CPU | 40 million random `a * b + c` (32 and 64 bits), equal to the computer's own multiplier |
| Formal proof | Different architectures proved equal for all inputs, up to W = 9 |
| Bug injection | 24 deliberate bugs, all caught |
| Lint | Verilator `-Wall` (unused-signal and file-name warnings off): clean in 48 configurations |
| Synthesis (Yosys) | 1,755 generic cells, 263 of them flip-flops (default design) |

## Block diagram
```mermaid
flowchart LR
    A[a, sign] --> PP
    B[b, sign] --> E[booth_enc<br/>3 bits to 1 digit] --> PP[pp_booth<br/>9 rows]
    PP --> R1[/register/]
    C[c, optional] --> R1
    R1 --> T[Wallace or Dadda tree<br/>9 rows to 2, no carry chain]
    T --> R2[/register/]
    R2 --> S[one normal adder]
    S --> R3[/register/] --> P[p]
```

| Parameter | Values |
|---|---|
| `BOOTH` | 1 = Booth rows, 0 = plain AND rows (Baugh-Wooley) |
| `TREE` | 0 = linear chain, 1 = Wallace, 2 = Dadda |
| `MAC` | 1 = the result is `a * b + c` |
| `PIPE` | Number of registers, 0 to 3 |

| File | What it is |
|---|---|
| `rtl/booth_wallace_mult.v` | Top: operand signs, pipeline, final adder |
| `rtl/booth_enc.v`, `pp_booth.v` | Booth digits and rows |
| `rtl/pp_and.v` | Plain rows, for comparison |
| `rtl/tree_wallace.v`, `tree_dadda.v`, `tree_linear.v` | Three ways to add the rows |
| `rtl/csa_row.v`, `full_adder.v`, `half_adder.v` | Building blocks |

## How it works, step by step
Multiplying on paper has two parts: write one row per digit, then add the rows. A fast multiplier improves both.

### 1. Fewer rows: Booth recoding
Plain binary needs one row per bit of `b`. Radix-4 Booth looks at two bits at a time, plus the top bit of the pair below, and picks a digit from -2 to +2:

| Bits | 000 | 001 | 010 | 011 | 100 | 101 | 110 | 111 |
|---|---|---|---|---|---|---|---|---|
| Digit | 0 | +1 | +1 | +2 | -2 | -1 | -1 | 0 |

Every one of these is easy to make: times 2 is a shift, a minus sign is an inversion plus 1. A plain base-4 digit would need times 3, which costs a real adder. Booth avoids it by writing 3 as 4 - 1.

**Example: 25 x 7.** 7 is `0111`. With a 0 added on the right, the groups are `110` = -1 and `011` = +2, so 7 = -1 + 2 x 4. Two rows instead of three: -25 + 200 = 175.

### 2. Signs without long rows
- **Signed or unsigned:** each operand gets one extra top bit: its sign bit if signed, 0 if unsigned. After that everything is signed. This is why W = 16 needs 9 digits, not 8.
- **The +1:** `-x` is `~x + 1`. The +1 is not added on the spot. It sits in the empty corner of the next row, so it costs no extra row (except when W is odd: then the top digit can be negative too, and its +1 needs a small row of its own. Tests with only 8, 16 and 32 bits would never reach that case).
- **Sign extension:** copying each sign bit all the way to the left would fill the tree with useless bits. A sign bit `s` in column `p` is worth `-s x 2^p`, and `-s = (1 - s) - 1`. So: invert the sign bit, and collect all the `-1` parts into one constant, worked out before synthesis. It becomes a `1` in front of each row and the pattern `~s s s` in the first row.

### 3. Adding rows without waiting for carries
Adding 9 rows with 8 normal adders is slow. A **carry-save adder** is just a row of full adders. It turns three numbers into two (sums and carries) in *one* full-adder delay, for any width, because no carry moves sideways.

| Tree | Idea | Levels, 9 rows | Levels, 33 rows |
|---|---|---|---|
| Linear | Add one row after another | 7 | 31 |
| Wallace | Reduce as much as possible, as early as possible | 4 | 8 |
| Dadda | Reduce as *late* as possible, only down to 28, 19, 13, 9, 6, 4, 3, 2 | 4 | 8 |

Wallace and Dadda have the same number of levels. Dadda uses fewer adders, because it works on single columns of bits and does no more than each level needs. In `tree_dadda.v` a constant function plans the entire tree while the design is compiled, so one file fits every width.

### 4. One real addition
The two remaining numbers go into the only carry-propagate adder. **The addend `c` is simply one more row in the tree.** A separate accumulator would need a second long adder.

## Measured results
Combinational versions, mapped to 2-input gates (`make compare`). An XOR counts as one gate although it is bigger in reality, so these numbers show trends, not a timing or area report. "Fast" keeps the fast carry tree in the last adder.

| W | Architecture | Rows | Gates, small | Depth, small | Gates, fast | Depth, fast |
|---|---|---|---|---|---|---|
| 8 | AND + linear | 9 | 415 | 36 | 538 | 32 |
| 8 | AND + Wallace | 9 | 436 | 31 | 555 | 22 |
| 8 | AND + Dadda | 9 | 429 | 30 | 543 | 21 |
| 8 | Booth + linear | 5 | 445 | 35 | 487 | 26 |
| 8 | Booth + Wallace | 5 | 445 | 35 | 489 | 26 |
| 8 | Booth + Dadda | 5 | 412 | 34 | 475 | 25 |
| 8 | `a * b`, left to Yosys | - | 508 | 30 | 648 | 24 |
| 16 | AND + linear | 17 | 1,600 | 76 | 2,119 | 60 |
| 16 | AND + Wallace | 17 | 1,711 | 63 | 2,178 | 34 |
| 16 | AND + Dadda | 17 | 1,629 | 62 | 2,142 | 29 |
| 16 | Booth + linear | 9 | 1,633 | 67 | 1,715 | 42 |
| 16 | Booth + Wallace | 9 | 1,564 | 66 | 1,705 | 34 |
| 16 | Booth + Dadda | 9 | 1,496 | 66 | 1,670 | 32 |
| 16 | `a * b`, left to Yosys | - | 1,974 | 64 | 2,484 | 33 |
| 32 | AND + linear | 33 | 6,280 | 156 | 8,347 | 112 |
| 32 | AND + Wallace | 33 | 6,602 | 125 | 8,559 | 43 |
| 32 | AND + Dadda | 33 | 6,378 | 126 | 8,114 | 38 |
| 32 | Booth + linear | 17 | 6,194 | 131 | 6,280 | 70 |
| 32 | Booth + Wallace | 17 | 5,912 | 130 | 6,340 | 43 |
| 32 | Booth + Dadda | 17 | 5,706 | 130 | 6,039 | 41 |
| 32 | `a * b`, left to Yosys | - | 7,639 | 129 | 9,867 | 43 |

What I learned from it:
1. **The tree sets the speed.** For 32 bits, depth falls from 112 to 43 by rearranging the same adders. The linear chain grows with W, the trees only with its logarithm.
2. **Booth saves size here, not depth.** At 32 bits it needs 26% fewer gates than AND + Dadda, but its depth is 41 against 38. Half the rows saves only two levels of the tree, and the encoder and row selection use that up again.
3. **"Half the rows" is not half the gates.** Each Booth bit needs a selector and an inverter where a plain bit needs one AND gate.
4. **The gain shrinks with the width.** At 8 bits, Booth + Dadda saves only 12% of the gates of AND + Dadda, and it is deeper (25 against 21).
5. **The last adder matters.** The small script turns it into a ripple-carry adder, and then all trees look equally slow.

## Test plan
The expected result comes from the simulator's own wide multiplication, which knows nothing about Booth or trees.

| Test | What it proves |
|---|---|
| Known answers | 16 products worked out separately, so a wrong reference model would be noticed |
| Every input | All `a`, `b` and sign modes for W = 4, 5 and 8 |
| Corners | Pairs of 0, 1, -1, most negative, most positive, `0101..`, `1010..`, -2, in all sign modes |
| Single bits | One bit set in each operand: finds a wire in the wrong column |
| Random | Runs of ones, sparse and dense numbers, with gaps, stalls and resets shorter than a clock |
| Coverage | The test **fails** unless every Booth digit saw every bit pattern that can occur |
| Mask | No row bit may be 1 where the Dadda plan expects nothing |

### Against real hardware
`make cpu` compiles the RTL to C++ with Verilator and compares it with your computer's multiplier: 10 million operations for each of four designs (32 and 64 bits, Booth + Wallace and AND + Dadda).

### Why formal tools struggle with multipliers
`make sat` asks a SAT solver to prove that two versions are equal for all inputs:

| W | AND linear = Booth Wallace | Booth Wallace = Booth Dadda |
|---|---|---|
| 4 | 0.04 s | 0.04 s |
| 5 | 0.14 s | 0.05 s |
| 6 | 0.67 s | 0.14 s |
| 7 | 3.75 s | 0.97 s |
| 8 | 27.43 s | 3.74 s |
| 9 | 235.2 s | 1.21 s |

All of them are proved, but look at the first column: **each extra bit makes the proof about 6 times slower**. At that pace 16 bits would take around 2 years. The second pair is easier because both sides start from the same rows, so the solver finds matching signals inside. Real projects use special equivalence checkers that understand arithmetic, or split the problem: prove the rows, the tree and the adder separately. A deliberately damaged copy is checked too, to be sure the method can find a difference.

### Three mistakes I made
1. **One wide bus made simulation over 50 times slower.** The first Dadda tree kept a whole stage in one long vector. Every bit that changed woke up all its readers. With one small bus per column, the same test fell from 14 s to 0.2 s. The hardware is identical.
2. **A known answer that was wrong.** I typed the expected value of 1234567 x 7654321 by hand and got it wrong. Always work out such values with a tool, here Python.
3. **A synthesis script that never finished.** My first "fast" script used the ABC command `dch`, which searches for signals that are equal inside the circuit. On the 32-bit Booth + Wallace version I stopped it after about ten minutes. It seems to hit the same wall as the proofs above.

## Waveform
Six operations in a row with `c` added, results 3 clocks later. `ts_q` and `tc_q` are the two numbers that leave the tree: each pair adds up to `p` one clock later.

| Operation | `p` | Note |
|---|---|---|
| 25 x 7 | `AF` = 175 | |
| -3 x 5 | `FFFFFFF1` = -15 | |
| `FFFF` x `FFFF`, unsigned | `FFFE0001` | 65535 x 65535 |
| `FFFF` x `FFFF`, signed | `1` | -1 x -1. Same bits, other meaning |
| `FFFF` x `FFFF`, mixed | `FFFF0001` | -1 x 65535 |
| 25 x 7 + 1000 | `497` = 1175 | |

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # 7 to 10 minutes
make lint
make synth
make bugs      # about 2 minutes
make cpu       # about 6 minutes, needs a 64-bit computer
make compare   # size and depth, slow for 64 bits
make sat       # formal equivalence, about 5 minutes
```

## Interview questions
1. **What are the three parts of a fast multiplier?** Partial product generation, reduction to two rows, and a final carry-propagate adder.
2. **How does radix-4 Booth recoding work?** It scans three overlapping bits of the multiplier and picks a digit from {-2, -1, 0, 1, 2}. This halves the number of partial products.
3. **Why not radix-8?** It needs 3 x a, which takes a carry-propagate adder before the tree starts. It has fewer rows still, so it is sometimes used for very wide multipliers.
4. **Why can a carry-save adder be so fast?** Each bit position works alone. Carries are kept as a second number and only resolved once, at the end.
5. **Wallace or Dadda?** The same number of levels. Dadda needs fewer adder cells but leaves a slightly longer final adder. Wallace reduces early, so fewer bits cross a pipeline register in the middle of the tree.
6. **How many levels for 9 rows?** Four: 9, 6, 4, 3, 2. Each level leaves about 2/3 of the rows.
7. **How do you handle negative partial products?** Invert the row and add 1 in an unused position. Replace sign extension by an inverted sign bit and precomputed constants.
8. **Does the low half of a product depend on the signs?** No. The lower W bits are the same for signed and unsigned. That is why RISC-V has one `MUL` but three `MULH` versions.
9. **How do you build a MAC?** Feed the accumulator into the tree as one more row. For the highest speed, keep the running total in carry-save form and add the two halves only at the end.
10. **What is a 4:2 compressor?** A cell made of two full adders, reducing four rows to two. Its layout is more regular than a Wallace tree, and its delay is about 3 XORs instead of 4.
11. **Why are linear arrays also bad for power?** Signals arrive at each adder at very different times, so outputs switch several times before they settle (glitches). Trees have more balanced paths.
12. **Where would you put pipeline registers?** After the tree is natural: only 2 rows to store. Before the tree is costly: here up to 9 rows. Balance the delay of the stages, not their number of blocks.
13. **When do you write a multiplier by hand?** Rarely. Synthesis tools choose Booth and tree structures themselves from `a * b`, and FPGAs have DSP blocks. You need the theory to read reports, to pipeline well, and to merge additions into the tree.

## Extensions to try
Add 4:2 compressors, saturate or round the result for DSP use, keep an accumulator in carry-save form, or use the W = 24 version to build a float32 multiplier next to the [floating-point adder](../ieee754-fp-adder).

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
