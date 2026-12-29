# Round-Robin Arbiters with SVA and Formal Proof (Verilog)

An arbiter decides who may use a shared resource when several requesters ask at once: masters on a bus, inputs of a router, clients of a memory. This project contains two round-robin arbiters with different architectures and one weighted arbiter. They are checked in **three separate ways**: simulation, SystemVerilog assertions and formal proof.

| Item | Value |
|---|---|
| Arbiters | Round robin (mask), round robin (rotate), weighted round robin |
| Size | Any number of requesters N; tested for 1, 2, 3, 4, 8 and 16 |
| Speed | Grant in the same clock as the request; one transfer per clock, no idle clock between winners |
| Longest wait (proved) | Plain: N-1 transfers. Weighted: sum of the other weights |
| Simulation | 21 configurations, **2,697,255 checks, 0 errors** ([sim.log](sim/sim.log)) |
| SVA | Same testbench with bound concurrent assertions, 9 configurations, 0 failures ([sva.log](sim/sva.log)) |
| Formal | 11 proofs for all inputs and unlimited time; 2 more that must fail, and do ([formal.log](formal/formal.log)) |
| Bug injection | 16 deliberate bugs, all caught: 16 by simulation, 13 by SVA, 14 by formal ([bugs.log](sim/bugs.log)) |
| Lint | Verilator `-Wall` clean for N = 1, 2, 4, 5, 8, 16 |

## Why not simply use fixed priority?
Four clients share one resource for 8000 clocks. In each clock, every idle client starts to ask with a 60% chance (from `sim.log`):

| Arbiter | Transfers of client 0 / 1 / 2 / 3 | Longest wait of client 0 / 1 / 2 / 3 (clocks) |
|---|---|---|
| Fixed priority | 4855 / 2456 / 630 / **55** | 0 / 14 / 93 / **1059** |
| Round robin | 2012 / 1993 / 2005 / 1988 | 3 / 3 / 3 / 3 |
| Weighted 4:2:1:1 | 2984 / 2220 / 1399 / 1394 | 4 / 6 / 7 / 7 |

If all ask in every clock, fixed priority gives client 0 all 8000 transfers and the others nothing. This is called **starvation**. Round robin gives each exactly 2000.

## Block diagram
```mermaid
flowchart LR
    REQ["req[N-1:0]"] --> AND{{"req & mask"}}
    MASK["mask register<br/>(who is above the last winner)"] --> AND
    AND --> P1["prio_lsb<br/>first above the winner"]
    REQ --> P2["prio_lsb<br/>first of all"]
    P1 --> SEL{anyone above?}
    P2 --> SEL
    SEL --> KEEP{"stalled grant<br/>to keep?"}
    HELD["held register"] --> KEEP
    KEEP --> GNT["gnt, gnt_idx"]
    GNT -->|"on transfer"| MASK
    GNT -->|"if not accepted"| HELD
```

| File | Job |
|---|---|
| `rtl/rr_arbiter.v` | Round robin, mask architecture |
| `rtl/rr_arbiter_rotate.v` | Round robin, rotate architecture, same behaviour |
| `rtl/wrr_arbiter.v` | Weighted round robin |
| `rtl/prio_lsb.v`, `rtl/onehot_to_bin.v` | Small helpers |
| `sva/rr_sva.sv` | Concurrent assertions, attached with `bind` |
| `formal/f_arb.v`, `formal/f_equiv.v` | Formal harnesses |
| `tb/arb_env.v`, `tb/tb_rr_arbiter.v` | Reference model, tests, fairness measurement |

## How it works, step by step

### 1. Find the lowest set bit
`req & (~req + 1)` keeps only the lowest 1. Example: `req = 0110_1000`, `~req + 1 = 1001_1000`, and the AND is `0000_1000`. This is a fixed-priority picker: bit 0 always wins.

### 2. Make it fair
After a win, the winner must become the last choice. The `mask` has a 1 for every requester **above** the last winner.

| Last winner | mask | req | req & mask | Winner |
|---|---|---|---|---|
| 1 | `1100` | `1111` | `1100` | 2 |
| 2 | `1000` | `1111` | `1000` | 3 |
| 3 | `0000` | `1111` | `0000`: nobody above, so use all of req | 0 |

Two pickers work side by side, one for `req & mask` and one for `req`. A multiplexer selects. No clock is lost at the wrap-around.

### 3. Move the priority only on a transfer
A transfer happens when `gnt_valid && accept`. If the receiver is not ready, nothing was used, so the priority must not move.

### 4. Keep a stalled grant (`LOCK = 1`)
Suppose 3 is granted, but the receiver stalls. Now 1 arrives and has better priority. Without a lock the grant jumps from 3 to 1, and the data at the output changes while `valid` is high. This breaks the AXI rule that a waiting transfer must stay stable. The `held` register keeps the grant until it is accepted. If the requester withdraws, the grant is released.

### 5. The other architecture: rotate, pick, rotate back
A binary pointer says who has the best priority. Rotate `req` so that this requester is at bit 0, pick the lowest bit, rotate the result back. Two copies `{req, req} >> ptr` make the rotation correct for any N.

