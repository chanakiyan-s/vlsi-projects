# Formal Verification of a FIFO, an Arbiter and a Stream Merger (Verilog)

Simulation tries some inputs. A formal proof covers **all** inputs for **unlimited** time. This project proves three small designs with free tools, and shows how: how to write the rules, what the engines do, why a proof can fail although the design is right, and what a proof does not tell you.

| Item | Value |
|---|---|
| Designs | `sync_fifo` (any depth), `rr_arbiter` (round robin, N requesters), `stream_merge` (N FIFOs + the arbiter) |
| Rules | 18 assertions, written only on the pins of the designs |
| Proofs for unlimited time | **124 rule proofs in 21 configurations**, up to 4 inputs x 8 bits x depth 4 for the complete merger ([formal.log](formal/formal.log)) |
| Two different engines | PDR (yosys-abc) without help, and k-induction (yosys-smtbmc + cvc5) with 11 helper invariants |
| Rules that must fail | 5 bounds made one too small: both engines refute exactly that rule |
| Can the rules fail at all? | Every one of the 18 rules is broken by at least one planted bug |
| Bug comparison | 26 deliberate bugs: formal caught 26, the 20,000-clock simulation 24 ([bugs.log](sim/bugs.log)) |
| Simulation | 27 sizes, 19,324,824 checks against separate reference models, 0 errors ([sim.log](sim/sim.log)) |
| Lint, synthesis | Verilator `-Wall` clean for 17 sizes; merger with 4 x 8 bits x 4: 503 generic cells, 171 of them flip-flops |

The [round-robin arbiter project](../round-robin-arbiter-sva) uses formal as one of three checks. Here the proof itself is the subject.

## Block diagram
```mermaid
flowchart LR
    subgraph H["Proof harness (formal/f_merge.v)"]
        FREE(["Free inputs: the solver<br/>picks them in every clock"])
        subgraph D["stream_merge"]
            F0["sync_fifo 0"] --> MUX{{mux}}
            F1["sync_fifo N-1"] --> MUX
            ARB["rr_arbiter"] -->|gnt| MUX
        end
        CHK["merge_checker<br/>7 rules, pins only"]
        FREE --> F0 & F1
        FREE -->|"watch, track"| CHK
        MUX --> CHK
    end
    H --> Y[Yosys] --> AIG["gates and flip-flops<br/>(AIGER)"] --> PDR["ABC: PDR"]
    Y --> SMT["formulas<br/>(SMT-LIB 2)"] --> BMC["cvc5: BMC and k-induction"]
```

| File | Job |
|---|---|
| `rtl/*.v` | The three designs |
| `formal/*_checker.v` | **The rules. Start reading here** |
| `formal/*_lemmas.vh` | Helper invariants, only for k-induction |
| `formal/f_*.v` | Harness: free inputs, reset, coverage |
| `formal/fv.py` | Calls the tools |
| `formal/prove.py`, `mutants.py`, `counterexample.py` | All proofs, the bug comparison, the picture below |
| `tb/*.v` | Simulation with reference models. The formal checkers run here too |

## How it works, step by step

### 1. Write rules, not tests
A test says "push 3 words, expect them back". A rule says what must hold in **every** clock:

| Rule | Meaning |
|---|---|
| F1, F2, F3 | `in_ready`, `out_valid` and `level` agree with the checker's own count of words |
| F4 | A word that is offered and not taken stays the same |
| F5 | The followed word comes out with the right value, at the right place in the order |
| A1, A2, A3 | At most one grant, only to a requester, never idle while somebody asks |
| A4 | A stalled grant stays |
| A5 | Nobody waits for more than N-1 transfers of others |
| A6 | The winner is the first requester behind the last winner |
| M1 to M4 | The merger refuses words only when full, is busy when it has work, invents no word, and names a legal source |
| M5, M6 | A stalled output stays; words of one input keep their value and order |
| M7 | A word with `a` words in front of it leaves within `(a+1) x N` output transfers |

