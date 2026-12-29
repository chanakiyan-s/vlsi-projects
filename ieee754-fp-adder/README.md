# IEEE 754 Floating-Point Adder (Verilog)

Adds and subtracts floating-point numbers of any size, from 6-bit toys to float64, one result per clock. It follows the full standard: subnormal numbers, signed zeros, infinities, NaNs, 5 rounding modes and exception flags. The core comes in two versions, a simple one and a faster **dual-path** one, that give exactly the same bits.

| Item | Value |
|---|---|
| Default format | float32: 1 sign, 8 exponent and 23 fraction bits (`EW`, `FW` parameters) |
| Speed | One result per clock. Latency: 4 clocks (dual path) or 5 (single path) |
| Simulation | **7,643,120 checks, 0 errors**: 14 configurations. Three small formats tested with **every** pair of inputs |
| Against a real FPU | 400 million random operations (float32 and float64), results and flags equal to the computer's own |
| Formal proof | float16 equals an exact specification for **all** 2^36 inputs. Dual path = single path for all inputs, up to float64 |
| Bug injection | 24 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 14 configurations |
| Synthesis (Yosys) | 1,852 generic cells, 191 of them flip-flops (float32, dual path) |

## Block diagram
```mermaid
flowchart LR
    AB[a, b, sub] --> P[fp_prep<br/>sort by size<br/>find special cases]
    P --> AL[FAR: fp_align<br/>long right shift]
    P --> ND[NEAR: subtract<br/>shift by 0 or 1]
    AL --> AD[add or subtract<br/>shift by at most 1]
    ND --> NO[fp_norm<br/>count leading zeros<br/>long left shift]
    AD --> M{{which path?}}
    NO --> M
    M --> R[fp_round<br/>round, overflow,<br/>special values]
    R --> O[result, flags]
```

| File | What it is |
|---|---|
| `rtl/fp_adder.v` | Top. `DUAL` selects the version |
| `rtl/fp_add_single.v`, `fp_add_dual.v` | The two pipelines |
| `rtl/fp_prep.v` | Unpacks, sorts, detects special cases |
| `rtl/fp_align.v` | Right shift with guard, round and sticky bits |
| `rtl/fp_norm.v`, `fp_lzc.v` | Left shift, leading-zero counter |
| `rtl/fp_round.v` | Rounding, overflow, final result |

## What is in a float
```
value = (-1)^sign * 1.fraction * 2^(exponent - bias)       bias = 127 for float32
```

| Exponent field | Fraction | Meaning |
|---|---|---|
| all zeros | 0 | Zero (+0 and -0 both exist) |
| all zeros | not 0 | Subnormal: `0.fraction`, with the scale of exponent field 1 |
| anything between | any | Normal number, with a hidden leading 1 |
| all ones | 0 | Infinity |
| all ones | not 0 | NaN, "not a number" |

## How it works, step by step
Example: 10 - 3, which is `1.010 x 2^3 - 1.100 x 2^1`.

1. **Sort.** Put the larger number first. Without the sign bit, floats compare like plain integers. The later subtraction can now never go negative.
2. **Align.** Shift the smaller number right by the exponent difference, 2: `1.100` becomes `0.011`.
3. **Add or subtract** the significands: `1.010 - 0.011 = 0.111`.
4. **Normalise.** Shift left until the first bit is 1, and lower the exponent by the same amount: `1.110 x 2^2` = 7.
5. **Round** to the bits that fit. Here nothing is lost.

### Guard, round and sticky
Aligning can shift bits out on the right, for float32 by over 250 places. Keeping them all would need a huge adder. Three extra bits are enough:
- **Guard:** the first bit that does not fit, worth half of the last bit
- **Round:** one more, because the result may move left by one place
- **Sticky:** 1 if *any* lower bit was 1

They answer the only question rounding asks: is the lost part zero, less than half, exactly half, or more than half?

### Rounding modes

| `rm` | Name | Rule |
|---|---|---|
| 0 | RNE | Nearest. An exact tie goes to the even neighbour. The normal choice |
| 1 | RTZ | Towards zero (cut off) |
| 2 | RDN | Down, towards -infinity |
| 3 | RUP | Up, towards +infinity |
| 4 | RMM | Nearest. A tie goes away from zero |

