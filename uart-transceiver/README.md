# UART Transceiver with FIFOs, Parity, 16× Oversampling and Noise Filtering (Verilog)

A complete UART IP of the kind found in every SoC and microcontroller: a fractional baud generator, a TX engine, a robust RX engine, and 16-deep TX/RX FIFOs. The testbench goes beyond a basic loopback check: it also tests error detection, ±3 % baud mismatch, and glitch rejection.

| Item | Value |
|---|---|
| Frame formats | 8 data bits, none/even/odd parity, 1 or 2 stop bits (8N1, 8E1, 8O2, …) |
| Baud generation | 24-bit phase-accumulator (fractional) divider, so any CLK/BAUD ratio works |
| RX robustness | 2-flop synchroniser, mid-bit start validation, **3-sample majority vote** per bit |
| Error flags | parity error, framing error, RX FIFO overrun (sticky) |
| Verification | 7 self-checking tests, **500 loopback bytes + 40 off-baud bytes, 0 errors** |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys) | ~1.1k generic cells, 295 FFs (most are the two 16×8 FIFOs) |

## Block diagram
```mermaid
flowchart LR
    H1[Host write] --> TXF[TX FIFO 16x8] --> TX[uart_tx FSM<br/>START-DATA-PAR-STOP] --> TXD((txd))
    RXD((rxd)) --> SYNC[2-FF sync] --> RX[uart_rx FSM<br/>16x oversample + majority vote] --> RXF[RX FIFO 16x8] --> H2[Host read]
    BG[Fractional baud gen<br/>tick16 = 16 x BAUD] --> TX
    BG --> RX
    RX --> ERR[parity / frame / overrun flags]
```

## Key design points
* **Why 16× oversampling?** The receiver has no clock from the transmitter. It detects the falling edge of the start bit, then samples each bit at ticks 7, 8 and 9 (the centre of the bit). That leaves ±7/16 of a bit of timing margin, enough for a few percent of baud mismatch.
* **Start-bit validation:** at tick 7 of the start bit, the line must still be low. Otherwise the low pulse was a glitch, and the RX returns to IDLE (test T7).
* **Majority vote:** a single noisy sample in the bit centre can't flip the bit.
* **Fractional divider:** 50 MHz / (16 × 115200) = 27.13 is not an integer. A plain counter would give −0.5 % error. The phase accumulator spreads the remainder, so the average error is under 0.01 %.
* **Early IDLE:** the RX goes idle in the middle of the stop bit. That way the next start edge is never missed, even when back-to-back frames arrive from a slightly faster transmitter.

## Test plan (`tb/tb_uart_top.v`)
| Test | What it proves |
|---|---|
| T1 8N1 loopback, 300 random bytes | basic datapath + FIFO back-pressure (scoreboard) |
| T2 8E1 / T3 8O2 loopback | parity generation/check, 2 stop bits |
| T4 bad stop bit | framing-error flag |
| T5 wrong parity bit | parity-error flag |
| T6 TB transmitter at +3 % and −3 % bit time | clock-tolerance margin |
| T7 1/4-bit low glitch | false-start rejection |

![waveform](docs/waveform.png)

## Run it
```bash
make sim     # -> sim/sim.log  (*** TEST PASSED ***)
make lint
make synth
```

## Interview questions this project prepares you for
1. **How does a UART receiver synchronise without a clock?** It uses the start-bit falling edge, plus oversampling to find the centre of each bit.
2. **What is the maximum baud mismatch allowed?** About ±4–5 % in theory for 8N1 (the error accumulates over 10 bits, and the sampling must stay inside the bit). In practice, design for under 2 %.
3. **Why a 2-flop synchroniser on rxd?** rxd is asynchronous to clk, so a flop can go metastable. The second flop gives it a full cycle to resolve.
4. **Framing error vs parity error vs overrun?** Wrong stop-bit level / parity mismatch / data arriving while the RX FIFO is full.
5. **UART vs SPI vs I2C?** Asynchronous 2-wire point-to-point / synchronous full-duplex master-slave with chip selects / synchronous 2-wire multi-master with addressing and ACK.
6. **How does a FIFO detect full vs empty?** Use (N+1)-bit pointers. Equal pointers mean empty; equal low bits with different MSBs means full.

## Possible extensions
APB/AXI4-Lite register interface, RTS/CTS hardware flow control, auto-baud detection, interrupt generation on FIFO thresholds.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