### 6. Weights
In `wrr_arbiter`, a winner may make up to `weight[i]` transfers in a row before the turn moves on.
- Weight 0 counts as 1, so a wrong setting cannot starve anybody.
- If the owner stops asking and someone else makes a transfer, the rest of the turn is lost.
- A turn reads its weight once, at its first transfer.

## Waveform
Weights are 4:2:1:1. All four ask: `rr_gnt` goes 1, 2, 4, 8, while `wrr_gnt` stays on requester 0 for four transfers, then two, one, one. At 116 ns only requester 3 asks, and `accept` is low. At 136 ns all ask. `mask` is `E`, so requester 1 would be next, but `held` keeps the grant at 8 until it is accepted.

![waveform](docs/waveform.png)

## Which architecture is better?
Yosys, 2-input gates and 2:1 muxes, from [compare.log](synth/compare.log). *Depth* is the longest chain of gates, a rough hint at speed.

| N | Mask: gates / FFs / depth | Rotate: gates / FFs / depth | Weighted (3-bit): gates / FFs / depth |
|---|---|---|---|
| 4 | 55 / 7 / 10 | 50 / 6 / 10 | 151 / 14 / 16 |
| 8 | 135 / 15 / 17 | 211 / 11 / 19 | 328 / 26 / 21 |
| 16 | 296 / 31 / 26 | 512 / 20 / 33 | 560 / 50 / 30 |
| 32 | 627 / 63 / 36 | 1187 / 37 / 52 | 1081 / 98 / 40 |
| 64 | 1289 / 127 / 54 | 2576 / 70 / 81 | 2322 / 194 / 57 |

The rotate version saves flip-flops, because the pointer needs only log2(N) bits. But the two barrel shifters cost twice the gates at N = 64 and a longer path. For large N the mask version is the better choice here. This was generic synthesis without timing constraints. A real library and a timing-driven tool will give other numbers.

## Test plan

### Method 1: simulation against a model
The model has no mask and no pointer. It keeps a **list of people in a queue** and moves them to the back. All three outputs are compared in every clock.

| Test | What it proves |
|---|---|
| T1 | Order when all ask. The expected sequence is written by hand, not taken from the model |
| T2 | Every last winner x every request pattern x accept 0 and 1 (for N up to 8) |
| T3 | Stalled grant held for 5 clocks while others arrive, then withdrawn |
| T4 | Exact shares: after 20 rounds, 20 x weight transfers each, and the exact longest wait |
| T5 | Clients that keep asking until served, 6 load levels: the waiting bound is never broken |
| T6 | 20,000 clocks without rules: requests come and go, weights change, asynchronous resets |

The test also fails if a corner was never reached: wrap-around, a held grant with rivals, a withdrawn request, a lost turn.

### Method 2: concurrent assertions (SVA)
`bind` places the checker inside every arbiter without touching the RTL:

```systemverilog
// a stalled grant may change only if that requester gives up
a_grant_stable: assert property (@(posedge clk) disable iff (!rst_n)
    gnt_valid && !accept |=> !prev_ok || $stable(gnt) || (req & $past(gnt)) == '0);

// if anybody asks, exactly one grant is given in the same clock
a_work_conserv: assert property (@(posedge clk) disable iff (!rst_n)
    (|req) |-> $onehot(gnt));
```

`prev_ok` is 0 if a reset came since the last clock edge (see Lessons). Cover points confirm that the interesting cases really happened. A property that is never triggered passes without checking anything. This is a **vacuous** pass.

### Method 3: formal proof
Simulation tries some inputs. A formal tool shows that a rule holds for **every** input sequence of **any** length. Yosys converts RTL and rules to a gate graph, and the PDR engine of ABC searches for a proof. Proved here:
- All grant rules, the stable stall and the waiting bound for the three arbiters (small N, see `formal.log`).
- The mask and rotate arbiters are **equivalent** for N = 4, 5 and 8.
- The weighted arbiter with all weights 0 or 1 is equivalent to the plain one.

Two extra proofs use a waiting bound that is one too low. The tool finds a counterexample of a few clocks for both. So the bounds are exact, and the checker is able to fail.

### Which method finds which bug?
Each bug was planted in a temporary copy, and all three methods were run on it:

| Bug | Simulation | SVA | Formal |
|---|---|---|---|
| Index: bit 1 stuck at 0 | caught | caught | caught |
| RR: winner keeps the best priority | caught | caught | caught |
| RR: no wrap-around | caught | caught | caught |
| RR: priority moves without a transfer | caught | caught | caught |
| RR: stalled grant is not held | caught | caught | caught |
| RR: hold not released after the transfer | caught | caught | caught |
| RR: grant held after request withdrawn | caught | caught | caught |
| RR: gnt_valid looks at the masked requests | caught | caught | caught |
| RR: reset is not asynchronous | caught | **missed** | **missed** |
| Rotate: requests below the pointer not seen | caught | caught | caught |
| Rotate: wrapped half is lost | caught | caught | caught |
| WRR: one transfer too many per turn | caught | caught | caught |
| WRR: weight 0 underflows | caught | caught | caught |
| WRR: credit is never used up | caught | caught | caught |
| WRR: weights ignored (plain RR) | caught | **missed** | **missed** |
| WRR: lost turn continues later | caught | **missed** | caught |

