# Mini SoC: RISC-V with UART, timer, GPIO and interrupts (Verilog)

A complete small microcontroller. A 5-stage RISC-V core runs C programs from RAM, talks to its peripherals over AHB-Lite and APB, reacts to interrupts, sleeps when there is nothing to do, and can load a new program over the UART. This project joins several earlier ones into one chip: the CPU, the AHB to APB bridge, the UART, the timer and GPIO block, and the interrupt controller. The hard part of an SoC is not the blocks but what happens between them, and that is what this README explains.

| Item | Value |
|---|---|
| Core | RV32I + Zicsr + Zifencei, machine mode, 5 stages, precise traps, WFI |
| Memory | 1 KB boot ROM, 16 KB RAM, both without wait states |
| Buses | AHB-Lite for data, APB4 for peripherals, a separate fetch port |
| Peripherals | UART with FIFOs, 32-bit timer with PWM, 16 GPIO pins, PLIC with 3 sources |
| Verification | reference model follows every instruction: **1,249,193 instructions, 11,381,729 checks, 0 errors** |
| Second opinion | 83,562 instructions replayed with Unicorn (the emulator based on QEMU), 0 differences |
| Bug injection | 44 deliberate bugs, all caught |
| Benchmark | 1.378 clocks per instruction over 5 C programs, results equal to the PC |
| Lint | Verilator `-Wall` with the `DECLFILENAME` and `UNUSEDSIGNAL` warnings turned off: clean |
| Synthesis (Yosys) | 13,935 generic cells, of which 2,579 are flip-flops, plus the two memories |
| FPGA estimate (Yosys, Xilinx 7 series) | about 3,000 LUTs, 1,363 flip-flops, 4 block RAMs. Not run on a board, no timing result |

## Block diagram
```mermaid
flowchart LR
    subgraph CPU[rv32_core]
        IF --> ID --> EX --> MEM --> WB
        CSR[CSRs, traps] --- EX
    end
    ROM[Boot ROM<br/>1 KB, 2 ports] -->|fetch| IF
    RAM[RAM 16 KB, 2 ports<br/>+ write buffer] -->|fetch| IF
    EX -->|address phase| FAB[AHB-Lite fabric<br/>decoder, default slave]
    FAB -->|data phase| MEM
    FAB <--> ROM
    FAB <--> RAM
    FAB <--> BR[AHB to APB<br/>bridge]
    BR <--> UART
    BR <--> TG[Timer, PWM<br/>GPIO]
    BR <--> PLIC
    UART -->|irq 1| PLIC
    TG -->|GPIO, irq 2| PLIC
    PIN[ext_irq pin] -->|irq 3| PLIC
    PLIC -->|external interrupt| CSR
    TG -->|timer interrupt| CSR
```

| Folder | Content |
|---|---|
| `rtl/mini_soc.v` | top level: connects everything |
| `rtl/core/` | `rv32_core.v` (pipeline), `csr_file.v` (CSRs, traps, counters), `decoder.v`, `alu.v`, `regfile.v` |
| `rtl/bus/` | fabric, RAM with write buffer, two-port memory, bridge, reset synchroniser |
| `rtl/periph/` | UART, timer and GPIO, PLIC |
| `fw/` | boot ROM, demo console, benchmark and test programs, with their hex files |
| `tb/` | reference model, monitor, bus checkers, the two testbenches |

New in this project: the pipeline control with traps and interrupts, the CSRs, the strict decoder, the fabric, the RAM, the UART registers, all firmware and the testbenches. Reused from my other projects: ALU, register file, bridge, timer and GPIO, PLIC, UART transmitter, receiver and FIFO.

## Memory map

| Address | Device |
|---|---|
| `0x0000_0000` | boot ROM. The core starts here. Writing gives a bus error |
| `0x0C00_0000` | PLIC: priorities `+4*i`, pending `+0x1000`, enable `+0x2000`, threshold `+0x20_0000`, claim and complete `+0x20_0004` |
| `0x2000_0000` | RAM |
| `0x4000_0000` | UART: `DATA` 0, `STATUS` 4, `CTRL` 8, `BAUD` C |
| `0x4000_1000` | timer: `CTRL` 0, `PRESCALE` 4, `LOAD` 8, `COMPARE` C, `COUNT` 10, `STATUS` 14 |
| `0x4000_1100` | GPIO: `DIR` 0, `OUT` 4, `IN` 8, `SET` C, `CLR` 10, `IRQ_EN` 14, `IRQ_TYPE` 18, `IRQ_POL` 1C, `IRQ_STAT` 20 |
| everything else | bus error: the core takes a load or store access fault |

