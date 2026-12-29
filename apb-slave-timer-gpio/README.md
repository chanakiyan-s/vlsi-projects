# APB4 Slave with Timer/PWM and GPIO (Verilog)

A small peripheral of the kind found in every microcontroller. A CPU programs it over the APB bus to make delays, PWM signals and interrupts, and to control pins.

| Item | Value |
|---|---|
| Bus | APB4: `PREADY` wait states, `PSLVERR`, `PSTRB` byte strobes |
| Timer | 32-bit down counter, 16-bit prescaler, one-shot and periodic modes, PWM output |
| GPIO | 1 to 32 pins (`N`, default 16), atomic set/clear, edge or level interrupt per pin |
| Verification | 3 configurations, **89,796 transfers, 7,598,248 checks, 0 errors** |
| Bug injection | 9 deliberate bugs, all caught (`make bugs`) |
| Lint | Verilator `-Wall` with the `DECLFILENAME` and `UNUSEDSIGNAL` warnings turned off: clean |
| Synthesis (Yosys, N = 16) | 1774 generic cells, of which 280 are flip-flops |

## Block diagram
```mermaid
flowchart LR
    M[APB master<br/>CPU bridge] -->|PSEL PENABLE PADDR PWDATA PSTRB| IF[apb_slave_if<br/>phases, wait states, errors]
    IF -->|PREADY PRDATA PSLVERR| M
    IF --> DEC[Address decode<br/>one write strobe per register]
    DEC --> T[apb_timer]
    DEC --> G[apb_gpio]
    T --> MUX[Read mux] --> IF
    G --> MUX
    T --> TO[timer_pwm, timer_irq]
    PIN[gpio_in] --> S[2-FF sync] --> G
    G --> GO[gpio_out, gpio_oe, gpio_irq]
```

## Register map
| Address | Name | Access | Meaning |
|---|---|---|---|
| 0x000 | CTRL | RW | bit 0 `EN`, bit 1 `PERIODIC`, bit 2 interrupt enable |
| 0x004 | PRESCALE | RW | bits 15:0, divides the clock by `PRESCALE + 1` |
| 0x008 | LOAD | RW | start value of the counter |
| 0x00C | COMPARE | RW | PWM is high while `COUNT < COMPARE` |
| 0x010 | COUNT | RO | current count |
| 0x014 | STATUS | W1C | bit 0: timer expired |
| 0x100 | DIR | RW | 1 = output |
| 0x104 | OUT | RW | output value |
| 0x108 | IN | RO | pin values after the synchroniser |
| 0x10C / 0x110 | SET / CLR | WO | write 1 to set or clear bits of OUT; reads as 0 |
| 0x114 | IRQ_EN | RW | interrupt enable per pin |
| 0x118 | IRQ_TYPE | RW | 1 = edge, 0 = level |
| 0x11C | IRQ_POL | RW | 1 = rising or high, 0 = falling or low |
| 0x120 | IRQ_STAT | W1C | event seen on this pin |

RO = read only, WO = write only, W1C = write 1 to clear.

## How it works

### 1. An APB transfer
APB has no pipeline and no bursts. Every transfer has two phases:

1. **Setup**, one clock: `PSEL = 1`, `PENABLE = 0`. The address and data are placed on the bus.
2. **Access**, one clock or more: `PENABLE = 1`. The slave holds `PREADY` low if it needs more time. The transfer ends on the clock edge where `PREADY` is high.

So the fastest transfer takes 2 clocks. `apb_slave_if` turns this into a single `wr_en` pulse in the last cycle. If the pulse lasted for the whole access phase, a wait state would repeat the write.

### 2. Errors
`PSLVERR` is raised for an unmapped address, an address that is not a multiple of 4, or a write to a read-only register. The bad write changes nothing.

### 3. Timer
The prescaler makes one tick every `PRESCALE + 1` clocks, and each tick lowers `COUNT` by one. The timer expires on the tick after `COUNT` reaches 0, so:

**Period = (LOAD + 1) x (PRESCALE + 1) clocks**

Example: for a 1 ms interrupt at 50 MHz you need 50,000 clocks. `PRESCALE = 49` gives a 1 us tick and `LOAD = 999` counts 1000 of them.

PWM duty is `COMPARE / (LOAD + 1)`. `COMPARE = 0` gives 0% and `COMPARE = LOAD + 1` gives 100%.

New LOAD and PRESCALE values are used at the next reload, so software can change them without cutting a period short. COMPARE acts at once.

### 4. GPIO
Pins are not related to the clock, so each goes through two flops before use. A third flop keeps the previous value, which is how edges are found.

SET and CLR exist because `OUT = OUT | 1` in software is a read, a change and a write. If an interrupt routine changes another pin between the read and the write, its change is lost. A single write to SET can't be interrupted.

### 5. When hardware and software act in the same clock
This is the part most worth learning. The RTL must choose a winner:

| Collision | Winner | Why |
|---|---|---|
| Event sets a status bit while software clears it | The event | Otherwise an interrupt is lost for good |
| One-shot stops while software writes `EN = 1` | Software | It asked for a new run, so it gets one |

```verilog
// Safe:  clear first, then OR in the new event
irq_stat <= (irq_stat & ~clear) | event_now;
// Buggy: an event in the same clock as a clear disappears
irq_stat <= (irq_stat | event_now) & ~clear;
```

## Test plan
The testbench has a bus master, a protocol checker (`apb_checker.v`) and a reference model (`ref_model.v`). The model compares every output on every clock. It is written differently from the RTL: it schedules the clock number of the next tick instead of counting a prescaler down.

