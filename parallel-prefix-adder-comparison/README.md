# Parallel-Prefix Adders: Nine Architectures Compared (Verilog)

How fast can a computer add? This project builds the same add/subtract unit with nine different carry networks, from the ripple-carry adder to Kogge-Stone, proves that all of them are correct, and measures what each one costs in gates, fan-out and wires.

| Item | Value |
|---|---|
| Function | `a + b + cin` or `a - b`, with carry, signed overflow and zero flags |
| Architectures (`ARCH`) | ripple, carry-skip, carry-select, Sklansky, Kogge-Stone, Brent-Kung, Han-Carlson, Ladner-Fischer, Knowles |
| Size and speed | Any width `W` from 1 bit (tested to 128), 0 to 3 clocks latency (`PIPE`), one result per clock |
| Simulation | **@CHECKS@ checks, 0 errors**: @CONF@ configurations with 13 adders each. W = 1 to 5 and 8 with **every** input |
| Against a real CPU | 270 million additions and subtractions, 64 bits, equal to the computer's own adder |
| Formal proof | **@PROOFS@ configurations proved equal to one plus sign, for all inputs**, up to 128 bits |
| Bug injection | 30 deliberate bugs, all caught. 2 harmless changes proved harmless |
| Lint | Verilator `-Wall` (unused-signal and file-name warnings off): clean in 288 configurations |
| Synthesis (Yosys) | 633 generic cells, 36 of them flip-flops (32-bit Kogge-Stone, output register) |

**The result in one line:** for 64 bits, Kogge-Stone is 3.7 times faster than ripple and 1.9 times bigger. A plain carry-skip adder is 2.4 times faster for only 4% more area. Once wires cost something, Kogge-Stone can lose its lead.

## Block diagram
```mermaid
flowchart LR
    A[a] --> GP
    B[b] --> X[invert if sub] --> GP[every bit:<br/>g = a AND b<br/>p = a XOR b]
    CI[cin] --> GP
    GP -->|g, p| N[carry network<br/>ARCH picks one of nine]
    N -->|carries| S[every bit:<br/>sum = p XOR carry]
    GP -->|p| S
    GP --> Z[zero check,<br/>needs no carry]
    S --> R1[/register/] --> SUM[sum, cout, ovf]
    Z --> R2[/register/] --> ZF[zero]
```

| File | What it is |
|---|---|
| `rtl/prefix_adder.v` | Top: subtraction, flags, pipeline |
| `rtl/prefix_net.v` | The six prefix networks in one file |
| `rtl/pg_cell.v` | The single building block of all of them |
| `rtl/simple_net.v` | Ripple, carry-skip and carry-select |
| `tb/tb_adder.v` | Self-checking testbench |
| `tb/golden.v` | The specification for the proof: one plus sign |
| `tb/tb_delay.v` | Gate-level simulation, 1 ns per gate |

## How it works, step by step
### 1. The problem is the carry
Adding two bits is easy. The top bit has to wait because its carry may come all the way from bit 0. In a ripple adder that takes W steps.

### 2. Ask a different question
Each bit can say two things without waiting:
- **generate** `g = a & b`: "I make a carry, whatever comes in."
- **propagate** `p = a ^ b`: "I pass on whatever comes in."

Two neighbouring groups can be joined into one bigger group with the same two answers:

```
G = G_high | (P_high & G_low)      the upper half makes a carry, or passes on one from the lower half
P = P_high & P_low                 both halves must pass it on
```

This is `pg_cell.v`. The operation is **associative**: `(x o y) o z = x o (y o z)`. So the groups can be joined in any grouping, as a tree instead of a chain. With log2(W) levels, every bit can know the answer for the group from itself down to bit 0, which is exactly its carry.

### 3. The networks: who joins with whom?
All six answers for 8 bits fit in a table. "5-3" means: column 5 joins with column 3 in this level.

| Level | Sklansky | Kogge-Stone | Brent-Kung |
|---|---|---|---|
| 1 | 1-0, 3-2, 5-4, 7-6 | 1-0, 2-1, 3-2, 4-3, 5-4, 6-5, 7-6 | 1-0, 3-2, 5-4, 7-6 |
| 2 | 2-1, 3-1, 6-5, 7-5 | 2-0, 3-1, 4-2, 5-3, 6-4, 7-5 | 3-1, 7-5 |
| 3 | 4-3, 5-3, 6-3, 7-3 | 4-0, 5-1, 6-2, 7-3 | 7-3 |
| 4 | | | 5-3 |
| 5 | | | 2-1, 4-3, 6-5 |

