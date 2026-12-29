# I2C Master with Arbitration, Clock Stretching and Bus Recovery (Verilog)

An I2C master that is safe on a real, shared bus: it waits for slow slaves, backs off when another master wins, filters glitches, and can free a bus that a slave has locked up.

| Item | Value |
|---|---|
| Speeds tested | Standard, Fast and Fast-mode Plus: **99, 370 and 943 kHz** measured from a 50 MHz clock |
| Command size | One byte, with optional START and STOP |
| Verification | **7,855 checks, 0 errors**; 2,130 STARTs; every edge measured against the I2C timing table, 0 violations |
| Two-master test | 600 transfers, arbitration lost 142 times by A and 231 by B, no data lost |
| Bug injection | 14 deliberate bugs, all caught ([bugs.log](sim/bugs.log)) |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys) | 2,335 generic cells, 104 flip-flops |

## I2C in one minute
- Two wires, SCL (clock) and SDA (data). A resistor pulls each one high. Chips can only pull **low**. This is called *open drain*.
- **START**: SDA falls while SCL is high. **STOP**: SDA rises while SCL is high. At all other times SDA changes only while SCL is low.
- Bytes go most significant bit first. In a ninth clock the receiver answers: low = ACK, high = NACK.
- The first byte holds a 7-bit address and a direction bit (0 = write, 1 = read).

Because a wire is low if *anyone* pulls it low, a master must always look at what the wire really does, not at what it asked for. Most of this design follows from that one fact.

## Block diagram
```mermaid
flowchart LR
    HOST[Host logic] -->|"command: START, byte, STOP"| FSM[Command and<br/>SCL-cycle FSM]
    FSM -->|"status, read data"| HOST
    FSM --> SH[9-bit shift registers<br/>data + ACK]
    FSM -->|scl_pull, sda_pull| BUS((SCL / SDA))
    BUS --> F[2-FF sync +<br/>glitch filter x2]
    F -->|real line levels| FSM
    F --> MON[Bus monitor<br/>busy, free]
    MON -->|START allowed| FSM
```

| File | Job |
|---|---|
| `rtl/i2c_master.v` | Commands, bit timing, arbitration, recovery |
| `rtl/i2c_filter.v` | Synchroniser and glitch filter for one pin |
| `rtl/i2c_bus_monitor.v` | Tracks START and STOP from *any* master |
| `tb/i2c_slave_model.v` | 256-byte memory that reacts to bus edges only, with no clock |
| `tb/i2c_checker.v` | Measures the wires against the specification |
| `tb/od_wire.v` | Open-drain wire with a slow rising edge |

## How it works
1. **The host sends commands.** Reading one byte from pointer `0x10` of a memory at address `0x50` takes four:

   | Command | On the bus |
   |---|---|
   | START + write `0xA0` | START, address, write |
   | write `0x10` | pointer |
   | START + write `0xA1` | *repeated* START, address, read |
   | read + NACK + STOP | data, NACK, STOP |

2. **Between commands the master holds SCL low.** Nobody else can take the bus, and the host can take as long as it likes.
3. **Every SCL cycle has three phases.** `P_LOW` pulls SCL low and moves SDA a quarter of the way in. `P_RISE` releases SCL and *waits until the wire is really high*. `P_HIGH` counts the high time.
4. **`P_RISE` gives clock stretching for free.** If a slave holds SCL low because it needs time, the master just stays there. The `timeout` input limits the wait.
5. **Arbitration.** If the master sends 1 (releases SDA) but reads 0, another master is sending 0. It releases both lines at once and reports `ARB_LOST`. The winner notices nothing. This check must be off in slots where the *slave* may pull SDA low: the ACK of a write and the data of a read.
6. **Clock synchronisation.** `P_HIGH` also ends as soon as someone else pulls SCL low. With two masters, SCL then has the longest low time and the shortest high time.
7. **Waiting for the bus.** A new START needs a STOP from the previous owner, then the bus-free time.

| `rsp_status` | Meaning | Owns the bus afterwards? |
|---|---|---|
| 0 `OK` | Done | Yes, unless STOP was requested |
| 1 `NACK` | A written byte was refused. Send STOP or a repeated START | Yes, unless STOP was requested |
| 2 `ARB_LOST` | Another driver won. Start again from the beginning | No |
| 3 `TIMEOUT` | A line stayed low too long | No |
| 4 `CMD_ERR` | Useless command, e.g. a write without START | No change |
| 5 `STUCK` | Recovery failed after 9 clocks | No |

### Freeing a locked bus
Suppose the master is reset in the middle of a read while the slave is sending a 0. The slave now waits, for ever, for a clock edge with SDA held low. No START is possible, and resetting the master again does not help.

`cmd_recover` sends clock pulses (nine at most) until SDA goes high, then a START and a STOP to reset the slave's state. The START matters. If the slave was sending `0100…`, SDA is high for only one bit, and a plain STOP would run into the next 0.

## Choosing the timing
`t_low` and `t_high` are separate inputs for a good reason. At 400 kHz the period is 2.5 us, so a 50/50 clock has 1.25 us low. **The specification requires 1.3 us.** Splitting the period in half is a very common I2C bug.