`fw/soc.h` has all registers for C.

## How it works, step by step

### 1. The AHB-Lite bus fits the pipeline
AHB-Lite is a pipelined bus: the address goes out in one clock and the data follows in the next. The pipeline has the same shape, so the **address phase is in EX and the data phase is in MEM**. A load from RAM needs no extra clock. If a slave is slow, it holds `HREADY` low and the whole pipeline stands still (`go = 0`). A peripheral access takes a few clocks, because it passes through the bridge.

### 2. The RAM and its write buffer
A block RAM port can read or write in one clock, not both. AHB makes this a problem:

| Clock | Store | Load behind it | RAM port |
|---|---|---|---|
| 1 | address | | |
| 2 | **data** | **address** | both want the port |
| 3 | | data | |

The easy answer is a wait state. Here the store data goes into a one-entry buffer, the load gets the port, and the buffer is written in the next clock in which no load address is on the bus. If the load reads the same word, it takes the bytes from the buffer.

One entry is enough: a second store must first send its own address, and in that clock the port is free, so the buffer empties itself.

**Is it worth it?** In the random programs the buffer was used 3,258 times. In the five benchmark programs it was used 0 times, because the compiler never put a load directly behind a store there. The console used it 89 times. So for this software a plain wait state would be almost as good. It is a good example of an optimisation that you should measure before you build it.

### 3. Precise traps
Precise means: everything before the faulting instruction has happened, and nothing behind it has.

* Illegal instructions, misaligned addresses, `ECALL` and fetch faults are all known in EX. Older instructions have passed EX already, younger ones are in IF and ID and get flushed.
* **A bus error comes later, in MEM.** By then the next instruction is in EX and may already have a store address on the bus. AHB-Lite is prepared for this: an ERROR response takes two clocks. In the first one the core learns about the error, in the second one it sets `HTRANS` to IDLE, and the next transfer is cancelled before any slave accepts it.

### 4. Interrupts
The core decides when an instruction moves from ID to EX. The instruction is then **marked**, and in EX it traps instead of executing.

Why not simply decide in EX? The instruction there may be a store whose address phase is waiting for `HREADY`. AHB does not allow the master to take back an address during a wait state. With the mark, an instruction either puts its address on the bus or it doesn't, and never changes its mind.

A second trap for the designer: if the instruction in EX writes `mstatus` or `mie`, the decision in ID would use the old value. ID waits one clock in this case (`csr_wait`).

### 5. A bug found while writing the firmware
In the first version, ID didn't wait. It simply did not interrupt an instruction directly behind a CSR instruction. All 1,000 random programs passed. Then I wrote the main loop of the console:

```c
irq_off();
while (head == tail) { wfi(); irq_on(); irq_off(); }   // let the handler run here
```
`irq_on` and `irq_off` are two CSR instructions in a row. The interrupt could never come between them, so the program would sleep for ever. The specification is clear: after a write to `mstatus`, the interrupt condition must be evaluated **immediately**. The design was wrong, and my reference model was too patient, because it only demanded an interrupt "within a few instructions". Now the model has the exact rule: no instruction may execute if an enabled interrupt was pending when it entered EX.

**Lesson: a loose check hides bugs. If the specification gives an exact rule, check the exact rule.**

### 6. WFI
`WFI` waits in EX until an interrupt that is enabled in `mie` is pending. It wakes up **even if `mstatus.MIE` is 0**. That makes the loop above safe: check the condition with interrupts off, sleep, then let the handler run. If you check with interrupts on, a byte can arrive between the check and `WFI`, and you sleep although there is work to do. In the console test the core slept 77 % of the time.

### 7. FENCE.I
The boot loader writes a program into RAM and then jumps to it. The fetch side may already hold old words from there. `FENCE.I` throws away everything behind it and fetches again. It also waits until no load or store is in MEM, for two reasons: a store must reach the RAM first, and even a load can keep an older store waiting in the write buffer. The second reason is easy to forget, and one of the injected bugs is exactly this.

### 8. Boot
The ROM looks at GPIO 15. If it is low, the program in RAM starts. If it is high, the ROM sends `B` and waits for the length, the program and a CRC-32. A wrong length or CRC is answered with `E` and nothing is started. The boot code uses only registers, no stack, because the program may fill the whole RAM.

