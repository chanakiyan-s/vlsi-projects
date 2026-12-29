# AHB-Lite to APB4 Bridge (Verilog)

A processor talks to its memories over a fast, pipelined bus (AHB) and to its slow peripherals, such as UART, timer and GPIO, over a simple bus (APB). This bridge connects the two. It is in almost every ARM Cortex-M microcontroller, and it is a favourite interview topic because it needs a good understanding of both protocols.

| Item | Value |
|---|---|
| AHB side | AHB-Lite slave, 32 bits, byte, halfword and word transfers, two-cycle `ERROR` |
| APB side | APB4 master for 1 to 16 slaves: `PREADY` wait states, `PSLVERR`, `PSTRB`, `PPROT` |
| Clocks | `PCLK` = `HCLK` or any integer fraction of it, through a clock enable |
| Options | low latency or fully registered, posted writes, watchdog for slaves that never answer |
| Verification | 10 configurations, **298,428 AHB transfers, 23,211,131 checks, 0 errors**: every output predicted on every clock |
| Formal proof | bus rules, data and order proved without a time limit for 6 configurations (Yosys + Z3) |
| Second opinion | 6,120 transfers against the bus models of cocotbext-ahb and cocotbext-apb |
| Bug injection | 38 deliberate bugs, all caught |
| Lint | Verilator `-Wall` with the `DECLFILENAME` and `UNUSEDSIGNAL` warnings turned off: clean |
| Synthesis (Yosys, 4 slaves) | 578 generic cells, of which 186 are flip-flops |

## Block diagram
```mermaid
flowchart LR
    M[AHB-Lite master<br/>CPU or DMA] -->|HADDR HTRANS HWRITE HSIZE HWDATA| D
    subgraph ahb_slave_if
        D[Decode and check<br/>slave, size, alignment] --> S[Slot<br/>transfer in its data phase]
        S --> R[Answer<br/>OKAY, wait or ERROR]
    end
    subgraph apb_master_if
        O[APB output registers<br/>IDLE, SETUP, ACCESS]
        W[Watchdog]
        E[bwerr<br/>late write errors]
    end
    S -->|start| O
    O -->|finished, data, error| R
    W --> O
    O --> E
    R -->|HREADYOUT HRESP HRDATA| M
    O -->|PSEL PENABLE PADDR PWDATA PSTRB| P[APB slaves]
    P -->|PREADY PRDATA PSLVERR| O
```

| File | Content |
|---|---|
| `rtl/ahb_apb_bridge.v` | top level, parameters |
| `rtl/ahb_slave_if.v` | AHB side: address phase, checks, answer |
| `rtl/apb_master_if.v` | APB side: phases, watchdog, late errors |
| `tb/bridge_env.v` | bus models and the reference model |
| `tb/ahb_lite_checker.v`, `tb/apb_checker.v` | protocol checkers that can be used in other projects |
| `formal/fv_bridge.v` | assumptions and assertions of the proof |

## The two protocols in one minute

| | AHB-Lite | APB |
|---|---|---|
| Phases | address phase, then data phase | setup, then access |
| Pipelined | yes: the next address is sent during the current data phase | no |
| Shortest transfer | 1 clock (in a stream) | 2 clocks |
| Slave says "wait" with | `HREADYOUT = 0` | `PREADY = 0` |
| Error | `HRESP` for **two** cycles | `PSLVERR` in the last cycle |

So the bridge must catch an address that is on the bus for one clock only, hold it, and make the master wait while the slower APB transfer runs.

## How it works, step by step

### 1. Catching the address phase
```verilog
wire accept = hsel && hready && htrans[1];
```
All three parts matter. `HREADY` is the ready signal of the **whole bus**. If another slave is still busy, the address phase is not over yet. `HTRANS` is `NONSEQ` or `SEQ` for a real transfer, and `IDLE` or `BUSY` (bit 1 = 0) for none.

### 2. Checking it
The bridge refuses three kinds of transfer without touching APB: no slave at that address, a size above 32 bits, and a misaligned address.

### 3. Running the APB transfer
The state needs no extra flip-flops, because the outputs show it: no `PSEL` is idle, `PSEL` without `PENABLE` is setup, both is access. If the next transfer is already waiting, its setup phase follows directly, without an idle cycle.

`PADDR` is always word aligned, and `PSTRB` says which bytes to write. A byte write to `0x1009` becomes `PADDR = 0x1008`, `PSTRB = 0010`. APB allows an unaligned `PADDR`, but the result is unpredictable. The first version of this bridge sent `0x1009`, and its own testbench passed, because the slave model there ignored the two lowest bits. The problem showed up while the test with cocotbext-apb was being prepared, whose slave model adds the byte number to `PADDR`, so it would have written to the wrong byte. **A testbench written by the designer shares the designer's assumptions.**

