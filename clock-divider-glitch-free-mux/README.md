# Clock Divider and Glitch-Free Clock Mux (Verilog)

A clock generator that picks one of several unrelated clocks, divides it by a whole or fractional number, and gates it, without ever producing a short pulse. It also shows where the well-known two-input glitch-free mux fails.

| Item | Value |
|---|---|
| Dividers | `clkdiv`: 1 to 255 plus a 4-bit fraction, 50% duty cycle in every period, ratio changes while running. `clkdiv_half`: exact 1.5, 2.5, 3.5 ... |
| Muxes | `clkmux2`: the classic circuit. `clkmux_safe`: N inputs, `sel` may change at any time, survives stopped clocks |
| Simulation | **3,853,335** checks in 4 runs, 0 errors |
| Gate-level | Same clock generator test on synthesised gates with random delays: 54,919 checks, no pulse shorter than a full clock phase |
| Formal | `clkmux_safe` (3 inputs) and `clkdiv` (3-bit ratio, 2-bit fraction) proved with k-induction |
| Bug injection | 33 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean (declaration-filename and unused-signal messages are off) |
| Synthesis (Yosys) | Clock generator with 4 inputs: 497 generic cells, 123 flip-flops, 2 clock-gate latches |

## Block diagram
```mermaid
flowchart LR
    A[clk_i 0..N-1] --> M[clkmux_safe<br/>one gate per clock, OR]
    S[sel] --> F[control FSM<br/>on cclk]
    F -->|request, reset| M
    M -->|enable, synchronised back| F
    M -->|clk_src| D[clkdiv<br/>pos, neg, byp, OR]
    R[div_int, div_frac] --> H[toggle handshake<br/>cclk to clk_src] --> D
    D -->|clk_div| G[clock gate icg] -->|clk_o| O[to the logic]
    E[gate_en] --> Y[2-flop sync] --> G
```

## The problem
A flip-flop reacts to every edge on its clock pin. If a clock pulse is much shorter than normal, some flops see it and others don't, and the chip is in a state that no one designed. A normal logic glitch is harmless because it dies out before the next clock edge. **A glitch on a clock is itself a clock edge.**

Two common lines of RTL create such glitches:

```verilog
assign clk_o = sel ? clk_b : clk_a;     // cuts a pulse when sel changes
assign clk_o = (cnt < n/2);             // comparator output glitches while cnt changes
```

The first one fails in RTL simulation: 3,000 switches gave 4,116 wrong edges, and the shortest pulse was 1 ps. The second one looks perfect in RTL simulation. It fails only on gates: with random gate delays, the comparator gave short pulses for 6 of 14 ratios.

## How the divider works
`clkdiv` builds each output period from `len` input clocks. The output is an OR of three signals:

| Signal | Source | Used for |
|---|---|---|
| `pos` | posedge flop, high for floor(len/2) clocks | len of 2 or more |
| `neg` | negedge flop, a copy of `pos` half a clock later | odd len |
| `byp` | gated input clock | len = 1 |

1. **Even ratio.** `pos` alone has a 50% duty cycle.
2. **Odd ratio.** For 3, `pos` is high for 1 clock and `neg` for the same length but half a clock later. Together they are high for 1.5 clocks out of 3.
3. **Why the OR is safe.** `pos` rises while `neg` is 0, and `neg` falls while `pos` is 0. The two never switch at the same moment, so the OR gate has nothing to glitch on.
4. **Ratio 1.** No flop can make this, so the input clock passes through a clock gate.
5. **Ratio changes.** A new setting waits in `new_int` and `new_frac`. It is used only when the counter reaches the end of a period.
6. **Fractions.** An accumulator adds `div_frac` in every period. When it overflows, that period gets one extra clock. For 2 + 5/16, 16 periods take exactly 37 clocks. The average is exact, but single periods differ by one input clock. That is jitter.
7. **`div_int` = 0** stops the output low.

`clkdiv_half` divides by 2.5 with *equal* periods. Every second pulse starts on a falling input edge. This needs an input clock with a 50% duty cycle. The output duty cycle isn't 50%: 67% for 1.5 and 40% for 2.5.

![Waveform](docs/waveform.png)

