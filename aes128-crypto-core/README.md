# AES-128 Crypto Core with ECB, CBC and CTR Modes (Verilog)

A hardware block cipher that encrypts and decrypts, one round per clock. A small wrapper adds the three classic modes of operation. The S-box comes in two versions, a table and pure arithmetic, so you can compare their size and speed.

| Item | Value |
|---|---|
| Standards | FIPS-197 (AES), NIST SP 800-38A (modes) |
| Speed | 10 clocks latency, a new block every **11 clocks** (11.6 bits per clock) |
| Key load | 10 clocks, once per key |
| Key schedule | Computed on the fly in both directions, no round-key memory |
| Verification | **479,396 checks, 0 errors** in `make sim`, 2,817,676 in `make long`, 4 configurations |
| Second opinion | 9,391 blocks from `make long` recomputed with OpenSSL, 0 mismatches |
| Bug injection | 20 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in all 4 configurations |
| Synthesis (Yosys) | 11,860 generic cells, 786 flip-flops (default configuration) |

## Block diagram
```mermaid
flowchart LR
    IN[in_data] --> PRE[Mode input<br/>ECB: data<br/>CBC: data xor chain<br/>CTR: counter]
    CFG[mode, direction, IV] --> CH[chain / counter<br/>register]
    CH --> PRE
    subgraph CORE[aes128_core]
      ST[state register] --> R[aes_round<br/>16 S-boxes, ShiftRows,<br/>MixColumns, AddRoundKey]
      R --> ST
      RK[round key register] --> KS[aes_key_step<br/>4 S-boxes, forward or back]
      KS --> RK
      KS -->|round key| R
      FSM[FSM + round counter]
    end
    KEY[key] --> RK
    PRE --> ST
    ST --> POST[Mode output xor] --> OUT[out_data]
    CH --> POST
    ST --> CH
```

| File | What it is |
|---|---|
| `rtl/aes128_modes.v` | Top: ECB, CBC, CTR |
| `rtl/aes128_core.v` | FSM, state and key registers |
| `rtl/aes_round.v` | One round, encrypt or decrypt |
| `rtl/aes_key_step.v` | One key-schedule step, forwards or backwards |
| `rtl/aes_sbox*.v` | The two S-boxes and a selector |

Parameters: `COMPOSITE` (1 = arithmetic S-box, 0 = table) and `DECRYPT` (0 removes the decrypt hardware).

## How AES works
The 16 data bytes form a 4x4 grid, filled column by column. First the key is XORed in. Then come 10 rounds of four steps:

| Step | What it does | Why |
|---|---|---|
| SubBytes | Replaces each byte using the S-box | The only non-linear step. Without it, AES would be a set of linear equations |
| ShiftRows | Rotates row r by r bytes | Spreads each column over four columns |
| MixColumns | Multiplies each column by a fixed matrix | Every output byte depends on four input bytes |
| AddRoundKey | XORs the round key | Brings in the secret |

The last round has no MixColumns. The arithmetic is in **GF(2^8)**: adding is XOR, and multiplying by 2 is a left shift, followed by XOR with `1B` if a 1 fell out (`xtime` in the RTL).

## How this design works, step by step
1. **Key load.** The core steps the key schedule 10 times and keeps the *last* round key next to the first. Decryption starts from the last key, so it needs it ready.
2. **Accept a block.** The state register takes `data ^ first key` (or `data ^ last key` for decryption).
3. **Ten rounds.** Each clock, `aes_key_step` makes the next round key and `aes_round` uses it at once. For decryption the key schedule runs backwards. This works because every step is XOR, and XOR undoes itself.
4. **Finish.** `out_valid` rises and stays until `out_ready`. A new block can enter in the very clock the old one leaves.

Storing all 11 round keys would take 1,408 flip-flops. This design uses 384: the first, the last and the current key.

### Hardware shared between encrypt and decrypt
- **S-box:** SubBytes is "invert in GF(2^8), then an affine transform". InvSubBytes is "undo the affine transform, then invert". One inverter serves both.
- **MixColumns:** the InvMixColumns matrix is the MixColumns matrix times a much simpler one: `{0e 0b 0d 09} = {02 03 01 01} x {05 00 04 00}`. So decryption adds a small stage and reuses the same MixColumns.
- **Last round:** in both directions it is just `S-box output ^ key`.

### The S-box without a table
Finding an inverse in GF(2^8) directly is expensive. The trick is to write each byte as two 4-bit halves, `h*w + l`, in the field GF((2^4)^2). Then
```
d            = LAMBDA*h^2 + h*l + l^2          (4 bits)
(h*w + l)^-1 = (h/d)*w + (h + l)/d
```
Only a 4-bit inverse is left, a 16-entry function. XOR networks convert into and out of this field. `tools/gen_sbox.py` finds the conversion constants by search, and it also writes the table version from the definition.

### The three modes
| Mode | Encrypt | Decrypt | Good to know |
|---|---|---|---|
| ECB | `E(P)` | `D(C)` | Equal blocks give equal ciphertext, so patterns stay visible. Don't use it for real data |
| CBC | `E(P ^ previous C)` | `D(C) ^ previous C` | Encryption can't be parallelised, because each block needs the one before |
| CTR | `P ^ E(counter)` | the same | Turns AES into a stream cipher. Needs no decrypt hardware |

CBC encryption at full speed needs **forwarding**: the next block arrives in the clock its predecessor leaves, before the chain register has the new ciphertext.

## Results
All logic mapped to 2-input gates and 2:1 muxes (`make compare`). Depth is the longest chain of those between registers or ports. It is a rough guide to speed, not a timing report.

