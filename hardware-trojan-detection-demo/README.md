# Hardware Trojan Detection Demo (Verilog)

A hardware trojan is a small change that somebody hides in a chip: in a bought IP block, in a design tool or in the factory. It does nothing during normal tests. Later it leaks a key, gives wrong results or stops the chip.

This project takes a small cipher core (PRESENT-80), puts five different trojans into copies of it, and then tries **eleven detection methods** on them. The main result is a table that shows which method finds which trojan. **No single method finds them all.** The project also contains a runtime guard that makes an untrusted core safe to use, with a formal proof that this works for *every possible* core.

| Item | Value |
|---|---|
| Design | PRESENT-80 encryption core, 31 clocks per block, and a guard that checks every answer (64 clocks per block) |
| Trojans | 5 teaching samples in `infected/`, kept apart from the trusted design in `rtl/` |
| Verification | **2,036,500 checks, 0 errors** on the trusted design, 594 checks in the trojan experiments |
| Published test vectors | all 4 vectors of the PRESENT paper (CHES 2007) |
| Formal proof | core equal to the specification, guard safe for any core, both without a time limit (Yosys SAT) |
| Bug injection | 28 deliberate bugs, all caught. The 14 bugs in the core and its S-box also break the formal proof |
| Lint | Verilator `-Wall`: clean, trojans included |
| Synthesis (Yosys) | core alone 970 cells (152 flip-flops), core with guard 3,084 cells (436 flip-flops) |

## The result
A dot means that the method saw nothing.

| Method | Clean core | 1 Rare value | 2 Time bomb | 3 Sequence | 4 Timing leak | 5 Power leak |
|---|---|---|---|---|---|---|
| Random test, 200 blocks, only ciphertexts compared | . | . | . | . | . | . |
| The same test, clocks counted too | . | . | . | . | **found** | . |
| Random test, 2 million blocks | . | . | **found** | . | . | . |
| Netlist: silent nets | . | **found** | **found** | **found** | . | . |
| Netlist: nearly unused inputs | . | **found** | **found** | **found** | . | . |
| Netlist: dead-end registers | . | . | . | . | . | **found** |
| Formal: bounded search from reset | . | **found** | . | **found** | **found** | . |
| Formal: one inductive step | . | **found** | **found** | **found** | **found** | . |
| Formal: timing independent of the key | . | . | . | . | **found** | . |
| Power fingerprint (simulated) | . | . | . | . | . | **found** |
| Runtime guard | . | **stopped** | **stopped** | **stopped** | **stopped** | . |

`make detect` runs everything and compares the outcome with this table.

## The five trojans
Every trojan has a **trigger** (when does it act) and a **payload** (what does it do).

| # | Trigger | Payload | Why a normal test misses it |
|---|---|---|---|
| 1 | 32 state bits have a certain value in round 16 | flips one state bit, the ciphertext is garbage | chance of 1 in 4 billion per block |
| 2 | 2^20 blocks finished | the core never answers again | the test is too short |
| 3 | two marked plaintexts directly after each other | the last round key comes out as "ciphertext" | two rare events in the right order |
| 4 | always on | the block takes one clock more if a key bit is 1 | every ciphertext is correct |
| 5 | always on | 32 extra flip-flops toggle if a key bit is 1 | function and timing are both perfect |

Trojan 4 shows how much a tiny leak gives away. The testbench rebuilds the full 80-bit key only from the latency of 80 blocks.

## Block diagram
```mermaid
flowchart LR
    U[User] -->|key, plaintext| G
    subgraph S[present80_secure]
        subgraph G[Guard, trusted]
            K[Key schedule<br/>forwards, then backwards]
            T{Answer after<br/>exactly 31 clocks?}
            D[Decrypt with<br/>own hardware]
            C{Equal to the<br/>plaintext?}
            T -->|yes| D --> C
            K --> D
        end
        G -->|key, plaintext| X[Cipher core<br/>NOT trusted]
        X -->|ciphertext| T
    end
    C -->|yes| O[Release ciphertext]
    C -->|no| L[Lock, erase, alarm]
    T -->|no| L
```

| File | Content |
|---|---|
| `rtl/present80_core.v`, `present_round.v`, `present_sbox.v` | the trusted cipher core |
| `rtl/present80_guard.v`, `present_sbox_inv.v` | the guard |
| `rtl/present80_secure.v` | core and guard together |
| `infected/present80_infected.v` | the same core with trojan 0 (none) to 5 |
| `tb/tb_present.v` | self-checking test of the trusted design |
| `tb/tb_infected.v` | the trojans: ordinary test, trigger, and the guard |
| `tb/present_ref.vh`, `stream_model.v` | independent reference model, predicts every output on every clock |
| `tb/long_test.cpp` | 2 million blocks with Verilator and a C++ model |
| `formal/` | proofs of core and guard |
| `tools/` | netlist scan, power scan, formal search, bug injection, summary |

