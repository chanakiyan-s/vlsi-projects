# RISC-V M Extension: Multiply and Divide Unit (Verilog)

The unit that executes `MUL`, `MULH`, `MULHSU`, `MULHU`, `DIV`, `DIVU`, `REM` and `REMU` in a RISC-V processor, for RV32 and RV64. Three multipliers and three dividers can be swapped by a parameter, so you can see what speed costs. It also skips useless division steps and answers `DIV` + `REM` with one calculation. At the end it runs real C programs inside the 5-stage pipeline of this repository.

| Item | Value |
|---|---|
| Instructions | all 8 of RV32M, all 13 of RV64M |
| Speed, 32 bits | multiply in 2, 19 or 34 clocks; divide in 4 to 36 clocks, or a fixed 20 to 36 |
| Interface | valid/ready on both sides, flush, tag |
| Simulation | **55,314,006 checks, 0 errors**: 144 configurations, 3,952,300 operations, every output predicted on every clock |
| Against a RISC-V emulator | 8,110,080 results equal to the real instructions run in Unicorn (QEMU) |
| Against a real processor | 39,335,424 results equal, with **every** operand pair of an 8-bit unit |
| Inside a CPU | 600 runs of random programs correct; C programs 4.4 to 19.5 times faster than RV32I |
| Formal proof | all operands and all orders of operations, 4 and 6 bits (division also 8 bits) |
| Bug injection | 39 deliberate bugs, all caught; 7 also given to the proof, all caught |
| Lint | Verilator `-Wall` (unused-signal and file-name warnings off): clean in 72 configurations |
| Synthesis (Yosys) | 3,030 generic cells, 263 of them flip-flops (default design) |

## Block diagram
```mermaid
flowchart LR
    RQ[request<br/>funct3, rs1, rs2, tag] --> CMP{same operands<br/>as last time?}
    CMP -->|yes, 1 clock| OUT
    CMP -->|no| OPR[operand registers]
    OPR --> MUL[multiplier<br/>MUL_ARCH]
    OPR --> DIV[divider<br/>DIV_ARCH, SKIP]
    MUL -->|high, low half| OUT[select, sign-extend<br/>word results]
    DIV -->|quotient, remainder| OUT
    OUT --> RS[response<br/>rd value, tag]
    FL[flush] -.-> MUL
    FL -.-> DIV
```

| Parameter | Values |
|---|---|
| `XLEN` | 32 or 64 (any even number from 4, for tests) |
| `MUL_ARCH` | 0 = radix-2 shift and add, **1 = radix-4 Booth**, 2 = one big multiplier |
| `DIV_ARCH` | **0 = restoring**, 1 = non-restoring, 2 = radix-4 |
| `SKIP` | **1 = leave out division steps that must give 0** |
| `FUSE` | **1 = reuse the last result for the partner instruction** |
| `WORD` | 1 = `MULW`, `DIVW`, ... (on by default for 64 bits) |

| File | What it is |
|---|---|
| `rtl/muldiv_unit.v` | Top: decoding, handshake, reuse |
| `rtl/mul_serial.v`, `rtl/mul_fast.v` | The multipliers |
| `rtl/div_core.v`, `rtl/lzc.v` | The dividers, leading-zero counter |
| `tb/muldiv_env.v` | Driver, reference model and checks for one configuration |
| `formal/fv_muldiv.vh` | Properties for the proof |
| `cpu/` | 5-stage pipeline with this unit, C benchmark |

## The rules
| funct3 | Instruction | Result |
|---|---|---|
| 0 | `MUL` | lower half of rs1 x rs2 (the same for signed and unsigned) |
| 1, 2, 3 | `MULH`, `MULHSU`, `MULHU` | upper half: signed x signed, signed x unsigned, unsigned x unsigned |
| 4, 5 | `DIV`, `DIVU` | quotient, rounded toward zero |
| 6, 7 | `REM`, `REMU` | remainder, with the sign of the **dividend** |

RISC-V does not raise an exception for bad divisions. It fixes the answers:

| Case | Quotient | Remainder |
|---|---|---|
| x / 0 | all ones (-1, or the largest unsigned number) | x |
| most negative / -1 | most negative | 0 |

## How it works, step by step

