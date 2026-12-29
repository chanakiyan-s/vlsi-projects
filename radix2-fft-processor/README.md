# Radix-2 FFT Processor: Streaming and One-Butterfly Versions (Verilog)

A fixed-point FFT and inverse FFT for any power-of-two size. It comes in two architectures with the same ports and **the same results, bit for bit**: a pipeline that takes one sample per clock, and a small engine with one butterfly. So you can compare speed and area directly.

| Item | Value |
|---|---|
| Size | N = 2^`LOGN`, tested from 4 to 1024 points |
| Width | `W`-bit real and imaginary data, `TW`-bit twiddles (tested 8 to 24 bits) |
| Per frame | Forward or inverse, and which stages divide by 2 |
| Rounding | Truncate, half up, or half to even (`RND`) |
| Overflow | Results clamp, and every bin that a clamped value reached is marked |
| Streaming, 256 points | One frame every **256 clocks**, 24 multipliers, first output after 291 clocks (548 in natural order) |
| One butterfly, 256 points | One frame every **1577 clocks**, 4 multipliers, first output after 1321 clocks |
| Simulation | 34 runs, **1,352,118 checks, 0 errors** |
| numpy | 694,176 output words equal to a separate Python model, 548,995 of them also compared with `numpy.fft` |
| Formal | 15 proofs by induction: memory sharing, and the 3-multiplier trick at small widths |
| Bug injection | 32 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 11 configurations |

## Block diagram
```mermaid
flowchart LR
    subgraph SDF[fft_r2sdf: one stage for each bit of the index, here N = 8]
      IN[samples in] --> S0[Stage 0<br/>delay 4<br/>multiplier]
      S0 --> S1[Stage 1<br/>delay 2<br/>only -j]
      S1 --> S2[Stage 2<br/>delay 1<br/>add, subtract]
      S2 --> RB[(Reorder buffer<br/>N words)] --> OUT[bins 0, 1, 2 ...]
    end
```
```mermaid
flowchart LR
    subgraph IT[fft_iter: one butterfly, used N/2 x log2 N times]
      I2[samples in] --> B0[(Bank 0<br/>N/2 words)] & B1[(Bank 1<br/>N/2 words)]
      B0 & B1 --> BF[Butterfly<br/>5-clock pipeline]
      ROM[(Twiddle ROM)] --> BF
      BF -->|write back in place| B0 & B1
      B0 & B1 --> O2[bins 0, 1, 2 ...]
    end
```

## The idea of the FFT
The DFT asks "how much of each frequency is in these N samples?":

`X[k] = sum of x[n] * W^(nk)`, with `W = exp(-j*2*pi/N)`

Done directly, that takes N² complex multiplications. For N = 1024 that is a million. The FFT splits the job in half. For the first and second half of the input, `a = x[n]` and `b = x[n + N/2]`:

* the **even** bins are an N/2-point DFT of `a + b`
* the **odd** bins are an N/2-point DFT of `(a - b) * W^n`

This pair of operations is the **butterfly**. Repeat the split log2 N times and only (N/2) x log2 N multiplications are left: 5,120 for N = 1024, which is 200 times fewer. Splitting the output into even and odd bins is called **decimation in frequency (DIF)**. It is also why the results come out in **bit-reversed order**: the first split sorts by the lowest bit of k, the next by the second lowest, and so on.

## How the streaming version works
A stage with delay L works on blocks of 2L samples (`rtl/sdf_stage.v`):

1. **First half:** store the L samples. Nothing can be calculated yet, because `b` hasn't arrived.
2. **Second half:** each arriving sample is `b`, and its partner `a` comes out of the memory. Send `a + b` on. Put `a - b` in the place that `a` has just left. This reuse of the delay memory gives the design its name, **single-path delay feedback**.
3. **Drain:** send the L stored differences, multiplied by the twiddle factor. At the same time, the first half of the next block fills the memory.