- **Sklansky** is a direct halving. The price: in the last level, column 3 drives everybody.
- **Kogge-Stone** gives every column its own tree. Nobody drives many others, but there are the most cells and wires.
- **Brent-Kung** builds only one tree, then fills the gaps on the way back down. Smallest, but more levels.
- **Han-Carlson** is Kogge-Stone on the odd columns only, and **Ladner-Fischer** is Sklansky on the odd columns only. The even columns need one more level.
- **Knowles** is Kogge-Stone where neighbours share a long wire (`KF` says how many). It works because groups may *overlap*: counting a bit twice does no harm in an AND/OR formula.

In the code this table is the function `src(level, column)`. Everything else in `prefix_net.v` is the same for all six.

### 4. Three details worth knowing
- **Black and gray cells.** When a group reaches bit 0, nothing can come in below it, so its P is never needed. Such a "gray" cell saves a gate.
- **The carry-in costs no extra level.** It is merged into bit 0 (`g[0] = a&b | p&cin`). Treating it as an extra column would make 64 bits into 65, and 65 needs a seventh level.
- **The zero flag does not wait for the sum.** If the sum is 0, then every carry equals `p`, and in that case the carry out of a bit is simply `a|b`. So the sum is 0 exactly when `p == {a|b, cin}` (shifted by one). Example with 4 bits: 5 + (-5) = `0101 + 1011`. `p = 1110`, `a|b = 1111`, shifted: `1110`. Equal, so the sum is 0, and no carry was calculated.

## Measured results
### Shape of the networks (`make structure`, read from the real netlist)
| W = 64 | Levels | Cells | Formula for the cells (L = log2 W) | Largest fan-out | Wire tracks |
|---|---|---|---|---|---|
| Sklansky | 6 | 192 | W/2 x L | **33** | 2 |
| Kogge-Stone | 6 | **321** | W x L - W + 1 | 6 | **32** |
| Brent-Kung | **11** | 120 | 2W - 2 - L | 7 | 2 |
| Han-Carlson | 7 | 192 | W/2 x L | 7 | 16 |
| Ladner-Fischer | 7 | 143 | W + (L - 1) x W/4 - 1 | 18 | 2 |
| Knowles, KF = 1 | 6 | 321 | as Kogge-Stone | 11 | 16 |

**Levels, fan-out, wires: you can have two of them small, not all three.** That triangle is the whole subject. Fan-out here counts every gate input on the wire, with no buffers added. Books often give 2 for Brent-Kung, because they draw buffers.

### Complete adders as gates (`make compare`)
Area is total transistor width compared with ripple, delay is in FO4 (one inverter driving four others).

| Architecture | 16: area | 16: delay | 32: area | 32: delay | 64: area | 64: delay | 128: area | 128: delay |
|---|---|---|---|---|---|---|---|---|
| Ripple | 1.00 | 22.8 | 1.00 | 40.5 | 1.00 | 75.2 | 1.00 | 144.0 |
| Carry-skip | 1.02 | 18.3 | 1.33 | 22.6 | **1.04** | 31.4 | 0.98 | 48.6 |
| Carry-select | 1.49 | 19.0 | 1.18 | 28.2 | 1.12 | 45.1 | 1.07 | 80.1 |
| Sklansky | 1.58 | 15.3 | 1.64 | 18.3 | 1.73 | 22.4 | 1.73 | 24.6 |
| Kogge-Stone | 1.43 | **15.1** | 1.71 | 17.9 | 1.87 | **20.2** | 2.13 | **22.0** |
| Brent-Kung | 1.51 | 16.2 | 1.39 | 20.9 | 1.48 | 24.0 | 1.47 | 27.2 |
| Han-Carlson | 1.70 | 15.8 | 1.96 | 17.9 | 1.91 | 20.6 | 2.10 | 23.0 |
| Ladner-Fischer | 1.22 | 15.7 | 1.68 | 18.4 | 1.76 | 21.6 | 1.51 | 25.9 |
| Knowles | 2.05 | 15.3 | 2.36 | **17.4** | 2.57 | 20.7 | 2.26 | 24.2 |
| `a + b`, left to Yosys | 1.07 | 19.1 | 1.27 | 23.3 | 1.20 | 27.7 | 1.06 | 32.6 |