### 9. Two kinds of interrupt
The timer has its own input into the core (cause 7), so its handler needs no claim. The UART, the GPIO and the pin share the external interrupt (cause 11). The handler asks the PLIC which one it was (claim), serves it, and reports back (complete).

## The demo console
`make console` loads `fw/console.c` over the UART and types commands:

```
> l a5              ->  ok              LEDs on GPIO 7..0
> r 40001104        ->  000000a5        read any address
> w 20003000 cafe1234 -> ok
> r 30000000        ->  bus error       nothing there: trap, and the program goes on
> b                 ->  0003 0004       button edges, edges of ext_irq
> t                 ->  00000025        timer ticks (hex)
```

## Measured results

| Program | Clocks | Instructions | CPI |
|---|---|---|---|
| sort (loads, stores, branches) | 35,948 | 27,990 | 1.284 |
| crc32 (shifts, xor) | 39,441 | 31,243 | 1.262 |
| matmul (multiply in software) | 110,211 | 76,495 | 1.441 |
| strings (bytes) | 35,820 | 28,460 | 1.259 |
| collatz (short loops) | 90,963 | 62,523 | 1.455 |
| **all** | **312,383** | **226,711** | **1.378** |

About 96 % of the lost clocks are taken jumps and branches, 2 clocks each, because fetches and RAM accesses never wait. A branch predictor is the first thing to add, then the M extension.

* Interrupt latency out of WFI: 2 clocks from the line to the trap. In the random programs up to 7, because a bus access has to finish first.
* The timer interrupt was exact: 20 periods of 700 clocks took 14,000 clocks, measured by the software with `mcycle`.

Size of each block, synthesised alone (`make paths`):

| Block | Cells | Flip-flops |
|---|---|---|
| Core | 9,674 | 1,688 |
| Timer and GPIO | 1,781 | 280 |
| UART | 1,259 | 378 |
| AHB to APB bridge | 616 | 155 |
| PLIC | 369 | 31 |
| Fabric | 237 | 5 |
| RAM controller | 191 | 54 |

**Known weak point: the longest path.** It has 113 generic gates: forwarding from WB, adder (`haddr`), then "is the address misaligned?", then trap, then the next fetch address, all in one clock. The function is correct, but the clock frequency would be low. See the extensions.

## Waveform
A store to an address without a device (`30000000`), directly followed by a store that must not happen (`20002000`):

![waveform](docs/waveform.png)

* 13,930 ns: the first store is in EX, its address is on the bus.
* 13,950 ns: `hready` = 0, `hresp` = 1, the first clock of the ERROR. The second store is in EX and its address phase waits (`htrans` = 2).
* 13,970 ns: the second clock of the ERROR. `mem_fault` is high, `htrans` goes to 0, so the second store is cancelled. The fetch address changes to the trap handler (`200007C8`).
* 13,990 ns: `mcause` = 7 (store access fault), `mtval` = `30000000`.
* The values on `haddr` later on are only ALU results. They mean nothing while `htrans` is 0.

## Test plan

### The reference model runs next to the core
`tb/rv32_model.v` is a RISC-V machine without a pipeline: one call, one instruction. `core_monitor.v` watches the real core. Whenever an instruction finishes or a trap is taken, the model does the same, and everything is compared: PC, instruction word, register write, bus address, direction, size and data, `mepc`, `mcause`, `mtval`. It also checks that there is no bus access and no register write that belongs to no instruction.

A model can't know two things: what a peripheral answers, and when an interrupt line rises. The answer is taken from the bus. For interrupts, the model checks that the core took exactly the right one at exactly the right instruction.

| Test | What it proves |
|---|---|
| Core alone, 1,000 random programs | Random wait states (up to 9), random interrupts, bus errors, self-changing code, garbage on `HRDATA` until the data is valid. 30 of 30 coverage goals |
| ISA test (`fw/isa.S`) | Every trap, CSR rules, counters, FENCE.I, WFI and vectored mode, with expected values written by hand |
| Peripheral test (`fw/periph.c`) | GPIO, exact timer period, PWM, UART loopback, parity, overrun, interrupt priority, threshold, nested interrupts, bus errors |
| Benchmark (`fw/bench.c`) | Same results as the same C code on the PC |
| Boot and console | Three bad images refused, a good one loaded, then commands with interrupts and sleep |
| SoC, 300 random programs | Real bus, real RAM with its buffer, real peripherals. RAM compared at the end of each |
| Bus checkers | AHB-Lite and APB rules in every clock of every test |