### 4. Answering
* **OKAY:** `HREADYOUT` goes high for one clock, together with the read data.
* **ERROR:** two cycles. First `HRESP = 1` with `HREADYOUT = 0`, then `HRESP = 1` with `HREADYOUT = 1`. AHB is pipelined, so the master has already put its next address on the bus. The first cycle gives it time to cancel that transfer.

### 5. Posted writes
A write normally keeps the CPU waiting until the peripheral has it. If the master marks it as bufferable (`HPROT[2] = 1`), the bridge answers as soon as the APB registers have taken the write, and the CPU goes on.

The price is that an error comes too late for `HRESP`. The bridge then sets `bwerr` and keeps the address of the first failed write. Software should use a non-posted write, or a read after the write, when the order of effects matters. An example is clearing an interrupt flag just before the return from the interrupt routine.

### 6. A slower PCLK
`pclken` is high in the last `HCLK` cycle before each rising edge of `PCLK`. The APB outputs change, and `PREADY` is sampled, only in those cycles. Both clocks come from the same source, so no synchronisers are needed. If they were unrelated, an asynchronous bridge would be needed instead.

### 7. The watchdog
A peripheral with its clock turned off may never raise `PREADY`, and the whole processor would hang. With `TIMEOUT = n`, the bridge gives up after `n` access cycles and reports an error. This breaks the rule that a transfer must wait for `PREADY`, so use it only if the slaves accept that `PSEL` falls early. It is off by default.

### 8. Two versions of the timing

Measured with slaves that need no wait states:

| PCLK | Setting | Wait states: read | write | posted write | Clocks per transfer in a stream: read | write | posted write |
|---|---|---|---|---|---|---|---|
| HCLK | registered | 3 | 3 | 1 | 4 | 4 | 2 |
| HCLK | low latency | 1 | 2 | 0 | 2 | 3 | 2 |
| HCLK / 2 | registered | 5 | 5 | 1 | 6 | 6 | 4 |
| HCLK / 2 | low latency | 4 | 4 | 0 | 4 | 6 | 4 |
| HCLK / 4 | registered | 11 | 11 | 3 | 12 | 12 | 8 |
| HCLK / 4 | low latency | 10 | 10 | 2 | 8 | 12 | 8 |

For a divided clock, the wait states of a single transfer also depend on where in the `PCLK` period it starts. The table shows one fixed starting point.

APB needs at least 2 `PCLK` per transfer. Posted writes reach this limit in both versions, and low-latency reads reach it too.

What does the speed cost? From `make paths`, for 4 slaves:

| | Registered | Low latency |
|---|---|---|
| Cells | 545 | 567 |
| Flip-flops | 186 | 153 |
| Longest path | 9 gates | 10 gates |
| Inputs with a direct path to an output | **none** | `pclken`, `pready`, `pslverr`, `prdata` |

The longest path inside the bridge is almost the same. The last row is the real difference: in the low-latency version, the delay of the peripheral, the bridge and the CPU add up in one clock. A chip with many slow peripherals often can't afford that. (The cell counts are from a mapping to simple gates, so they differ a little from the first table.)

## Waveform
Default version, `PCLK = HCLK`: a posted write to slave 1, a byte write to slave 1, a read from slave 0, and a read that slave 2 answers with an error.

![waveform](docs/waveform.png)

Things to look for:
* The posted write waits 1 clock, the byte write 3.
* `haddr` is `1009`, but `paddr` is `1008` with `pstrb = 2`.
* The byte write follows the posted write on APB without a gap: `psel` stays at 2 and only `penable` falls.
* `hresp` is high for two clocks, and `hreadyout` only in the second one.
* `paddr` and `pwdata` don't move when the bus is idle, which saves power.

## Test plan
| Test | What it proves |
|---|---|
| T1 | Every size and byte lane, first and last word of every slave |
| T2 | A bad transfer gets an ERROR and never reaches APB |
| T3 | `PSLVERR` becomes a two-cycle ERROR. The master cancels its next transfer, or doesn't |
| T4 | Posted writes: order, late errors, first address kept, clear |
| T5 | Watchdog: slaves that never answer, and slaves that answer in the last allowed cycle |
| T6 | 60 resets in the middle of traffic |
| T7 | 37,500 commands of random traffic per configuration, for `PCLK = HCLK/1` to `HCLK/4` and an irregular `pclken` |
| T8 | Wait states and throughput, measured |

The 10 configurations use 1 to 16 slaves, windows from 256 bytes to 64 KB, both latency settings, and the watchdog and posting on and off.

### The reference model has no state machine
If the testbench copies the state machine of the design, it also copies its mistakes. This model works with **edge numbers** instead. When a transfer is accepted, it calculates once:

* start = the first `PCLK` edge that is late enough, but not before the previous transfer has finished
* finish = start + 2 + wait states

All outputs follow from comparing these two numbers with the current edge. So the testbench checks not only the data, but also that every signal is right in every clock, including the speed.