Everything below runs on three configurations: 16 pins with 0 wait states, 32 pins with 3, and 5 pins with 1.

| Test | What it proves |
|---|---|
| T1 | Reset values, every register bit, all 16 `PSTRB` patterns |
| T2 | All 4096 byte addresses give the right error response, with no side effects |
| T3 | PWM high time for 9 settings, including 0% and 100% |
| T4 | 40 random one-shot delays and 10 periodic interrupts, exact to the clock |
| T5 | A clear moved across the expiry, and a restart moved across the auto-stop, one clock at a time |
| T6 | SET and CLR; every pin in all 4 interrupt modes; 3 clocks from pin to interrupt |
| T7 | 20,000 random transfers with pins changing at random times, and resets in mid-transfer |

T3 and T4 count real clocks, so they would find a mistake even if the RTL and the model shared it.

### Results
```
*** TEST PASSED : 89796 transfers, 7598248 checks, 0 errors ***
```
Logs: [sim/sim.log](sim/sim.log), [sim/bugs.log](sim/bugs.log), [synth/yosys.log](synth/yosys.log).

| Bug planted in a copy | Errors reported |
|---|---|
| Write strobe ignores `PREADY` | 90,722 |
| No `PSLVERR` for a write to a read-only register | 3,762 |
| Unaligned addresses accepted | 161,546 |
| Software clear beats timer expiry | 207 |
| Restart lost when it meets the auto-stop | **13** |
| Expiry one count too early | 15,245 |
| Clear loses a GPIO event in the same clock | 480 |
| One-flop GPIO synchroniser | 1,305 |
| Byte strobes ignored by SET | 32,118 |

Look at the row with 13 errors out of 7.6 million checks. Same-clock bugs are rare, so random tests can easily miss them. T5 creates the collision on purpose, and the coverage counters in the log prove that it happened.

### Testbench mistakes found on the way
The first run failed, and all the causes were in the testbench:
- **Checks ran before the first reset**, when flops are correctly X.
- **The clock counter was updated on the same edge that other blocks read it.** The results were one too high or one too low, depending on which block ran first. Counting on the falling edge removed the race.
- **A hand-worked expected value went negative** after the one-shot stopped, but COUNT holds 0.

When a test fails, first find out which side is wrong. Don't change the RTL just to match the test.

## Waveform
The master writes LOAD = 3, COMPARE = 1 and CTRL = 7, and the count then repeats 3, 2, 1, 0. PWM is high for one clock in four. The write to 0x14 clears `timer_irq`, and the next expiry sets it again. The write to COUNT (0x10) at 266 ns gives `pslverr`, and the timer isn't disturbed. SET 0x0F then CLR 0x05 changes `gpio_out` from F to A.

![waveform](docs/waveform.png)

## Run it
```bash
make sim     # about 1 minute
make lint
make synth
make bugs    # about 6 minutes, runs the full test on 9 broken copies
```

## How software uses it
```c
TIMER->LOAD = 999;  TIMER->PRESCALE = 49;
TIMER->CTRL = 0x7;                       // enable, periodic, interrupt on

GPIO->IRQ_TYPE = 1 << 3;  GPIO->IRQ_POL = 1 << 3;   // pin 3, rising edge
GPIO->IRQ_STAT = ~0u;                    // clear old events first
GPIO->IRQ_EN   = 1 << 3;                 // enable last
```
Clear IRQ_STAT before you enable interrupts. The synchroniser resets to 0, so a pin that is already high looks like a rising edge just after reset.

## Interview questions
1. **What are the APB phases?** Setup (`PSEL` high, `PENABLE` low, one clock), then access (`PENABLE` high until `PREADY`). After it the bus goes idle, or straight to the next setup.
2. **Why use APB when there is AXI?** Timers, GPIO and UARTs need few accesses. APB has few signals and little logic, so it saves area and power. A bridge connects it to AXI or AHB.
3. **What is the best APB throughput?** One transfer every 2 clocks. At 100 MHz and 32 bits that is 200 MB/s.
4. **What did APB3 and APB4 add?** APB3 added `PREADY` and `PSLVERR`. APB4 added `PSTRB` and `PPROT`. This design doesn't have the optional `PPROT`.
5. **When does a write take effect?** On the edge where `PSEL`, `PENABLE` and `PREADY` are all high.
6. **Why write 1 to clear, and not write 0?** Software writes back the bits it handled and leaves the others alone. No read-modify-write is needed, so a new event on another bit is safe.
7. **An event and a clear arrive in the same clock. What should happen?** The bit stays set, because a repeated interrupt is better than a lost one.
8. **Edge or level interrupt?** An edge catches a short event once. A level stays active until the source is dealt with: here the status bit returns at once if you clear it too early.
9. **Can the GPIO miss a pulse?** Yes. A pulse shorter than one clock can fall between two sampling edges. Stretch it, or catch it with an asynchronous set flop.
10. **Is the 2-flop synchroniser safe for reading IN as a 16-bit number?** No. Each pin is safe alone, but pins that change together may appear in different clocks. Use a strobe or a handshake for buses.
11. **Why does the timer count down?** The end test is always "equal to 0", and a new LOAD can't be missed. An up counter compared with a limit can run past it if software lowers the limit.

## Extensions to try
Add input capture (store COUNT on a pin edge), a second PWM channel with dead time, a debounce filter for buttons, a watchdog mode that resets the chip, or connect it to an AXI4-Lite to APB bridge.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
