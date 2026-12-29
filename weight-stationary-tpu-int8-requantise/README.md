# Weight-Stationary TPU with INT8 Requantisation (Verilog)

A small tensor processor for fully connected INT8 layers, built like the first Google TPU: the weights wait inside the multiplier array, activations flow through it, and partial sums run down into accumulators. Results are scaled back to int8 and stored in the same buffer, so a whole network runs from a command queue. The output matches ONNX Runtime bit for bit.

| Item | Value |
|---|---|
| Array | N x N multipliers, N = 4, 8 (default), 16 |
| Layer | `Y = scale(X * W + bias)`, any size that fits the memories, cut into N x N tiles |
| Numbers | int8 data and weights, 32-bit sums, 16-bit multiplier and 6-bit shift per output channel, zero points, ReLU |
| Weight loading | Two versions to compare: shift chain and tagged |
| Speed | 1 activation row per clock without gaps for batches of N rows or more (tagged loading) |
| Simulation | **2,050,423 checks, 0 errors** in 6 configurations, **8,106,787** in the long run |
| Clock count | Predicted exactly for every layer |
| Against ONNX Runtime | 600 random layers, **295,519 output values, 0 differences** |
| Formal proof | Rounding and clamping proved for all products, zero points, limits and shifts |
| Digit recognition | 97.50% of 400 test images, the same as in floating point |
| Bug injection | 43 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 6 configurations |
| Synthesis (Yosys) | 81,352 generic cells for N = 8, 5,674 of them flip-flops, plus 18 memories |

The [first project](../systolic-array-matmul-accelerator) of this repository is an *output*-stationary array. The [CNN engine](../cnn-convolution-engine) handles convolutions. This one shows the third classic way to arrange the same multiplications, and what it costs to change the weights.

## Block diagram
```mermaid
flowchart LR
    CMD[Command queue<br/>4 layers] --> SCH[sched<br/>loader + issuer]
    HOST[Host] <--> UB[(Unified buffer<br/>256 x 8 bytes)]
    HOST --> WM[(Weights<br/>512 x 8 bytes)]
    SCH -->|address| UB
    SCH -->|address| WM
    UB --> SK[Skew<br/>row r: r clocks] -->|activations go right| ARR[N x N array<br/>weights stay]
    WM --> WS[Skew<br/>column c: c clocks] -->|weights go down| ARR
    ARR -->|partial sums go down| LN[N lanes<br/>accumulator, bias,<br/>scale, clamp]
    SCH -->|control word, passed<br/>from lane to lane| LN
    LN --> DS[De-skew<br/>8 bits] --> UB
```

## How it works
1. **Tiles.** X has `m` rows (the batch) and K columns, W is K x P. Both K and P are cut into blocks of N. One tile is N x N weights and N of the K columns of X.
2. **One PE** keeps a weight and computes `sum_out = sum_in + a * weight`. Activations move right, sums move down, one step per clock.
3. **Skew.** Row r gets its activation r clocks late. When the sum arrives at row r, the matching activation arrives at the same time.
4. **Accumulators.** One tile gives only a part of the sum. Each column has a small memory with one 32-bit sum per batch row. The first tile adds the bias, the next ones add the stored sum, and the last one goes directly to the scaling unit. The bias needs no adder of its own.
5. **Requantisation.** `out = clamp(round(sum * mult / 2^shift) + zp, lo, hi)`. With `lo = zp` this is also a ReLU.
6. **Unified buffer.** The output layout equals the input layout of the next layer. No data has to be moved between layers.

### A new tile without stopping
Every PE has two weight registers: `w_act` is used, `w_sh` (shadow) is filled for the next tile. A **swap flag travels together with the first activation** of a tile. So a PE changes its weight exactly when the first number that needs the new weight arrives, while its neighbours may still work on the old tile.

The question is how the shadow registers are filled:

| | Shift chain (`FAST = 0`) | Tagged (`FAST = 1`) |
|---|---|---|
| Idea | The shadow registers of a column form a shift register | Weights run down in a separate register, with a row number. Each PE picks its own |
| Next loading may start | When the **last** row has swapped | When the **first** row has swapped |
| Shortest time per tile | 2N - 1 clocks | N clocks |
| 8 x 8 array | 36,070 gates, 3,197 flip-flops | 36,283 gates, 3,694 flip-flops |

Why is N possible? Swapping reaches row r after r clocks. The weight for row r is sent r clocks after the first one and travels r more clocks, so it arrives after 2r clocks. That is never too early.

