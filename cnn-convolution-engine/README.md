# CNN Convolution Engine (Verilog)

Computes complete INT8 convolution layers: many input and output channels, padding, stride, depthwise mode, requantisation, ReLU and max pooling. The image streams in, the result streams out, and the results match ONNX Runtime bit for bit. A small network running on it recognises handwritten digits.

| Item | Value |
|---|---|
| Layer | 3x3 kernel, padding 0 or 1, stride 1 or 2, normal or depthwise, optional 2x2 max pooling |
| Numbers | int8 pixels with zero point, int8 weights, int32 bias, one scale per output channel |
| Parallelism | `PO` lanes (default 4) with 9 multipliers each. One lane computes one output channel |
| Speed | 16 -> 32 channels: **99.1% of the multipliers busy** with 4 lanes (measured) |
| Simulation | **219,572 checks, 0 errors** in 6 configurations, **9,630,204** in the long run |
| Against ONNX Runtime | 600 random layers, **1,198,845 output values, 0 differences** |
| Digit recognition | 99.00% of 400 test images on the RTL (99.25% in floating point) |
| Bug injection | 37 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 6 configurations |
| Synthesis (Yosys) | 30,567 generic cells, 2,494 of them flip-flops, plus 11 memories |
| FPGA estimate (Lattice ECP5) | 4,552 logic cells, 39 DSP multipliers, 10 block RAMs, 81 to 91 MHz |

![digits](docs/digits.png)

Three test images on their way through the network. All feature maps and scores were computed by the RTL.

## Block diagram
```mermaid
flowchart LR
    IN[Image stream<br/>row, pixel, channel] --> LD[conv_loader<br/>counts x, y, c]
    LD <--> LM[(Line memory<br/>rows y-2, y-1)]
    LD --> CB[(4 column banks<br/>3 pixels per channel)]
    LD -->|window token| SQ[conv_seq<br/>groups and channels]
    SQ --> CB
    SQ --> WM[(Weights<br/>one memory per lane)]
    CB --> AL[Order columns,<br/>subtract zero point,<br/>blank padding]
    AL --> MAC[PO lanes<br/>9 multipliers + tree<br/>+ accumulator]
    WM --> MAC
    MAC -->|one per clock| RQ[requant<br/>bias, scale, clamp]
    RQ --> FI[Output FIFO] --> PO[maxpool2x2] --> OUT[Result stream]
    FI -->|credits| SQ
```

## What a convolution layer computes
```
sum = bias[o] + Σ over c, r, k of  weight[o][c][r][k] * (pixel[c][y+r][x+k] - zp_in)
out = clamp( round(sum * mult[o] / 2^shift[o]) + zp_out,  act_min, act_max )
```
Every output channel `o` looks at **all** input channels `c`. One output pixel of a 16 -> 32 layer therefore needs 32 x 16 x 9 = 4,608 multiplications. The whole design is about keeping the multipliers busy.

## How it works
1. **Line memory.** A 3x3 window needs three rows. One memory word holds the pixels of the two rows above, so a single read and a single write per input value are enough.
2. **Column banks.** The three pixels of a column go into one of four small memories, one word per channel. Three banks hold the current window. **The fourth is filled while the lanes work**, so loading costs no extra time.
3. **Window token.** When a column is complete, the loader offers a token. It may touch the next bank only after the sequencer has taken that token, because only then is the oldest column free.
4. **Sequencer.** It takes the output channels in groups of `PO`. For each group it steps through the input channels, one per clock. All lanes see the same nine pixels, each with its own weights.
5. **Zero point and padding.** `pixel - zp_in` is computed first (9 bits). Padding means "real value 0", so padded positions simply become 0 here.
6. **Requantisation.** The lanes finish together, but results leave one per clock and share **one** scaling unit. `mult / 2^shift` replaces a division or a floating-point number.
7. **ReLU for free.** With `act_min = zp_out` the final clamp is a ReLU.
8. **Pooling.** A memory holds the running maximum of each 2x2 block. The fourth pixel produces the output.

### Credits instead of a stall signal
If the receiver stops, a deep pipeline can be frozen with one enable signal. That signal would drive thousands of flip-flops and all multipliers. Here the pipeline **never stops**. The sequencer counts the free places in the output FIFO ("credits") and starts a group only if all its results will fit. A credit comes back when a value leaves the FIFO.

