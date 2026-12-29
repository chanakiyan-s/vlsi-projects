# CORDIC Sine and Cosine Generator (Verilog)

Calculates sin and cos of any angle using only shifts and additions: no multiplier, and no sine table. The core comes in two versions, pipelined (fast) and iterative (small), that give exactly the same bits. A small oscillator built on top turns it into a sine-wave generator.

| Item | Value |
|---|---|
| Default format | 16-bit angle (65,536 = one turn), 16-bit signed results (16,384 = 1.0) |
| Accuracy | Worst error **0.802 LSB**, checked for **all 65,536 angles**. 91.2% of results are the nearest possible value |
| Speed | Pipelined: one result per clock. Iterative: one every 17 clocks. Latency 18 clocks for both |
| Verification | **5,270,310 checks, 0 errors**: 7 core configurations and 2 oscillators |
| Second opinion | All 65,536 results of both cores equal a separate Python model |
| Bug injection | 18 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 5 configurations |
| Synthesis (Yosys) | Pipelined: 8,891 generic cells, 1,003 of them flip-flops |

## Block diagram
```mermaid
flowchart LR
    PH[phase] --> F[cordic_fold<br/>nearest multiple of 90 deg<br/>+ remainder]
    F -->|remainder z| R[cordic_rot x 16<br/>shift and add]
    K[cordic_gain<br/>x = 1/K, y = 0] --> R
    A[cordic_atan<br/>16 angle constants] --> R
    R -->|x, y| U[cordic_unfold<br/>round, swap, change sign]
    F -->|quadrant| U
    U --> O[sin, cos]
```

| File | What it is |
|---|---|
| `rtl/cordic_sincos.v` | Top. `PIPELINED` selects the version |
| `rtl/cordic_pipe.v` | 16 rotation stages with registers between them |
| `rtl/cordic_iter.v` | One rotation unit used 16 times |
| `rtl/cordic_rot.v` | One rotation step |
| `rtl/cordic_fold.v`, `cordic_unfold.v` | Range reduction, and undoing it |
| `rtl/cordic_atan.v`, `cordic_gain.v` | Constants, written by `tools/gen_tables.py` |
| `rtl/cordic_nco.v` | Oscillator: phase accumulator + CORDIC |

Parameters: `W` (result width), `PW` (angle width), `N` (rotations), `G` (guard bits).

## The idea
Take an arrow of length 1 lying on the x-axis and turn it by an angle. Its tip is then at (cos, sin). So a circuit that can *rotate an arrow* can calculate sine and cosine.

Rotating normally needs four multiplications:
```
x' = x*cos(a) - y*sin(a) = cos(a) * (x - y*tan(a))
y' = y*cos(a) + x*sin(a) = cos(a) * (y + x*tan(a))
```
CORDIC only uses angles where **tan(a) = 1/2, 1/4, 1/8, ...** Multiplying by those is a right shift. Any angle can be reached by adding or subtracting these special angles: 26.57, 14.04, 7.13, 3.58 degrees and so on, each about half the one before.

The `cos(a)` factor is left out, so every step makes the arrow slightly longer. The direction does not matter, because cos(a) = cos(-a). The total growth is therefore always the same number, K = 1.1644. Starting with length **1/K** instead of 1 cancels it, and costs nothing.

## How it works, step by step
1. **Fold.** The remainder after the nearest multiple of 90 degrees is always between -45 and +45 degrees.
2. **Rotate 16 times.** `z` is the angle still to go. If z is positive, turn forwards and subtract the step angle. If it is negative, turn back and add it.
3. **Round.** The core works with 6 extra bits. They are rounded away at the end.
4. **Unfold.** Turning by 90 degrees is just (cos, sin) -> (-sin, cos), a swap and a sign change.

The first steps for 30 degrees, taken from the simulation:

