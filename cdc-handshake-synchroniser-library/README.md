# CDC Handshake and Synchroniser Library (Verilog)

Nine small modules for moving levels, pulses, words and counters between two unrelated clocks. The project also shows, with measured numbers, how the usual shortcuts fail and why ordinary simulation doesn't notice.

| Item | Value |
|---|---|
| Modules | Synchroniser, reset pair, 2 pulse crossings, 3 word crossings, counter and event crossings |
| Parameters | Data width, 2 or more synchroniser stages |
| Simulation | 6 runs, **4,756,791 checks, 0 errors**: 197,538 words, 2,598 resets, stopped clocks |
| Physical effects modelled | Random synchroniser results, slow data wires, skew between Gray-coded bits |
| Formal proof | 41 unbounded proofs for **all** clock ratios, phases and reset moments, plus 18 that must fail and do |
| Structural check | Own clock-crossing checker: library clean, 5 of 6 bad examples flagged (the sixth needs simulation) |
| Bug injection | 26 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean for 2, 3 and 4 stages |
| Synthesis (Yosys) | 129 gates and 162 flip-flops for all modules together, 8-bit data. The testbench also passes on the netlist |

## Which module do I need?

| I want to send | Module | Gates / flops (8 bit) | Limits |
|---|---|---|---|
| One bit that stays for a while | `cdc_sync` | 0 / 2 | Must come straight from a flop and stay for more than one destination period |
| Pulses that are far apart | `cdc_pulse` | 2 / 4 | At least 2 destination periods apart. Nothing tells you if one is lost |
| Pulses at any time | `cdc_pulse_fb` | 4 / 6 | Look at `s_busy` first |
| Many events in a burst | `cdc_event` | 55 / 31 | 15 on the way (4-bit counter), then `s_ready` drops |
| A counter value to look at | `cdc_gray` | 25 / 32 | Source changes by at most 1 per cycle |
| A word now and then | `cdc_hs4`, `cdc_hs2` | 8 / 23, 7 / 23 | Slow: one word per one or two round trips |
| Words, a bit faster | `cdc_fifo2` | 24 / 37 | Twice as fast as `cdc_hs2` |
| A stream of words | [async-fifo-cdc](../async-fifo-cdc) | | Deeper FIFO, one word per cycle |
| Reset for all of these | `cdc_reset_pair` | 1 / 4 | Resets both sides together |

## Block diagram
The two-phase handshake. The data never passes through a synchroniser.
```mermaid
flowchart LR
    subgraph S[Source clock]
      H[hold register]
      REQ[req flips<br/>for each word]
      SA[2-flop sync]
      RDY[s_ready when<br/>req = ack_s]
    end
    subgraph D[Destination clock]
      SR[2-flop sync]
      T[take when<br/>req_d differs from ack]
      Q[d_data, d_valid]
      ACK[ack flips]
    end
    H -->|cdc_net: many bits,<br/>held still| Q
    REQ -->|1 bit| SR --> T --> Q
    T --> ACK
    ACK -->|1 bit| SA --> RDY
    REQ --> RDY
```

## How it works
**1. One bit.** A flop that samples a changing signal can go metastable. A second flop gives it a full cycle to settle. The result is a clean 0 or 1, but it may be the old value, so the change can arrive one cycle late.

**2. A pulse.** A fast one-cycle pulse can fall between two slow clock edges. So each pulse flips a level (`tgl`), and a level waits to be seen. The destination compares the level with its value one cycle ago and makes a new pulse.

**3. A word.** Synchronising 8 bits one by one can mix old and new bits. Instead, the source puts the word in a register, holds it still and sends *one* bit that says "it is ready". That bit needs at least `STAGES` cycles to get through, and the data uses this time to settle.

**4. Two or four phases.**
   - *Four-phase* (`cdc_hs4`): req up, ack up, req down, ack down. Two round trips per word.
   - *Two-phase* (`cdc_hs2`): every flip of req is a new word. One round trip per word.

**5. The two-word mailbox** (`cdc_fifo2`) has two hold registers and 2-bit Gray pointers. While one word is on its way, the next one is loaded.

**6. Counters.** Gray code changes one bit per step, so a late bit gives the previous value, not garbage. The Gray value must be registered, because the XOR gates that make it can glitch.

**7. Reset.** If one side is reset, `cdc_reset_pair` resets both. Reset starts at once and ends in step with each clock.

## Waveform
The same three words A1, A2, A3 through each word crossing. Blue belongs to the source clock and orange to the destination clock. Red marks data that is still moving on slow wires (`held_x`, `c0`, `c1`), or not loaded yet.