These are the codes of RISC-V. Codes 5 to 7 are reserved there; this design treats them as RNE.

**A neat trick:** the exponent and fraction are rounded up as *one* integer. If the fraction is all ones, the carry runs into the exponent. That turns 1.99...9 into 2.0, and the largest number into infinity, with no extra logic.

## Why two paths?
The single path has two long shifters, one after the other: align, then normalise. But no operation needs both:

| Path | When | Align | Normalise |
|---|---|---|---|
| **Near** | Subtracting, exponents differ by 0 or 1 | 0 or 1 place | Any distance |
| **Far** | Everything else | Any distance | At most 1 place |

Leading bits can only cancel in large numbers when the two values are close. If the exponents differ by 2 or more, the result is still more than half of the larger number. So both paths run side by side, each with one long shifter, and the right one is picked. This saves a clock.

Mapped to 2-input gates and 2:1 muxes (`make compare`). Depth is the longest chain of those between registers. It is a rough guide to speed, not a timing report.

| Format | Core | Gates | Flip-flops | Depth | Clocks |
|---|---|---|---|---|---|
| float16 | Single | 710 | 124 | 25 | 5 |
| float16 | Dual | 832 | 109 | 25 | 4 |
| bfloat16 | Single | 697 | 121 | 29 | 5 |
| bfloat16 | Dual | 815 | 103 | 29 | 4 |
| float32 | Single | 1,414 | 209 | 33 | 5 |
| float32 | Dual | 1,653 | 191 | 33 | 4 |
| float64 | Single | 2,824 | 382 | 38 | 5 |
| float64 | Dual | 3,543 | 361 | 38 | 4 |

The dual path pays for the saved clock with 17% more gates in float32.

**The tool matters as much as the RTL.** The same float32 design has depth 56, 33 or 24, depending only on the ABC script:

| Script | Gates | Depth |
|---|---|---|
| Default, saves gates | 1,536 | 56 |
| Keeps the adder structure (table above) | 1,653 | 33 |
| Restructured for speed | 2,480 | 24 |

The default script finds the fast carry trees too expensive and turns them back into slow ripple-carry chains. A real flow would be told the clock period and would do this only where there is time to spare.

## Flags

| Bit | Name | Set when |
|---|---|---|
| 4 | NV | Invalid: infinity - infinity, or a signalling NaN |
| 3 | DZ | Divide by zero: never for an adder |
| 2 | OF | The rounded result is too large |
| 1 | UF | Underflow: **never for an adder** |
| 0 | NX | Inexact: the result was rounded |

Why no underflow? Every float is a whole multiple of the smallest subnormal, so every sum is too. A tiny result therefore always fits exactly, and the flag needs a result that is tiny *and* inexact. The computer's FPU agrees: 0 underflows in 400 million operations.

## Test plan
`tb/fp_ref.v` predicts every result in a completely different way. It turns both floats into very wide integers (over 2,100 bits for float64), adds them exactly and rounds once. It has no alignment and no sticky bit, so it can't share a mistake with the RTL.

| Test | What it proves |
|---|---|
| Known cases | 42 float32 cases worked out by hand, independent of the reference model |
| Every pair | All inputs, both operations, all 5 rounding modes: FP8 E5M2 (used in AI chips) and two 6-bit formats |
| Random | float16, bfloat16, float32, float64, aimed at ties, cancellation, subnormals, overflow and NaNs |
| Handshake | Input gaps, refused results, resets at random moments, against a cycle model |
| Coverage | The test **fails** if any difficult case never happened |

### Against real hardware
`make fpu` compiles the RTL to C++ with Verilator and compares it with the floating-point unit of your computer (x86), 100 million times for each format and core. x86 has no RMM mode, so that one is covered by the other tests.

### Formal proof
Random tests can't cover float32: there are 2^68 inputs. `make prove` shows equality for *all* inputs instead, by asking a SAT solver for an input where two circuits differ.