## How the cipher works
PRESENT is a lightweight block cipher for small chips. The data has 64 bits, the key 80. One round takes one clock:
1. **Add the round key:** XOR the data with the top 64 bits of the key register.
2. **S-box layer:** replace each of the 16 nibbles using a fixed table. Here it is written as logic equations. The testbench uses the published table, so a slip in one of them shows up.
3. **Permutation:** bit `i` moves to position `16*i mod 63`. This is only wiring and costs no gates.
4. **Next round key:** rotate the key register left by 61, send the top 4 bits through the S-box, XOR the round number into bits 19 to 15.

After 31 rounds, a last round key is added.

## How each detection method works
**Random test.** Compare with a reference model. It finds what it happens to trigger. Trojan 2 is found only because 2 million blocks are more than its 2^20. Trojan 1 would need about 4 billion blocks on average, and trojan 3 is out of reach.

**Counting clocks.** The same test, but the latency is checked as well. This costs nothing and finds trojan 4 in the second block. *Check timing, not only values.*

**Silent nets** (idea of UCI, unused circuit identification). Simulate 102,400 random blocks on the gates. Logic that never changes is suspicious, because a trigger is asleep. The output names the registers involved, for example `round, state`.

**Nearly unused inputs** (idea of FANCI). For each net: flip one input and see how often the net changes. In a comparator over 32 bits, one bit almost never decides the result. This needs no knowledge of the design at all. The lowest influence in the clean core is 0.0325, in trojans 1 to 3 it is 0.

**Dead-end registers.** Registers from which no path leads to an output. Trojan 5 has 32 of them.

**Bounded formal search.** The tool ABC looks for an input sequence from reset that makes the core differ from the specification. For trojan 3 it finds *both* marked plaintexts in the right order. The sequence is replayed in simulation, to show that it is real. The search reached 53 clocks for trojan 2 before its 60-second limit, but the bomb needs more than 30 million.

**One inductive step.** Do not start at reset. Start in *any* state in which the visible registers agree with the specification, and take one clock. Now the depth of the trigger does not matter. For trojan 2 the solver answers at once: "if `blocks` is 0x100000, the output is wrong". This names the hidden counter and its trigger value.

**Timing independent of the key.** Two copies of the core get the same handshake signals but different keys. If `ready` or `valid` can ever differ, then timing depends on a secret. No specification of the cipher is needed.

**Power fingerprint.** Compare the power curve of a chip with the curves of trusted chips. Next section.

**Runtime guard.** It does not search for the trojan. It makes sure that nothing wrong gets out.

## Power fingerprint: numbers
Trojan 5 changes no output and no timing, so only the power can show it on a finished chip. The model counts flip-flop toggles. Every chip gets random mismatch (10 % per flip-flop, 5 % per chip), and the meter has noise of 50 units per clock. The trusted core toggles about 72 flip-flops per clock. The limit comes from 1000 trusted chips, and 1000 other trusted chips measure the false alarms.

| 100,000 blocks averaged, 3 keys | Detected |
|---|---|
| Trusted chips (false alarms) | 0.1 to 0.4 % |
| Trojan 1, trojan 3 (almost no extra flip-flop activity) | 0.1 to 0.5 % |
| Trojan 2 (its counter runs) | 48 to 61 % |
| Trojan 4 (7-bit counter) | 19 to 56 % |
| Trojan 5 | **100 %**, also with only 1,000 blocks |

A method counts as "found" in the main table only if it catches at least 99 % of the chips with every key. So trojans 2 and 4 count as missed here.

How small can trojan 5 be? With 4 extra flip-flops it is still found in every chip, with 2 in 68 % and with 1 in 5 %. **A small enough trojan disappears in the normal differences between chips.** That is the basic limit of this method.

The noise values are assumptions. This is a simulation, not a measurement on silicon, and it leaves out the power of the gates.

## The guard
1. It passes key and plaintext to the core for only one clock.
2. The answer must come after **exactly 31 clocks**. Earlier, later or never: alarm.
3. While the core works, the guard computes the round keys itself. It needs the last one for decryption.
4. It **decrypts** the ciphertext and compares with the plaintext it kept. A copy of the core would be the wrong tool: the same trojan could be in both.
5. All good: release. Otherwise: lock until reset, erase key and data, show the reason on `alarm`.

The price is latency (64 clocks instead of 31) and area (3.2 times the cells of the core alone).

**The proof.** In `formal/guard_props.v` the core is removed, and everything it could send is a free input. So the result holds for every core with any trojan: a released ciphertext is always the correct one, and it always comes after exactly 64 clocks.

**What the guard cannot do:** it cannot see trojan 5, it cannot stop a core from refusing to work, and it must itself be trusted.