### Control as a systolic signal
Column c finishes c clocks after column 0. The usual solution is a triangle of registers that lines up the 19-bit sums. Here the **control word is passed from lane to lane** instead, one clock per step. Each lane has its own accumulator and scaling unit and simply works one clock later than its neighbour. Only the finished 8-bit results are lined up, which saves 11 bits in each of the 28 stages: 308 flip-flops for N = 8.

### The zero point that disappears
An int8 value x stands for the real number `scale * (x - zp)`. Subtracting `zp` in front of the array would need 9-bit multipliers. But

```
sum( (x - zp) * w ) = sum(x * w) - zp * sum(w)
```

and the last term does not depend on the data. The software adds it to the bias once (`tools/rtl.py`), and the hardware never sees the input zero point. This is also why padding needs no hardware: unused inputs get weight 0.

### Rounding
Many designs add one half and shift, so 2.5 becomes 3. ONNX Runtime rounds exact halves to the **even** number, 2.5 to 2 and 3.5 to 4, because always rounding halves up adds a small drift. The extra hardware is one OR gate over the bits that are shifted out ("sticky") and a look at the last result bit. The value is limited to 10 bits right after the shift, so the final adders are 11 bits wide instead of 49.

## The lesson: weight-stationary arrays need batches
Network with 64 inputs, 32 hidden neurons and 10 outputs on the 8 x 8 array, measured with `make digits`:

| Batch | Shift chain: clocks per image | Multipliers useful | Tagged: clocks per image | Multipliers useful |
|---|---|---|---|---|
| 1 | 639.0 | 5.8% | 373.0 | 9.9% |
| 2 | 320.5 | 11.5% | 187.5 | 19.7% |
| 4 | 161.2 | 22.9% | 94.8 | 39.1% |
| 8 | 81.6 | 45.3% | 48.4 | 76.5% |
| 16 | 44.2 | 83.7% | 44.2 | 83.7% |

A tile needs `max(m, reload time)` clocks. With one image, 64 multipliers load for 8 clocks and work for one. This is the reason why the first TPU processed requests in batches, and why latency and throughput pull in different directions.

The tagged version is **1.7 times faster for small batches and exactly equal for a batch of 16**. The better circuit is only worth its 497 extra flip-flops if small batches matter. That is the kind of question to ask before optimising.

The full-batch limit is 83.7% and not 100% because the last layer has 10 outputs on 16 columns (6 columns compute nothing useful), and each layer needs about 3N clocks to start and to empty the pipeline.

```
clocks = 3N + 10 + (tiles - 1) * max(m, reload) + m        reload = N or 2N - 1
```

The testbench checks this formula for every layer.

## Using it
| Port | Content |
|---|---|
| `ub_*` | Buffer access with `ready`. Allowed during a run, the engine has priority |
| `wt_*` | One row of a tile per word. Tile order: for each output block, all input blocks |
| `q_*` | Per output channel `{shift[5:0], mult[15:0], bias[31:0]}` |
| `cmd_*` | One layer: addresses, batch size, block counts, output zero point and limits |
| `done`, `err` | One pulse per command. A command that does not fit the memories is refused with `err` and changes nothing |

Buffer word of row `i`, block `b`: `base + b * m + i`. The host must not change data that a waiting layer still needs. Input and output may overlap only with one output block. Sums are 32 bits and wrap around, as in ONNX.

## Test plan
The reference model is the matrix formula in nested loops on a copy of all memories. After each batch of commands the **complete** buffer is compared, so a write to a wrong place is found as well.

| Test | What it proves |
|---|---|
| T1 | A single weight 1 at each position of the array: nothing is transposed or shifted |
| T2 | Largest sums of both signs, bias near the 32-bit limits, large shifts |
| T3 | Rounding with many exact halves |
| T4 | Batch sizes from 1 to 2N + 3 (both sides of the two reload times), 1 to 3 blocks each way |
| T5 | Random layers while the host reads and writes the buffer |
| T6 | Up to 9 queued layers that use each other's results, mixed with illegal ones |
| T7 | Result written over its own input |
| T8 | Each memory limit exactly reached and exceeded by one |
| T9 | Reset at random moments |
| Monitors | No X on control outputs, no accumulator read before its write is finished, host reads correct |

The test fails if a clamp case, exact halves, a full queue or a delayed host write never occurred.

**Outside checks.** `make onnx` runs 600 random layers of any size (1 to 99 inputs, 1 to 69 outputs) through ONNX Runtime: once with `MatMulInteger` and exact scaling, once with `QGemm`, which does everything itself in float32. `make prove` compares the rounding unit with a plain 120-bit definition for all 2^48 products, with the SAT solver in Yosys, one proof per shift value.

