# Low-Power ALU: Clock Gating, Operand Isolation and Power Gating (Verilog)

A 32-bit pipelined ALU in which each power-saving technique can be switched on separately. The testbench checks that the results are right **and that the power is really saved**. A gate-level measurement then shows what each technique is worth.

| Item | Value |
|---|---|
| Operations | 16: add/sub/compare, logic, shift/rotate, multiply (low and high halves) |
| Pipeline | 2 stages, valid/ready handshakes, 1 result per clock |
| Techniques | Latch-based clock gating, operand isolation (2 styles), power-gated multiplier |
| Verification | 11 configurations, **1,490,027 operations, 31,833,740 checks, 0 errors** |
| Exhaustive | W=8 and W=4: every operation with every operand pair |
| Formal | Gated ALU = plain ALU for every input in the first 10 clock cycles after reset (W=4, SAT solver) |
| Bug injection | 25 deliberate bugs, all caught; 10 of them only by the power checks |
| Measured saving | Switching activity down to **11%** of the plain ALU for a typical instruction mix |
| Lint | Verilator `-Wall`: clean, 7 variants x 4 widths |
| Synthesis (Yosys) | 8,959 generic cells, 286 flip-flops, 5 latches (one per clock gate) |

## Block diagram
```mermaid
flowchart LR
    IN[op, a, b<br/>valid/ready] --> R0[Add bank]
    IN --> R1[Logic bank]
    IN --> R2[Shift bank]
    IN --> R3
    CG[Clock gates<br/>one per bank] -.gclk.-> R0 & R1 & R2 & R3
    R0 --> ADD[Adder] --> MX
    R1 --> LOG[Logic] --> MX
    R2 --> SHF[Shifter] --> MX
    subgraph PD[Power-gated island]
      R3[Multiply bank] --> MUL[Multiplier]
    end
    MUL --> ISO[Isolation clamps] --> MX[Result mux]
    MX --> RES[Result and flags<br/>own clock gate] --> OUT[valid/ready]
    PC[Power controller] -->|iso| ISO
    PC -->|pwr_en| SW[Power switch] -.supply.-> PD
    SW -->|ack| PC
```

## Where power goes
- **Dynamic power** = activity x C x V² x f. Every net that toggles costs energy, even if nobody uses the value.
- **Leakage** flows whenever the supply is on, even if nothing toggles.

| Technique | What it stops | Parameter |
|---|---|---|
| Clock gating | Clock pins toggling in registers that don't load | `GATE=1` |
| Operand isolation, AND gates | Units computing results that nobody will use | `ISO=1` |
| Operand isolation, separate banks | The same, by not loading the unused unit's registers | `ISO=2` |
| Power gating | Leakage of an idle block | `PG=1` |

## How it works
1. **Clock gate (`icg.v`).** `gclk = clk & en` alone is unsafe: `en` changes just after the rising edge, while `clk` is high, so `gclk` gets a glitch. The latch passes `en` only while `clk` is low, when the AND gate is closed anyway.
2. **One register module, two styles (`en_reg.v`).** `GATE=0` uses an enable mux per flop and a clock that never stops. `GATE=1` uses one clock gate for the whole bank and no muxes.
3. **Operand isolation.** With shared operand registers, an ADD also makes the multiplier work on `a` and `b`. `ISO=1` forces the inputs of unused units to 0. `ISO=2` gives each unit its own registers, and only the needed bank gets a clock pulse. The other units see no change at all.
4. **Power gating (`mul_pwr_ctrl.v`).** After `IDLE` clocks without a multiply:
   - **Sleep:** clamp the outputs to 0 (`iso`), and one clock later open the switch.
   - **Wake:** close the switch, wait for `ack` (supply good), and only then remove the clamp. The waiting multiply is held off with `in_ready = 0`.
5. **No retention needed.** The island never sleeps with a multiply inside, so there is nothing in it worth saving.
6. **What is not gated.** The valid bits and the unit select are 4 flops. A clock gate has its own latch and AND gate on the clock, so gating so few flops doesn't pay.

`iso` and `pwr_en` are state bits taken straight from flops, so they can't glitch.

