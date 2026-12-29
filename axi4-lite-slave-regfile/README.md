# AXI4-Lite Slave Register File with Protocol Checker (Verilog)

A 16-register AXI4-Lite slave, the block that lets a processor configure almost any IP in an SoC. It comes with a reusable protocol checker and a testbench that drives all five channels independently.

| Item | Value |
|---|---|
| Bus | AXI4-Lite, 32-bit data, 8-bit address |
| Registers | 1 constant ID, 1 hardware status, 14 read/write with byte strobes |
| Errors | `SLVERR` for unmapped addresses and for writes to read-only registers |
| Throughput | 1 write and 1 read every 2 cycles, at the same time (measured) |
| Verification | 7 tests, **4147 checks, 0 errors, 0 protocol violations** |
| Bug injection | 4 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys) | 1658 generic cells, 529 flip-flops |

## Block diagram
```mermaid
flowchart LR
    AW[AW channel] --> AH[Address holding register]
    W[W channel] --> WH[Data + strobe holding register]
    AH --> C{Both held and B free?}
    WH --> C
    C -->|yes| DEC[Decode + byte strobes] --> RF[(Registers)]
    C --> B[B channel<br/>OKAY or SLVERR]
    AR[AR channel] --> RD[Decode + read mux] --> R[R channel]
    RF --> RD
    HW[hw_status] --> RD
    RF --> CT[ctrl_out]
```

## Register map
| Offset | Name | Access |
|---|---|---|
| 0x00 | ID (`0xC0DE0001`) | read only |
| 0x04 | STATUS (from hardware) | read only |
| 0x08 | R2, also drives `ctrl_out` | read/write |
| 0x0C to 0x3C | R3 to R15 | read/write |
| 0x40 to 0xFF | not mapped | `SLVERR` |

## The handshake
AXI-Lite has five channels: AW, W and B for writes, AR and R for reads. Each uses the same rule: **a transfer happens on a clock edge where VALID and READY are both high.** Two more rules matter most:

* Once VALID is high, it must stay high with the same payload until READY.
* A source must not wait for READY before raising VALID, or both sides can wait forever.

## How the design works
1. **Write address and data are independent.** The master may send either first, so each has its own holding register. READY drops while that register is full.
2. **Commit.** When both are held and the last response has been taken, the write happens and BVALID rises.
3. **Byte strobes.** `WSTRB[n]` allows byte lane `n` to change. This is how a CPU writes a single byte.
4. **Reads** use separate logic, so a read and a write can run in the same cycle.
5. **Registered outputs.** No path runs through the block from a bus input to a bus output, which is what AXI requires. The price is one transfer every two cycles. A skid buffer would give one per cycle.

## Test plan
| Test | What it proves |
|---|---|
| T1 | Reset values, ID and STATUS |
| T2 | AW before W, W before AW, and both together |
| T3 | All 16 byte-strobe patterns |
| T4 | Error responses, and that a rejected write changes nothing |
| T5 | 2000 random writes with 2000 random reads in parallel, random gaps on every channel |
| T6 | Reset between address and data leaves nothing behind |
| T7 | Throughput |

T5 also counts the order of arrival, and the test fails if any order was never seen. That is a simple form of **functional coverage**.

### Protocol checker
`tb/axil_checker.v` only watches the bus, so it can be attached to any AXI-Lite slave. It is plain Verilog so that Icarus can run it. In SystemVerilog, the same rules are short assertions:

```systemverilog
// Rule 1: VALID holds until READY, with a stable payload
assert property (@(posedge aclk) disable iff (!aresetn)
    bvalid && !bready |=> bvalid && $stable(bresp));
```

## Waveform
Three writes: address first, then data first, then both together with a slow BREADY.

![waveform](docs/waveform.png)

## Run it
```bash
make sim
make lint
make synth
```

## Interview questions
1. **Why five channels?** Address, data and response are separated so they can be buffered and pipelined on their own, and so reads and writes don't block each other.
2. **What happens if a slave waits for AW before accepting W?** It is legal for the slave, but a master that sends W first and waits will deadlock with a slave that insists on AW first *and* needs W to finish. Accepting both independently is safest.
3. **Can READY depend on VALID?** Yes. VALID must not depend on READY.
4. **AXI4-Lite or full AXI4?** Lite has no bursts, no IDs and only 32 or 64-bit data. Full AXI4 supports bursts of up to 256 beats, IDs and out-of-order responses.
5. **AXI-Lite or APB?** APB is simpler, not pipelined, and takes at least two cycles per transfer. AXI-Lite has independent read and write channels.
6. **SLVERR or DECERR?** SLVERR: the slave was reached but rejected the access. DECERR: the interconnect found no slave at that address.
7. **What is a skid buffer?** A one-entry buffer that lets READY be registered without losing throughput.

## Extensions to try
Add skid buffers for full throughput, write-1-to-clear interrupt registers, or connect this block to the UART or SPI project as its control interface.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
