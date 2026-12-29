# FIR Filter in Four Architectures (Verilog)

A 32-tap low-pass filter, built in four ways that give exactly the same output bits: direct, transposed, folded symmetric with a pipelined adder tree, and serial with one multiplier. It shows how the same formula can become a large fast circuit or a small slow one.

| Item | Value |
|---|---|
| Default filter | 32 taps, 16-bit data and coefficients, passband 0 to 0.10 fs, stopband from 0.20 fs (fs = sample rate) |
| Quality | 0.043 dB passband ripple, 60.3 dB stopband attenuation, gain exactly 1 for a constant input |
| Speed | Three versions: one sample per clock. Serial version: one sample every 32 clocks |
| Verification | **2,829,756 checks, 0 errors**, 16 configurations with 2 to 33 taps |
| Second opinion | 61,137 results equal numpy's convolution, 0 mismatches |
| Bug injection | 23 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 8 configurations |
| Synthesis (Yosys) | Default (symmetric): 15,396 generic cells, 1,740 of them flip-flops |

## What it does
Each output is a weighted sum of the last N inputs:
```
out[n] = h[0]*in[n] + h[1]*in[n-1] + ... + h[N-1]*in[n-N+1]
```
The weights `h` decide what the filter does. Equal weights give a moving average. The weights here let slow signals through and remove fast ones. FIR filters are found in audio, radio receivers, modems and sensor interfaces.

## Block diagram
The default version, `ARCH = 2`:
```mermaid
flowchart LR
    I[in_data] --> D[delay line<br/>32 samples]
    D --> P[16 pre-adders<br/>x k + x 31-k]
    P --> M[16 multipliers<br/>times h k]
    M --> T[adder tree<br/>4 levels, 16-8-4-2-1]
    T --> R[fir_round<br/>round, clamp]
    R --> O[out_data<br/>out_sat]
```
There is a register after every box and after every tree level: 8 in total, so the latency is 8 clocks.

| File | What it is |
|---|---|
| `rtl/fir_filter.v` | Top. `ARCH` selects the version, `COEFS` holds the coefficients |
| `rtl/fir_direct.v` | `ARCH 0`: the textbook drawing, all arithmetic in one clock |
| `rtl/fir_transposed.v` | `ARCH 1`: registers between the adders |
| `rtl/fir_symmetric.v` | `ARCH 2`: half the multipliers, pipelined adder tree |
| `rtl/fir_serial.v` | `ARCH 3`: one multiplier, used N times |
| `rtl/fir_round.v` | Rounding and clamping, the same for all |
| `tools/gen_coefs.py` | Designs the default coefficients |

Parameters: `N` taps, `DW` data bits, `CW` coefficient bits. Input and output use a valid/ready handshake.

## How it works, step by step
**Fixed point.** A 16-bit number stands for *integer / 32768*, so the range is -1.0 to almost +1.0. A product of two such numbers has 30 fraction bits. The sum keeps all of them. Only the final result is cut back to 15.

**Growth bits.** Adding 32 numbers can make the result 32 times larger, so the sum needs log2(32) = 5 extra bits. Then it can never overflow, whatever the data.

**Rounding.** The nearest value wins. An exact tie goes to the *even* neighbour: 2.5 becomes 2 and 3.5 becomes 4. Always rounding ties up would add a small constant offset.

**Clamping (saturation).** The absolute values of these coefficients add up to 1.504. An unlucky input can therefore give a result of 1.5, which does not fit. It is limited to the largest value and `out_sat` is set. Without this the result would wrap around from a large positive to a large negative number.