The output starts at ratio 1, goes to 3 and to 4. Then `sel` moves from `clk_a` to `clk_b`. `clk_src` finishes its last pulse, stays low, and starts again with a full pulse of the new clock. The divided pulse at 445 ns is simply built from the slower clock.

## How the classic mux works, and where it fails
Each clock has its own enable, which changes on that clock's falling edge. The AND gate is then already closed by the clock itself, so no pulse is cut. Each side also waits until it sees the other enable at 0.

This is correct **only if `sel` stays still until the switch is complete**. Here `sel2` goes back to 0 too early:

![Early sel](docs/early_sel.png)

1. `sel2` rises. `en0` goes off at 780 ns.
2. The slow clock `b2` samples "go" at 781 ns.
3. `sel2` falls at 783 ns. The fast side sees `en1` = 0 and switches on again at 795 ns.
4. The old "go" is still travelling through the slow synchroniser. `en1` goes on at 814 ns.
5. Both enables are on. `a2` and `b2` are ORed together.

In simulation, 3,000 early turn-backs gave 477 wrong edges with a shortest pulse of 17 ps. With `sel` held, the same circuit made none. The formal tool finds the same problem without a testbench.

## How the safe mux works
A small state machine on an always-running control clock does one thing at a time:

`OFF -> ARM -> WAIT_ON -> ON -> WAIT_OFF -> FLUSH -> OFF`

1. **Drop the request** of the old clock and wait until its enable is seen at 0.
2. **Put the old channel in reset.** Anything still inside its synchroniser is erased.
3. **Flush** for 4 control clocks, so that no old answer is left in the return path.
4. **Release the new channel**, then request it one clock later.
5. **Wait for its enable** to come back, then raise `ready`.

At most one channel is ever out of reset, and a channel in reset can't drive the output. That one sentence is the whole safety argument. A change of `sel` during a switch is handled afterwards.

**Stopped clocks.** A dead clock can never deliver the falling edge that clears its enable, so the classic mux hangs. Here, after `TIMEOUT` control clocks the channel is reset asynchronously, and `forced_off` or `no_clock` reports it. If the clock stopped high, this ends one very long pulse early.

**Costs.** It needs a control clock that never stops, 47 flip-flops for 4 inputs against 6 for `clkmux2`, and more dead time. `TIMEOUT` must be longer than about 5 periods of the slowest clock, or a healthy clock gets cut in the middle of a pulse.

## Test plan
| Test | What is checked | Result |
|---|---|---|
| Dividers | Output, `tick` and `div_busy` in every half clock, for 4 sizes. The reference computes start times as k*INT + floor(k*FRAC/2^FW); it has no counter like the RTL | 3,107,184 checks, 0 errors |
| Dividers | Every whole ratio, 8,000 random reloads per size, stop and restart, 200 resets, exact average | same run |
| Half-integer | 1.5 to 5.5, every half clock | same run |
| Classic mux | `sel` held: must be clean. `sel` turned back early and the plain mux: the checker must complain | as expected |
| Safe mux | Each output pulse must be one complete high phase of one input clock, after a complete low phase. 5 inputs, 20 ordered pairs, random periods and jitter, bursts on `sel`, `sel` >= N | 343,229 checks with random synchroniser delay, 348,721 without; 0 bad edges |
| Safe mux | 400 clocks frozen low or high, before and after being chosen, also with the output then switched off; 200 resets | 0 bad edges |
| Clock generator | 600 random source and ratio changes; 16 output periods must have the exact length; gate and stop | 54,201 checks, 0 errors |
| Gate level | The same test, 20 to 90 ps random delay per gate, glitches are not filtered | 54,919 checks, 0 errors |

Two details matter:
- **Synchronisers in simulation** use `tb/sync_2ff_jitter.v`, which takes a changed input one clock late at random. The mux test runs a second time with the plain synchronisers.
- **The mux checker looks only at clock pins**, never at enables. It would work on any mux.

### Bugs that only one kind of test finds
- One planted bug feeds the clock OR gate from a comparator (`rem >= lo`) in place of the `pos` flop. The logic is identical, and all 54,201 RTL checks pass. The gate-level run fails, because the glitches clock the flops behind it.
- The first version of the mux test missed one bug: a stopped channel that was not put in reset. The test always moved on to another running clock, which hid it. Switching the output *off* while the clock is dead, and then letting the clock run again, exposes it.

