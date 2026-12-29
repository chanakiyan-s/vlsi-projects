# Soft-Decision Viterbi Decoder with Puncturing (Verilog)

A radio channel flips bits. The transmitter adds redundancy with a convolutional code, and the Viterbi decoder finds the message that fits the noisy signal best. This project has the whole chain for the code used in Wi-Fi (IEEE 802.11a/g): encoder, puncturer, depuncturer and decoder.

| Item | Value |
|---|---|
| Code | K = 7, 64 states, generators 133 and 171 (octal). K, generators and soft width are parameters |
| Rates | 1/2, 2/3, 3/4 and 5/6 with the 802.11 puncturing patterns |
| Decoder speed | One trellis step per clock, frames back to back with no gap |
| Survivor memory | Traceback in 4 single-port RAMs, or register exchange (parameter `TRACE`) |
| Verification | 1,240,902 checks over 11 runs, **0 errors** |
| Outside references | IEEE 802.11a example bits, scikit-commpy (600 frames, 0 mismatches), theory curve |
| Measured gain | At a bit error rate of 1e-5, about 5 dB better than no coding and 2 dB better than hard decision |
| Bug injection | 35 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys) | Completes. FPGA sizes are in the table below |

## Block diagram
```mermaid
flowchart LR
    D[data bits] --> E[Encoder<br/>adds K-1 tail bits] --> P[Puncturer] --> CH((channel<br/>noise))
    CH -->|3-bit soft values| DP[Depuncturer<br/>marks missing bits as erased]
    DP --> BM
    subgraph V[viterbi_decoder]
      BM[Branch metrics] --> ACS[64 add-compare-select units]
      ACS <--> PM[(Path metrics)]
      PM --> BS[Best state]
      ACS -->|64 decisions per step| SMU[Survivor memory<br/>traceback]
      BS --> SMU
      T[Tag delay<br/>valid, last] --> O
      SMU --> O[Output]
    end
```

| File | Job |
|---|---|
| `conv_encoder.v`, `puncturer.v`, `punct_pattern.v` | Transmit side |
| `depuncturer.v` | Rebuilds the (A,B) pairs and marks erased bits |
| `branch_metric.v` | Cost of each possible pair for this step |
| `acs_array.v` | Updates all states, one decision bit per state |
| `best_state.v` | Compare tree that finds the best state |
| `smu_traceback.v`, `sp_ram.v` | Survivor memory in RAM |
| `smu_register_exchange.v` | The alternative, in flip-flops |
| `viterbi_decoder.v` | Pipeline, frame control, padding, tags |

## The idea
The encoder is a shift register. Its **state** is the last K-1 = 6 data bits, so there are 64 states. Each data bit moves it to a new state and sends two coded bits, A and B. Draw the states at every step, connect them with the allowed moves, and you get the **trellis**. Every message is one path through it.

The decoder needs the path whose coded bits fit the received values best. There are 2^N paths for N bits, far too many to try. The trick: when two paths meet in the same state, their future is the same. So the worse one can never win and is dropped. Only 64 survivors are left at every step, however long the message is.

## How it works
1. **Soft values.** The receiver doesn't decide 0 or 1. It gives 3 bits: 0 = surely 0, 7 = surely 1, 3 or 4 = no idea.
2. **Branch metric.** The cost of "the bit was 0" is the value `q`. The cost of "it was 1" is `7 - q`. An erased bit costs 0 either way.
3. **Add-compare-select (ACS).** State `s` can be reached from two states. For both, add the branch cost to the path metric. Keep the smaller sum, and store one bit saying which one won.
4. **Survivor memory.** Go back through the stored bits to read the message. All survivors join into one path if you go back far enough, so the depth D can be fixed.
5. **Output.** Tail bits are removed, and `m_last` marks the last data bit.

### Path metrics that never need resetting
Metrics grow forever, but only the differences matter. They stay below a limit, because any state can be reached from any other in 6 steps. So the metric may simply overflow: if the number range is more than twice the largest difference, the sign bit of `c1 - c0` still gives the right answer. For K = 7 and 3 soft bits, that is 9 bits per state.

### Traceback with single-port RAMs
Four banks of D steps take turns. While bank n is written:

| Bank | What happens |
|---|---|
| n | New decisions are written |
| n-1 | Traced backwards from the best state, only to find where the path came in |
| n-2 | Waits |
| n-3 | Decoded backwards, starting from the state found by the last trace |

Every bank does one read or one write per clock. Decoding runs backwards, so two D-bit buffers turn the bits round. The delay is 4D + 1 steps. **Register exchange** has a delay of only D steps, but it needs D x 64 flip-flops.