### 1. Multiplying with one adder
`{p, q}` is one long shift register and `q` starts as `b`. Each step looks at the lowest bits of `q`, adds a multiple of `a` to `p` and shifts everything right. Used bits of `b` leave on the right while finished product bits enter `q` from the left, so one register holds both.

* **Radix-2** uses one bit per clock: 32 steps. The top bit of a signed number has a *negative* weight (`1000` = -8), so the last step subtracts.
* **Radix-4 Booth** uses two bits per clock with the digits -2, -1, 0, 1, 2: 17 steps. All five are shifts and sign changes. The 17th step is needed only for unsigned `b`, whose top bit may be 1.

### 2. Dividing: school division in binary
Signed division uses absolute values and repairs the signs at the end. `{r, q}` is again one shift register, now moving left. In each step the next dividend bit moves into `r`, and the divider asks: does `d` fit?

**100 / 7** with 7 = `111`: `r` takes in the bits of `1100100` one by one.

| Next bit | r after shift | 7 fits? | Quotient bit | r |
|---|---|---|---|---|
| 1 | 1 | no | 0 | 1 |
| 1 | 3 | no | 0 | 3 |
| 0 | 6 | no | 0 | 6 |
| 0 | 12 | yes | 1 | 5 |
| 1 | 11 | yes | 1 | 4 |
| 0 | 8 | yes | 1 | 1 |
| 0 | 2 | no | 0 | 2 |

Quotient `0001110` = 14, remainder 2. Every row where 7 does not fit still costs one clock.

| Architecture | Idea |
|---|---|
| Restoring | Subtract. Negative? Keep the old value. |
| Non-restoring | Accept the negative value, and *add* `d` in the next step instead of subtracting. One correction at the end. |
| Radix-4 | Two bits per clock: compare with `d`, `2d` and `3d` at the same time. `3d` is made once, before the first step. |

### 3. Skipping steps
A 7-bit number divided by a 3-bit number has at most 7 - 3 + 1 = 5 quotient bits. The unit counts leading zeros and shifts `{r, q}` over all other steps in one clock. 100 / 7 then takes 9 clocks instead of 35. If the dividend is shorter than the divisor, no step is left at all.

### 4. The special cases
* **Overflow needs no logic.** |-2^31| = 2^31 fits in 32 unsigned bits. Divided by 1 it stays 2^31, both signs are negative so nothing is negated, and `0x80000000` comes out: exactly what the specification wants.
* **Division by zero** is answered straight away in 2 clocks. The sign repair must not touch it, or -5 / 0 would give +1.

### 5. One calculation for two instructions
A program that wants `a / b` and `a % b` sends `DIV` and `REM` with the same registers. The divider has both answers in `q` and `r` anyway. So the unit remembers which operands the results belong to, and the second instruction takes 1 clock. The same works for `MULH` + `MUL`. The RISC-V specification recommends exactly these instruction orders for this reason.

When is an old result still valid? Three traps, each a bug in the injection list:
1. The mode counts too: `DIV` and `DIVU` differ. Only `MUL` may use any earlier product, because the lower half does not depend on the signs.
2. A flushed operation leaves half-finished numbers behind.
3. New operands make *both* saved results useless, not just the one being recalculated.

### 6. In the pipeline
`cpu/riscv_core.v` is the RV32I core of [project 2](../riscv-rv32i-5stage-pipeline). Every change is marked `M:`. The instruction waits in EX, the stages before it stop, and bubbles go to MEM. **The trap:** the instructions in MEM and WB move on during the wait, so the forwarded operands are correct in the *first* clock only. The unit takes its own copy in that clock.

## Measured results
### Size and speed, 32 bits
Mapped to 2-input gates (`make compare`). An XOR counts as one gate, so these numbers show trends, not a real area or timing report.

| Block | Gates | Flip-flops | Depth | Clocks |
|---|---|---|---|---|
| Multiplier, radix-2 | 773 | 72 | 28 | 34 |
| Multiplier, radix-4 Booth | 988 | 74 | 27 | 19 |
| Multiplier, one clock | 10,040 | 64 | 44 | 2 |
| Divider, restoring | 1,441 | 106 | 26 | 35 |
| Divider, restoring, skip | 3,240 | 108 | 44 | 4 to 36 |
| Divider, non-restoring | 1,767 | 108 | 26 | 36 |
| Divider, non-restoring, skip | 3,184 | 108 | 44 | 4 to 37 |
| Divider, radix-4 | 2,858 | 142 | 30 | 20 |
| Divider, radix-4, skip | 4,183 | 142 | 43 | 4 to 20 |

