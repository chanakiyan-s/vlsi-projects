# 4×4 Systolic Array Matrix-Multiply Accelerator (TPU-style) — Verilog

A parameterised **N×N output-stationary systolic array** that computes `C = A × B` for signed 8-bit matrices with 32-bit accumulation. This is the same dataflow idea that sits at the heart of Google's TPU and most modern AI/ML accelerators.

| Item | Value |
|---|---|
| Language | Verilog-2001 (synthesisable) |
| Default config | N = 4, 8-bit signed operands, 32-bit accumulators |
| Latency | 3N − 2 compute cycles (10 for N = 4) + 2 control cycles |
| Verification | Self-checking TB, **203 matrix multiplies, 0 errors** (identity, signed corner cases, 200 random) |
| Lint | Verilator `-Wall`: clean |
| Synthesis (Yosys generic) | ~13.4k generic cells, 969 flip-flops for N = 4 |

## Architecture

```mermaid
flowchart LR
    subgraph CTRL[Controller FSM]
      S[IDLE → CLEAR → RUN] --> CNT[cycle counter]
    end
    CNT --> FA[Skewed A feeder\nrow i gets A i,cnt-i]
    CNT --> FB[Skewed B feeder\ncol j gets B cnt-j,j]
    FA -->|row 0| P00[PE00] --> P01[PE01] --> P02[PE02] --> P03[PE03]
    FA -->|row 1| P10[PE10] --> P11[PE11] --> P12[PE12] --> P13[PE13]
    FB -->|col 0| P00
    FB -->|col 1| P01
    P00 --> P10
    P01 --> P11
```

* **PE (`rtl/pe.v`)**: one MAC (`acc += a_in * b_in`), plus two pipeline registers that pass `a` to the right and `b` downwards.
* **Array (`rtl/systolic_array.v`)**: a `generate`-built N×N mesh, operand latches, skewed feeders and a small FSM.

### Why the skew?
Row *i* of A is delayed by *i* cycles, and column *j* of B is delayed by *j* cycles. At global cycle *T*, PE(i,j) sees `A[i][T−i−j]` and `B[T−i−j][j]`. Both carry the **same k = T−i−j**, so every PE accumulates exactly the dot product for `C[i][j]`. The last PE (N−1,N−1) gets its final pair at T = 3N−3, which is why the latency is **3N−2 cycles**.

### Interface
| Port | Dir | Description |
|---|---|---|
| `clk`, `rst_n` | in | clock, active-low async reset |
| `start` | in | 1-cycle pulse; latches `a_flat` / `b_flat` |
| `a_flat`, `b_flat` | in | row-major flattened matrices, `A[i][k] = a_flat[(i*N+k)*8 +: 8]` |
| `c_flat` | out | row-major result, 32 bits per element |
| `busy`, `done` | out | status; `done` is a 1-cycle pulse when C is valid |

## Waveform
Identity × ramp test: `start` → `busy` → 10 compute cycles → `done`, and C[3][3] = 15 as expected.

![waveform](docs/waveform.png)

## Run it
```bash
make sim     # Icarus Verilog simulation  -> sim/sim.log, sim/*.vcd
make lint    # Verilator lint
make synth   # Yosys synthesis            -> synth/yosys.log, netlist
make wave    # GTKWave
```
Tools: `iverilog`, `verilator`, `yosys`, optionally `gtkwave`. It also works in Vivado or Synopsys VCS: add `rtl/` and `tb/` as sources.

## Interview questions this project prepares you for
1. **What is a systolic array, and why do AI accelerators use it?** Data is reused as it pulses through neighbouring PEs, so each operand is read from memory once but used N times. That gives high arithmetic intensity, local wiring only, and an easy-to-scale, regular layout.
2. **Output-stationary vs weight-stationary vs input-stationary?** The choice is which operand stays fixed inside the PE. Here the partial sum (C) stays put. The TPU v1 uses weight-stationary: weights are preloaded, and activations and partial sums move.
3. **Derive the latency.** See the skew section above: 3N−2 cycles.
4. **How would you handle matrices larger than N×N?** Use tiling: split them into N×N blocks, accumulate partial products across k-tiles, and double-buffer the operand SRAMs so loading overlaps compute.
5. **Accumulator width?** An 8×8 signed product is 16 bits, and N of them sum to 16 + log2(N) bits. 32 bits gives a big safety margin.
6. **What limits Fmax?** The multiply-accumulate path inside each PE. You can pipeline the multiplier, or use DSP slices on an FPGA.

## Possible extensions
- Weight-stationary variant with preload of B
- An AXI4-Stream interface plus an SRAM tile buffer
- INT8 → INT32 with requantisation / ReLU post-processing unit
- Parameter sweep (N = 2…16) for an area / Fmax trade-off table

## Directory
```
rtl/   pe.v, systolic_array.v
tb/    tb_systolic_array.v        (self-checking)
sim/   sim.log                    (PASS log)
synth/ yosys.log                  (cell statistics)
docs/  waveform.png
tools/ vcd2png.py                 (VCD -> PNG timing diagram)
```

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