**Flags:** `{N, Z, C, V}`. For SUB, C = 1 means *no* borrow (the ARM convention). Only ADD and SUB set C and V; they are 0 for everything else.

## Two details that are easy to get wrong
**The acknowledge is late in both directions.** After the switch opens, `ack` stays high for a while. A controller that wakes at once sees that old `ack` and uses a multiplier without supply. So the controller must see `ack = 0` before it closes the switch again.

**The synchroniser for `ack` resets to 1, not 0.** A reset opens the switch, and 0 would claim "the old supply is gone" when nobody has checked. My first testbench missed this bug, because its resets were always followed by a few quiet clocks. I added very short resets with an immediate wake-up request, and now it is caught.

## Measured result
`make power` maps each variant to gates with Yosys, simulates the netlist with one unit of delay per gate (so glitches count), and adds up *toggles x load* for every net. All variants run the same instruction stream, and every result is compared with a Python model.

![switched capacitance](docs/power.png)

| Workload | Plain | + clock gating | + AND isolation | + operand banks | + power gating |
|---|---|---|---|---|---|
| Idle | 100 | 7.0 | 7.0 | 11.3 | 20.7 |
| Light, 20% busy | 100 | 91.8 | 15.6 | 11.7 | 12.8 |
| Integer mix, 3% multiplies | 100 | 99.1 | 16.1 | 11.0 | 11.3 |
| Add only | 100 | 99.1 | 9.5 | 9.3 | 9.5 |
| Equal mix | 100 | 98.9 | 43.4 | 29.6 | 30.3 |
| Multiply only | 100 | 98.2 | 88.7 | 88.5 | 90.0 |

What this teaches:
- **Clock gating helps only when registers are idle.** At full load every register loads anyway, so it saves about 1%. When idle it saves 93%.
- **Here, wasted computation is the big cost.** The multiplier takes about 80% of the activity in the plain ALU, even in the add-only run. Isolation removes that.
- **Separate banks beat AND gates** when operations are mixed (11 against 16). AND gates switch the inputs to 0 and back, and each change makes the unit work again. The price is 171 more flops.
- **Power gating costs a little dynamic power.** Its gain is in leakage, which this measurement can't show. The island holds about 82% of the cells.
- **Sleeping has a price in speed.** In the integer mix the run took 2,292 clocks instead of 2,001, because multiplies kept waiting for the supply. `IDLE=16` is too eager for that program.

**Limits of this measurement.** The unit is arbitrary: 1 per net, 1 per gate input and 2 per flop clock pin. There are no library cells, wires or voltages. With a clock pin load of 1 or 4 the numbers move a little but the ranking of the isolation styles stays the same (`synth/power.log`). The multiplier is the simple one that Yosys generates, and all results come from its one-unit delay model, so a real multiplier would have a different share. The instruction mixes are my own assumptions. A sign-off number needs a cell library, extracted wires and a power tool.

## Test plan
| Test | What it proves |
|---|---|
| T1 | Every operation with all pairs of 9 corner operands |
| T2, T3 | Random operations at full speed, then with gaps and back-pressure |
| T4 | Rare multiplies, only multiplies, and gaps of 1 to 59 clocks: sleep and wake in many phases |
| T5 | `sleep_en = 0` keeps the multiplier on |
| T6 | `scan_en = 1` makes every gated clock run |
| T7 | Reset during traffic, awake and asleep, and very short resets |
| T8 | W=4 and W=8 exhaustive |

These checks run all the time:
- **Results** against a bit-by-bit model that shares no code with the RTL.
- **Handshake** timing, exact to the clock. Only a multiply with `PG=1` may wait longer.
- **Clock pulses:** each gated clock pulses exactly when its bank must load, and each pulse is a full copy of the `clk` high phase.
- **Isolation:** the inputs of unused units don't move (or are 0 for `ISO=1`).
- **Power sequence:** the testbench sets the island's registers to X when the supply is off, so using it too early gives a wrong result.

The run went through 75,512 sleeps and 75,655 wake-ups. In 57,306 clock cycles a multiply was already waiting while the old supply was not yet reported gone.

### Why the power checks matter
`make bugs` runs 25 deliberate bugs (`sim/bugs.log`). 10 of them give **correct results in every test** and are caught only by the power checks. Examples: all banks load on every operation, or the multiplier never sleeps. A normal functional testbench would pass a "low-power" design that saves nothing.