| Mode | Spec: min. low / high | Used at 50 MHz: `t_low` / `t_high` | Measured speed |
|---|---|---|---|
| Standard | 4.7 / 4.0 us | 265 / 205 | 99 kHz |
| Fast | 1.3 / 0.6 us | 70 / 50 | 370 kHz |
| Fast-mode Plus | 0.5 / 0.26 us | 27 / 17 | 943 kHz |

Why 370 kHz and not 50 MHz / 120 = 417 kHz? The high time is counted from the moment the master *sees* SCL high. The rise time of the wire, the synchroniser and the filter add about 15 clocks to each period.

`t_low` is also used for the repeated-START setup and bus-free times, and `t_high` for START hold and STOP setup. In all three modes this meets the specification.

## Test plan
| Test | What it proves |
|---|---|
| T1 | Writes, reads, pointer wrap and current-address read in three speeds |
| T2 | Refused address, refusal at each data byte, five wrong commands that must stay off the bus, long pause between commands |
| T3 | A stretch in every SCL cycle; SCL stuck low gives a timeout of the right length |
| T4 | Arbitration lost in each of 8 data bits, the NACK, a repeated START and a STOP. START waits for another master, even when that master holds both lines high |
| T5 | Master reset at 19 different points. The slave was holding SDA low in 13 of them. All recovered, and the next read was correct |
| T6 | 19,938 glitches of 5 to 38 ns on the pins during 120 transfers |
| T7 | 640 random transfers in three speeds with random stretching and refusals |
| T8 | Identical writes from two masters merge without either noticing. Then 600 random transfers at the same time |

Data is checked against a separate copy of both memories, and the memories are compared in full at the end. The number of STARTs and STOPs is checked too, so an extra or missing one is found even if the data is right.

### What the bug injection showed
Three bugs were caught by the watchdog, not by a data check: the transfer never finished. One was *"last byte of a read is ACKed"*. The slave then keeps sending, holds SDA low, and the STOP cannot happen. A testbench without a timeout would hang there instead of failing.

### A surprise worth talking about
In the first version of T8, master A had `t_low` = 70 and master B had 90. The result was **zero** lost arbitrations. Nothing was broken: `t_low` is also the bus-free time, so A always started 20 clocks earlier, B saw the bus busy and waited. B got nothing until A had finished everything. I2C arbitration is *safe*, but it is not *fair*.

## Waveform
A one-byte read. SCL and SDA are the real wires; `a_sda` and `s0_sda` show who is pulling SDA low (1 = pulling). `seg` = 1 is the repeated START, where SDA falls while SCL is high. After that the slave drives SDA and sends `0x26`. In the ninth clock nobody pulls: that is the master's NACK.

![waveform](docs/waveform.png)

## Run it
```bash
make sim      # about 1 minute
make lint
make synth
make bugs     # 14 full simulations, about 12 minutes on 2 cores
```
On an FPGA, connect the pins like this, with external pull-up resistors:
```verilog
assign scl = scl_pull ? 1'b0 : 1'bz;
assign sda = sda_pull ? 1'b0 : 1'bz;
```

## Limits
- Master only. A chip that must also be addressed as a slave needs a slave block next to it.
- 10-bit addresses and High-speed mode are not supported or tested.
- Three quarters of `t_low` must be longer than the rise time plus about 6 clocks. The smallest values tested are 27 / 17.
- Simulated and synthesised with generic cells. Not tried on an FPGA.

## Interview questions
1. **Why does I2C need pull-up resistors?** Outputs are open drain, so nothing drives a line high. That is what lets many chips share a wire without a short circuit.
2. **How do you choose the resistor?** Small enough for the rise time (about 0.85 x R x C, at most 300 ns in Fast mode), large enough for the sink current of the outputs (3 mA at 0.4 V). For 3.3 V and 100 pF, that gives roughly 1 kΩ to 3.5 kΩ.
3. **What is clock stretching?** A slave holds SCL low to get more time. The master must read SCL back after releasing it.
4. **Why does arbitration lose no data?** The loser stops at the first bit that differs, and up to then both sent the same bits. The winner's bits were never changed.
5. **Who wins arbitration?** The master that sends the first 0 where the other sends a 1. A lower address beats a higher one.
6. **Why a repeated START instead of STOP and START?** The master keeps the bus, so no other master can change the memory's pointer between writing it and reading the data.
7. **Why must the master NACK the last byte it reads?** To tell the slave to stop sending and release SDA. Otherwise the slave may hold SDA low, and no STOP is possible.
8. **A board hangs after a reset in the middle of a read, and SDA stays low. Why, and what do you do?** The slave is still waiting for clocks. Send up to nine clock pulses, then a STOP.
9. **I2C or SPI?** I2C uses two wires for many devices and has an acknowledge, but it is slow and half duplex. SPI is faster and full duplex but needs a select wire per device.
10. **How do you tell a START from a data bit?** Data may change only while SCL is low. SDA falling while SCL is high is therefore always a START.

## Extensions to try
Add an APB register interface with a command FIFO and interrupt, add a slave mode, support 10-bit addresses, or write the checker's rules as SystemVerilog assertions.

## Reference
Timing values come from the NXP document UM10204, *I2C-bus specification and user manual*.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
