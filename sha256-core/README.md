# SHA-256 / SHA-224 Hash Engine (Verilog)

You stream message bytes in and get the 256-bit fingerprint out. Padding is done in hardware. Three parameters switch the classic speed tricks on and off, so you can measure what each one is worth.

| Item | Value |
|---|---|
| Standard | FIPS 180-4, SHA-256 and SHA-224, selected per message |
| Input | 32-bit words with `valid/ready`, byte-exact message length, empty message allowed |
| Speed | 65, 33 or 17 clocks per 64-byte block (`UNROLL` = 1, 2, 4) |
| Verification | **1,586,007 checks, 0 errors** in `make sim`, 50,867,161 in `make long`, 12 configurations |
| Second opinion | 79,400 digests (26 million message bytes) recomputed with Python's `hashlib`, 0 mismatches |
| Bug injection | 28 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in all 12 configurations |
| Synthesis (Yosys) | 11,537 generic cells, 1,652 of them flip-flops (default configuration) |

## Block diagram
```mermaid
flowchart LR
    IN[32-bit words<br/>keep, last, sha224] --> PAD
    subgraph PAD[sha256_pad]
      M[mask unused bytes<br/>add the 1 bit] --> BUF[16-word buffer]
      CNT[length counter] --> BUF
    end
    BUF -->|512-bit block| W
    subgraph CORE[sha256_core]
      W[16-word window<br/>message schedule] --> KW[kw register<br/>h + K + W, one clock early]
      K[(64 constants K)] --> KW
      KW --> R[sha256_round<br/>1, 2 or 4 per clock]
      R --> S[a b c d e f g h]
      S --> R
      S --> ADD[8 adders] --> H[hash H0..H7]
      H --> S
      H --> KW
    end
    H --> OUT[digest]
```

| File | What it is |
|---|---|
| `rtl/sha256_top.v` | Top: padding + core |
| `rtl/sha256_pad.v` | Collects words into blocks, adds the padding and the length |
| `rtl/sha256_core.v` | FSM, message schedule, hash registers |
| `rtl/sha256_round.v` | One round, with plain or carry-save adders |
| `rtl/sha256_k.v` | The 64 constants, written by `tools/gen_constants.py` |

## How SHA-256 works
A hash turns any message into 256 bits. Change one letter and about half of the bits flip. Nobody knows a practical way to go back, or to find two messages with the same hash.

1. **Pad.** Add a single 1 bit, then zeros, then the message length as a 64-bit number, so that the total is a multiple of 512 bits.
2. **Expand.** Each block is 16 words. They grow to 64 words: `W[t] = sig1(W[t-2]) + W[t-7] + sig0(W[t-15]) + W[t-16]`.
3. **Mix.** Eight variables `a..h` start as the current hash. Then come 64 rounds:
```
T1 = h + S1(e) + Ch(e,f,g) + K[t] + W[t]
T2 = S0(a) + Maj(a,b,c)
h=g  g=f  f=e  e=d+T1  d=c  c=b  b=a  a=T1+T2
```
4. **Add.** The result is added to the old hash. That makes the next hash, and the next block starts from it.

All additions are modulo 2^32. `S0, S1, sig0, sig1` are XORs of rotated copies, so a rotation is only wiring. `Ch` is "if e then f else g". `Maj` is the majority vote of three bits.

The constants are not secret choices: `K[t]` is the fraction of the cube root of prime number `t`, and the start values come from square roots. `tools/gen_constants.py` computes them.

SHA-224 is the same machine with another start value and one word less at the output.

## How this design works, step by step
1. **Words enter the padder**, one per clock. In the last word `in_keep` says which bytes count (`F`, `E`, `C`, `8`, or `0` for "nothing in this word"). The others are replaced, so garbage there does no harm.
2. **Padding needs no extra block memory.** After the last word, the padder pushes the 1 bit, zeros and the length into the same buffer. If fewer than 8 bytes are free after the 1 bit, the length moves to one more block.
3. **The block jumps to the core** in one clock, and the padder starts to collect the next one while the core works.
4. **The window** holds 16 schedule words, not 64. Each clock it moves up by `UNROLL` words and new ones enter. That saves 1,536 flip-flops.
5. **Rounds run** for 64, 32 or 16 clocks, then one clock adds the result to the hash. The next block enters in that same clock.
6. **The digest waits** until `dig_ready`. Until then it is stable, and before it is complete the output is 0.