### C programs in the pipeline, clocks
`cpu/bench.c` is compiled once for RV32I, where the compiler calls software routines, and once for RV32IM.

| Configuration | 8x8 matrix product | Number to text | GCD | Q31 filter |
|---|---|---|---|---|
| RV32I, software | 96,708 | 54,932 | 16,309 | 174,070 |
| MUL 0, DIV 0, no skip, no reuse | 22,573 | 11,233 | 11,344 | 21,216 |
| the same with reuse | 22,573 | 6,439 | 11,344 | 12,768 |
| MUL 1, DIV 0, reuse | 14,893 | 6,439 | 11,119 | 8,928 |
| **MUL 1, DIV 0, skip, reuse (default)** | 14,893 | 3,786 | 3,699 | 8,928 |
| MUL 1, DIV 2, skip, reuse | 14,893 | 2,961 | 3,421 | 8,928 |
| MUL 2, DIV 2, skip, reuse | 6,189 | 2,961 | 3,166 | 4,576 |

What I learned from it:
1. **Reuse is the best bargain.** It costs about 210 gates and 2 flip-flops, because the results are stored already. It saves 40% in the filter (`MULH` + `MUL`) and 43% in the text conversion (`DIVU` + `REMU`).
2. **Skipping beats a faster divider, for small numbers.** GCD drops from 11,119 to 3,699 clocks with skip. Radix-4 on top saves only 278 more.
3. **Skip is not free.** The leading-zero counters and the wide shifter add 1,300 to 1,800 gates, more than doubling the restoring divider, and that one step is now the longest path (depth 44 against 26). In a fast design it should be split over two clocks.
4. **Booth is cheap.** 28% more gates than radix-2 for 44% fewer clocks, at the same depth. The one-clock multiplier is 10 times bigger than Booth.
5. **Non-restoring brought nothing here.** It is famous for needing one add or subtract per step. But the restoring step here also needs just one subtraction, because the old value is still in the register and a multiplexer picks it. Non-restoring adds a correction step and gates.

## Test plan
The reference model uses the simulator's own `*`, `/` and `%` on wider numbers. It also predicts **the exact clock** of every answer, so a reuse that does not happen, or a wrong skip, is an error even if the number is right.

| Test | What it proves |
|---|---|
| Known answers | The table of special cases in the RISC-V specification, plus values worked out in Python: is the *model* right? |
| Corner pairs | 10 special values in both operands, all instructions |
| Kill | Flush at every clock of every instruction, reset at every clock of four of them. The next instruction uses the same operands, so a stale result shows up |
| Every input | 4 and 6-bit units: all operand pairs, all instructions. 4 bits: every instruction after every other on the same operands |
| Random | Gaps, slow receiver, flushes, resets shorter than a clock, operands of random length, repeated operands |
| Coverage | The test **fails** if any instruction, special case, flush type or reuse never happened |

**Emulator** (`make qemu`): Unicorn contains the processor emulator of QEMU. It runs the real encoded instructions, and the RTL must give the same numbers. This checks my reading of the specification, not just my arithmetic.

**Pipeline** (`make core`): 100 random programs with only five registers, so nearly every instruction depends on the one before, on six configurations. The end state must equal the emulator's.

### Formal proof
Simulation cannot try all *orders* of operations. The proof uses induction over whole operations:

* Call a state **good** if the unit is waiting and every result marked as reusable is really correct.
* **Base:** reset gives a good state.
* **Step:** from *any* good state, with any input, the unit gives only right answers and is in a good state again after a limited number of clocks.

So it holds forever. Division is checked by its definition: `q x d + r = n`, `|r| < |d|`, `r` has the sign of `n`. All 42 runs are proved: 4 and 6-bit units with all architectures, and division alone with 8 bits. An 8-bit `MUL` did not finish within the 4 minutes I allowed; multiplication is known to be hard for solvers. The proof covers small widths only. For 32 and 64 bits the evidence is simulation.