### The four structures
1. **Direct.** Samples move through a delay line. All products are added in one clock.
2. **Transposed.** Turn the drawing around: each new sample goes to *all* multipliers at once, and the partial sums move instead of the samples. There is only one adder between two registers. The price is that one register drives every multiplier (high fan-out).
3. **Symmetric.** The coefficients read the same from both ends, h[0] = h[31]. Since `h*a + h*b = h*(a+b)`, adding the two samples first saves half the multipliers. The products are then added in pairs in a tree, with a register at each level.
4. **Serial.** One multiplier does one tap per clock. The samples stay in a small memory, and only a pointer moves (a circular buffer).

Pipelining is easy here because a FIR filter has **no feedback**. Extra registers delay the output but do not change it.

### Two details of the serial version
- The next sample may enter during the last read. It overwrites the very word that is being read. This is safe, because a clocked read returns the old value. It saves one clock per sample.
- A memory cannot be reset. A counter remembers how many words were written since reset, and all others are read as 0.

## Results
`make compare`, all 16-bit, mapped to 2-input gates and 2:1 muxes. Depth is the longest chain of gates between registers: a rough guide to speed, not a timing report.

| Taps | Version | Multipliers | Gates | Flip-flops | Depth | Clocks per sample |
|---|---|---|---|---|---|---|
| 16 | Direct | 16 | 14,316 | 275 | 77 | 1 |
| 16 | Transposed | 8 | 8,588 | 785 | 28 | 1 |
| 16 | Symmetric | 8 | 8,063 | 872 | 28 | 1 |
| 16 | Serial | 1 | 3,089 | 367 | 34 | 16 |
| **32** | Direct | 32 | 23,585 | 531 | 78 | 1 |
| **32** | Transposed | 16 | 14,383 | 1,540 | 29 | 1 |
| **32** | Symmetric | 16 | 13,832 | 1,740 | 29 | 1 |
| **32** | Serial | 1 | 3,556 | 628 | 33 | 32 |
| 64 | Direct | 64 | 34,475 | 1,011 | 77 | 1 |
| 64 | Transposed | 29 | 23,846 | 2,845 | 29 | 1 |
| 64 | Symmetric | 32 | 22,038 | 3,234 | 29 | 1 |
| 64 | Serial | 1 | 4,058 | 1,145 | 34 | 64 |

What the numbers say, including two things I did not expect:
- **Pipelining cuts the depth from 78 to 29**, about 2.7 times.
- **The direct form does not get deeper with more taps.** I expected it to, because it is written as a chain of adders. Yosys rebuilds the chain as a carry-save tree, whose depth grows only slowly. An adder chain that cannot be rebuilt, for example across module boundaries, would grow.
- **The transposed form also needs only 16 multipliers.** All its multipliers see the same sample. Two with equal coefficients have the same result, so the tool keeps one. The pre-adder trick wins only 4% of the gates here. It matters more when the coefficients can be changed while running, because then nothing can be shared.
- **The serial version is not 32 times smaller.** 512 of its flip-flops are the sample memory. In a real chip or FPGA that would be a RAM.

### How many coefficient bits?
Rounding the coefficients changes the filter itself (`make crosscheck`):

| Bits | Passband ripple (dB) | Stopband attenuation (dB) |
|---|---|---|
| 8 | 0.164 | 30.6 |
| 10 | 0.105 | 44.3 |
| 12 | 0.032 | 49.8 |
| 14 | 0.045 | 58.3 |
| **16** | 0.043 | **60.3** |
| No rounding | 0.044 | 61.2 |

The black dots below are measured: 25 cosine waves went through the simulated RTL. The largest difference from the calculated gain is 0.000013.

![response](docs/response.png)

## Test plan
`tb/fir_ref.v` is an independent model. It loops over the full list of samples, rounds with division and remainder, and clamps by comparing numbers. The RTL uses none of these methods.

| Test | What it proves |
|---|---|
| T1 | One sample of -1.0: the coefficients come out one by one, in order |
| T2 | Constant and alternating full-scale input, and signs matched to the coefficients, which gives the largest possible sum |
| T3 | Random data at full speed, half of it extreme or close to zero |
| T4 | Four mixtures of input gaps and refused outputs |
| T5 | Reset after 1, 2, 3 ... clocks of traffic. No old sample may appear in new results |
| T6 | 25 frequencies for the response plot |
| Monitors | Every clock: `in_ready` and `out_valid` against a cycle model, and a refused result stays unchanged |