How far to trust this: the cell library is **not a real process**. `tools/make_lib.py` writes it from textbook logical-effort numbers, without wires or signal slopes. ABC sizes the gates step by step and can stop at a good-enough answer, so differences of a few percent mean nothing. Two examples: 32-bit carry-skip looks bigger than it should, and 128-bit carry-skip comes out *smaller* than ripple. The last row also has a small handicap: its zero flag waits for the sum.

What I learned from it:
1. **Below 16 bits it hardly matters.** At 8 bits my nine adders are within 15% of each other in speed.
2. **Same levels, similar speed.** With buffers and good sizing, Sklansky's fan-out of 33 costs only about 11% at 64 bits.
3. **Doubling the width** makes ripple twice as slow, but adds only about 2 FO4 to a prefix adder.
4. **Carry-skip is underrated.** It has the best area x delay of my own nine at 64 bits (`synth/compare.log`).

### When wires cost something
The same networks with a load for every column that a wire crosses. All cells have one fixed size here and there are no buffers, so this shows a trend and not real delays. 64 bits, delay in FO4 of the network alone:

| Wire load per column (in inverter inputs) | 0 | 0.25 | 0.5 | 1 | 2 |
|---|---|---|---|---|---|
| Sklansky | 21.2 | 22.8 | 24.4 | 27.5 | 33.8 |
| Kogge-Stone | **11.8** | **15.8** | **19.8** | 27.8 | 43.8 |
| Brent-Kung | 20.7 | 22.6 | 24.6 | 28.5 | 36.3 |
| Han-Carlson | 12.8 | 16.8 | 20.9 | 28.9 | 45.0 |
| Ladner-Fischer | 17.7 | 19.3 | 20.9 | **24.1** | **30.5** |
| Knowles | 14.8 | 18.8 | 22.8 | 30.9 | 47.0 |

With free wires, Kogge-Stone wins easily. In this model it loses the lead somewhere between 0.5 and 1. Logic depth alone does not tell you which adder is fastest on a chip.

### When is the sum ready? (`make delay`)
Gate-level simulation of 32 bits, every gate takes 1 ns:

| | Slowest seen | Average, random numbers |
|---|---|---|
| Ripple | 64 ns | 11.2 ns |
| Carry-skip | 28 ns | 11.4 ns |
| Brent-Kung | 19 ns | 9.7 ns |
| Kogge-Stone | 12 ns | 9.5 ns |

For random numbers, ripple is almost as fast as Kogge-Stone, because long carry chains are rare. But a clock must wait for the *worst* case. Every output also changed about 4 times as often as needed before it settled. Those extra changes are glitches, and they cost power.

## Waveform
`FFFFFFFE + 1 + 1`: a carry has to cross all the bits. This is the gate-level simulation, and all four adders get the inputs at 200 ns. Every box is one more wrong intermediate value.

![waveform](docs/waveform.png)

## Test plan
The reference uses the simulator's own `+` and `-`. It finds overflow by calculating with two extra bits, not with the carry trick of the design.

| Test | What it proves |
|---|---|
| Known answers | 8 additions with typed-in results, so a wrong reference would be noticed |
| Every input | All `a`, `b`, `cin`, `sub` for W = 1 to 5 (every `PIPE`) and W = 8 (`PIPE` = 0) |
| Carry chain | A carry born at bit i, passed on up to bit j, stopped there: **all pairs (i, j)**, three backgrounds |
| Carry wall | Carries everywhere below, one single bit that stops them, everything above would pass one on |
| Single bits | One bit set or cleared, in each operand |
| Random | Plain, long chains, one stop, small numbers, with gaps and resets shorter than a clock |
| Coverage | The test **fails** unless every bit saw generate, propagate and kill with carry 0 and 1, and every chain length from 1 to W occurred |

### Formal proof
`make formal` builds one circuit per configuration that says "this adder and the plus sign differ", and ABC proves that it is always 0. A 128-bit adder has 2^258 possible inputs, and the proof takes seconds. (The [multiplier project](../booth-wallace-multiplier) shows the opposite: there, 9 bits already took minutes.) With registers, Yosys proves it by induction over the clocks.

### Experiment: one billion random tests miss the bug
I moved **one wire by one column** in a 64-bit Kogge-Stone adder and counted additions until the error appeared (`make hunt`):