### Making life hard for the design
* The slaves that are not selected drive random `PREADY`, `PSLVERR` and data, and so does the selected one until it is ready.
* A second AHB slave with its own wait states shares the bus. Without it, `HREADY` and `HREADYOUT` are always equal, and the most common bridge bug stays hidden.
* The master uses bursts, `BUSY`, idle cycles and cancelled transfers.
* 28 coverage goals must be reached, or the test fails. Goals that a configuration can't reach are left out. One of these wasn't obvious: without posted writes, the registered version never runs two APB transfers back to back. The goal was removed there only after the proof below had shown that it is impossible (`p1_gap`).

### Formal proof
`make formal` proves these for all inputs and with no time limit (k-induction):

1. APB rules: setup for one `PCLK`, stable signals, one `PSEL`, quiet when idle.
2. AHB rules: two-cycle ERROR, OKAY when idle.
3. The answer never comes before the APB transfer is over, except for posted writes, and carries the right data and error.
4. No transfer is lost, sent twice or invented.
5. The solver picks **any** transfer and follows it. It must appear on APB unchanged and in order.

A bounded check over 30 clocks also shows that every transfer ends. The proof covers 3 slaves, and a watchdog limit of 3 where it is on. To test the proof itself, three bugs are planted, and it must fail for each. At first it missed one: the address bus that moves when idle. That rule had not been written down. **A proof covers only the properties that you state.**

## Run it
```bash
make sim      # all 10 configurations, a few minutes
make quick    # only the default one
make lint
make synth
make bugs     # 38 planted bugs
make formal   # needs: pip install z3-solver
make cocotb   # needs: pip install cocotb cocotbext-ahb cocotbext-apb
make paths    # area and path comparison
```
The results are in `sim/sim.log`, `sim/bugs.log`, `sim/formal.log`, `sim/cocotb.log`, `synth/yosys.log` and `synth/paths.log`.

## Interview questions
1. **Why not connect the peripherals directly to AHB?** Each would need the pipelined AHB logic and would add load to the fast bus. APB slaves are small, and the APB signals move only during a transfer, which saves power.
2. **What is the difference between `HREADY` and `HREADYOUT`?** `HREADYOUT` is the output of one slave. The bus multiplexer selects one of them, and the result goes to the master and to all slaves as `HREADY`. A slave must look at `HREADY` before it takes an address.
3. **Why must the bridge store the address, but not the write data?** The address is on the bus only in the address phase. The master keeps `HWDATA` stable for the whole data phase, that is, until `HREADY` is high. A posted write ends the data phase early, so its data must be stored too. Here the `PWDATA` register does this.
4. **Why does an AHB ERROR take two cycles?** The next address is already on the bus. In the first cycle, `HREADY` is low, so the master can still change `HTRANS` to `IDLE`.
5. **How many clocks does an APB transfer need?** At least two: setup and access. Each wait state adds one more access cycle.
6. **Why is there a setup phase?** The address and `PSEL` settle one clock before `PENABLE`, so the slave has time to decode, and simple slaves can use `PENABLE` as a strobe.
7. **What must happen to `PENABLE` between two back-to-back transfers?** It must go low for the setup phase of the second one. `PSEL` may stay high if it is the same slave.
8. **What is the risk of posted writes?** The CPU continues before the peripheral has changed. An interrupt flag may still be set when the interrupt routine ends, so the interrupt starts again. Errors also arrive too late to belong to an instruction.
9. **Can a read overtake a posted write here?** No. There is only one APB stage, and a waiting write in the slot always goes first. This is one of the proved properties.
10. **The peripherals run at a quarter of the CPU clock. Do you need synchronisers?** Not if both clocks come from the same source and have a fixed phase. A clock enable is enough, and static timing analysis covers the paths. For unrelated clocks you need a handshake or an asynchronous FIFO.
11. **What does the bridge do with an AHB burst?** It treats each beat as a single transfer, because APB has no bursts. `HBURST` isn't even connected.
12. **Where is the critical path in a low-latency bridge?** From the peripheral through the `PRDATA` multiplexer and the bridge to the CPU, in one clock. Registering the answer cuts it and costs wait states.

The two-cycle ERROR as SVA, to practise:
```systemverilog
assert property (@(posedge hclk) disable iff (!hresetn)
    hresp && !hreadyout |=> hresp && hreadyout);
assert property (@(posedge hclk) disable iff (!hresetn)
    hresp && hreadyout |-> $past(hresp && !hreadyout));
```

## Extensions to try
* A deeper buffer for posted writes. When would it help, given that APB needs 2 clocks per transfer?
* Let a low-latency write start one clock earlier by passing `HWDATA` straight to `PWDATA` in the setup phase. Which path gets longer?
* An asynchronous version with two unrelated clocks, using the ideas of the async FIFO project.
* Connect the APB timer and GPIO project to this bridge and the RISC-V CPU to the AHB side.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
