# Asynchronous FIFO with Clock-Domain Crossing Verification (Verilog)

A FIFO whose write and read sides run on unrelated clocks. The testbench also imitates the timing uncertainty of real synchronisers, which ordinary RTL simulation hides.

| Item | Value |
|---|---|
| Default size | 16 words x 8 bits (`AW`, `DW` parameters) |
| Crossing method | Gray-coded pointers through 2-flop synchronisers |
| Flags | Registered `full`, `empty` and `almost_full` |
| Verification | 6 clock ratios x 3 traffic patterns, **36,116 words, 0 errors** |
| CDC stress | 34,995 random synchroniser delays injected |
| Bug injection | 4 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys) | 442 generic cells, 173 flip-flops (128 of them are storage) |

## Block diagram
```mermaid
flowchart LR
    subgraph W[Write clock domain]
      WP[Write pointer<br/>binary + Gray] --> FL[full, almost_full]
      S2[2-FF sync] --> FL
    end
    subgraph R[Read clock domain]
      RP[Read pointer<br/>binary + Gray] --> EM[empty]
      S1[2-FF sync] --> EM
    end
    WP --> MEM[(Dual-port memory)] --> RP
    WP -->|Gray pointer| S1
    RP -->|Gray pointer| S2
```

## The problem
A flop that samples a signal while it is changing can go **metastable**: its output takes extra time to settle, to either value. A 2-flop synchroniser gives it a full clock cycle to settle. It doesn't remove the uncertainty, though: the new value may arrive one cycle late.

For one bit, late is harmless. For a binary counter it isn't. Going from `0111` to `1000` changes four bits, and if each bit is late or on time independently, the other side can see any value at all.

**Gray code changes one bit per step.** The other side sees the old value or the new one, and both are valid pointers.

## How it works
1. **Pointers have one extra bit** (5 bits for 16 words). The extra bit tells you whether the write pointer is one lap ahead.
2. **Empty:** the read pointer equals the synchronised write pointer.
3. **Full:** the write pointer is exactly one lap ahead. In Gray code, that means the top *two* bits differ and the rest match.
4. **Flags are pessimistic.** Each side sees the other's pointer a little late, so `full` and `empty` can stay high slightly too long. They are never low when they should be high, so no word is lost.
5. **Reset** asserts at once but releases in step with each clock (`reset_sync.v`).

The memory data has no synchroniser. It doesn't need one: a word is written well before its pointer becomes visible on the read side.

## An experiment worth talking about
I replaced the Gray pointers with binary ones, the classic CDC mistake, and turned off the testbench's Gray-code check:

| Simulation | Result |
|---|---|
| Ordinary RTL simulation | **Passes**, 36,116 words, 0 errors |
| With synchroniser delays modelled | **Fails**, 922 errors |

So a passing simulation does not prove a clock crossing is safe. Real projects also use structural CDC tools (such as SpyGlass CDC or Questa CDC) and timing constraints.

There is a second lesson. The failures were all in `almost_full`. The data itself survived, because `full` and `empty` only test for *equality*, and one garbled cycle was not enough to fool them in this model. The fill level uses *subtraction*, so any garbled pointer gives a wrong answer. This doesn't make binary pointers safe: the model assumes the bits arrive within one cycle of each other.

## Test plan
| Test | What it proves |
|---|---|
| T1 | Holds exactly 16 words. Extra writes and reads are ignored |
| T2 | Equal, drifting, fast-write, fast-read and close clocks, each with balanced, mostly full and mostly empty traffic |
| T3 | Reset with data inside, then normal operation |
| Monitors | Data order, true overflow and underflow, one-bit Gray steps, `almost_full` never late |

## Waveform
`wgray` counts 1, 3, 2, 6, 7, 5, 4: one bit changes at a time. `full` rises after 16 words, so B0 to B3 are refused. `rq_wgray` is the same pointer seen later on the read clock. It skips some values, which is fine.

![waveform](docs/waveform.png)

## Timing constraints it needs on real hardware
Simulation can't replace these. For a 100 MHz write clock:
```tcl
set_clock_groups -asynchronous -group wclk -group rclk
# Better, because it also limits skew between the Gray bits:
# set_max_delay -datapath_only 10.0 -from [get_cells wgray_reg*] -to [get_cells u_w2r/meta_reg*]
```

## Run it
```bash
make sim
make lint
make synth
```

## Interview questions
1. **Why Gray code?** Only one bit changes per step, so a pointer sampled mid-change is still the old or the new value.
2. **Can you put a 2-flop synchroniser on each bit of a data bus?** No. Bits can arrive in different cycles. Use a FIFO, or a handshake that holds the data stable.
3. **Why must the depth be a power of two?** Gray code only wraps with a single-bit change after 2^n steps.
4. **Is it a problem if a fast clock's pointer skips values on the slow side?** No. Each sampled value is still a real past pointer value.
5. **How do you choose the depth?** Depth = burst length - words read during the burst. For 80 words written at 100 MHz and read at 50 MHz: the burst lasts 800 ns, 40 words are read, so the depth is at least 40, plus a margin for synchroniser delay.
6. **What is MTBF here?** The mean time between synchroniser failures. It grows exponentially with settling time, so a third flop is added at very high clock rates.
7. **Why release reset synchronously?** If reset ends too close to a clock edge, flops can leave reset in different cycles or go metastable (recovery and removal violations).

## Extensions to try
Add `almost_empty`, replace the storage with a RAM macro and a registered output, or write the checks as SystemVerilog assertions.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