F1, F2, F3 and F5 together fix every output of the FIFO that has a meaning. So any design that passes them behaves like a FIFO. If you leave out F5, a FIFO that always returns 0 passes.

### 2. Follow one word, and get all of them
How do you check the data of every word without storing all words in the checker? Follow **one**:

```verilog
if (push && track) begin            // "track" is a free input
    t_on    <= 1;
    t_data  <= in_data;             // remember this word
    t_ahead <= m_level - pop;       // and how many are in front of it
end
```
When `t_ahead` has counted down to 0, the output must show `t_data`. The solver chooses when `track` rises. If any word could ever go wrong, the solver would follow that word. So a proof about one word is a proof about every word. The same trick selects the watched requester (`watch`).

### 3. Bounded model checking (BMC)
BMC copies the logic for clock 1, 2, 3 ... k, connects the copies, and asks the solver: "is there an input that breaks a rule?" It finds the **shortest** counterexample. But if it finds nothing, you only know about the first k clocks.

This is a counterexample found by the solver. The planted bug flips a bit only if the data word is `C0FFEE42`, one value of 2^32. Nobody told the solver this number. It read it from the logic, solved the equation, and drove `in_data` with it. The FIFO returns `C0FFEE43`.

![counterexample](docs/counterexample.png)

(The first clock is the reset. The assertion reports one clock after the wrong value is visible.)

### 4. k-induction, and why it fails at first
To cover unlimited time: "if the rules held for k clocks, they hold in the next clock too". The starting point of this step is **any** state that obeys the rules, also one that the design can never reach. For the FIFO of depth 4 the solver answers with this:

| Clock | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| `count` (design) | **6** | 7 | 0 | 0 |
| `m_level` (checker) | **6** | 7 | 0 | 0 |
| `out_valid` | 1 | 1 | 0 | 0 |

A FIFO of depth 4 with 6 words inside! There, `count != 4` lets it accept more, the counter overflows to 0, and the waiting word is gone. The design is correct, but the *step* is not provable. A larger k does not help: the bad state can simply wait. I tried up to k = 10.

The cure is a **lemma**, a helper rule that excludes such states:

| Lemma | Says |
|---|---|
| L1 | `count <= DEPTH`, and the pointers are inside the memory |
| L2 | The distance between the pointers is `count` |
| L3 | The checker's count equals the design's count |
| L4, L5 | The followed word is in the FIFO, and the memory really holds it at place `rptr + t_ahead` |

With them, k = 2 is enough. The lemmas are proved together with the rules, so a wrong lemma cannot produce a false proof. It only makes the proof fail.

For the arbiter, the important lemma is `waited + dist <= N`: every transfer of somebody else brings the turn at least one step closer to you. That is exactly the argument that you would give in an interview. **Finding lemmas means understanding why the design works.**

### 5. PDR finds the lemmas alone
PDR (also called IC3) does the same job, but learns the helper facts by itself, from the bad states that it meets. That is why all 124 proofs need no lemmas.

| FIFO, PDR | 8 bits x 2 | x 4 | x 5 | x 8 | 1 bit x 12 | 1 bit x 16 |
|---|---|---|---|---|---|---|
| Time | 0.2 s | 1.1 s | 2.9 s | 18.1 s | 12.3 s | 35.1 s |

The time grows fast with the depth. This is the main limit of formal: small blocks, not whole chips.

### 6. Ask whether the proof is worth something
A rule like "if A then B" also holds when A never happens. Such a proof is **vacuous**, that is, empty. Three checks against it:

1. **Coverage.** Claim "the FIFO is never full after a wrap-around" and let the engine refute it. 21 such situations are all reachable.
2. **Bounds that are one too small.** N-1 transfers is proved, N-2 is refuted. So the bound is exact.
3. **Planted bugs.** Each rule must catch at least one.

