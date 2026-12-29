# RISC-V Platform-Level Interrupt Controller, PLIC (Verilog)

A chip has dozens of devices that want attention, but a CPU core has only one external interrupt input per privilege mode. The PLIC sits in between. It collects all interrupt lines, picks the most important one for each CPU, and makes sure that each interrupt is handled by exactly one CPU. This design has the register map of the RISC-V PLIC specification 1.0.0, behind an APB4 port.

| Item | Value |
|---|---|
| Sources | 1 to 1023, each level or edge triggered, with a 2-flop synchroniser |
| Contexts | any number (tested up to 16). A context is one interrupt input, for example "hart 0, machine mode" |
| Priorities | 1 to 8 bits (tested sizes: 1, 2, 3, 4 and 8), threshold for each context |
| Speed options | 0, 1 or 2 pipeline registers in the priority tree |
| Verification | 10 configurations, **41,902 interrupts claimed, 1,012,281 checks, 0 errors**: every output predicted on every clock |
| Formal proof | exact match with a specification model for 4 configurations, no time limit (Yosys + Z3) |
| Second opinion | 12,234 bus commands and line pulses given to QEMU's PLIC too, same answers. 4 places found where QEMU differs |
| Bug injection | 35 deliberate bugs, all caught |
| Lint | Verilator `-Wall` with the `DECLFILENAME` and `UNUSEDSIGNAL` warnings turned off: clean |
| Synthesis (Yosys, 31 sources, 2 contexts) | 2,641 generic cells, of which 303 are flip-flops |

## Block diagram
```mermaid
flowchart LR
    I[irq lines<br/>1 .. NSRC] --> SY[2-FF<br/>synchronisers] --> G
    subgraph G[Gateway, one per source]
        ID((IDLE)) -->|line| PE((PENDING))
        PE -->|claim| SE((IN SERVICE))
        SE -->|complete| ID
    end
    G -->|pending| T
    subgraph C[One per context]
        E[enable bits] --> T[Priority tree<br/>highest priority, then lowest ID]
        T -->|priority| CMP{"> threshold?"}
    end
    CMP --> EIP[eip to the CPU]
    T -->|ID| R[APB registers<br/>claim and complete]
    P[priority registers] --> T
    R <--> B[APB bus]
    R -->|claim, complete| G
```

| File | Content |
|---|---|
| `rtl/plic.v` | top level: registers, address decoding, claim and complete |
| `rtl/plic_gateway.v` | one source: level or edge, one request at a time |
| `rtl/plic_select.v` | the priority tree with optional registers |
| `rtl/irq_sync.v` | synchroniser |
| `tb/plic_env.v` | bus master and the reference model |
| `tb/tb_plic.v` | the tests |
| `formal/fv_plic.v` | specification model and properties for the proof |

## Register map

| Offset | Register |
|---|---|
| `0x000000 + 4*i` | priority of source `i`. 0 = never interrupts |
| `0x001000 + 4*w` | pending bits, read only |
| `0x002000 + 0x80*c + 4*w` | enable bits of context `c` |
| `0x200000 + 0x1000*c` | threshold of context `c` |
| `0x200004 + 0x1000*c` | read = **claim**, write = **complete** |

Source 0 doesn't exist. ID 0 means "no interrupt". Reserved addresses read 0. A misaligned address or a partial write gets `PSLVERR` and changes nothing.

## How it works, step by step

### 1. The life of an interrupt
1. A device raises its line. The gateway makes a request, and the **pending** bit is set.
2. If the source is enabled for a context and its priority is above the threshold, `eip` of that context goes high.
3. The CPU jumps to its handler and reads the claim register. The answer is the ID of the best source. **The same read clears the pending bit.** A read with a side effect sounds strange, but it does two things in one step that nobody can interrupt.
4. The handler serves the device, and the device lowers its line.
5. The handler writes the ID back (complete). Only now can the source interrupt again.

### 2. Why there is a gateway
A level line stays high until the handler has served the device, which can take thousands of clocks. Without the "in service" state, the PLIC would make a new request immediately after each claim. The gateway allows one request at a time and looks at the line again only after the completion.

For an edge source, further edges may arrive while the first one is being served. `CNT_W` decides what happens: up to `2^CNT_W - 1` of them wait in a counter, and with `CNT_W = 0` they are lost.

### 3. Two CPUs, one interrupt
If a source is enabled for two harts, `eip` rises for both and both handlers start. Both read the claim register. The bus puts the reads in order: the first gets the ID, the second gets 0 and returns. No lock is needed in software.

### 4. The priority tree
```verilog
wire right = pr > pl;      // not >=
```
A binary tree compares pairs. Ties must go to the lowest ID. The left input always has the lower IDs, so a strict `>` is enough. Leaf 0 has priority 0 and ID 0, so "nothing pending" also gives ID 0 without any extra logic.