The testbench also measures from outside: the PWM period and high time, and the bit time at 115,200 baud.

Registers start with random values, like in a real chip. A program that reads a register before writing it would be noticed.

### A second opinion
The model and the design have the same author, so both could contain the same misunderstanding. `make unicorn` gives the executed instructions of 200 more random programs to Unicorn and compares results and jump targets. CSR instructions and peripheral loads are not given to it, only copied from the trace, so for those the hand-written ISA test is the independent check.

### What is not covered
No official RISC-V compliance suite was run, there is no gate-level simulation, and the design has not been on an FPGA board.

## Run it
```bash
make sim       # all tests, about 5 minutes
make quick     # ISA and peripheral test, a few seconds
make console   # boot over the UART and the demo session
make lint
make synth     # generic gates
make fpga      # resources in a Xilinx 7-series FPGA
make bugs      # 44 planted bugs, about half an hour
make unicorn   # needs: pip install unicorn
make fw        # compile the firmware again, needs gcc-riscv64-unknown-elf
```
The results are in `sim/sim.log`, `sim/bugs.log`, `sim/unicorn.log`, `synth/yosys.log`, `synth/fpga.log` and `synth/paths.log`.

## Interview questions
1. **Why AHB for the memory and APB for the peripherals?** AHB is pipelined and fast, but every slave must handle overlapping phases. APB needs at least two clocks and very little logic. Slow devices don't need speed, so they get the simple bus.
2. **What happens in the pipeline when a slave inserts wait states?** `HREADY` is low, and all stages keep their contents. WB must stop too, because the instruction in EX may be forwarding from it.
3. **What is a precise trap, and why is a bus error harder than an illegal instruction?** All older instructions are complete, no younger one has an effect. The illegal instruction is known in EX. The bus error comes in MEM, when the next instruction has already started its bus access.
4. **Why does the AHB ERROR response take two cycles?** Because of the pipelined address phase. The master needs one clock to cancel the transfer that follows.
5. **When may a core take an interrupt?** Between two instructions, at a point where nothing has to be undone. Here that is the step from ID to EX.
6. **What does the hardware do on trap entry, and what does the software do?** Hardware: `mepc`, `mcause`, `mtval`, `MPIE = MIE`, `MIE = 0`, jump to `mtvec`. Software: save registers, serve the cause, restore, `MRET`.
7. **How do nested interrupts work on this chip?** The handler saves `mepc`, raises the PLIC threshold to its own priority, and sets `MIE`. Before the end it clears `MIE` and restores both.
8. **Why does WFI wake up when interrupts are globally disabled?** So that software can check a condition and go to sleep without a race.
9. **What is FENCE.I for?** It makes new code visible to the fetch side after a store. Boot loaders, debuggers and JIT compilers need it.
10. **How do you connect a synchronous RAM to AHB-Lite without wait states?** Delay the write in a buffer, give the port to the read, and forward from the buffer.
11. **What happens if software reads an address where nothing is?** The default slave answers ERROR and the core traps. Without a default slave, `HREADY` might never come and the chip would hang.
12. **Why is reset released through a synchroniser?** If it ends close to a clock edge, some flip-flops leave reset one clock before others. Asserting it needs no clock.
13. **How do you verify a CPU?** Random programs next to a reference model, compared after every instruction, plus directed tests, coverage goals and an independent model. Comparing only the final state makes a bug hard to find, and it may be overwritten.
14. **How do you know that your testbench is good?** Plant bugs and see if they are found (`make bugs`).

The cancel rule as SVA, to practise:
```systemverilog
// in the second clock of an ERROR the master must not start a transfer
assert property (@(posedge clk) disable iff (!rst_n)
    hresp && !hready |=> htrans == 2'b00);
```
(AHB-Lite allows the master to continue. This core always cancels.)

## Extensions to try
* Shorten the longest path: detect misaligned addresses one stage later, in MEM, where bus errors are handled anyway. Then `haddr` no longer reaches the fetch address through the trap logic. Measure with `make paths`.
* Add the multiplier and divider from the M extension project. Its `md_wait` fits into `ex_wait`, and a bus error must use its `flush` input.
* Add the branch predictor from the predictor project and measure the CPI again.
* Connect the DMA engine as a second AHB master. Now you need an arbiter.
* Use `sleeping` for clock gating of the core. Which flip-flops must keep their clock?
* Put it on an FPGA board: 50 MHz clock, a USB-UART, and load programs with a short Python script.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