## Simulation against formal: which finds which bug?
Each bug is planted in a temporary copy. *Simulation* is the clock in which the testbench sees the bug (20,000 clocks, directed tests first). *BMC* is the length of the shortest counterexample. Both count the reset.

| Bug | Simulation | BMC | Rules broken |
|---|---|---|---|
| full one word too early | 6 | 6 | F1 |
| full FIFO still accepts | 7 | 7 | F1 F4 F5 |
| empty FIFO still gives | 3 | 3 | F2 F4 F5 |
| write pointer wraps at 8, not at DEPTH | 15 | 9 | F4 F5 |
| read pointer wraps one too early | 12 | 7 | F4 F5 |
| push and pop together counts as push | 11 | 5 | F1 F2 F3 F4 F5 |
| push and pop together counts as pop | 11 | 5 | F1 F2 F3 F4 F5 |
| refused word overwrites memory | 8 | 8 | F4 F5 |
| reset forgets the read pointer | 4 | 4 | F4 F5 |
| **Rare:** one data value of 2^32 is damaged | **missed** | 4 | F5 |
| **Rare:** word lost after 100 full clocks in a row | **missed** | no answer in 60 s | F1 F2 F3 F4 F5 |
| turn moves on without a transfer | 13 | 4 | A4 A5 A6 |
| grant stays after its requester gave up | 19 | 4 | A2 A6 |
| better request steals a stalled grant | 13 | 4 | A4 A6 |
| winner keeps the best place | 4 | 4 | A5 A6 |
| no wrap-around | 3 | 3 | A3 A6 |
| fixed priority instead of round robin | 4 | 4 | A5 A6 |
| several grants at once | 3 | 3 | A1 A4 A6 |
| reset forgets the turn | 3 | 3 | A6 |
| every FIFO moves when one is read | 7 | 5 | M1 M2 M3 M6 M7 |
| FIFO moves although the output stalls | 5 | 5 | M1 M2 M3 M5 M6 M7 |
| arbiter does not know about the stall | 5 | 5 | M5 M7 |
| arbiter believes there is always a stall | 7 | 6 | M7 |
| data of all FIFOs mixed together | 4 | 4 | M1 M2 M3 M5 M6 M7 |
| source number of the neighbour | 4 | 4 | M1 M2 M3 M6 M7 |
| source number can be 3 with 3 inputs | 4 | 4 | M1 M2 M3 M4 M6 M7 |

- **Good directed tests find ordinary bugs quickly.** Formal is not needed for those, but its trace is never longer, and it is the shortest possible one.
- **The first rare bug is out of reach for random tests.** One word of 4.3 billion is damaged. Three more runs of 1,000,000 clocks missed it. PDR needed 0.1 s.
- **The second rare bug** needs 100 full clocks in a row. The short run missed it. Longer runs found it after 79,772, 218,323 and 71,003 clocks. PDR found a trace of 107 clocks in 2.7 s, but **BMC with 20 clocks could not see it** and gave up after 60 s. A clean BMC run proves nothing beyond its depth.

## Waveform
Two inputs, depth 2, from the simulation. At 45 ns both FIFOs are full (`in_ready` = 0) and the output stalls: `held` = 1 keeps the grant. From 60 ns the output takes words, and `gnt` goes 1, 2, 1, 2. The checker follows the word `47` of input 1. It has nothing in front of it, so M7 allows 2 transfers. The first one goes to the other input (`5F`), `t_left` falls to 1, and `47` leaves with the last allowed transfer. So the bound is really reached.

![waveform](docs/waveform.png)

## What I learned while building it
**A broken tool flow can look like a result.** At first, k-induction gave the same answer with and without lemmas. The reason: Yosys had stopped with an error, my script did not notice, and the solver read the *old* file. With a different old file, it would have reported a proof of something that was never built. Now the script deletes old files and checks the exit code. Since then I distrust every proof that I have not seen fail.

**Know what a number means before you print it.** I first took the frame number of PDR for the length of the trace and got 72 clocks for a bug that needs 100 full clocks. That is impossible. The real trace has 107 clocks: reset, 4 to fill, 100 full, and the reaction.