- In `hs4`, req goes up *and* down for each word. In `hs2`, each edge is a word.
- `d_data` never loads during a red phase. That is the whole point of the handshake.
- `fifo2` finishes at 119 ns, `hs2` at 180 ns and `hs4` at 302 ns.

![waveform](docs/waveform.png)

## Measured speed
Nanoseconds per word, 2 stages, ideal flops:

| Source to destination | hs4 | hs2 | fifo2 |
|---|---|---|---|
| 100 to 100 MHz | 100.0 | 50.4 | 25.2 |
| 100 to 68.5 MHz | 121.0 | 61.0 | 30.6 |
| 500 to 36.5 MHz | 166.4 | 83.2 | 41.8 |

At equal clocks, `hs2` needs 5 cycles per word. A 500 MHz source doesn't help much when the other side is slow, because every word waits for both clocks.

**Latency:** with ideal flops, the receiver samples a word on destination edge 4 after it was accepted (`STAGES` + 2). With synchroniser uncertainty it can be edge 3, 4 or 5. Never design logic that needs the exact number.

## Lessons, measured (`make lessons`)
"Model" means that a flop hit by a change captures the old or the new value at random, separately for each bit.

**1. Ordinary simulation passes most CDC mistakes.**

| Mistake | Ordinary simulation | With the model |
|---|---|---|
| Two flops on every bit of an 8-bit bus | 0 errors | 353 wrong samples in 5,000 words |
| XOR gate in front of a synchroniser | 0 errors | 1,613 false ones |
| Two one-hot bits, one synchroniser each | 0 errors | 220 samples with both or none |

**2. Pulses get lost.** 2,000 pulses from 100 MHz to 39.4 MHz, where one destination period is 2.54 source cycles:

| Distance (source cycles) | Lost with two flops | Lost with `cdc_pulse` |
|---|---|---|
| 2 | 1,575 | 850 |
| 3 | 1,637 | 0 |
| 7 | 1,224 | 0 |

Waiting longer never fixes the two-flop version. The pulse itself is too short.

**3. Resetting one side is dangerous.** Trials out of 500 in which a word was repeated or invented:

| Reset of one side only | hs4 | hs2 | fifo2 | With `cdc_reset_pair` |
|---|---|---|---|---|
| Idle, source reset | 0 | 241 | 369 | 0 |
| Idle, destination reset | 0 | 243 | 367 | 0 |
| In traffic, destination reset, 39 to 100 MHz | 19 | 210 | 390 | 0 |

After an odd number of words, `req` rests at 1. Resetting the source makes it fall to 0, and the destination takes that flip as a new word. The four-phase version returns to 0, so it survives when idle. It still fails if the reset hits in the middle of a word.

**4. How slow may the data wires be?** Wrong words in `cdc_hs2`:

| Data delay (destination periods) | 2 stages | 3 stages | 4 stages |
|---|---|---|---|
| 1.9 | 0 % | 0 % | 0 % |
| 2.1 | 12.6 % | 0 % | 0 % |
| 3.1 | 99.7 % | 3.6 % | 0 % |
| 4.1 | 100 % | 98.5 % | 4.4 % |

The budget is `STAGES` destination periods, and the proof finds the same number. Setup time comes out of this budget too, so real projects usually allow only one period (`set_max_delay`).

**5. How much skew may a Gray bus have?** Less than one *source* period. At 0.9 periods there were 0 garbled values, at 1.1 periods 94 in 20,000. With more skew, two steps overlap and two bits move at once. So Gray code alone is not enough: the bus still needs a timing constraint.

## Verification
| Method | What it does |
|---|---|
| Testbench (`tb_cdc.v`) | Sends traffic through all modules at once and checks it with independent scoreboards |
| Models (`cdc_sync_model.v`, `cdc_net_model.v`) | Replace two RTL files. Moving data is X, so capturing too early is always visible |
| Proofs (`formal/`) | The solver picks every clock edge, every reset and every synchroniser result |
| `tools/cdc_check.py` | Finds every path between the clocks in the netlist and judges its structure |

**Tests**
- **T1:** words stored when the receiver stalls (2, 2 and 3), an event burst in back-to-back cycles.
- **T2:** 8 clock ratios x 3 traffic patterns, ideal and worst case. Speed must stay inside calculated limits.
- **T3:** 362 resets, from either side or both, in mid-traffic.
- **T4:** 60 random mixes of periods, delays and traffic.
- **T5:** one clock stops during traffic, then runs again. Reset must work with the clock stopped.

**Proved, for any two clocks:** no word or pulse is lost, repeated or invented; the output holds until it is accepted; data is captured only after `STAGES` periods; everything arrives on time; an empty crossing becomes ready again. Each time limit is also tried one edge shorter, and that must fail, so the limits are exact.

