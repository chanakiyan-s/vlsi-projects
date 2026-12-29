# RV32I 5-Stage Pipelined RISC-V CPU, with Forwarding and Hazard Detection

A from-scratch, synthesisable **RISC-V RV32I** processor with a classic 5-stage in-order pipeline (IF → ID → EX → MEM → WB). It includes a complete forwarding unit, load-use stall logic, branch flush, a small SoC wrapper, and a **Python assembler**, so no RISC-V GCC toolchain is needed.

| Item | Value |
|---|---|
| ISA | RV32I base integer (37 instructions; FENCE/ECALL run as NOP) |
| Pipeline | 5 stages, in-order, predict-not-taken |
| Hazards | EX/MEM→EX and MEM/WB→EX forwarding, regfile WB→ID bypass, 1-cycle load-use stall, 2-cycle taken-branch flush |
| Verification | Self-checking assembly program: **13 test groups PASS** (ALU, shifts, SLT, LUI/AUIPC, all loads/stores, load-use, 6 branch types, JAL/JALR calls with a stack, Fibonacci, shift-add multiply, bubble sort). A mutation test confirms failures are caught. |
| Performance | 692 instructions in 943 cycles, **CPI = 1.36** (37 load-use stalls, 106 branch/jump redirects) |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys, core only) | ~7.1k generic cells, ~1.5k flip-flops (most of them are the 31×32 register file) |

## Pipeline block diagram

```mermaid
flowchart LR
    PC[PC] --> IF[IF<br/>imem]
    IF --> R1[[IF/ID]]
    R1 --> ID[ID<br/>decoder + regfile + imm]
    ID --> R2[[ID/EX]]
    R2 --> EX[EX<br/>ALU + branch unit]
    EX --> R3[[EX/MEM]]
    R3 --> MEM[MEM<br/>dmem]
    MEM --> R4[[MEM/WB]]
    R4 --> WB[WB mux]
    WB -.regfile write.-> ID
    R3 -.forward.-> EX
    R4 -.forward.-> EX
    HZ{{Hazard unit<br/>load-use}} -.stall.-> PC
    HZ -.bubble.-> R2
    EX -.redirect / flush.-> PC
```

## Hazard handling, explained
| Hazard | Example | Solution in this core |
|---|---|---|
| RAW, distance 1 | `add t2,t0,t1` → `sub t3,t2,t0` | forward from **EX/MEM** |
| RAW, distance 2 | `add t2..` → `x` → `add ..,t2` | forward from **MEM/WB** |
| RAW, distance 3 | write and read in the same cycle | register-file internal bypass |
| Load-use | `lw t1,0(s0)` → `addi t1,t1,1` | hazard unit stalls PC + IF/ID 1 cycle and injects a bubble, then forwards from MEM/WB |
| Control | taken `beq`, `jal`, `jalr` | resolved in EX; IF/ID and ID/EX are flushed (2-cycle penalty) |

## Waveform
JAL redirect around 665 ns (the 2 flushed slots appear as `idex_valid = 0`), then a load-use stall around 765 ns (`pc` holds at 0x124 while a bubble enters EX):

![waveform](docs/waveform.png)

## Files
```
rtl/rv_defs.vh      opcode / ALU encodings
rtl/decoder.v       main decoder + immediate generator
rtl/alu.v           ALU
rtl/regfile.v       32x32 register file with bypass
rtl/riscv_core.v    the 5-stage pipeline, forwarding + hazard unit
rtl/memories.v      instruction ROM ($readmemh) + byte-addressable data RAM
rtl/riscv_soc.v     core + memories
sw/rvasm.py         two-pass RV32I assembler (labels, ABI names, pseudo-ops)
sw/test.S           self-checking test program  -> sw/program.hex / program.lst
tb/tb_riscv_soc.v   testbench: watches TOHOST (0x400), prints CPI/stalls
```

## Run it
```bash
make sim      # assemble + simulate        -> sim/sim.log
make trace    # cycle-by-cycle pipeline trace (first 80 cycles)
make lint     # Verilator
make synth    # Yosys                      -> synth/yosys.log
```
**Write your own program:** edit `sw/test.S`, run `make sim`, and store `1` to address `0x400` to signal PASS.

## Interview questions this project prepares you for
1. **Why pipeline a CPU?** Throughput: ideally 1 instruction per cycle, and each stage is shorter, so Fmax goes up. Latency per instruction does not improve.
2. **The three hazard types?** Structural (separate I and D memories avoid them here), data (forwarding plus a stall), and control (flush, or prediction).
3. **Why can't forwarding fix load-use?** Load data only exists at the end of MEM, but the dependent instruction needs it at the start of EX in the same cycle. So 1 bubble is unavoidable.
4. **What's the branch penalty, and how do you reduce it?** 2 cycles here. To reduce it: resolve branches in ID, add a BTB plus a 2-bit predictor, or (in older ISAs) use delay slots.
5. **Why does x0 need special care in forwarding?** Writes to x0 must never be forwarded. Every forwarding comparison checks `rd != 0`.
6. **How do you compute CPI from the simulation?** cycles / retired instructions. The extra over 1.0 here comes from stalls plus flushes.
7. **How is RV32I's immediate encoding designed?** The sign bit is always instr[31], and the bit positions are shared across formats to keep the decode muxes small.

## Possible extensions
- Branch predictor (BHT + BTB) and a measured CPI improvement
- M-extension (MUL/DIV) as a multi-cycle EX unit
- CSRs plus ECALL/trap handling, then run the official `riscv-tests`
- AXI4-Lite / Wishbone memory interface and an instruction cache
- FPGA demo on a Basys-3 with UART output

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