### Equivalence proof
`make equiv` asks a SAT solver for any input sequence that makes the gated and the plain ALU differ. It finds none within 10 clock cycles after reset. This is a bounded proof for W=4 without power gating.

The script also breaks the RTL on purpose three times and requires the proof to fail. This is important: my first version passed on broken RTL too, because the design never left reset within the bound. It also can't see a bug in code that both variants share, since both sides then change together.

## Waveform
The multiplier has been idle for 16 clocks. `iso` rises first, then `pwr_en` falls and the supply (`rail_ok`) is gone. A multiply (op C) arrives and `in_ready` stays 0. `pwr_en` rises, then `rail_ok`, then `ack`. After the synchroniser delay `iso` falls and the multiply is accepted. The multiplier's clock (`g_pg.gclk`) gives a single pulse, and so does the result register's.

While `in_valid` is 0, `op` changes at random. No clock pulses, so nothing loads.

![waveform](docs/waveform.png)

## Run it
```bash
make sim      # about 2 minutes
make lint
make synth
make bugs     # about 10 minutes
make equiv    # about 1 minute
make power    # about 5 minutes, also draws docs/power.png
```

## On real silicon
- Replace `icg.v` with the library's clock-gating cell. Synthesis tools can also insert it from `if (en) q <= d;`.
- The power switch, clamps and supply rules are normally written in **UPF**, not in RTL. The tool then inserts the clamp cells, so the clamp line in `lp_alu.v` would go. An untested sketch:
```tcl
create_power_domain PD_MUL -elements {g_pg.u_isl}
create_power_switch  sw_mul -domain PD_MUL -output_supply_port {vout VDD_MUL} \
    -input_supply_port {vin VDD} -control_port {on mul_pwr_en} -on_state {ON vin {on}}
set_isolation iso_mul -domain PD_MUL -applies_to outputs -clamp_value 0 \
    -isolation_signal g_pg.iso -isolation_sense high
```
- Hold the multiplier on (`sleep_en = 0`) during scan test.
- The enable must arrive before the clock gate's latch closes. Static timing analysis checks this as **clock gating setup and hold**.

## Interview questions
1. **Why does a clock gate need a latch?** The enable changes while the clock is high. Without the latch, the AND gate would pass a glitch or cut a pulse short.
2. **Why a latch and not a flop?** A negative-edge flop also works, but the latch is smaller and gives the enable more time, because it is open for the whole low phase.
3. **Clock gating or enable mux?** Both keep the old value. With the mux, the clock pins still toggle every cycle and each flop needs a mux.
4. **When is clock gating not worth it?** For very small banks, or for registers that load almost every cycle. The gate itself uses clock power.
5. **What is operand isolation?** Keeping the inputs of an unused unit still, so that its logic doesn't toggle.
6. **Clock gating or power gating?** Clock gating saves dynamic power, keeps the state and works from one cycle to the next. Power gating also saves leakage, but it loses the state and needs time and energy to wake up.
7. **What is the order for power gating?** Down: stop the clock, isolate, (save state), switch off. Up: switch on, wait for a good supply, (reset or restore), remove isolation, start the clock.
8. **Why isolation cells?** The outputs of an unpowered block float. A floating input can turn on both transistors of the next gate and also spread unknown values.
9. **Where do isolation cells get their supply?** From the always-on supply, since they must work while the block is off.
10. **What is a retention flop?** A flop with a small always-on latch that keeps the value during sleep. It isn't needed here.
11. **How long must a block sleep to save energy?** Longer than *switching energy of one sleep/wake cycle / leakage power saved*. This is the break-even time.
12. **Why does a clock gate have a test enable?** During scan shift every flop needs a clock, whatever the functional enable says.
13. **How do you verify that clock gating saves power?** Function tests can't show it. Count the gated clock pulses, and check gating efficiency on real workloads.

## Extensions to try
Pipeline the multiplier, choose `IDLE` adaptively from past idle times, add a deep sleep with retention for the whole ALU, or run the power flow with an open cell library such as SkyWater 130 and compare the ratios.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
