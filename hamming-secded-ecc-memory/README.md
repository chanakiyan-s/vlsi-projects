# SECDED ECC Memory: Hamming and Hsiao Codes (Verilog)

A memory that repairs itself. Every word is stored with a few check bits, so that **one wrong bit is corrected and two wrong bits are detected** (SECDED: single error correct, double error detect). Around the code sits everything a real memory controller needs: partial writes, repair of the stored word, a background scrubber, protection against wrong addresses, error injection and an error log.

| Item | Value |
|---|---|
| Default size | 256 words x 32 bits, 7 check bits (`DW`, `AW` parameters, `DW` = 8 to 128) |
| Codes | Hsiao or extended Hamming (`HSIAO` parameter) |
| Speed | One read or full write per clock, answer after exactly 3 clocks. A partial write takes 4 clocks |
| Simulation | **2,163,608 checks, 0 errors**: 19 codes with every single and double error, 12 memory configurations |
| Formal proof | Codec proved for all data and all patterns of up to 2 wrong bits, both codes, up to 128 data bits |
| Bug injection | 29 deliberate bugs, all caught |
| Lint | Verilator `-Wall` (unused-signal and file-name warnings off): clean in 8 configurations |
| Synthesis (Yosys) | 1,521 cells including 344 flip-flops, plus the RAM as a black box |

## Block diagram
```mermaid
flowchart LR
    REQ[request] --> ARB{RAM port}
    INIT[fill with zeros<br/>after reset] --> ARB
    SCR[scrubber] --> ARB
    ARB --> ENC[encoder<br/>address + data] --> RAM[(RAM<br/>data + check bits)]
    RAM --> SYN[syndrome] --> R1[/register/] --> DEC[decoder<br/>fix, merge bytes]
    DEC --> RSP[answer + ce / ue]
    DEC --> LOG[counters, log, interrupts]
    DEC --> WB[write-back buffer] --> ARB
```

| File | What it is |
|---|---|
| `rtl/ecc_mem.v` | Top: pipeline, partial writes, repair, error injection |
| `rtl/ecc_enc.v`, `ecc_dec.v` | Encoder and decoder, usable on their own |
| `rtl/ecc_cols.vh`, `ecc_tables.vh` | The matrix that defines the code. The tables come from `tools/gen_tables.py` |
| `rtl/ecc_scrub.v` | Background scrubber |
| `rtl/ecc_log.v` | Counters and error log |
| `rtl/ecc_ram.v` | Plain single-port RAM, stands for the SRAM macro |

## The code, step by step
### 1. Hamming: let the parity bits point at the error
Number the bit positions from 1. Positions 1, 2, 4, 8... hold check bits, the rest hold data. Check bit 1 makes the parity even over all positions whose binary number has bit 0 set, check bit 2 does it for bit 1, and so on.

**Example.** Data `1011` becomes `0110011` (positions 1 to 7). Now position 5 flips: `0110111`.

| Group | Positions | Bits read | Parity |
|---|---|---|---|
| 1 | 1, 3, 5, 7 | 0 1 1 1 | odd: 1 |
| 2 | 2, 3, 6, 7 | 1 1 1 1 | even: 0 |
| 4 | 4, 5, 6, 7 | 0 1 1 1 | odd: 1 |

Read the results from bottom to top: `101` = 5. **The syndrome is the position of the wrong bit.**

### 2. One more parity bit, to notice double errors
Two wrong bits also give a syndrome, and it points at some innocent third bit. An overall parity bit solves this. One wrong bit makes the overall parity odd, two keep it even. Even parity with a syndrome that is not zero means: two errors, do not touch.

### 3. The same idea with columns
Write down for each data bit which check bits cover it. This is its **column**. One wrong bit gives a syndrome equal to its column. Two wrong bits give the XOR of two columns. So a code is SECDED if

- all columns are different and none is zero, and
- every column has an **odd** number of ones. Odd XOR odd is even, so a double error never looks like a single one.

The extended Hamming code fits this pattern too: `ecc_cols.vh` folds the overall parity into the columns.

### 4. Hsiao: choose the lightest columns
Any odd columns work, so Hsiao (1970) takes the ones with the fewest ones: weight 3 first, then 5. He also spreads them evenly over the rows, because each row is one XOR tree and the longest one sets the speed.

| Code | Ones in H | Ones per row |
|---|---|---|
| Hamming (72,64) | 248 | 8 to 36 |
| Hsiao (72,64) | **216** | **27 in every row** |

216 is the minimum: only 56 columns of weight 3 exist, so 8 columns need weight 5, and 56 x 3 + 8 x 5 + 8 check bits = 216. The testbench checks this minimum for every Hsiao code.