### Frames without gaps
After the last step of a frame, the path metrics go back to "state 0 is certain". That one action does two jobs. The next frame starts in state 0. And a trace that comes back over the border enters the old frame in state 0, which is correct because of the tail bits. If no new frame is waiting, the decoder feeds itself padding steps until the last bit is out.

One consequence: if a new frame starts and then pauses in the middle, the last bits of the frame before it wait too.

## Measured bit error rate
Random data goes through a Gaussian noise channel into the RTL, compiled with Verilator (`make ber`).

![bit error rate](docs/ber.png)

| Eb/N0 | Rate 1/2, 3-bit | Rate 1/2, 5-bit | Theory, upper bound | Rate 1/2, hard | Rate 3/4, 3-bit |
|---|---|---|---|---|---|
| 3.0 dB | 6.5e-4 | 3.8e-4 | 5.8e-4 | 3.3e-2 | 1.2e-2 |
| 3.5 dB | 1.7e-4 | 9.6e-5 | 1.1e-4 | 1.4e-2 | 3.5e-3 |
| 4.0 dB | 3.8e-5 | 1.8e-5 | 1.8e-5 | 4.7e-3 | 1.0e-3 |
| 4.5 dB | 8.6e-6 | 3.2e-6 | 3.0e-6 | 1.5e-3 | 2.4e-4 |

The theory column is the union bound for unquantised soft values, computed from the code's error events (`tools/ber.py`). Points with fewer than about 500 counted errors are rough. All counts are in `sim/ber.log`.

**Is the RTL as good as theory allows?** The 5-bit results sit on the theory bound (the 4.5 dB point is within its statistical error), so the decoder itself loses almost nothing. The 3-bit version is about 0.25 dB worse. That is the price of rough soft values, not a design error.

### How deep must the survivor memory be?
Bit error rate for different depths:

| D | Rate 1/2 at 3.5 dB, best state | from state 0 | Rate 3/4 at 4.5 dB, best state | from state 0 |
|---|---|---|---|---|
| 16 | 6.31e-04 | 2.49e-02 | 2.52e-03 | 1.03e-01 |
| 24 | 2.09e-04 | - | 1.14e-03 | - |
| 32 | 1.67e-04 | 6.33e-04 | 5.06e-04 | 1.13e-02 |
| 48 | 1.62e-04 | 1.75e-04 | 2.83e-04 | 2.16e-03 |
| 64 | 1.62e-04 | 1.62e-04 | 2.56e-04 | 4.79e-04 |
| 96 | 1.62e-04 | 1.62e-04 | 2.55e-04 | 2.61e-04 |

- With the best state, D = 32 is enough at rate 1/2. That agrees with the "5 x K" rule of thumb. In this design a bit is decoded with D to 2D steps behind it, so D is the worst case.
- Punctured codes need more depth, because there is less information per step.
- Always starting from state 0 removes the compare tree but needs more depth. At D = 96 the two are nearly equal.

## Size and speed of the options
Yosys, Xilinx 7-series cells, decoder core only (`make area`):

| Decoder | LUTs | Flip-flops | LUT-RAM cells | Levels |
|---|---|---|---|---|
| K=7, traceback, best state (default) | 3,590 | 1,105 | 258 | 187 |
| K=7, traceback, from state 0 | 2,447 | 1,099 | 258 | 32 |
| K=7, register exchange, best state | 6,656 | 4,405 | 2 | 187 |
| K=7, register exchange, from state 0 | 5,048 | 4,078 | 2 | 32 |
| K=7, traceback, hard decision | 2,566 | 905 | 258 | 91 |
| K=5, traceback, D=32 | 941 | 342 | 10 | 101 |
| K=3, traceback, D=16 | 316 | 143 | 6 | 51 |
| K=9, traceback, D=64 | 12,710 | 3,801 | 1026 | 249 |

Yosys put the 64-word survivor RAMs into LUT-RAM, so no block RAM is used. In `make synth`, which has no RAM cells, they become flip-flops, so that count (48,577 cells) looks much bigger.

"Levels" is the longest path in simple gates, without the timing optimisation a real tool does. Use it only to compare rows.

- Most of the logic is the ACS array, which doubles with every step of K.
- **The best-state tree is the longest path by far.** Six comparisons follow each other. Starting from state 0 cuts the path from 187 to 32 levels. The other fix is pipelining the tree, which is possible because it is not in a loop.
- **The ACS loop can't be pipelined.** Each step needs the metrics of the step before. This loop sets the top speed of a Viterbi decoder.