| Wrong wire in level | Plain random numbers | Carry chains, systematic |
|---|---|---|
| 0 | 3 | 2,144 |
| 1 | 3 | 2,142 |
| 2 | 161 | 2,135 |
| 3 | 419 | 2,109 |
| 4 | 150,348 | 2,009 |
| 5 (last) | **not found in 1,000,000,000** | **1,617** |

The wrong wire in the last level only matters if 32 neighbouring bits all propagate. For random numbers the chance is below 1 in 2^32. The number of random tests says very little. What matters is whether the hard situations were reached, and that is what the coverage check is for.

### Changes that look like bugs but are not
Two of my planted "bugs" would survive any test, because the circuit still works. The proof confirms it for 32 bits:
- Using `a | b` instead of `a ^ b` as propagate *inside the network*. They differ only when both bits are 1, and then `g` already makes the carry. The sum still needs the XOR.
- Making every cell black. It only wastes gates.

### Mistakes I made
1. **Buses made the simulation slow.** My first network used one wide bus per level, so every changed bit woke up all the cells of that level. With one wire per column the same 32-bit test took 4 s instead of 7 s.
2. **Free drive strength.** My first comparison let the inputs drive any load at no cost. ABC used the biggest XOR gates everywhere, and the adders looked faster than they are. Now a small inverter drives each input and each output has a load.
3. **A proof that failed for the wrong reason.** With registers, the first proof said DIFFERENT. The registers start with unknown values, so the first `PIPE` clocks must not be compared.

## Run it
```bash
make sim         # about @SIMTIME@ minutes
make lint
make synth
make bugs        # about 2 minutes
make cpu         # about 2 minutes
make formal      # about 20 minutes
make hunt        # a few minutes, N=100000000 for a short run
make structure
make compare
make delay
```

## Interview questions
1. **What are generate and propagate?** `g = a & b`: the bit makes a carry. `p = a ^ b` (or `a | b`): it passes one on. `c[i+1] = g[i] | p[i] & c[i]`.
2. **Why can carries be calculated in log2(W) steps?** Joining groups is associative, so a chain can become a tree. This is a parallel prefix problem.
3. **Compare Kogge-Stone, Brent-Kung and Sklansky.** Kogge-Stone: log2(W) levels, small fan-out, most cells and wires. Brent-Kung: fewest cells and few wires, 2 log2(W) - 1 levels. Sklansky: log2(W) levels, few wires, fan-out up to about W/2.
4. **Which one would you choose?** Kogge-Stone or Han-Carlson when the adder limits the clock. Brent-Kung or carry-skip when area and power matter more. In most designs, write `a + b` and let the synthesis tool choose from its timing constraints.
5. **What is the difference between a black and a gray cell?** A black cell calculates G and P, a gray cell only G, because its group already reaches bit 0.
6. **How does a carry-skip adder save time?** If all bits of a block propagate, the carry jumps over the block. The worst path ripples only in the first and the last block.
7. **What is a false path in a carry-skip adder?** The path through all the ripple chains exists in the netlist, but it can never be the slow one: when a block passes the carry on, the skip path is faster. A timing tool does not know that. Here the block carry comes from a chain that starts at 0, so that long path does not exist at all.
8. **How does carry-select work?** Each block calculates both answers, for carry-in 0 and 1. The real carry only controls a multiplexer. Fast, but almost double the logic if nothing is shared.
9. **How do you detect signed overflow?** Carry into the top bit XOR carry out of it.
10. **What does cout mean after a subtraction?** `a - b = a + ~b + 1`. cout = 1 means no borrow, so `a >= b` for unsigned numbers.
11. **How do you get a zero flag early?** Check `p == {a|b, cin}`. It needs no carry chain. A NOR of the sum must wait for the slowest sum bit.
12. **Why not use ripple if the average is fast?** A synchronous design must wait for the worst case. Asynchronous (self-timed) adders can use the average.
13. **What do FPGAs use?** Ripple with a dedicated carry chain. It is so much faster than normal routing that prefix adders usually lose, except for very wide numbers.
14. **How would you verify a 64-bit adder?** Formal equivalence against `a + b`. In simulation: all carry chains (start, end), and coverage of chain lengths. Not only random numbers.

## Extensions to try
Make a compound adder that gives `sum` and `sum + 1` together (used for rounding in the [floating-point adder](../ieee754-fp-adder)), try carry-skip blocks of different sizes, use cells that join three groups at once, or replace the last adder of the [Booth-Wallace multiplier](../booth-wallace-multiplier) with one of these.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