| Data bits | 8 | 16 | 32 | 64 | 128 |
|---|---|---|---|---|---|
| Check bits | 5 | 6 | 7 | 8 | 9 |
| Extra memory | 63% | 38% | 22% | 13% | 7% |

This is why server memory protects 64 bits at once, not 8.

## The memory, step by step
| Clock | t | t+1 | t+2 | t+3 |
|---|---|---|---|---|
| Read | RAM read | syndrome | correct, decide | answer, repair write if needed |
| Partial write | RAM read | syndrome | correct, merge bytes | RAM write, answer |
| Full write | RAM write | | | answer |

1. **Partial writes need a read first.** The check bits cover the whole word. To change one byte, the memory reads the word, corrects it, puts the new byte in and writes everything back (read-modify-write). That is 4 clocks instead of 1.
2. **Never bless a broken word.** If that read finds a double error, the partial write is dropped and reported. Writing would compute fresh check bits over damaged data, and the damage would look perfect from then on. A *full* write is fine: it replaces everything.
3. **Repair the RAM, not only the answer.** Otherwise the wrong bit stays, and the next hit turns it into a double error.
4. **The repair race.** A repair is written 3 clocks after its read. If a new full write to the same address was accepted in between, the repair would overwrite new data with old. Two address comparators cancel the repair in that case.
5. **Scrubbing.** A word that nobody reads collects errors. The scrubber reads the whole memory in a loop, using free clocks. If there are none for 16 clocks, it takes one.
6. **Wrong address.** A broken address line returns a perfectly valid word from the wrong row. So the address goes into the encoder as if it were extra data, but is *not stored*. If the row does not match, the syndrome shows it. For 32 data bits and up to 25 address bits this needs no extra check bit, because the 7-bit code has 57 columns. **Limit:** a *write* that lands in the wrong row leaves old but valid data in the right row, and no code can see that.
7. **Fill after reset.** An SRAM wakes up with random contents, which means errors everywhere. The memory writes valid zeros to every row before it accepts requests.
8. **Error injection.** Software can flip chosen bits in the next write. Without this, nobody could test the error handler on a finished chip.

## Measured results
### Size and depth
Mapped to 2-input gates (`make compare`). An XOR counts as one gate although it is bigger in reality, so read trends, not areas. "Textbook" works out the overall parity last, from the finished check bits.

| Data bits | Encoder: Hamming | Encoder: Hsiao | Encoder: textbook | Read path: Hamming | Read path: Hsiao |
|---|---|---|---|---|---|
| 8 | 16 gates, depth 3 | 19, 3 | 20, 7 | 81, 13 | 85, 13 |
| 16 | 36, 4 | 34, 3 | 52, 9 | 144, 15 | 139, 14 |
| 32 | 79, 5 | 83, 5 | 91, 11 | 248, 17 | 253, 17 |
| 64 | 178, 6 | 185, 6 | 226, 13 | 457, 19 | 472, 19 |
| 128 | 343, 7 | 401, 7 | 321, 15 | 858, 21 | 931, 21 |

**This surprised me.** Books say Hsiao is smaller and faster, and it has fewer ones. But once Hamming is written with odd columns, both have about the same depth here, and Hamming often needs slightly *fewer* gates. Its regular columns let the tool share XOR gates between rows. The large gain is in dropping the textbook structure: 13 levels become 6 at 64 bits. (These numbers ignore wiring and fan-out, where balanced rows can still help.)

### Three and four wrong bits
Every combination counted (`make study`). SECDED promises nothing here.

| Data bits | Code | 3 wrong bits: "corrected" into wrong data | 4 wrong bits: not noticed at all |
|---|---|---|---|
| 32 | Hamming | 69.3% | 1.92% |
| 32 | Hsiao | **59.7%** | **1.66%** |
| 64 | Hamming | 76.0% | 1.10% |
| 64 | Hsiao | **56.3%** | **0.82%** |

Here Hsiao clearly wins. And even so, **more than half of all triple errors are silently turned into wrong data**. The answer to this is not a better decoder but keeping errors apart: scrubbing, and spreading the bits of a word across the array (interleaving) so that one particle never hits two bits of the same word.

### What scrubbing buys
The real RTL with one random flip every 500 clocks, 256 words, 40 million clocks:

| Clocks per scrub pass | Words lost | Simple theory |
|---|---|---|
| 512 | 148 | 160 |
| 2,048 | 631 | 640 |
| 8,193 | 2,455 | 2,560 |
| 32,787 | 8,536 | 10,246 |
| never | 39,016 | 40,000 |