| After step | x (cos) | y (sin) | z, degrees to go | Next turn |
|---|---|---|---|---|
| start | 0.8588 | 0.0000 | 29.998 | forwards 26.57 |
| 1 | 0.8588 | 0.4294 | 3.433 | forwards 14.04 |
| 2 | 0.7514 | 0.6441 | -10.603 | back 7.13 |
| 3 | 0.8319 | 0.5502 | -3.478 | back 3.58 |
| 4 | 0.8663 | 0.4982 | 0.098 | forwards 1.79 |
| 16 | 0.8660 | 0.5000 | about 0 | |

### Two tricks worth knowing
**Angles as fractions of a turn.** With 2^16 = 360 degrees, the wrap from 359.99 to 0 degrees is ordinary binary overflow. The fold is almost free too: the top 2 bits are the quadrant, the next bit rounds it, and the remaining bits read as a *signed* number already are the remainder. It costs one 2-bit increment.

**Skipping the 45-degree step.** Textbook CORDIC starts with atan(1) = 45 degrees. After folding to the nearest multiple of 90 degrees, at most 45 degrees remain, and the other angles add up to 54.9. So step 0 is not needed: one pipeline stage less.

## How many steps and guard bits?
There are two sources of error, and each has its own cure:
- **Too few steps:** a little angle is left over. Each extra step halves it.
- **Bits lost in the shifts:** each `>>>` drops bits, and 16 of these losses add up. Guard bits make each loss smaller.

Worst error in LSBs over all 65,536 angles (`make study`):

| Steps | 0 guard bits | 2 | 4 | 6 | 8 |
|---|---|---|---|---|---|
| 10 | 21.01 | 17.02 | 16.51 | 16.41 | 16.41 |
| 14 | 10.01 | 3.02 | 1.86 | 1.52 | 1.46 |
| **16** | 10.01 | 3.02 | 1.30 | **0.80** | 0.75 |
| 18 | 12.00 | 3.02 | 1.11 | 0.68 | 0.57 |

Without guard bits, more steps stop helping at about 10 LSB, and 18 steps are *worse* than 16. The default is the smallest choice in this study with 16 steps that stays below 1 LSB with some margin. Perfect rounding would give 0.50.

![accuracy](docs/accuracy.png)

## Pipelined or iterative?
All logic mapped to 2-input gates and 2:1 muxes (`make compare`). Depth is the longest chain of those between registers. It is a rough guide to speed, not a timing report.

| Core | Bits | Steps | Gates | Flip-flops | Depth | Clocks per result |
|---|---|---|---|---|---|---|
| Pipelined | 12 | 12 | 3,419 | 565 | 36 | 1 |
| Iterative | 12 | 12 | 1,062 | 43 | 44 | 13 |
| Pipelined | 16 | 16 | 6,323 | 1,003 | 45 | 1 |
| Iterative | 16 | 16 | 1,455 | 55 | 51 | 17 |
| Pipelined | 24 | 24 | 14,404 | 2,153 | 62 | 1 |
| Iterative | 24 | 24 | 2,165 | 79 | 67 | 25 |

At 16 bits the pipeline needs 4.3 times the gates and 18 times the flip-flops for 17 times the results. The iterative core does not shrink by 16 times, because its shift distance changes every clock. It needs two **barrel shifters**, while in the pipeline each shift is fixed and is only wiring.

## The oscillator (NCO)
`cordic_nco` adds `step` to a 32-bit phase for every sample: `output frequency = step * sample rate / 2^32`. At 100 million samples per second the frequency resolution is 0.023 Hz. This circuit is found in radios, modems and signal generators.

| Measurement | Result |
|---|---|
| RTL output, 16,384 samples, 1,021 periods | Largest spur -113.3 dBc, signal to noise 91.5 dB |
| Python model, a tone that needs phase truncation | Largest spur -96.3 dBc |

The first tone uses only phases that 16 bits hold exactly, which flatters the design. Most frequencies don't, and cutting the 32-bit phase to 16 bits adds spurs at about **-6 dB per angle bit** (6.02 x 16 = 96.3). To improve this, widen `PW`, not `W`.

## Test plan
`tb/cordic_ref.v` predicts every output bit using floating-point numbers and constants from `$atan` and `$sqrt`. It shares no code or constants with the RTL. Matching it would not prove that the *algorithm* is accurate, so each result is also compared with the true `$sin` and `$cos`. The allowed error is calculated from theory, not adjusted until the test passes.