### Four mistakes I made
1. **A proof that was far too slow.** The first version proved everything about both cores in one go. One 6-bit instruction was not finished after 40 seconds. Then I split it: a multiplication must produce a right product and *must not change* the saved quotient. "Unchanged" is trivial to check, and the same proof took 4 seconds.
2. **Three injected bugs were missed at first.** All three were in the skip logic, and the script tried them on configurations with skip turned off. The testbench was fine, the choice of configuration was not. With many parameters, always ask which configuration can even *see* a bug.
3. **A bug that was no bug.** I planned to remove the flush input of the fast multiplier. Reading the code showed that nothing would happen: the control logic gives flush priority already. An injected change must alter the behaviour, or missing it means nothing.
4. **Flip-flops counted twice.** The first size table said 144 flip-flops for the radix-2 multiplier. By hand it is 33 + 32 + 6 + 1 = 72. Yosys prints its statistics twice, and my script added both. Always check one line of a generated table by hand.

## Waveform
Restoring divider with skip, fast multiplier. `st`: 0 idle, 1 multiply, 2 divide, 3 answer.

![waveform](docs/waveform.png)

| Request | What to see |
|---|---|
| -100 / 7 (op 4) | `cnt` goes from 32 (`20`) to 5: 27 steps skipped. `q` becomes 14 (`E`), then -14 (`FFFFFFF2`) |
| -100 % 7 (op 6) | `hit` is high, the answer -2 (`FFFFFFFE`) follows in the next clock |
| 9 / 0 | all ones after 2 clocks |
| 6 x 7 | 42 (`2A`) |
| 200 / 3 (op 5) | cancelled by `flush`: no answer appears, and the next request works |

## Run it
```bash
make quick     # default configuration, a few seconds
make sim       # all 144 configurations, a few minutes
make lint
make synth
make compare   # size and depth table
make cpu       # against your own processor
pip install unicorn yices-solver
make qemu      # against a RISC-V emulator
make core      # inside the pipeline, with C programs
make formal    # proof, 10 to 20 minutes
make bugs
```

## Interview questions
1. **Why is there one `MUL` but three `MULH`?** The lower half of a product is the same for signed and unsigned numbers: signed and unsigned readings of a number differ by a multiple of 2^32, which cannot reach the lower half. The upper half does change.
2. **What is `MULHSU` for?** Multiplying long signed numbers in pieces: the top word is signed, all lower words are unsigned.
3. **Why does RISC-V not trap on division by zero?** It would be the only arithmetic trap in the standard instructions. A program that cares can add one branch.
4. **Restoring or non-restoring?** Restoring keeps the old remainder if the subtraction goes negative. Non-restoring keeps the negative value, because `2(r - d) + d = 2r - d`: adding in the next step gives the same result as restoring and subtracting.
5. **What is SRT division?** Radix-4 or higher with *redundant* digits such as -2 to 2. A few top bits are enough to choose the digit, because a slightly wrong choice can be repaired later. So the remainder can stay in carry-save form, without a long carry chain. The Intel Pentium bug of 1994 was missing entries in such a selection table.
6. **Why does the divider use absolute values?** One unsigned core then handles everything. The price is up to two negations.
7. **Can a division take a variable number of clocks in a real processor?** Yes, with a stall or a valid signal. But the time then tells something about the operands, which is a side channel. RISC-V has the `Zkt` list of instructions with data-independent timing: multiplications are on it, divisions are not.
8. **How do you keep a slow divider from blocking the pipeline?** Let later instructions pass, and use a scoreboard to stop those that need the result. That is what the tag is for.
9. **Why does `DIVUW` sign-extend an unsigned result?** RV64 keeps every 32-bit value sign-extended in its register, signed or not. Then one 64-bit compare works for both.

## Extensions to try
* Split the skip step over two clocks and measure the depth again.
* Share one shift register and one adder between multiplier and divider.
* Replace the radix-4 divider with an SRT divider.
* Pipeline the fast multiplier, so that it accepts a new operation in every clock.
* Use the Booth-Wallace multiplier of [this repository](../booth-wallace-multiplier) as `MUL_ARCH = 3`.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