So the stage always has something useful to send, and samples can flow at one per clock for ever. The delays are N/2, N/4 ... 1, which add up to only N - 1 words.

**The last two stages need no multiplier.** Their twiddles are 1 and -j, and multiplying by -j is just a swap and a sign: `(x + jy) * -j = y - jx`.

**The last frame gets out on its own.** Many SDF designs move only when a new sample arrives, so somebody has to push N dummy samples to get the last frame. Here, draining has its own counter and doesn't wait for input. You can see this in the waveform. The risk is that a new sample overwrites a word that is not yet sent. The formal proof shows that this can't happen.

### Natural order with one buffer
The usual way to undo bit reversal is two N-word buffers used in turn. `rtl/bitrev_buffer.v` uses **one**. Every word that is read frees its place for a word of the next frame in the same clock. That frame is then stored in a different order, but it isn't chaos: reversing the bits twice gives the original order, so the addressing just alternates between normal and reversed.

## How the one-butterfly version works
1. **Load** N samples, **run** log2 N stages over the same memory, **unload** N results.
2. Each clock reads two words (`a`, `b`) and writes two words. That normally needs a four-port memory.
3. **The trick is two banks, chosen by the parity of the address** (the XOR of all its bits). The two addresses of a butterfly differ in exactly one bit, so one has even parity and the other odd. They are *always* in different banks, in every stage.
4. The butterfly has 5 pipeline registers, so each stage waits 5 clocks before the next one starts. Otherwise it would read old values.
5. Reading at bit-reversed addresses gives natural order for free.

Clocks per frame: `N + log2(N) * (N/2 + 5) + N + 1`.

## Fixed-point details that matter
**Growth.** A butterfly adds two numbers, so values can double in each stage. `s_sched` says which stages divide by 2. All ones gives DFT/N.

**One rounding, not two.** The product has extra fraction bits, and scaling drops one more. The design does both in a single rounding step. Rounding twice adds noise.

**Twiddle format.** With 16 bits, the usual Q1.15 format can't hold +1.0. The largest value is 0.99997. This design uses Q2.14, where 1.0 and -1.0 are exact. That is why the sum can simply go through the multiplier with a twiddle of 1.0, and why a constant input gives *exactly* one non-zero bin (test T2).

**Dividing by 2 everywhere is not always safe.** Rotating a full-scale corner value like (32767, 32767) by 45 degrees makes its real part 41% bigger. With the real and imaginary parts at full scale, all 2,000 test frames clamped. With the complex *magnitude* limited to full scale, none did.

**The overflow mark travels with the data.** Each word carries one extra bit that says "a clamped value contributed to this". So `m_ovf` tells you exactly which bins you can't trust, not just that something went wrong.

**Inverse FFT for free.** Swap the real and imaginary parts at the input and at the output. The same hardware then calculates the inverse.

## Measured: what each architecture costs
Yosys generic gates, W = TW = 16. RAM and ROM are listed in bits and are not in the gate and flip-flop counts.

| Design | N | Multipliers | RAM bits | ROM bits | Gates | Flip-flops | Clocks per frame |
|---|---|---|---|---|---|---|---|
| Streaming, natural order | 64 | 16 | 4,317 | 1,920 | 38,272 | 1,849 | 64 |
| One butterfly | 64 | 4 | 2,112 | 1,024 | 9,703 | 525 | 351 |
| Streaming, natural order | 256 | 24 | 17,373 | 8,064 | 57,238 | 2,686 | 256 |
| Streaming, three-multiplier | 256 | 18 | 17,373 | 8,064 | 51,312 | 2,506 | 256 |
| One butterfly | 256 | 4 | 8,448 | 4,096 | 9,820 | 552 | 1,577 |
| Streaming, natural order | 1024 | 32 | 69,597 | 32,640 | 77,410 | 3,559 | 1,024 |
| One butterfly | 1024 | 4 | 33,792 | 16,384 | 10,496 | 578 | 7,219 |

