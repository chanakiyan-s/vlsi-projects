# VLSI Projects

RTL design and verification projects in Verilog. Each folder stands alone: RTL, a self-checking testbench, a Makefile, a simulation log, and a README with the design explanation and interview questions.

| # | Project | Topic | Verification |
|---|---|---|---|
| 1 | [4x4 systolic array accelerator](systolic-array-matmul-accelerator) | AI hardware | 203 matrix multiplies against a reference model |
| 2 | [5-stage RISC-V RV32I CPU](riscv-rv32i-5stage-pipeline) | Processor design | 13 assembly test groups |
| 3 | [UART with FIFOs](uart-transceiver) | Communication protocol | 7 tests, including error injection and baud mismatch |
| 4 | [SPI master and slave](spi-master-slave-all-modes) | Communication protocol | 2136 word checks across all 4 modes, 4 injected bugs caught |
| 5 | [AXI4-Lite slave with protocol checker](axi4-lite-slave-regfile) | SoC bus | 4147 checks, 0 protocol violations, 4 injected bugs caught |
| 6 | [Asynchronous FIFO](async-fifo-cdc) | Clock-domain crossing | 36,116 words over 6 clock ratios with 34,995 injected synchroniser delays |
| 7 | [APB timer/PWM and GPIO](apb-slave-timer-gpio) | SoC peripheral | 89,796 transfers over 3 configurations, exact clock timing, 9 injected bugs caught |
| 8 | [I2C master](i2c-master) | Communication protocol | 7,855 checks in 3 speeds, two-master arbitration, 0 timing violations, 14 injected bugs caught |
| 9 | [Set-associative cache controller](set-associative-cache-controller) | Memory hierarchy | 739,590 checks over 7 configurations, exact hit, miss and eviction order, 18 injected bugs caught |
| 10 | [Round-robin arbiters with SVA and formal proof](round-robin-arbiter-sva) | Arbitration, assertions, formal | 2,697,255 checks over 21 configurations, bound SVA checker, 11 unbounded formal proofs, 16 injected bugs caught |
| 11 | [AES-128 core with ECB, CBC and CTR](aes128-crypto-core) | Cryptography hardware | 479,396 checks over 4 configurations, NIST vectors, 9,391 blocks matched with OpenSSL, 20 injected bugs caught |
| 12 | [CORDIC sine and cosine generator](cordic-sin-cos) | Fixed-point arithmetic, DSP | 5,270,310 checks over 9 test setups, all 65,536 angles within 0.81 LSB, bit-exact with a Python model, 18 injected bugs caught |
| 13 | [FIR filter in four architectures](pipelined-fir-filter) | DSP, pipelining, fixed-point | 2,829,756 checks over 16 configurations, 61,137 results matched with numpy, measured frequency response, 23 injected bugs caught |
| 14 | [IEEE 754 floating-point adder](ieee754-fp-adder) | Floating-point arithmetic, formal | 7,643,120 checks over 14 configurations, 400 million results matched with a real FPU, float16 formally proved for all inputs, 24 injected bugs caught |
| 15 | [Streaming Sobel edge detector](sobel-edge-detector) | Image processing, video streaming | 361,419 checks over 5 configurations, 715,362 pixels matched with OpenCV, all 4,165,681 gradient pairs checked, 30 injected bugs caught |
| 16 | [Branch predictor with BTB and return stack](branch-predictor-bht-btb) | Processor design, branch prediction | 5,657,125 checks over 8 configurations, 4,482,376 CPU instructions matched with a simulator, CPI 1.547 to 1.138, 31 injected bugs caught |
| 17 | [SDRAM controller with bank look-ahead](sdram-controller) | Memory controller | 1,013,800 checks over 12 configurations, chip model with 20 timing rules, 99% bus use in sequential traffic, 28 injected bugs caught |
| 18 | [Booth-Wallace multiplier](booth-wallace-multiplier) | Computer arithmetic, formal | 1,909,048 checks over 72 configurations, widths 4 to 64, 40 million results matched with a real CPU, six architectures compared, 24 injected bugs caught |
| 19 | [CNN convolution engine](cnn-convolution-engine) | AI hardware, INT8 inference | 9,630,204 checks over 6 configurations, 1,198,845 outputs matched with ONNX Runtime, 99% of 400 digits recognised on the RTL, 37 injected bugs caught |
| 20 | [Low-power ALU with clock and power gating](low-power-clock-gated-alu) | Low-power design | 31,833,740 checks over 11 configurations, gated clock pulses and power sequence checked, bounded SAT equivalence proof, switching activity down to 11% in an instruction mix, 25 injected bugs caught |
| 21 | [Scan chains and logic BIST](dft-scan-chain-lfsr-misr-bist) | Design for test (DFT), fault simulation, ATPG | 953,719 checks, all 2,534 stuck-at faults simulated in the full chip, 1,402 of 1,408 collapsed faults detected and 6 proved untestable, formal equivalence, 29 injected bugs caught |
| 22 | [Network-on-chip router and mesh](network-on-chip-router) | On-chip networks, flow control | 16,606,520 checks over 16 configurations, 10 million packets measured on an 8x8 mesh, a routing deadlock shown and fixed, 24 injected bugs caught |
| 23 | [AXI Stream DMA engine](axi-stream-dma-engine) | SoC bus, data movement, formal | 38,135,586 checks over 8 configurations, 2,400 transfers matched with cocotbext-axi, buffer safety formally proved, 34 injected bugs caught |
| 24 | [UVM-style FIFO verification](uvm-style-fifo-verification) | Verification methodology, UVM concepts, functional coverage | 74,040,250 checks in 810 runs over 6 configurations, own mini-UVM class library, scoreboard, cycle-accurate model and SVA compared, 100% functional and RTL code coverage, 26 injected bugs caught |
| 25 | [cocotb verification suite: IPv4 packet filter](cocotb-verification-suite) | Python verification (cocotb), AXI4-Stream, networking | 1,956,210 checks over 7 configurations, 10,799 packets matched with tcpdump, reusable drivers, register model and coverage, 40 injected bugs caught |
| 26 | [SHA-256 and SHA-224 hash engine](sha256-core) | Cryptography hardware, critical-path optimisation | 50,867,161 checks over 12 configurations, 79,400 digests matched with hashlib, exact clock counts, carry-save and unrolling compared, 28 injected bugs caught |
| 27 | [SECDED ECC memory: Hamming and Hsiao codes](hamming-secded-ecc-memory) | Memory reliability, error correction, formal | 2,163,608 checks over 19 codes and 12 memory configurations, every single and double error tested and formally proved, scrubbing and triple errors measured, 29 injected bugs caught |
| 28 | [VGA controller with patterns, text and video input](vga-controller-pattern-generator) | Display timing, video streaming, formal | 55,959,334 clocks compared in 6 configurations, 7 monitor modes matched with edid-decode, 71.8 million pixels matched with numpy, timing formally proved for all legal settings, 37 injected bugs caught |
| 29 | [Gigabit Ethernet MAC with CRC-32 and flow control](ethernet-mac-crc32) | Networking, clock-domain crossing, CRC | 1,495,856 checks in 7 runs, 1,488,095 frames/s measured, 485 frames accepted by Wireshark, CRC proved for all inputs, 37 injected bugs caught |
| 30 | [Radix-2 FFT processor, two architectures](radix2-fft-processor) | DSP, fixed-point, architecture trade-offs, formal | 1,352,118 checks over 34 runs, 4 to 1024 points, 694,176 words matched with a Python model and numpy, streaming and one-butterfly versions bit-exact, 32 injected bugs caught |
| 31 | [AHB-Lite to APB4 bridge](ahb-lite-to-apb-bridge) | SoC bus, protocol conversion, formal | 23,211,131 checks over 10 configurations, every output predicted on every clock, bus rules and data path formally proved, matched with cocotbext-ahb and cocotbext-apb, 38 injected bugs caught |
| 32 | [Soft-decision Viterbi decoder](viterbi-decoder) | Error correction, wireless (802.11) | 1,240,902 checks over 11 runs, IEEE example bits, 600 frames matched with scikit-commpy, measured bit error rate on the theory curve, 35 injected bugs caught |
| 33 | [AXI4 memory slave with bursts and exclusive access](axi4-full-memory-slave-bursts) | SoC bus, atomic access, formal | 2,546,440 checks over 8 configurations, 8 to 1024 bits, 12,000 transfers matched with cocotbext-axi, burst addresses formally proved for all legal bursts, 47 injected bugs caught |
| 34 | [Weight-stationary TPU with INT8 requantisation](weight-stationary-tpu-int8-requantise) | AI hardware, INT8 inference, formal | 8,106,787 checks over 6 configurations, exact clock counts, 295,519 outputs matched with ONNX Runtime, rounding formally proved, digit network on the RTL, 43 injected bugs caught |
| 35 | [RISC-V interrupt controller (PLIC)](interrupt-controller-plic) | SoC peripheral, interrupts, formal | 1,012,281 checks over 10 configurations up to 1,023 sources, matched with QEMU, formally proved against a specification model, longest path cut from 151 to 28 gates, 35 injected bugs caught |
| 36 | [RISC-V M extension: multiply and divide unit](riscv-m-extension-multiplier-divider) | Processor design, computer arithmetic, formal | 55,314,006 checks over 144 configurations, 8,110,080 results matched with a RISC-V emulator, runs C programs inside the 5-stage pipeline, small widths formally proved for all operation orders, 39 injected bugs caught |
| 37 | [Clock divider and glitch-free clock mux](clock-divider-glitch-free-mux) | Clocking, clock-domain crossing, formal | 3,853,335 checks in 4 runs, gate-level run with random delays, no short pulse in either; the classic mux shown to fail when select turns back early, safe N-input version formally proved, 33 injected bugs caught |
| 38 | [CDC handshake and synchroniser library](cdc-handshake-synchroniser-library) | Clock-domain crossing, structural CDC check, formal | 4,756,791 checks over 6 runs with metastability and wire-skew models, 41 unbounded proofs for all clock ratios and resets, own CDC checker, common mistakes measured, 26 injected bugs caught |
| 39 | [MESI cache coherence for N cores](mesi-cache-coherence) | Multicore memory system, cache coherence, formal | 66,797,930 checks over 9 configurations with 2 to 8 cores, MSI, MESI and MOESI compared, litmus tests for memory ordering, coherence and no livelock formally proved for small sizes, 40 injected bugs caught |
| 40 | [Parallel-prefix adders: nine architectures compared](parallel-prefix-adder-comparison) | Computer arithmetic, logical effort, formal | 17,399,187 checks over 60 configurations, 1 to 128 bits, 564 configurations formally proved equal to a plus sign, 270 million results matched with a real CPU, area, delay, fan-out and wires measured, 30 injected bugs caught |
| 41 | [Constrained-random, coverage-driven ALU verification](constrained-random-coverage-driven-alu) | Verification methodology, functional coverage | 241,731,162 checks in 121 runs over 4 widths, 100% of 2,743 coverage bins, reached 18 times sooner with coverage feedback, reference model matched with a real CPU, 33 injected bugs caught |
| 42 | [Hardware trojan detection demo](hardware-trojan-detection-demo) | Hardware security, side channels, formal | 2,036,500 checks, five teaching trojans against eleven detection methods, runtime guard formally proved safe for any untrusted core, 28 injected bugs caught |
| 43 | [Out-of-order RISC-V core (Tomasulo, reorder buffer)](out-of-order-tomasulo-core) | Processor design, out-of-order execution, speculation | 15,328,878 checks over 10 configurations, 29,855,842 structural checks, exact clock counts, 1,000 programs matched with the QEMU-based Unicorn, up to 2.37x fewer clocks than in-order issue, 43 injected bugs caught |
| 44 | [Formal verification of a FIFO, an arbiter and a stream merger](formal-verification-fifo-arbiter-properties) | Formal verification: BMC, k-induction, PDR, invariants | 124 rule proofs for unlimited time in 21 configurations with two engines, all 18 rules shown able to fail, 26 injected bugs caught (2 of them missed by the standard simulation), 19,324,824 simulation checks |
| 45 | [FSM set: traffic light, vending machine, elevator](traffic-light-vending-elevator-fsm-set) | State machines, safety, formal | 24,877,769 checks in 6 runs, 16,488 simulated passengers all arrived, no-starvation formally proved for 3 and 4 floors, state-bit upsets tried on gate netlists, 47 injected bugs caught |
| 46 | [Mini SoC: RISC-V with UART, timer, GPIO and interrupts](mini-soc-riscv-uart-timer-gpio) | SoC integration, RISC-V, firmware | 11,381,729 checks, a reference model follows all 1,249,193 instructions, 83,562 replayed with Unicorn, boots C programs over UART, precise traps and interrupts, 44 injected bugs caught |

## Run a project

```bash
cd uart-transceiver
make sim      # Icarus Verilog
make lint     # Verilator
make synth    # Yosys
```

Planned work is in [ROADMAP.md](ROADMAP.md).