| Claim | Result |
|---|---|
| FP8, both cores = specification | Proved in 6 to 7 s each |
| float16, dual path = specification | Proved in 72 s, split into 1,024 cases |
| Dual = single path: float16, bfloat16, float32, float64 | Proved in 1 to 9 s each |

- **Registers become wires.** The pipeline has no feedback, so without stalls each result depends on one input only. The proof covers the arithmetic; the handshake is covered by simulation.
- **Splitting.** The float16 proof did not finish within the few minutes I gave it in one piece. With both exponents fixed the shifts are constant and each piece is easy. All 32 x 32 exponent pairs together still cover everything.
- **float32 and float64** are not proved against the specification, only against each other. Their correctness rests on that proof plus the FPU comparison and the simulation.

### Three mistakes I made
1. **An empty proof.** My first proofs all "passed" in 0.00 s. I had tied the clock to 0, so Yosys removed the whole design and compared nothing with nothing. Now `make prove` also runs a damaged copy, and must find the difference.
2. **`small` is a Verilog keyword.** It is an old charge strength, like `large` and `medium`. Using it as a signal name gives a confusing syntax error.
3. **A testbench that missed short resets.** The RTL has an asynchronous reset, but my model only looked at reset once per clock. A 1 ns pulse emptied the pipeline and not the model.

## Waveform
Five operations in a row, results 4 clocks later:

| Operation | Result | Note |
|---|---|---|
| 1.5 + 2.25 | `40700000` = 3.75 | Exact |
| 1.0000001 - 1 | `34000000` = 2^-23 | `near2` is high: 23 places cancelled |
| 1 + 2^-24, RNE | `3F800000` = 1 | A tie, goes to even. Flag 1 = inexact |
| 1 + 2^-24, RUP | `3F800001` | The same sum, rounded up |
| infinity - infinity | `7FC00000` = NaN | Flag `10` (hex) = invalid |

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # about 2 minutes
make lint
make synth
make bugs      # about 1 minute
make prove     # about 2 minutes
make fpu       # about 3 minutes, needs an x86 computer
make compare   # size and depth
```

## Interview questions
1. **What are the steps of floating-point addition?** Compare exponents, align the smaller number, add or subtract, normalise, round, and handle special cases.
2. **Why is adding floats harder than multiplying them?** Multiplication needs no alignment, and its result needs at most one place of normalisation (for normal numbers). Addition needs a variable shift before *and* after.
3. **What are guard, round and sticky bits?** Three extra bits that hold just enough about the shifted-out part to round as if the result had been calculated exactly.
4. **Why round ties to even?** Always rounding ties up makes long sums drift upwards. To even goes up and down equally often.
5. **What is massive cancellation?** Subtracting two close numbers removes the leading bits. The subtraction itself is exact, but errors the inputs already had become large in comparison.
6. **Is the near path ever rounded?** Yes, but only if the exponents differ by 1 and nothing cancels. Then one guard bit is left over.
7. **Why support subnormals?** Without them, `a - b` could be 0 although a is not equal to b. They cost little in an adder: the hidden bit becomes 0, and the left shift must stop at exponent 1.
8. **Is float addition associative?** No. In float32, (2^24 + 1) + 1 = 2^24, but 2^24 + (1 + 1) = 2^24 + 2.
9. **What is x - x?** +0, or -0 when rounding down. But -0 + -0 = -0.
10. **Can rounding cause overflow?** Yes. The largest number plus half of its last bit rounds to infinity in RNE.
11. **What does a leading-zero anticipator do?** It estimates the shift from the inputs *while* the subtraction is running, instead of counting zeros afterwards. It can be wrong by one, so a correction follows.
12. **Why does AI hardware like bfloat16?** It has the same exponent range as float32 with a much shorter significand. The multiplier is far smaller, and converting is just cutting off 16 bits (with rounding if you want it).
13. **Simulation or formal for datapaths?** Both. Formal covers all inputs, but wide formats must be split into cases or proved against a simpler design. Simulation also covers the handshake and the environment.

## Extensions to try
Add a leading-zero anticipator, switch off the unused path to save power, add a multiplier and build a fused multiply-add, or prove float32 against the specification by splitting on the exponent difference.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