### 5. The threshold does not affect the claim
This is a rule that many people get wrong. The threshold only masks `eip`. A claim returns the best pending source even if its priority is below the threshold. A handler that wants to poll can therefore block all interrupts with a high threshold and still claim them.

### 6. A completion can be ignored
The specification says that a completion for a source that is not enabled for this context is silently ignored. If a driver disables an interrupt inside its handler and completes it afterwards, the source stays "in service" and never interrupts again. This looks like a hardware bug, but the hardware is right. Drivers must complete first, then disable.

The PLIC does not check **who** claimed the interrupt. Any context that has it enabled may complete it.

### 7. A pipeline inside a read with side effects
With many sources the tree is slow, so it can have registers. The danger: after a claim, the tree still shows the old winner for `PIPE` clocks. A second claim in that time would return the **same interrupt again**.

APB helps here. Each transfer starts with a setup clock, so two claims are never on neighbouring clocks:

| Clock | Bus | `PIPE = 1`: tree output | `PIPE = 2`: tree output |
|---|---|---|---|
| T | claim A, access | A | A |
| T+1 | claim B, setup | A (old) | A (old) |
| T+2 | claim B, access | **new, correct** | A (old): `pready = 0` |
| T+3 | | | **new, correct** |

So `PIPE = 1` needs no extra logic, and `PIPE = 2` needs one wait state, only for a claim that directly follows a claim or a write to a priority or enable register. The formal proof fails at once if this wait state is removed.

## What the pipeline gives, and a mistake in the first version
`make paths` counts the gates on the longest path (2 contexts):

| Sources | First version, `PIPE` = 0 / 1 / 2 | Now, `PIPE` = 0 / 1 / 2 | Flip-flops now |
|---|---|---|---|
| 7 | 30 / 21 / 18 | 31 / 21 / 19 | 71 / 83 / 106 |
| 31 | 43 / 43 / 43 | 42 / 33 / 21 | 287 / 303 / 354 |
| 127 | **151 / 151 / 151** | 53 / 46 / 28 | 1151 / 1171 / 1286 |

In the first version the pipeline had no effect on larger sizes. All tests passed, but the longest path was not in the tree at all. It was in the read multiplexer, written like this:

```verilog
for (i = 1; i <= NSRC; i = i + 1)
    if (paddr[11:2] == i) prdata = prio[i];      // "the last one wins": a chain of NSRC multiplexers
```
Only one address can match, but the synthesis tool didn't find that out. It built a priority chain. With AND-OR logic, `prdata = prdata | ({W{hit}} & prio[i])`, the order doesn't matter, and the tool can build a balanced tree.

**Lesson: measure before and after an optimisation.** (These are generic gates from Yosys, not a real cell library, so use them to compare versions, not to predict a clock frequency.)

## Latency, measured

| From | To | Clocks | Default |
|---|---|---|---|
| line rises | `eip` high | `SYNC + PIPE + 2` | 5 |
| claim | `eip` low | `PIPE + 1` | 2 |
| threshold write | `eip` low | 1 | 1 |

`eip` stays high for a short time after the last claim. A handler that returns very quickly could be called again and get ID 0. Software must accept that.

## Waveform
Source 2 (level, priority 1) and source 5 (edge, priority 3) interrupt in the same clock.

![waveform](docs/waveform.png)

Things to look for:
* `pend_bits` becomes `24` (hex): bits 5 and 2. It takes three clocks, two for the synchroniser and one for the gateway.
* The first claim returns 5 (higher priority), the second returns 2. Each clears its bit.
* `irq5` was high for one clock only, but the request is remembered.
* `irq2` is still high after its claim, and nothing happens: source 2 is in service.
* The last two transfers are the completions, with `pwdata` 5 and 2.

## Test plan
| Test | What it proves |
|---|---|
| T1 | Reset values, read back, unused bits, reserved and illegal addresses |
| T2 | Every source reaches every context, and only that one, with the right ID (a sample for 1023 sources) |
| T3 | Claims in order of priority, then ID. Priority 0 is never claimed |
| T4 | The threshold masks `eip`, not the claim |
| T5 | Level: quiet while in service, again if still high, request stays if the line falls |
| T6 | Edge: a long pulse counts once, waiting edges are counted up to the limit |
| T7 | Completion with a wrong ID, for a disabled source, from another context |
| T8 | Two harts race for one interrupt: exactly one wins |
| T9 | Nested handlers: a higher priority interrupts a running handler, an equal one waits |
| T10 | Random software and random lines at five different rates, with resets |
| T11 | Latency, measured |

The 10 configurations use 1, 7, 10, 31, 32, 95, 127 and 1023 sources, 1 to 16 contexts and all pipeline settings.