| Test | What it proves |
|---|---|
| T1 | Multiples of 45 degrees, plus and minus 2 steps. 0, 90, 180 and 270 degrees are exact |
| T2 | Every angle at full speed (random samples for the 32-bit angle). No DC offset over a turn, and sin(a + 90) = cos(a) bit for bit |
| T3 | Four mixtures of input gaps and refused outputs |
| T4 | Reset at every stage of a calculation |
| Oscillator | Frequency, phase shift, enable, clear and ready all changing at random |
| Monitors | Every clock: both handshake signals against a cycle model, and a refused result stays unchanged |

The exactness check in T1 only applies when `N >= W - 1`. One configuration has just 3 steps to test the small end. It is far less accurate (31.5 LSB of 256), as theory predicts (limit 32.7).

### A bug I hit
The constant 1/K first came from `always @(*) case (N)`. `N` is a parameter, so nothing in the block ever changes, and Icarus Verilog never ran it: 1/K stayed `x`. Synthesis would have built it correctly. The fix is a function in an `assign`. *A combinational block without a changing input may never execute in simulation.* SystemVerilog's `always_comb` avoids this, because it always runs once at time zero.

## Waveform
30 degrees (`1555`) in the iterative core. `z` shrinks towards 0 while `y` settles at `80000` = 0.5. `x` does not change in step 1, because y is still 0. The result `2000` / `376D` is 0.5 / 0.8660. The next angle, 150 degrees (`6AAB`), is accepted in the same clock as the rounding step.

![waveform](docs/waveform.png)

## Run it
```bash
make sim          # about 1 minute
make crosscheck   # after make sim, needs numpy
make lint
make synth
make bugs         # about 1 minute
make study        # accuracy table and plot
make compare      # size and depth
```

## Interview questions
1. **Why does CORDIC need no multiplier?** It only rotates by angles whose tangent is a power of two, so the multiplications become shifts.
2. **What is the CORDIC gain?** Each step stretches the vector by sqrt(1 + 2^-2i). The product is 1.6468 when starting at step 0, and 1.1644 here because step 0 is skipped. It is constant, because every step is always done, forwards or backwards.
3. **Why not skip a step when z is already 0?** Then the gain would depend on the angle and could not be cancelled by a constant.
4. **What range of angles works directly?** The sum of all step angles: 99.9 degrees with step 0, 54.9 without. Everything else needs range reduction.
5. **How many iterations for n bits?** About one per result bit, because each step halves the angle that is left.
6. **What are guard bits for?** Every shift drops low bits. About log2(N) extra bits, plus one or two, keep the sum of those losses below the final LSB.
7. **Why 1.0 = 2^14 and not 2^15 in 16 bits?** Signed 16-bit numbers stop at 32,767, so 2^15 does not fit and cos(0) would overflow. The price is one bit of resolution.
8. **CORDIC or a sine table?** A table is good for small widths or when block RAM is free. It roughly doubles with each angle bit, while CORDIC grows roughly with the square of the width (pipelined). A table with interpolation is also common when multipliers are available.
9. **What is vectoring mode?** The direction comes from the sign of y instead of z, driving y to 0. Then x becomes the magnitude and z the angle of the input: atan2 and square root of x^2 + y^2.
10. **What limits the clock speed?** The carry chain of one addition per stage. Faster designs use redundant (carry-save) arithmetic, but then the sign of z is hard to find.
11. **Why are the data registers not reset?** Only the valid bits decide if data counts. Leaving out the reset saves area and routing.
12. **What is the drawback of stopping the whole pipeline?** One `out_ready` signal drives the enable of about 1,000 flip-flops, which is a large fan-out. Skid buffers or a FIFO at the output solve this.

## Extensions to try
Add vectoring mode, do two rotations per clock in the iterative core, add dither to the oscillator to spread the spurs, or reduce the width of `z` in the later stages, where its top bits only repeat the sign.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