`UNROLL = 4` needs 17 clocks per block. The input also needs 17: 16 words and one clock to hand the block over. So the two halves match, and a faster core would only wait for its 32-bit bus.

## The three speed tricks
A round adds seven numbers to make the new `a`, and the next round needs that `a`. You cannot put a pipeline register into that loop without losing the clock you gain. So you have to make the loop shorter.

**1. Precompute (`PRECOMP`).** In the next round `h` is just today's `g`. So `h + K + W` for the next round is already known now. Add it a clock early and keep it in a register: three of the seven numbers become one.

**2. Carry-save adders (`CSA`).** Adding column by column with full adders, without passing carries along, turns three numbers into two (a sum and a carry word). That takes one full-adder delay at any width. Only the last addition needs a real carry chain.

**3. Unrolling (`UNROLL`).** Do 2 or 4 rounds in one clock. Fewer clocks, but each is longer.

### Results
Mapped to 2-input gates and 2:1 muxes (`make compare`). Depth is the longest chain of them between registers. It is a rough guide to speed, not a timing report. *Small* is the default Yosys script, *fast* keeps the parallel-prefix adders. Speed = 512 bits / (clocks x fast depth), compared with the first row.

| UNROLL | PRECOMP | CSA | Small: gates | depth | Fast: gates | depth | Clocks per block | Speed | Speed per gate |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | 9,816 | 81 | 8,367 | 47 | 65 | 1.00 | 1.00 |
| 1 | 0 | 1 | 10,218 | 83 | 9,217 | 37 | 65 | 1.27 | 1.15 |
| 1 | 1 | 0 | 10,164 | 80 | 9,076 | 38 | 65 | 1.24 | 1.14 |
| **1** | **1** | **1** | 10,651 | 80 | 9,730 | **34** | 65 | **1.38** | **1.19** |
| 2 | 0 | 0 | 12,306 | 143 | 10,878 | 84 | 33 | 1.10 | 0.85 |
| 2 | 0 | 1 | 13,056 | 145 | 12,845 | 61 | 33 | 1.52 | 0.99 |
| 2 | 1 | 0 | 13,118 | 129 | 11,692 | 69 | 33 | 1.34 | 0.96 |
| 2 | 1 | 1 | 13,913 | 133 | 13,476 | 52 | 33 | **1.78** | 1.11 |
| 4 | 0 | 0 | 16,216 | 263 | 16,020 | 159 | 17 | 1.13 | 0.59 |
| 4 | 0 | 1 | 17,878 | 266 | 19,338 | 110 | 17 | 1.63 | 0.71 |
| 4 | 1 | 0 | 16,718 | 251 | 16,528 | 145 | 17 | 1.24 | 0.63 |
| 4 | 1 | 1 | 18,318 | 256 | 19,765 | 105 | 17 | 1.71 | 0.72 |

What to take from it:
- **Both tricks together** make the one-round core 38% faster for 16% more gates.
- **Unrolling saturates.** Going from 2 to 4 rounds halves the clocks but doubles the depth, so nothing is gained. Use it when the clock is fixed by the rest of the chip, not to raise the peak speed.

### Two lessons from building it
**Carry-save adders did nothing at first.** My first table had only the *small* numbers: 81 without, 83 with. The default script had turned every adder into a ripple-carry chain. Ripple adders in a row overlap: the second can start on bit 0 as soon as the first has finished bit 0. So a chain of them is only slightly slower than one, and removing some saves nothing. With fast adders the same RTL gives 47 against 37. *A trick is only worth something together with the rest of the flow.*

**The critical path moved out of the rounds.** With `PRECOMP` the first version had a depth of 36, only one better than without it (37). The longest path was now in the clock where a new block enters: `H + h` (finish the old block), then `+ K + message word` (prepare the new one). The way out: in the last round, `kw` has nothing to prepare, because there is no round 65. Now it uses that clock to add `K[0]`, the hash word and its final `h`. Loading a block then needs one adder. Depth 34, no extra register and no extra clock.

## Test plan
`tb/sha256_ref.v` is an independent model. It works on whole messages, not a stream, and it calculates all constants from the prime numbers itself, so a typing mistake in the RTL table cannot hide.