### The reference model has no states
The testbench has its own model, which predicts `eip`, `pready`, `pslverr` and `prdata` on **every clock**. To avoid copying the design's mistakes, it is built differently. It only counts requests, claims and completions for each source. "Pending" means requests ≠ claims, "in service" means claims ≠ completions. The best source is found with a simple search instead of a tree.

The expected values in T1 to T9 are written by hand from the specification, so they also check the model. 18 coverage goals (for example "request and claim in the same clock") must be reached, or the test fails. Goals that a configuration can't reach are left out.

### Formal proof
`make formal` compares the design with a small specification model for **all** inputs (k-induction, 3 sources, 2 contexts, `PIPE` 0 to 2):
1. A claim returns only a source that is pending, enabled and above priority 0.
2. A source is never claimed again before its completion.
3. Every claim, every other read and `eip` have exactly the value of the model.
4. A transfer waits at most one clock, and only with `PIPE = 2`.

To test the proof itself, three bugs are planted, and it must fail for each.

### Comparison with QEMU
QEMU has a software model of a PLIC. `make qemu` sends the same random commands to it and to this design, and compares every answer and both interrupt outputs. In four cases QEMU 8.2.2 behaves differently, and the script shows each one separately:

| Situation | This design | QEMU 8.2.2 |
|---|---|---|
| Claim with a priority below the threshold | returns the ID, as specified | returns 0 |
| Completion while the source is disabled | ignored, as specified | accepted |
| A pending source gets enabled | `eip` rises | the interrupt output changes only after another register write |
| Line falls while the request is pending | request stays | request disappears |

The random commands avoid these four cases. The lesson for embedded software: code that works in an emulator can still fail on a real chip, for example if a driver disables an interrupt before completing it.

## Run it
```bash
make sim      # all 10 configurations, about 10 minutes
make quick    # only the default one
make lint
make synth
make bugs     # 35 planted bugs
make formal   # needs: pip install z3-solver
make qemu     # needs: apt install qemu-system-misc
make paths    # size and depth
```
The results are in `sim/sim.log`, `sim/bugs.log`, `sim/formal.log`, `sim/qemu.log`, `synth/yosys.log` and `synth/paths.log`.

## Interview questions
1. **What is the difference between the PLIC and the CLINT?** The PLIC handles external interrupts from devices and shares them between harts. The CLINT creates timer and software interrupts, which belong to one hart each and need no claim.
2. **Level or edge triggered: which is safer?** Level. The line stays high until the device is served, so nothing is lost, and several devices can share a line. An edge can be missed or merged with another one.
3. **Why does a claim both read the ID and clear the pending bit?** With two separate steps, two harts could read the same ID before either clears it. One atomic step avoids this without a lock.
4. **Two harts claim at the same time. What happens?** The bus orders the two reads. The first gets the ID, the second gets the next pending source or 0.
5. **Why must software complete an interrupt?** The completion opens the gateway again. Without it, this source never interrupts again.
6. **How do you build nested interrupts?** In the handler: claim, save the threshold, set it to the priority of this source, and enable interrupts in the CPU. Only higher priorities can then interrupt. At the end, restore the threshold and complete.
7. **How do you find the highest priority of 1023 sources quickly?** With a comparator tree: about log2(N) levels instead of a chain of N. If that is still too slow, add registers and handle the old result after a claim.
8. **What can go wrong when you pipeline the tree?** A second claim can see the old winner and return the same interrupt twice. Either wait until the tree has settled, as here, or check the pending bit again.
9. **How do you break ties in the tree?** Keep the lower IDs on the left and take the right input only if it is strictly greater.
10. **Why are the interrupt lines synchronised?** Devices may run on other clocks. An unsynchronised line can make flip-flops metastable. An edge source must also hold its pulse for more than one clock period of the PLIC, or the pulse can be missed.
11. **Interrupt latency: what adds up?** Synchroniser, gateway, priority tree, output register, then the CPU: finish the instruction, jump, save registers, and the bus read of the claim.
12. **Why does a loop with `if` create a long path?** The last assignment wins, so the synthesis tool builds a priority chain. If only one condition can be true, write AND-OR logic or an indexed select.

The rule "one request at a time" as SVA, to practise:
```systemverilog
// after a claim of source s, no second claim of s before its completion
assert property (@(posedge clk) disable iff (!rst_n)
    claim && claim_id == s |=> !(claim && claim_id == s) throughout complete_s[->1]);
```

## Extensions to try
* Connect it to the RISC-V CPU project and write a real interrupt handler in assembly.
* Add access control with `PPROT`, so that user code can't claim interrupts.
* Share one comparator tree between all contexts, one context per clock. How many cells do you save, and what happens to the latency?
* Read about the newer RISC-V interrupt architecture (AIA: APLIC and IMSIC), where interrupts are sent as memory writes.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
