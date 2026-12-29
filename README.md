# VLSI Projects

RTL design and verification projects in Verilog. Each folder stands alone: RTL, a self-checking testbench, a Makefile, a simulation log, and a README with the design explanation and interview questions.

| # | Project | Topic | Verification |
|---|---|---|---|
| 1 | [4x4 systolic array accelerator](systolic-array-matmul-accelerator) | AI hardware | 203 matrix multiplies against a reference model |
| 2 | [5-stage RISC-V RV32I CPU](riscv-rv32i-5stage-pipeline) | Processor design | 13 assembly test groups |
| 3 | [UART with FIFOs](uart-transceiver) | Communication protocol | 7 tests, including error injection and baud mismatch |

## Run a project

```bash
cd uart-transceiver
make sim      # Icarus Verilog
make lint     # Verilator
make synth    # Yosys
```

Planned work is in [ROADMAP.md](ROADMAP.md).