What the proofs don't cover: `cdc_pulse` and `cdc_gray` are only simulated, and the "becomes ready again" proof of `cdc_hs4` was done for 2 stages only, because 3 stages takes too long.

### No single method finds everything
| Bug | Ideal simulation | With models | Proof | Structure |
|---|---|---|---|---|
| Wrong Gray conversion, or plain binary, in `cdc_gray` | missed | **caught** | not run | missed |
| Binary pointers in `cdc_fifo2`, binary count in `cdc_event` | missed | missed | **caught** | missed |
| One synchroniser flop instead of two | missed | missed | not run | **caught** |
| Handshake logic wrong | **caught** | **caught** | **caught** | missed |

- The binary-pointer bug is interesting. No word was lost, because these small designs only test pointers for *equality*. The proof found a rare case where a word arrives later than promised.
- One flop instead of two behaves the same in simulation. It only fails more often on silicon.
- The checker can't tell Gray from binary. It lists such buses, and someone has to confirm them. Commercial tools ask for the same review.

All 26 bugs are in [sim/bugs.log](sim/bugs.log).

### Two traps I met in my own tools
- Yosys merged two identical synchronisers into one, which hid the "synchronised twice" mistake. The checker now runs without that optimisation.
- The first checker looked only at the data input of each flop. A foreign signal on the *enable* input slipped through until an injected bug showed it.

## Timing constraints
[constraints/cdc.xdc](constraints/cdc.xdc) is an example for Vivado. I had no vendor tool here, so it has **not been run**. Two rules:
- Give data and Gray buses a `set_max_delay -datapath_only`. Use `set_false_path` only for single-bit synchronisers and resets.
- Don't add `set_clock_groups -asynchronous` between the same clocks. It cancels the max-delay limits.

## MTBF
`MTBF = exp(t / tau) / (T0 x f_clk x f_data)`, where `t` is the settling time. `make mtbf` prints a table for **example** flop values (tau 40 ps, T0 50 ps, not from a real library). At 500 MHz, two flops give about 10^6 years. At 1 GHz they give about eight minutes, and a third flop brings that back to 10^4 years. Settling time sits in the exponent, so a small change in speed changes everything.

## Run it
```bash
make sim       # 2 minutes, 6 configurations
make lessons   # the tables above
make check     # structural clock-crossing check
make formal    # proofs, 4 minutes
make bugs      # 26 deliberate bugs, 10 minutes
make lint
make synth     # also runs the testbench on the netlist
make mtbf
```
Needs Icarus Verilog, Verilator, Yosys (with ABC) and Python 3. The waveform needs matplotlib.

## Files
| Path | Content |
|---|---|
| `rtl/` | The library, one module per file. `cdc_lib_top.v` puts one of each together |
| `tb/naive_cdc.v` | Six wrong designs, kept as examples of what not to do |
| `tb/tb_lessons.v` | The measurements above |
| `formal/`, `tools/`, `constraints/` | Proofs, checker and scripts, example constraints |

## Interview questions
1. **Why does a synchroniser need two flops?** The first may go metastable. The second gives it a full period to settle before any logic uses it.
2. **Does it guarantee the right value?** No. It guarantees a clean value, which may be one cycle old. Correct data comes from the protocol around it.
3. **How do you send a bus?** Hold it still and synchronise one control bit (handshake), use an asynchronous FIFO, or use Gray code if it is a counter.
4. **Why is a pulse from a fast clock lost?** It can start and end between two slow edges. Turn it into a level change.
5. **Two-phase or four-phase?** Two-phase is about twice as fast. Four-phase is simpler to reset, because its signals rest at 0.
6. **Why must the signal come from a flop?** Logic can glitch when its inputs change, and an asynchronous clock may catch the glitch.
7. **What is reconvergence?** Related signals pass through separate synchronisers and are combined again. They can arrive one cycle apart. Send them as one bit, or as data with a handshake.
8. **May I synchronise one signal in two places?** No. The two copies can differ for a cycle. Synchronise once, then fan out.
9. **When do you use three flops?** At high clock rates, when two flops don't reach the MTBF target.
10. **Is `set_false_path` right for a CDC bus?** No. It removes all limits on delay and skew. Use a maximum delay.
11. **What happens when only one side is reset?** Request and acknowledge disagree, and a word can be invented or repeated. Reset both sides.
12. **Simulation passes. Is the CDC safe?** Not proven. RTL simulation has no metastability. Add a structural check, constraints and a model like the one here.

## Extensions to try
- Write the handshake rules as SystemVerilog assertions.
- Add the multiplexer (enable-controlled) synchroniser, which has no acknowledge.
- Teach the checker to follow reset pins, and to find a reset that is released on the wrong clock.
- Put two PLL clocks on an FPGA board and count lost pulses.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