### Is the proof worth anything?
A proof that cannot fail proves nothing. `python3 tools/prove.py --bug` swaps "even" and "odd" in the rounding rule. The proof then fails for shifts 1 to 48 and still holds for 0 and 49 to 63. That is exactly right: with shift 0 there is no fraction, and above 48 the product is too small to reach one half.

### Two mistakes made on the way
* **Unsigned by accident.** `z < {{3{lo[7]}}, lo}` looks signed, but a concatenation is always unsigned in Verilog, and one unsigned operand makes the whole comparison unsigned. Almost every result came out as -128 or 127. `$signed(...)` fixes it.
* **A test that did not test.** The testbench asked for a scale address one above the limit, but that number did not fit into the port and wrapped around to 0, a legal value. The design was right and the test was wrong. Limit tests must check that the illegal value can be expressed at all.

## Waveform
4 x 4 array, tagged loading, 6 rows, 2 input and 2 output blocks: 4 tiles. `iss_act` stays high for 24 clocks: **the tiles follow each other without a gap**. `ld_act` shows the weights of the next tile being loaded meanwhile. `iss_swap` marks the first row of each tile. `iss_addr` returns to the start for the second output block. Results (`res_we`) appear only for the second and fourth tile, because the first and third only fill the accumulators.

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # Icarus Verilog, a few minutes
make lint      # Verilator
make synth     # Yosys
make long      # many more random layers, Verilator
make prove     # rounding proof, about 1 minute
make bugs      # 43 deliberate bugs
make area      # both loading versions for 4x4, 8x8, 16x16
make onnx      # needs: pip install onnx onnxruntime
make digits    # needs: pip install scikit-learn
```

## Interview questions
1. **Weight, output or input stationary: what is the difference?** It names the data that stays in the PE. Weight stationary: weights stay, sums move (this design). Output stationary: the sum stays, and nothing has to be reloaded between inputs. Input stationary: activations stay.
2. **When is weight stationary a good choice?** When the same weights are used for many inputs: large batches, or convolutions with many positions. Loading N x N weights is then spread over many rows.
3. **Why did the TPU use batches?** A tile costs at least the reload time, here N clocks. A single row uses the array for one of them.
4. **Why two weight registers per PE?** One is used while the other is loaded. With one register, the array would have to be empty during loading.
5. **Why does the swap signal travel with the data?** PEs reach the end of a tile at different times. A global swap would give some of them the new weight too early, or force the array to run empty: 2N - 2 lost clocks per tile.
6. **How wide must the partial sum be?** The largest product is (-128) x (-128) = 2^14. N of them give N * 2^14, so 16 + log2(N) signed bits: 19 for N = 8. One bit less fails only if all inputs are -128, which T2 tests.
7. **How do you handle matrices larger than the array?** Cut them into tiles and add the partial results in accumulator memories.
8. **Is there a read-after-write hazard in the accumulators?** The same address comes back after one tile. A tile takes at least N clocks and the path from read to write needs 2, so not for N of 4 or more. A monitor in the testbench checks it.
9. **How does int8 scaling avoid division and floating point?** The real factor is written as `mult / 2^shift` with a 16-bit integer: one multiplication and one shift.
10. **Where does the input zero point go?** Into the bias: `bias - zp * sum(weights)`. The sum of the weights is known before the run.
11. **What if the weights had a zero point too?** Then the sum of the *activations* would be needed for each row. This depends on the data and needs extra hardware. That is why weights usually use zero point 0.
12. **Can the 32-bit accumulator overflow on the way and still be right?** Yes. In two's complement, wrapping in the middle does no harm if the final sum fits.
13. **What is a sticky bit?** The OR of all bits below the half bit. It tells an exact half from "a little more than half".
14. **What does the critical path look like?** In the PE: 8 x 8 multiplier and 19-bit adder in one clock. The scaling multiplier (32 x 16) is in its own stage. A real design would add a register between multiplier and adder of the PE. All products are then one clock later, so the skew stays the same and only the total latency grows by one.
15. **Why is the unified buffer useful?** Outputs become inputs without a trip to external DRAM, which costs far more energy than the arithmetic.

## Extensions to try
Add a pipeline register in the PE, let the next layer start while the previous one is still leaving the array, stream the weights from outside through a FIFO, skip the clocks of zero activations to save power, or connect the buffer to the [AXI Stream DMA](../axi-stream-dma-engine).

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