### Loading the settings
| Port | Content |
|---|---|
| `cfg_*` | Sizes and modes, read at `start` |
| `wt_*` | 9 weights per word. Output `o`, input `c`: lane `o % PO`, address `(o / PO) * cin + c`. Depthwise: lane 0, address `c` |
| `q_*` | Per output channel: `{shift, mult, bias}` |

Weights stay loaded for the next image, and writes during a run are ignored. Settings that do not fit the memories are refused: `done` comes with `err[0] = 1` and no input is taken. `err[1]` reports `s_last` in the wrong place. The sum including the bias must fit into 32 bits, as in ONNX.

## More lanes do not always help
Measured with `make bench`, 28 x 28 image, stride 1, padding 1:

| Lanes | 16 -> 32 channels | Busy | 1 -> 16 channels | Busy | Depthwise, 32 | Busy |
|---|---|---|---|---|---|---|
| 1 | 402,348 clocks | 99.8% | 12,629 | 99.3% | 26,940 | 93.1% |
| 2 | 201,645 | 99.5% | 12,629 | 49.7% | 26,940 | 46.6% |
| 4 | 101,295 | 99.1% | 12,629 | 24.8% | 26,940 | 23.3% |
| 8 | 51,123 | 98.1% | 12,629 | 12.4% | 26,940 | 11.6% |
| 16 | 26,043 | 96.3% | 12,629 | 6.2% | 26,940 | 5.8% |

With one input channel, each result needs a single clock of work, but results still leave one per clock. The layer is **limited by the output, not by the multipliers**. Depthwise layers have the same limit. This is one reason why MobileNet-style networks often run at low efficiency on accelerators built for normal convolutions. As a rule:

```
clocks per window = sum over the groups of max(cin, results in the group)
```

## Timing lessons from this project
The first version reached 68 MHz in the ECP5 estimate (one placement), the final one 81 to 91 MHz. Each step came from reading the critical path report:

| Slow path | Fix |
|---|---|
| Pool memory output -> compare -> write back, in one clock | An extra stage, with a second forwarding path to keep the results right |
| `cin - 1`, then compare | The setting is constant during an image, so `cin - 1` sits in a register |
| 49-bit rounding adder, then compare for saturation | Saturate first, then round in 11 bits |
| Channels left -> lanes -> end of the group | Prepare the size of the next group one step early |

This is a tool estimate with free pin placement and five placement seeds, not a measurement on a board. The seed alone moves the result by about 10 MHz, so one run is not enough to judge a small change.

## Test plan
The reference model stores the whole image and evaluates the formula with nested loops. It has no windows, banks or lanes in common with the RTL.

| Test | What it proves |
|---|---|
| T1 | A single weight at each of the nine kernel positions: orientation is right |
| T2 | Largest possible sums of both signs, and rounding at exact halves |
| T3 | Every image size from 1x1 to 7x7 in all legal modes, and pooling with a completely full memory |
| T4 | **Exact clock count** of random layers, predicted by a separate timing model |
| T5 | Random layers at nine mixes of input and output speed, with stray writes and `start` pulses during the run |
| T6, T7 | Weights reused for several images. `s_last` in the wrong place |
| T8 | Illegal settings are refused, and the next image is right |
| T9 | Reset at random moments |
| Monitors | Output stable while waiting, no X on control outputs, FIFO never overflows, no result overwritten |

The settings inputs carry random garbage except during `start`. The test also fails if one of the 16 modes was never used, or if results never fell below, inside and above the clamp limits.

The constants of the timing model (pipeline depth) were taken from a first measurement. Everything that depends on sizes and modes is predicted.

`make onnx` builds the same random layers as ONNX models and compares every value, first with the integer sums of `ConvInteger`, then with the complete chain `QLinearConv`, `Clip`, `MaxPool`.

### A real bug that only the long run found
The short run passed, and so did ONNX Runtime and 35 injected bugs. Then the long run showed 3 wrong values in 9.5 million checks. All were in layers with pooling, an odd width and a **nearly full** pool memory. The odd last column is dropped, but its values were still written. Normally they land in unused words. With a full memory their address wrapped around to word 0 and destroyed the first block of the row.

The size check was right, the arithmetic was right, and only a rare mix of three conditions showed the problem. The fix is one signal, `b_keep`. A directed test now fills the pool memory in every configuration, so the short run finds it too. Two more injected bugs confirm this.

