# SPI Master and Slave, All Four Modes (Verilog)

An SPI master and an SPI slave that support every CPOL/CPHA mode, a programmable clock, burst transfers and four chip selects.

| Item | Value |
|---|---|
| Modes | 0, 1, 2 and 3, selected at run time |
| Word size | Parameter `DW` (8 by default), MSB first |
| SCLK | `f_clk / (2 x (clk_div + 1))` |
| Fastest rate | Master alone: tested at `clk_div = 1`. Master with this slave: `clk_div >= 3` |
| Verification | 6 tests, **2136 word checks, 0 errors** |
| Bug injection | 4 deliberate bugs, all caught by the testbench |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys, both blocks) | 285 generic cells |

## Block diagram
```mermaid
flowchart LR
    H1[Host] --> TX[Master TX shift register]
    subgraph Master
      DIV[Clock divider] --> FSM[FSM + edge counter]
      FSM --> TX
      FSM --> RX[RX shift register]
    end
    FSM -->|SCLK, CS_N| SY[2-FF synchronisers]
    TX -->|MOSI| SY
    subgraph Slave
      SY --> ED[Edge detector] --> SH[RX and TX shift registers]
    end
    SH -->|MISO| RX
    SH --> H2[Host]
```

## The four modes
**CPOL** is the idle level of SCLK. **CPHA** picks which edge samples the data.

| Mode | CPOL | CPHA | Data sampled on | Data changed on |
|---|---|---|---|---|
| 0 | 0 | 0 | rising | falling |
| 1 | 0 | 1 | falling | rising |
| 2 | 1 | 0 | falling | rising |
| 3 | 1 | 1 | rising | falling |

You don't need four designs. Call the first edge of each clock pulse *leading* and the second *trailing*. Then CPHA=0 samples on leading edges, and CPHA=1 samples on trailing edges, whatever CPOL is.

## How the master works
1. In `IDLE`, a `start` pulse loads the word and pulls one chip select low.
2. `LEAD` waits half an SCLK period, so the slave has time to prepare.
3. `XFER` makes `2 x DW` edges. `edge_cnt[0]` says whether an edge is leading (0) or trailing (1), so `edge_cnt[0] == cpha` means "sample now". The other edges shift the next bit out.
4. With `burst = 1` it goes to `HOLD`: chip select stays low and the next word follows. Otherwise `TAIL` and `GAP` release chip select cleanly.

## How the slave works
The slave does **not** use SCLK as a clock. SCLK, CS_N and MOSI go through 2-flop synchronisers, and edges are found by comparing the current and previous values. The whole block stays in one clock domain, which keeps timing analysis simple.

The cost is speed. An SCLK edge takes three clocks to change MISO, so half an SCLK period must be at least **4 clocks** (`clk_div >= 3`). Running the testbench with `clk_div = 2` makes it fail, which confirms the limit. A slave clocked directly by SCLK is faster but needs clock-domain crossing.

**CPHA=0 detail:** the slave must drive its first bit *before* any clock edge, so it loads the word when CS_N falls. In CPHA=1 the first bit goes out on the first leading edge.

## Test plan (`tb/tb_spi.v`)
| Test | What it proves |
|---|---|
| T1 RTL master with RTL slave | 4 modes x 3 clock rates, full duplex |
| T2 RTL master with a model slave | The master is correct on its own |
| T3 Asynchronous model master with RTL slave | The slave is correct on its own, with an unrelated clock |
| T4 16-word bursts | One chip-select pulse, exactly 16 edges per word |
| T5 Word cut off after 5 bits | Partial data is dropped, the next word is correct |
| T6 Chip-select decode | Only the chosen line goes low |

T2 and T3 matter most. If a master and slave share the same misunderstanding, they still agree with each other in T1.

## Waveform
One mode-0 word. The master sends `24` while the slave sends `81`, and each ends up with the other's value. MOSI changes on falling edges, and MISO follows three clocks after them.

![waveform](docs/waveform.png)

## Run it
```bash
make sim
make lint
make synth
```

## Interview questions
1. **Explain CPOL and CPHA.** CPOL is the idle clock level. CPHA selects whether data is sampled on the first or second edge of each clock pulse.
2. **Why is SPI full duplex?** Master and slave are two shift registers in a ring. Each clock moves one bit out and one bit in.
3. **How does the master read if the slave only answers?** It sends dummy data, because only the master makes clocks.
4. **SPI or I2C?** SPI is faster and full duplex but needs a chip select per slave and has no ACK. I2C uses two wires, with addresses and ACK, but is slower.
5. **Why not clock the slave logic with SCLK?** You can, but it creates a second clock domain and a clock that stops. Oversampling avoids both at a lower maximum speed.
6. **What limits SCLK on a real board?** The round trip: the master's clock output, the trace, the slave's clock-to-out delay, the trace back and the master's setup time must fit in half a period.
7. **Can slaves share MISO?** Yes, if each one goes high-impedance when not selected. That is what `miso_oe` is for.

## Extensions to try
Dual and quad SPI, a FIFO on each side, an APB register interface, LSB-first mode, or a flash controller that sends real read commands.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