Simulation caught 16, SVA 13 and formal 14. The misses show why one method is not enough:
- **Reset is not asynchronous.** The assertions look only at clock edges, and the formal model treats the reset as synchronous. Only the testbench pulses reset between two edges.
- **Weights ignored.** The arbiter is still legal and nobody waits too long, so no rule is broken. *No assertion says that a weight must be used.* Only the model knows the exact winner. An assertion finds only what you thought of writing down.
- **Lost turn continues later.** The SVA bound uses the largest possible weight and is too loose. The formal harness uses the exact bound and finds it.

The table compares these particular checkers, not the methods in general. Formal needs no stimulus at all and covers every input, but only for the rules that were written.

## Lessons from building it
1. **A bug that nobody could find.** The rotate pointer first had logic to wrap from N-1 to 0. Removing it as a planted "bug" for N = 3 and 5 was not caught by any method. The equivalence proof gave the answer: a pointer value of N shifts by one whole copy of `req`, the same as 0. The wrap logic was not needed, so it was deleted.
2. **An asynchronous reset between two clock edges.** By the standard, `disable iff` cancels a running check. Verilator 5.020 looks at the reset only on the clock edge and reported a false failure. The `prev_ok` bit makes the checker correct in both cases.
3. **When inputs change matters.** An early testbench changed the weights just before the clock edge, after the model had read them. The DUT was right, the testbench was wrong. Inputs now never change close to the rising edge.

## Run it
```bash
make sim       # Icarus Verilog, about 1 minute
make sva       # Verilator 5 with assertions, about 1 minute (mostly compiling)
make formal    # Yosys and ABC, about 15 seconds
make bugs      # 16 bugs x 3 methods, about 15 minutes
make lint
make synth
make compare   # the architecture table
make png       # redraw the waveform (after make sim)
```

## Limits
- `gnt` depends on `req` in the same clock. For large N this path may need a pipeline register, which adds one clock of latency.
- The waiting bound counts transfers, not clocks. If the receiver never accepts, everybody waits.
- The exact weighted bound is for constant weights. If weights change, only the bound with the largest weight holds.
- Proofs were run for N up to 8 (plain) and N up to 4 with 2-bit weights (weighted). Larger sizes are covered by simulation only.
- Shares are counted in transfers. If packets have different lengths, this is not fair in bytes.
- Not run on an FPGA or through static timing analysis.

## Interview questions
1. **What is starvation, and how does round robin prevent it?** Starvation means a requester may wait forever. With round robin, a winner goes to the back of the line, so a waiting requester is passed at most N-1 times.
2. **Write a fixed-priority picker in one line.** `gnt = req & (~req + 1)`, the same as `req & -req`.
3. **How does the mask arbiter wrap around without losing a clock?** A second picker without a mask runs in parallel. If the masked request is all zero, its result is used.
4. **When should the priority pointer move?** Only on a real transfer (`gnt_valid && accept`). Otherwise a requester can lose its turn without being served.
5. **Why lock the grant?** With valid/ready, a waiting transfer must not change. A later request with better priority would switch the output multiplexer.
6. **`|->` or `|=>`?** `|->` checks the right side in the same clock, `|=>` in the next clock. `a |=> b` equals `a |-> ##1 b`.
7. **What is the difference between immediate and concurrent assertions?** An immediate one is a statement that checks at that moment, like an `if`. A concurrent one is tied to a clock, samples values just before the edge and can describe several clocks.
8. **Why use `bind`?** The checker stays outside the design file. RTL is not changed, and every instance gets a checker.
9. **What is a vacuous pass?** `a |-> b` is true whenever `a` is false. If `a` never happens, the check passes and proves nothing. Add a cover on `a`.
10. **What does formal give that simulation cannot?** A proof for all inputs. What does it not give? It proves only the rules you wrote. A missing rule is a missing check.
11. **Safety or liveness?** Safety: something bad never happens. Liveness: something good happens at some time. "Everyone is served some day" is liveness. "At most N-1 others go first" is a safety rule, easier to prove and more useful.
12. **Weighted round robin or deficit round robin?** Weighted counts transfers or packets. Deficit counts bytes, so it stays fair with packets of different length.
13. **Round robin or matrix arbiter (least recently served)?** A matrix arbiter stores one bit per pair, N(N-1)/2 bits. It is fast and gives true least-recently-served order, but the storage grows with the square of N.

## Extensions to try
- Matrix arbiter, and a proof of its own waiting bound.
- Packet lock: keep the grant until a `last` signal.
- Two priority levels with round robin inside each level (QoS).
- Use it in the crossbar of a network-on-chip router.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