| Test | What it proves |
|---|---|
| T1 | FIPS 180-4 / NIST examples for both modes, including the empty message |
| T2 | Every message length from 0 to 130 bytes (1,100 in `make long`), both ways to mark the end |
| T3 | Exact clock counts: 1 to 20 blocks, and ten messages without a gap |
| T4 | The 64-bit length counter, up to its limit. The testbench presets the counter, since a message of 2^61 bytes would never finish |
| T5 | A chain in which each digest is the next message |
| T6 | Random messages with gaps, stalls and changing modes |
| T7 | `clear` or reset in every single clock of a message. All data registers must be 0, and the next message must be right |
| T8 | HMAC-SHA-256 (RFC 4231) and the hash of the first Bitcoin block |
| T9 | One million letters "a" (`make long`) |
| Monitors | Every clock: digest, order, exact block timing, stable output while stalled, nothing visible early |

`make crosscheck` then recomputes the digests that came out of the design with Python's `hashlib`.

**A "bug" that was no bug.** One of my first planted bugs read the SHA-224 flag at the end of each block instead of the first. The testbench missed it. The reason: the padder holds that flag for the whole message, so both versions always behave the same. This is called an *equivalent mutant*. When a planted bug survives, first ask whether it can change the behaviour at all. If it can, improve the test. If it can't, replace the bug, as I did here.

**Two simulators, two results.** My testbench first changed the inputs at the rising clock edge, the edge at which the monitors sample. It passed in Icarus and failed in Verilator: a race between testbench processes. Now it drives at the falling edge and samples at the rising edge, and both agree. Verilator also ran this testbench over 100 times faster, which is why `make long` uses it.

## Waveform
The message "abc" on the default configuration. **Start:** the block is loaded with the initial hash `6A09E667..` in `s`, and `w` begins with `61626380`: "abc" and the 1 bit. (Leading zeros of long values are not printed.)

![start](docs/start.png)

**End:** after round `3F` (63), `fsm` = 2 adds `s` to `hash`, and the known digest `BA7816BF..` appears. Look at `kw`: it holds `348A4545`, which is `K[0]` + the last digest word = `428A2F98 + F20015AD`. It is ready in case another block follows.

![waveform](docs/waveform.png)

## Run it
```bash
make quick        # default configuration, about 20 seconds
make sim          # all 12 configurations, about 4 minutes
make lint
make synth
make bugs         # about 3 minutes
make compare
make long         # needs Verilator 5, about 11 minutes, mostly compiling
make crosscheck   # after sim or long
```

## Interview questions
1. **What limits the clock rate of a SHA-256 core?** The loop from `a` and `e` back to themselves. The new `a` is a sum of seven values, and the next round needs it.
2. **Why can't you simply pipeline a round?** The next round needs the result of this one. A register inside the loop makes each round take two clocks. It helps only if you interleave two independent messages.
3. **How does precomputation help?** `h` of the next round equals the current `g`, so `h + K + W` can be added a clock early.
4. **What is a carry-save adder and when is it useful?** A row of full adders that turns three numbers into two in one full-adder delay. Useful when many numbers are added. It doesn't replace the last carry-propagate adder.
5. **Why keep only 16 words of the schedule?** `W[t]` depends on words at most 16 places back. A shift register of 16 words is enough.
6. **When does padding need an extra block?** When the last block holds 56 bytes or more. The 1 bit (one byte here) and the 8 length bytes no longer fit.
7. **Why is the length part of the padding?** So that messages of different length never end with the same final block. The security proof of the construction needs this.
8. **What is a length-extension attack?** The digest is the full internal state. Whoever knows `hash(secret + message)` and its length can continue hashing and get a valid digest of a longer message. HMAC prevents this with a second hash. With SHA-224 the attacker must also guess 32 state bits that are missing from the output, which is an obstacle but not real protection.
9. **How do Bitcoin miners get their speed?** They unroll all 64 rounds into a pipeline and accept a new block header every clock. That works because each header is independent, so there is no loop between blocks.
10. **How do you test a 64-bit length counter?** Preset it close to the interesting values in simulation, and add the same amount in the reference model.
11. **Hash or encryption?** A hash has no key and cannot be reversed. It protects integrity, not secrecy.

**What it does not do:** it has no protection against power analysis, which matters when the message contains a key, as in HMAC. It is a learning project.

## Extensions to try
Add an HMAC wrapper that stores the two key states, interleave two messages in a two-stage round, build a fully unrolled Bitcoin-style pipeline, extend it to SHA-512 (64-bit words, 80 rounds), or connect it to the [AXI DMA](../axi-stream-dma-engine) or to registers like those in [axi4-lite-slave-regfile](../axi4-lite-slave-regfile).

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