Theory: `lost words = words x clocks x rate^2 x period / 2`, with `rate` = flips per word and clock. **Scrub four times as often and you lose about four times fewer words.** The simple formula counts too many when hits become frequent (the fourth line), because it is only an approximation for `rate x period` far below 1, and here that is already 0.26. (Without scrubbing the theory is different: a word is lost at every second hit.)

## Test plan
The memory model keeps a shadow copy of the RAM. It predicts every answer and its exact clock, `req_ready`, the counters, the log, and compares the **complete RAM contents in every clock**.

| Test | What it proves |
|---|---|
| Known answers | All 16 words of the Hamming (7,4) table |
| Matrix | All columns different and odd, Hsiao minimum weight, balanced rows |
| Encoder | Hamming against a bit-by-bit textbook version |
| Decoder | **Every** single and **every** double error for 19 codes, every triple error for 13 of them |
| T1, T2 | Random power-up contents, exact speed of reads, full and partial writes |
| T3, T4 | Each bit of a row flips and is repaired. Double error, refused partial write, healing full write |
| T5 | Repair races: a write follows the bad read after 0, 1, 2 or 3 idle clocks |
| T6 | Words from a row whose address differs in 1 or 2 bits |
| T7, T8 | Scrubber alone cleans the whole memory. Injection port |
| T9 | Random traffic with bit flips, no idle clocks, few rows, reset in the middle |
| Coverage | The test **fails** if a case never happened, for example a cancelled repair |

### Formal proof
`make prove` asks a SAT solver for any data word and any error of up to 2 bits that is handled wrongly. Asked directly, it needs 11 seconds for the 16-bit Hsiao code, and the 32-bit Hamming code took 91 seconds, because long XOR trees are hard for SAT. So the proof is split:
1. The encoder netlist contains XOR gates and nothing else. So it is linear, and the syndrome depends only on the error, never on the data.
2. That makes data = 0 good enough for all data, and the solver only has to search the errors.

Now even the 128-bit codes are proved in under two minutes. A planted bug makes the proof fail, as it should.

### One mistake I made
The first run showed RAM mismatches after "bad read, then partial write to the same row". The RTL was right and **my model was wrong**: it treated the partial write as newer data from the moment it was accepted, but the RAM only changes 3 clocks later. Until then the repair is still correct. When a test fails, suspect both sides.

## Waveform
![waveform](docs/waveform.png)

- 116 ns: two full writes, then reads of rows 1 and 2. A bit of row 1 was flipped in between.
- 165 ns: the answer is `CAFE0001` with `rsp_ce`. In the same clock `ram_we` repairs row 1 and `req_ready` drops for one clock.
- 186 ns: a partial write of byte 1. `req_ready` stays low for 3 clocks, and the merged word is written at 215 ns. The next read gives `1234AB78`.
- 265 ns: two bits of row 1 were flipped. The answer comes with `rsp_ue`, and nothing is written.

## Run it
```bash
make sim       # about 1 minute
make lint
make synth
make bugs      # 29 injected bugs
make prove     # formal proof
make study     # triple errors and scrubbing
make compare   # Hamming against Hsiao
```

## Interview questions
1. **How many check bits for 64 data bits?** Hamming needs `2^r >= data + r + 1`, so r = 7. Double error detection adds one: 8, giving (72,64).
2. **Why can't plain Hamming detect double errors safely?** Its minimum distance is 3. Two errors can look like one error in a third bit, and the decoder would add a third wrong bit. SECDED needs distance 4.
3. **How does the decoder tell one error from two?** With odd columns: an odd syndrome means one error, an even one that is not zero means two.
4. **What is special about a Hsiao code?** Odd columns with as few ones as possible, spread evenly over the rows. It also miscorrects fewer triple errors.
5. **Why is a byte write slow in an ECC memory?** The check bits cover the full word, so it becomes a read-modify-write.
6. **A partial write hits a word with a double error. What now?** Do not write new valid check bits. Report the error and keep the word marked as bad (some designs write a deliberately wrong "poison" pattern).
7. **What is scrubbing, and how fast should it be?** Reading and repairing the memory in the background. Lost words grow in proportion to the scrub period, so choose the period from the error rate and the failure target.
8. **Does ECC catch address faults?** Not by itself: the wrong row holds a valid word. Mix the address into the check bits.
9. **Why interleave bits?** One particle can flip neighbouring cells. If neighbours belong to different words, each word sees only one error.
10. **What if a check bit itself flips?** The syndrome has a single 1. The data is fine, but the word should still be repaired.
11. **Parity or ECC for a cache?** An instruction cache can use parity, because a bad line can be fetched again. A write-back data cache may hold the only copy, so it needs ECC.

## Extensions to try
Let partial writes to different rows overlap, retire rows that fail again and again (row repair), add an AXI4-Lite port for the log, or build a code that corrects two errors (BCH).

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