The configurations include filters where every coefficient is -1.0 (the largest sum the adders can ever see), odd and even tap counts, only 2 taps, and unsymmetric random coefficients. The test also fails if refused results, gaps or (with short coefficients) rounding ties never happened.

### A bug I hit
The serial version returned +42 where -42 was correct. The line was:
```verilog
p <= a_blank ? {(DW+CW){1'b0}} : xr * cr;     // wrong
```
Both `xr` and `cr` are signed. But a concatenation `{...}` is always **unsigned**, and in Verilog one unsigned operand makes the *whole expression* unsigned, including the multiplication in the other branch. Neither Icarus nor Verilator gave a warning. The fix is to calculate the product in its own signed wire. This bug is now number 17 in the bug list.

## Waveform
A small 4-tap filter with h = 0.125, 0.375, 0.375, 0.125. A single sample of 80 (`50` hex) comes out as 10, 30, 30, 10 (`A 1E 1E A`): the coefficients. Then the input steps to 40 (`28`), and the output climbs 5, 20, 35, 40. `v` shows the first sample moving through the pipeline.

![waveform](docs/waveform.png)

## Run it
```bash
make sim          # about 30 seconds
make crosscheck   # after make sim, needs numpy, scipy and matplotlib
make lint
make synth
make bugs         # about 30 seconds
make compare      # about 1.5 minutes
```

## Interview questions
1. **What is the difference between FIR and IIR?** A FIR output depends only on inputs. It is always stable and can have exactly linear phase. An IIR filter also uses old outputs. It needs fewer taps for a sharp edge, but it can be unstable and is hard to pipeline because of the feedback.
2. **Direct or transposed form?** Transposed has one adder per stage without extra latency, but a high fan-out on the input and wide registers. Direct has narrow registers (samples), but needs a pipelined adder tree to be fast.
3. **Why can you add pipeline registers without changing the result?** There is no loop. Registers across a feed-forward cut delay all paths equally. Latency goes up, throughput stays or improves.
4. **What does linear phase mean?** All frequencies are delayed by the same time, (N-1)/2 samples, so the wave shape is kept. Symmetric coefficients guarantee it.
5. **How wide must the accumulator be?** `DW + CW + ceil(log2 N)` is always safe. With known coefficients the sum of their absolute values gives a tighter limit.
6. **Saturation or wrap-around?** For the final output, saturation: a small error instead of a huge jump. Inside the sum, wrap-around is harmless as long as the *final* sum fits, because two's complement overflows cancel.
7. **Why round to even?** Always rounding ties up adds a small positive average error (DC offset). Rounding to even has no preferred direction.
8. **Why is truncation worse?** Dropping bits always rounds down, which adds an average error of -0.5 LSB.
9. **Why reset the delay line but not the pipeline registers?** Old samples in the delay line would enter new results. Pipeline data is ignored until its valid bit is set.
10. **How does this map to an FPGA?** A DSP slice contains a pre-adder, a multiplier and an accumulator, which is exactly one tap pair of the symmetric form. The serial form fits in one DSP slice and one small RAM.
11. **How do you make constant multipliers cheaper?** As shifts and additions, using canonical signed digits, and by sharing partial results between coefficients (multiple constant multiplication).
12. **Your clock is 200 MHz and the sample rate is 1 MHz. Which version?** Serial. There are 200 clocks per sample and only 32 are needed.

## Extensions to try
Load the coefficients through a register interface, add a decimate-by-2 polyphase version, use 4 multipliers for one sample every 8 clocks, or replace the constant multipliers with canonical-signed-digit adders.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