### Formal proofs
```
PROVED     clkmux_safe, 3 inputs: one enable at most, output edges are whole-clock edges, for any clocks and any sel
REACHED    both cover points: two clocks used one after the other, a stopped clock left
PROVED     clkdiv, W=3 FW=2: output equals the specification in every half clock, any ratio loaded at any time
FOUND      classic mux, sel free to change at any time: both enables on (both_enables_on)
FOUND      planted bug: channel released without waiting for its answer (cut_after_timeout)
FOUND      planted bug: enable on the rising edge (on_while_low)
FOUND      planted bug: neg flop also used for even ratios (output_is_spec)
FORMAL PASSED
```
In the mux proof the solver toggles every clock freely, so all frequencies, phases and stopped clocks are covered. The proof uses 3 inputs and TIMEOUT = 8. The proof doesn't say that a switch always ends; the simulation checks that against a time limit.

An earlier version of this proof accepted every cut-off pulse as soon as `forced_off` was set. A planted bug that never waited for the old clock then got through, because it set `forced_off` too. The property now also requires that `TIMEOUT` control clocks have really passed. **Planting bugs tests the properties as well as the design.**

## What is not covered
- Real metastability, clock tree delays and setup or hold times. They need static timing analysis with real cells.
- `clk_cells.v` holds behavioural gates. In a chip, use the library's clock gate, clock AND and clock OR there.
- A source that stops while it is in use is noticed only when `sel` changes.
- Asserting reset cuts the output at once and can shorten one pulse.

## Run it
```bash
make sim      # all RTL tests, about 2 minutes
make gl       # gate-level test
make lint
make synth
make bugs     # planted bugs, about 15 minutes
make formal   # needs Z3: pip install z3-solver
make png      # redraw the waveforms
```

## Interview questions
**1. How do you divide a clock by 3 with a 50% duty cycle?**
Count 0 to 2. Make a signal that is high for 1 clock with a posedge flop, copy it with a negedge flop, and OR the two. The result is high for 1.5 clocks.

**2. Why is `assign clk = cnt < n/2` bad?**
Several counter bits change at slightly different times. For a moment the comparator sees a wrong count and its output can glitch. Drive a clock only from a flop, or from gates whose inputs never switch together.

**3. Why does the enable in a glitch-free mux change on the falling edge?**
After the falling edge the clock is low, so the AND output is 0 whatever the enable does. It then has half a period to settle.

**4. Why do the two sides of the mux look at each other?**
Without that, the new clock could start while the old one is still on, and the OR would merge them into odd pulses.

**5. Is the classic glitch-free mux always safe?**
No. `sel` must be held until the switch is complete, both clocks must be running, and `sel` itself must be free of glitches.

**6. What happens if the current clock is dead when you switch away?**
Its enable flop never gets another edge, so the classic mux is stuck. You need a timeout and an asynchronous clear, as here, or a clock monitor.

**7. Latch-based clock gate or a plain AND gate?**
With a plain AND, an enable that changes while the clock is high cuts or creates a pulse. The latch is transparent only while the clock is low, so the enable stays still during the high phase.

**8. Divided clock or clock enable?**
Inside one block, prefer the fast clock with an enable (the `tick` output). It avoids a new clock tree and new timing constraints. Use a divided clock when a large part of the chip runs slower, to save power.

**9. How do you constrain these circuits?**
`create_generated_clock` on the divider and mux outputs. For the mux, declare the clocks that can't exist together as `set_clock_groups -logically_exclusive` or `-physically_exclusive`. Add a clock-gating check on the AND gates. The negedge flops leave only half a period for their paths.

**10. What does a fractional divider cost?**
Jitter. The average is exact, but periods differ by one input clock. Timing must be met for the shortest period, not the average. A real design often puts a PLL after it.

## Extensions
- Add a clock monitor that detects a dead source and switches to a backup.
- Add test-mode pins, so that scan can control every clock.
- Use a sigma-delta modulator instead of the accumulator and compare the jitter spectrum.
- Prove that a switch always ends if both clocks keep running.

---
**Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