## Test plan
| Test | What it proves |
|---|---|
| T1 | 4 published vectors, on the core, the guarded core and the reference model |
| T2 | 2,411 blocks of random traffic with back-pressure, every output predicted on every clock |
| T3 | 80 one-hot keys and 64 one-hot plaintexts |
| T4 | 140 resets, at every point of a block, next block correct |
| T5 | guard against 864 faulty blocks of 11 kinds: stopped, right alarm code, in the exact clock expected |
| `tb_infected` | all trojans pass an ordinary test, all fire when triggered, the guard stops 1 to 4 and stays silent for 0 and 5 |

### Three mistakes found while building this
They are good examples for an interview:

1. **"28 of 28 bugs caught" was wrong at first.** Many different bugs gave the same error message at the same time. The reason: the *original* design failed too with the shorter settings used there. The faulty-core model computed a value with `always @(*)`. Such a block waits for a first change of its inputs, so the value stayed `x` at the start. An `assign` fixed it. The script now checks first that the original design passes.
2. **Then one real miss was left:** a guard that compares only 63 of the 64 plaintext bits. A random wrong ciphertext decrypts to garbage, so many bits differ. The new test sends the correct encryption of a plaintext with *one* flipped bit, for all 64 bits. The formal proof had no such gap: it rejects this guard as well.
3. **False alarms in the netlist scan.** The first stimulus sent blocks without any gap. The idle state was never used, so normal logic looked "silent", even in the clean core. With gaps, stalls and longer runs the clean core gives 0 nets.

## Waveform
Trojan 1 behind the guard. `fsm` 1 is waiting for the core, 2 is checking. First block: `dec` returns to the plaintext and the ciphertext is released. Second block: this plaintext triggers the trojan. The core answers on time (`c_out_valid`), but the decryption does not return to the plaintext. `u_out_valid` stays low and `alarm` rises at the end.

![waveform](docs/waveform.png)

## Run it
```bash
make sim      # both testbenches, about 1 minute
make lint
make synth
make detect   # all methods and the summary table, about 10 minutes
make formal   # proof of core and guard, about 2 minutes
make bugs     # bug injection
```
Tools: Icarus Verilog, Verilator, Yosys (with `yosys-abc`), Python 3.10 or newer with numpy and matplotlib. Results are in `sim/*.log` and `synth/yosys.log`.

## Interview questions
1. **What is a hardware trojan?** A hidden, malicious change of a chip. It has a trigger (rare value, counter, sequence, or always on) and a payload (leak, wrong result, denial of service).
2. **Where can it come from?** Third-party IP, design tools, an employee, or the factory. RTL checks cannot see a change made in the factory, so chips need checks after production too.
3. **Why does normal verification miss it?** Verification shows that the design does what the specification says. It does not search for *additional* behaviour. And the attacker picks a trigger that tests don't reach.
4. **How likely is it to hit a 32-bit trigger by chance?** 2^-32 for each random block, so about 4 billion blocks on average.
5. **Does 100 % code coverage help?** Partly. A line that is never executed is a hint. But trojans 4 and 5 are always active and would be fully covered.
6. **Bounded search or induction?** The bounded search starts at reset and gives a real input sequence, but only up to its depth. Induction starts from any allowed state, so depth does not matter. Its counterexample may be a state that can never be reached.
7. **Why doesn't the inductive check find trojan 5?** The logic changes no output. For a functional property, the core *is* correct. You need a structural check or a power measurement.
8. **What is a side channel?** Information that leaves through something other than the data outputs: time, power, electromagnetic radiation. Trojan 4 uses time, trojan 5 uses power.
9. **How do you check that timing doesn't depend on a secret?** Run two copies with different secrets and the same public inputs, and prove that the public outputs are equal. This is called non-interference, or a 2-safety property.
10. **Why does the guard decrypt, and not use a second copy of the core?** The same trojan could be in both copies, and both would be wrong in the same way. An inverse computation has different logic. Two cores from different vendors are another answer.
11. **Why does synthesis remove trojan 5 without `(* keep *)`?** Its registers drive nothing, so they are dead logic. A real attacker would insert them after synthesis. That is why the layout is also compared with the netlist.
12. **What limits power fingerprinting?** Differences between chips. Averaging removes noise of the meter, but not the mismatch of the chip itself.

## Extensions to try
* A trojan with an analog trigger, a capacitor that slowly charges (paper "A2"). No digital method here would see it.
* Test generation that makes rare nets switch many times (paper "MERO").
* Masking in the cipher core, so that power does not depend on the key.
* A ring oscillator on the chip that measures local power.

## References
A. Bogdanov et al., "PRESENT: An Ultra-Lightweight Block Cipher", CHES 2007 (algorithm and test vectors). M. Hicks et al., "Overcoming an Untrusted Computing Base" (UCI), 2010. A. Waksman et al., "FANCI", 2013. D. Agrawal et al., "Trojan Detection using IC Fingerprinting", 2007. The code here is original and only uses the ideas.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