## Test plan
The main reference (`tb/ref_decoder.v`) is written the textbook way: integer metrics that never wrap, an "infinite" handicap, and a plain traceback loop. It has to give the same bits as the RTL, even when the noise is too strong to correct.

| Test | What it proves |
|---|---|
| T1 | The worked example of the 802.11a proposal, rate 1/2 and 3/4, encodes and decodes correctly |
| T2 | Encoder and puncturer at all rates, with random stalls |
| T3 | Clean channel, every rate, lengths from 1 bit to over 2D |
| T4 | Any 4 wrong bits in a frame are corrected, also in clusters (free distance 10) |
| T5 | Exact latency, and no lost clock between frames |
| T6 | Heavy noise, gaps, output stalls, pure random input |
| T7 | Brute force: short frames are compared with **every possible message** |
| T8 | Reset in the middle of a frame |
| T9 | A frame that lost its last value does not shift the next one |
| T10 | Frames without data give no output |

`make regress` repeats this in 10 configurations: K = 3, 5, 7 and 9, 1 to 4 soft bits, both survivor memories, and very small depths. At depths near K no decoder can always be right, so those two runs only require a bit-exact match with the reference, and T4 and T7 don't count there.

### What bug injection taught me
- The testbench held the transmit rate steady, so a puncturer that never stored it would have passed. The rate input now changes in the middle of frames.
- Removing `|| s_last` from the depuncturer was **not** caught at first. It only matters when the receiver loses the last value. T9 was added for it.
- One bug could not be caught because it had no effect: `m_last` was wrong only while `m_valid` was low. I replaced it with a real bug. Looking into it showed that very short frames had never been tested, so T10 was added.

## Waveform
A small decoder (K = 3, D = 8) so that all metrics fit in the picture. The metrics are in hex, relative to the best state. The channel flips one bit where `hit` is high. Before that, one state has metric 0 and every other state is at least E (14) behind. Two clocks after the wrong bit, states 0 and 1 are tied at 0: the decoder can't tell which path is right. The next received pair breaks the tie, and later pairs make the lead bigger. `m_bit` repeats `sent_bit` without the error.

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # testbench, about a minute (Icarus Verilog)
make regress   # 10 configurations
make bugs      # bug injection
make lint      # Verilator
make synth     # Yosys
make ber       # error rate curves (Verilator)
make commpy    # comparison with scikit-commpy (pip install scikit-commpy)
```

## Interview questions
1. **What does an ACS unit do?** It adds the branch cost to two old path metrics, compares the sums, selects the smaller one, and stores which one won.
2. **Why can the losing path be dropped?** From the shared state on, both paths have the same possible futures and costs. The one that is worse now stays worse.
3. **Why is soft decision about 2 dB better?** A hard decision throws away how sure the receiver was. With soft values, a doubtful bit costs little to overrule.
4. **Traceback or register exchange?** Register exchange has less delay but moves all D x 2^(K-1) flip-flops on every step, which costs power and area. Traceback writes one RAM word per step, so it is the usual choice for K = 7 and up.
5. **How do you stop the path metrics from overflowing?** Let them overflow and compare with the sign of the difference. The width must keep the largest difference below half the range. The older way is to subtract the minimum from all metrics.
6. **Why not pipeline the ACS?** It is a feedback loop. To go faster, use radix-4 (two steps per clock), or interleave independent streams.
7. **What is puncturing?** Not sending some coded bits, to raise the rate. The decoder treats them as erased, so one decoder serves all rates.
8. **What are tail bits for?** Six zeros bring the encoder back to state 0. The decoder then knows the end state, which protects the last bits. The cost is a lower rate for short frames.
9. **How many errors can this code correct?** The free distance is 10, so any 4 wrong hard bits. More can be corrected if they are spread out.
10. **What does K change?** One more doubles the states, and so the ACS units and the memory width, for a little more coding gain.

## Extensions to try
Pipeline the best-state tree. Try radix-4 ACS. Decode tail-biting frames, which need no tail bits. Add an interleaver to break up error bursts.

## References
- IEEE 802.11 document archive 1999, file 91077a, [proposed text for Annex E](https://www.ieee802.org/11/Documents/DocumentArchives/1999_docs/91077a-Annex-E-proposed-text.pdf): the example bits used in T1
- AMD/Xilinx [PG027 Viterbi Decoder](https://www.mouser.com/datasheet/2/903/pg027_viterbi_decoder-1596229.pdf): depth advice for a commercial decoder (6 x K, or 12 x K when punctured)
- [scikit-commpy](https://pypi.org/project/scikit-commpy/): the independent decoder

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