* At 256 points, streaming is **6.2 times faster for 5.8 times the gates**. Neither one wastes hardware. You choose by the sample rate you need.
* The one-butterfly logic hardly grows with N. Only its memory and run time do.
* The three-multiplier version saves 25% of the multipliers and about 10% of the gates. On an FPGA the multipliers are DSP blocks, so there the 25% is what counts.

All rows are in `synth/compare.log`. `make synth` maps the memories to flip-flops as well, because no RAM macros are available. That is why `synth/yosys.log` shows much larger numbers.

## Measured: accuracy
![accuracy](docs/accuracy.png)

These numbers come from the Python model, which matches the RTL bit for bit.

**Rounding mode** (16-bit data, white input near full scale, output DFT/N, N = 256):

| Mode | Signal-to-noise ratio | Mean error |
|---|---|---|
| Truncate | 62.5 dB | -0.498 LSB |
| Half up | 63.5 dB | **+0.497 LSB** |
| Half to even | 66.8 dB | -0.001 LSB |

The surprise is **half up**. It is the rounding most people write (`+ 0.5`, then truncate), and it is hardly better than truncating here. When you divide an integer by 2, the result is an exact tie *half of the time*, and half up always pushes a tie the same way. The errors add up over the stages. Rounding ties to even costs a few gates and gains 3.3 dB.

**Where to divide.** Same input (radius 2000) and same output scale (DFT/16), N = 256:

| Stages that divide by 2 | Signal-to-noise ratio |
|---|---|
| First four | 54.8 dB |
| Every second one, starting with stage 0 | 60.1 dB |
| Every second one, starting with stage 1 | 63.0 dB |
| Last four | 66.3 dB |

Divide as late as you can: early division throws away bits, and the later stages make that error bigger. The limit is overflow. With an input twice as large, the "last four" schedule already clamps in 1.5% of the frames.

**Twiddle width.** For 16-bit data and N = 1024, 14 twiddle bits give 60.6 dB, and 16 or more give 60.9 dB. Wider twiddles would be wasted area.

## Test plan
The reference model in `tb/tb_fft.sv` is written from the arithmetic rules, not from the RTL: cosine and sine in floating point, and rounding by division and remainder. Every output word, index, last flag and overflow mark is compared exactly.

| Test | What it proves |
|---|---|
| Rounder | `round_sat` alone, **all** inputs of a 12-bit version in all modes, 11,904 exact ties |
| T1 | An impulse gives equal magnitude in every bin |
| T2 | A constant gives exactly one non-zero bin, at full scale |
| T3 | A tone in bin f gives one line at f, or at N - f for the inverse |
| T4 | Forward and then inverse gives the input back |
| T5 | Random frames in 9 shapes, each with its own direction and scaling, random gaps and back-pressure |
| T6 | Reset in the middle of traffic leaves nothing behind |
| T7 | Exact latency and frame rate, alone and back to back |

T1 to T4 use facts about the DFT, so they would also catch a mistake in the model. The inputs are X whenever `s_valid` is low, so a design that uses them at the wrong time fails.

There are no official test vectors for the FFT, so `tools/crosscheck.py` does two outside checks: a second bit-exact model, written recursively in Python, and `numpy.fft` in double precision. With half-to-even rounding and DFT/N, the largest error against numpy was 1.64 LSB, at 1024 points.

### Formal proofs
With the SAT solver in Yosys, by induction, so for any length of time and any pattern of gaps and stalls:
* **Delay memory** (L = 1 to 64): the two users never need the read port together, and no word is replaced before it is sent.
* **Reorder buffer** (N = 4 to 1024): the same for the single buffer.
* **Multiplier:** the three- and four-multiplier versions are equal for all 3-bit and all 4-bit inputs. The 5-bit proof did not finish in a few minutes, because multipliers are hard for SAT solvers. Larger widths are covered by simulation only.