### Two surviving bugs that improved the design
* *"Accumulator one bit too narrow"* was not caught at first. The test was right: the accumulator was one bit wider than any possible sum. The largest product is 255 x 128 = 32,640, so nine fit in 20 bits, not 21. The products, the tree and the accumulators became narrower.
* *"Padding mask without checking `cfg_pad`"* changed nothing, because without padding no window ends at x = 1. The check was useless logic and was removed.

## The digit network
| Layer | MACs | Clocks per image |
|---|---|---|
| 1 -> 8 channels, padding, ReLU | 4,608 | 557 |
| 8 -> 16 channels, ReLU, pooling | 41,472 | 1,414 |
| 16 -> 10 channels on a 3x3 image | 1,440 | 220 |

The last layer is a **fully connected layer**: a 3x3 convolution on a 3x3 image has one position and uses every input once. The network was trained in plain numpy (`tools/train_digits.py`) with the 8x8 digits from scikit-learn. The three layers run one after the other, and the test program feeds each result back. Clocks do not include loading the weights.

## Waveform
4 x 3 image, 3 input and 6 output channels, 4 lanes. While one window is computed (`iss_valid`), the next column is already loaded (`s_ready`). The first group has 4 results but only 3 input channels, so there is **one empty clock** in `iss_valid`: the output limit from the table above. `ser_n` counts the results that wait for the scaling unit: 4 from the first group, 2 from the second.

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # Icarus Verilog, 1 to 2 minutes
make lint      # Verilator
make synth     # Yosys
make long      # many more random layers, Verilator
make onnx      # needs: pip install onnx onnxruntime
make digits    # needs: pip install scikit-learn matplotlib
make bench     # clocks for 1 to 16 lanes
make bugs      # 37 deliberate bugs, takes some minutes
make fpga      # needs nextpnr-ecp5
```

## Interview questions
1. **How many MACs does a convolution layer need?** `out_w * out_h * cin * cout * k * k`. Depthwise: without the factor `cin`. A 3x3 depthwise layer plus a 1x1 layer needs about 8 to 9 times fewer than a normal 3x3 layer.
2. **How do you compute the output size?** `(n + 2p - k) / s + 1`, rounded down.
3. **Why INT8 and not floating point?** An 8-bit multiplier is far smaller and needs less energy, memory traffic drops to a quarter of float32, and the accuracy loss is usually small: 99.25% to 99.00% here.
4. **What is a zero point?** The integer that stands for the real number 0. It lets an int8 range cover values such as 0 to 6 without wasting half of it. It must be exact, because padding and ReLU use real 0 all the time.
5. **Why is padding not the byte 0?** The byte 0 stands for a real value other than 0 unless the zero point is 0. Padding must be `zp_in`, or 0 after the subtraction.
6. **How wide must the accumulator be?** Largest product 255 x 128 = 32,640. Nine of them: 20 bits. With 32 input channels, 5 more: 25 bits. The bias is added later in 32 bits.
7. **Why one scale per output channel?** The weights of different kernels can have very different ranges. With one common scale, small kernels would use only a few of the 255 steps.
8. **How do you divide by a floating-point scale in hardware?** Multiply by a 16-bit integer and shift right. The relative error is at most about 1/65,536.
9. **Why add half before the shift?** A plain shift rounds down, which makes every result about 0.5 too small on average. The error adds up over the layers.
10. **What is the difference between a stall and credits?** A stall stops everything with one large enable net. Credits stop only the source, and the FIFO must be deep enough for everything already on its way.
11. **How deep must the FIFO be for full speed?** At least one round trip: the time from starting a group until its credits come back, times one result per clock, plus one group.
12. **Weight, output or row stationary?** It says which data stays in place. Here each accumulator keeps its output until it is finished: output stationary. It needs little traffic for partial sums, but reads weights in every clock.
13. **What limits real accelerators most?** Usually memory bandwidth, not multipliers. Reading a word from external DRAM costs far more energy than one MAC, so buffers and reuse decide the efficiency.
14. **Why does the pooling need forwarding?** With one channel, two neighbouring pixels update the same word in consecutive clocks. The second one would read the old value, a read-after-write hazard as in a CPU pipeline.
15. **How would you run a 5x5 kernel?** Two 3x3 layers see a 5x5 area with 18 instead of 25 weights. A 1x1 kernel works here by setting only the centre weight, with 1/9 of the multipliers useful.

## Extensions to try
Add a fifth column bank so that stride 2 does not wait for the second column, process several depthwise channels in parallel, skip zero pixels to save power, add a second set of weights that loads during a run, or connect the streams to an AXI DMA.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