| Block | S-box | Decrypt | Gates | Flip-flops | Depth |
|---|---|---|---|---|---|
| One S-box, both directions | table | yes | 982 | 0 | 12 |
| One S-box, both directions | composite | yes | 241 | 0 | 29 |
| Core | table | yes | 22,040 | 522 | 37 |
| Core | composite | yes | 9,104 | 522 | 51 |
| Core | table | no | 12,873 | 393 | 20 |
| Core | composite | no | 6,217 | 393 | 34 |
| Complete, with modes | table | yes | 25,123 | 786 | 37 |
| Complete, with modes | composite | yes | 12,371 | 786 | 51 |
| Complete, with modes | table | no | 15,844 | 656 | 20 |
| Complete, with modes | composite | no | 9,173 | 656 | 33 |

- The arithmetic S-box is **4 times smaller** and more than twice as deep. The table is for speed, the arithmetic for area.
- An FPGA is different: a 256 x 8 table fits its LUTs or block RAM well, so the table usually wins there.
- A CTR-only design should set `DECRYPT = 0`. With the composite S-box that removes 26% of the gates.

### A critical path worth talking about
My first version updated the CTR counter with `chain + 1`. It passed every test. Then `make compare` showed a depth of **132** for the complete design, against 51 for the cipher alone. The slowest part of an AES core was a 128-bit increment.

A block takes 11 clocks anyway, so the counter does not have to finish in one. Now it adds 16 bits per clock and rotates, done after 8 clocks. The depth is back to **51**, throughput is unchanged, and the cost is 5 flip-flops. A real synthesis tool would build a faster adder than Yosys does here, but the idea holds: *look for spare clocks before you build a faster circuit*.

## Security behaviour
- **Constant time.** Always 10 clocks, whatever the key and data. The testbench checks this for every block.
- **No half-finished output.** `out_data` is 0 until the block is done. The state after one or two rounds would make the key easy to recover.
- **`zeroize`** clears every key and data register in one clock. The testbench fires it at every stage of a key load and of a block, then looks inside the DUT.

**What it does not do:** it has no protection against power analysis (that needs masking), and these modes do not detect tampering (that needs GCM or a MAC). It is a learning project, so don't protect real data with it.

## Test plan
`tb/aes_ref.v` is an independent model that shares no method with the RTL: log tables, all 44 key words expanded first, and the published matrices used directly.

| Test | What it proves |
|---|---|
| S-box | All 512 inputs, both versions |
| T1 | FIPS-197 examples and NIST CAVP known answers |
| T2 | SP 800-38A examples for ECB, CBC and CTR, both directions |
| T3 | Every single key bit and data bit |
| T4 | A long chain where each output is the next input, then all the way back |
| T5 | Exactly 11 clocks per block in every mode at full speed |
| T6 | Counter carry across digits and wrap from all ones to zero |
| T7 | Random messages with gaps, stalls, and keys and configurations arriving at any time |
| T8 | `zeroize` or reset at every stage |
| Monitors | Every clock: data, order, latency, ready rules, stable output while stalled, no early data |

`make bugs` plants 20 bugs, one at a time. The most useful one is "CBC chain not forwarded at full speed". All published vectors **pass** with it, because T1 and T2 send one block at a time. It first fails in T5, with blocks back to back. Standard vectors check the arithmetic, not the handshakes.

## Waveform
The FIPS-197 Appendix B example. The key loads while `fsm` = 1 and `rk` walks through all round keys. When the block starts (`fsm` = 2), `rk` returns to the first key `2B7..` and walks again next to `state`. The result `3925841D..` appears 10 clocks after the block was accepted, and `out_data` is 0 until then. Long values are cut to fit their boxes.

![waveform](docs/waveform.png)

## Run it
```bash
make sim          # about 1 minute
make lint
make synth
make bugs         # about 2 minutes
make compare
make long         # several minutes
make crosscheck   # after sim or long, needs: pip install cryptography
```

## Interview questions
1. **Why is the S-box the main area and timing problem?** There are 20 of them here (16 for data, 4 for the key), and it is the only complicated function. The rest is XOR and wiring.
2. **What does ShiftRows cost?** In a one-direction core, nothing: it is only wiring. Here it costs a 2:1 mux per bit, because decryption shifts the other way.
3. **Why does decryption need the last round key first?** It undoes the rounds in reverse order. Without stored round keys you must run the schedule to the end once, then step backwards.
4. **How would you make it faster?** Unroll and pipeline: 10 round stages accept a block every clock, for roughly 10 times the area. That helps ECB, CTR and CBC decryption, but **not CBC encryption**, because of its feedback.
5. **How would you make it smaller?** Use a 32-bit or 8-bit datapath and reuse 4 S-boxes or 1, for more clocks per block.
6. **Why does CTR decryption use the encrypt circuit?** Both sides compute the same `E(counter)`. XORing it twice gives the plaintext back.
7. **What happens if a CTR counter value is reused with the same key?** Both messages get the same key stream, and XORing the ciphertexts gives the XOR of the plaintexts. The secrecy is gone.
8. **What does one flipped ciphertext bit do?** ECB: one garbage block. CBC: one garbage block and one flipped bit in the next. CTR: exactly one flipped bit, so an attacker can change data at will. That is why authentication is needed.
9. **Table or composite-field S-box?** Composite for a small ASIC, a table for high clock rates or an FPGA. A composite S-box can also be pipelined inside, which a ROM can't.
10. **Why isn't passing the FIPS-197 vectors enough?** They are single blocks with no back-pressure. Interface bugs only appear with stalls, back-to-back blocks and key changes at awkward moments.

## Extensions to try
Add AES-256 (14 rounds and a different key step), a fully pipelined CTR version, GCM (needs a GF(2^128) multiplier), partial last blocks for CTR, or an AXI4-Lite register interface based on [axi4-lite-slave-regfile](../axi4-lite-slave-regfile).

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