### What bug injection taught me
The first round missed one bug: ignoring the lowest dropped bit when testing for a tie. It was caught in one architecture by 2 wrong words, and in the other two not at all. Random FFT data almost never lands exactly one step away from a tie. The fix was not more random data but a small **exhaustive** test of the rounder alone. If a corner case is too rare at the top level, test the block that contains it.

## Waveform
One 8-point frame, alone. `cnt` counts samples into each stage, and `drn` is high while a stage sends its stored differences. `s_valid` goes low after 8 samples, but the frame still moves through all three stages and the reorder buffer.

![waveform](docs/waveform.png)

## Interface
A transfer happens when valid and ready are both high, as in AXI4-Stream. `s_inverse` and `s_sched` are read with the first sample of each frame. In the streaming version, `m_ready` low freezes the whole pipeline, so `s_ready` depends on `m_ready` in the same clock. In a large system, put a skid buffer or FIFO at the output to cut that path.

`LOGN` must be 2 or more. Read the output with `m_index` if you use the bit-reversed version (`NATURAL = 0`).

## Run it
```bash
make quick        # three short runs, a few seconds
make sim          # everything, about 6 minutes
make lint
make synth
make crosscheck   # needs numpy
make bugs
make formal
make compare
make study        # needs numpy and matplotlib
```

| File | Contents |
|---|---|
| `rtl/fft_r2sdf.v`, `sdf_stage.v`, `bitrev_buffer.v` | Streaming FFT, one stage, reorder buffer |
| `rtl/fft_iter.v` | One-butterfly FFT |
| `rtl/cmul.v`, `round_sat.v`, `twiddle_rom.v` | Shared arithmetic |
| `tb/tb_fft.sv`, `tb/tb_round_sat.sv` | Testbenches |
| `tools/fft_model.py` | Bit-exact Python model |

## Interview questions
1. **Why is the FFT faster than the DFT?** It reuses partial sums. N² complex multiplications become (N/2) log2 N.
2. **DIT or DIF?** Decimation in time multiplies *before* the add and subtract, and takes its input in bit-reversed order. Decimation in frequency multiplies *after*, and gives its output in bit-reversed order. The amount of work is the same.
3. **How much memory does an SDF pipeline need?** N - 1 words: N/2 + N/4 + ... + 1. That is the minimum for a streaming FFT.
4. **How often is an SDF multiplier busy?** Half of the time in radix-2, because sums only need a factor of 1. Radix-2² keeps the same simple butterflies but needs a full multiplier only after every second stage.
5. **How can one butterfly read two words per clock from single-read memories?** Use two banks and choose the bank by address parity. The two addresses differ in one bit, so their parities differ.
6. **How many bits can the result grow?** log2 N bits for the DFT sum. Either let the word grow by one bit per stage, divide by 2 in some stages, or use block floating point.
7. **What is block floating point?** The whole frame shares one exponent. Each stage divides only if the largest value needs it. It is more accurate for quiet signals, but it has to see a whole stage's results first, so it suits the one-butterfly version.
8. **Why does a complex multiplier with three real multipliers work?** `c(a+b) - b(c+d)` gives the real part and `c(a+b) + a(d-c)` the imaginary part. The product `c(a+b)` is shared. The price is three more adders and slightly wider multipliers.
9. **How do you get an inverse FFT from a forward FFT?** Swap real and imaginary at the input and output, or conjugate both. Then divide by N.
10. **A 100 MSa/s radio needs a continuous 1024-point FFT. Which version?** Streaming, at 100 MHz or more. The one-butterfly version needs 7,219 clocks for 1,024 samples, so it would have to run at about 705 MHz.
11. **Why does half-up rounding hurt so much here?** Dividing by 2 gives an exact tie half of the time, and all of those ties are pushed up.

## Extensions to try
Radix-2² stages to save multipliers, block floating point for `fft_iter`, storing only one eighth of the twiddle circle, loading the next frame during unload, or a Hann window in front. With the [FIR filter](../pipelined-fir-filter) you could build a small spectrum analyser.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