**The solver matters.** For 8 bits x 5, Z3 gave no answer in 120 s. cvc5 needed about 3 s for the same file.

**Yosys may delete an assertion** when it simplifies to "always true". The script counts these. Otherwise an assertion could vanish without anybody noticing.

**No bug broke rule M4 at first.** So I had no evidence that M4 can fail. I added a bug for it (source number 3 with three inputs).

## Run it
```bash
make formal   # all proofs, about 3 minutes
make sim      # Icarus Verilog, 27 sizes
make bugs     # simulation against formal, about 6 minutes
make lint     # Verilator
make synth    # Yosys
make png      # both pictures, and the table of step 4
```
Needs `yosys` (with `yosys-abc` and `yosys-smtbmc`), `cvc5`, `iverilog`, `verilator`, and Python with matplotlib. On Ubuntu 24.04 all come from `apt`.

**Try this first:** delete lemma L2 in `formal/fifo_lemmas.vh`, run `make formal`, and see which part of section 4 fails.

## Limits
- Each proof is for fixed parameters. "Proved for N = 2, 3, 4, 5, 8 and 12" is not "proved for every N".
- The proofs cover the RTL as Yosys understands it, not the netlist and not timing.
- Undefined values are treated as "any value", which is the careful choice.
- The word "within" in A5 and M7 counts output transfers, not clocks. If the receiver never accepts, everybody waits forever, and that is correct.
- The tools could have bugs too. That is why two independent engines are used, but k-induction was run only for the FIFO and the arbiter, not for the merger.

## Interview questions
1. **What is the difference between simulation and formal?** Simulation checks chosen inputs. Formal checks all inputs, but only for the rules you wrote and for blocks small enough.
2. **What does a clean BMC run with depth 20 mean?** No rule can break in the first 20 clocks. Nothing more.
3. **What is k-induction?** Base: the rules hold in the first k clocks. Step: if they hold for k clocks in a row, they hold in the next one. Together: always.
4. **The induction step fails. Is the design wrong?** Not necessarily. Look at the first state of the trace. If it is unreachable, add a lemma that excludes it. If it is reachable, you have found a bug.
5. **Can a wrong lemma give a false proof?** Not if it is an assertion, because it must be proved as well. An *assumption* can: it removes cases silently.
6. **What is a vacuous proof, and how do you detect it?** The condition of the rule never becomes true. Use cover properties, and plant bugs.
7. **How do you prove data integrity of a FIFO?** Follow one word chosen by a free signal: store its value and the number of words in front of it, and compare when it reaches the output.
8. **assert, assume, cover?** `assert`: must hold, prove it. `assume`: a limit for the inputs, the environment promises it. `cover`: show me that this can happen.
9. **Safety and liveness?** Safety: something bad never happens. Liveness: something good happens at some time. M7 is a bounded version of liveness, which can be checked as safety.
10. **What is over-constraining?** Too many assumptions. Real cases disappear and the proof passes. This project has no assumption except the reset in the first clock.
11. **Your proof does not finish. What do you do?** Reduce depth and width, split the rule, add lemmas, cut the design at a clean interface, replace a part by a simpler model, or try another engine.
12. **Which blocks suit formal best?** Control logic: arbiters, FIFOs, handshakes, bus bridges, state machines. Multipliers and long pipelines with data are hard.
13. **How do you know that you have enough rules?** Ask whether two different designs could both pass. And plant bugs: if one passes, a rule is missing.

## Extensions to try
- Write lemmas for `stream_merge` and prove it by k-induction too.
- Replace the FIFOs in `f_merge.v` by their rules only (an abstraction), and prove a merger with 16 inputs.
- Prove the [asynchronous FIFO](../async-fifo-cdc) with two free clocks.
- Add a weighted arbiter and find its exact bound.
- Check that the netlist from Yosys is equivalent to the RTL.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
