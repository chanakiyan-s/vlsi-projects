# Streaming Sobel Edge Detector (Verilog)

Finds edges in a video stream: one pixel in and one pixel out per clock, with only two image lines of memory. The output image has the same size as the input, frames can follow each other without a gap, and a broken frame never damages the one before it.

| Item | Value |
|---|---|
| Interface | AXI4-Stream video: `valid`/`ready`, `user` = first pixel of a frame, `last` = last pixel of a line |
| Image size | 1 x 1 up to `MAXW` (default 640) x 4095, chosen per frame at run time |
| Outputs | Edge strength, edge yes/no (threshold), direction in 45 degree steps |
| Speed | 1 pixel per clock. Output appears one line + 1 pixel + 8 clocks after its input pixel |
| Simulation | **361,419 checks, 0 errors** in 5 configurations (2, 8, 10 and 12-bit pixels) |
| Against OpenCV | **715,362 pixels, 0 differences** (6 directions exactly on a sector limit were skipped) |
| Strength and direction | All 4,165,681 possible (Gx, Gy) pairs checked with both formulas |
| Bug injection | 30 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 7 configurations |
| Synthesis (Yosys) | 1,879 generic cells, 432 of them flip-flops, plus two 640 x 8 line memories. No multiplier |
| FPGA estimate (iCE40 HX8K) | 937 logic cells, 4 block RAMs, about 78 MHz |

![edges](docs/edges.png)

The input picture was drawn by `tools/check_opencv.py`. The other three were computed by the RTL.

## Block diagram
```mermaid
flowchart LR
    IN[Pixel stream] --> CT[sobel_ctrl<br/>x, y, borders, flush]
    CT --> L1[(Line 1<br/>row y-1)]
    L1 --> L2[(Line 2<br/>row y-2)]
    CT -->|row y| COL[Column of 3 pixels<br/>s = t + 2m + b<br/>d = b - t]
    L1 --> COL
    L2 --> COL
    COL --> WIN[Window<br/>left, centre, right] --> G[Gx, Gy]
    G --> ABS[Absolute<br/>value] --> SORT[Sort<br/>a >= b] --> LEN[Length,<br/>direction] --> TH[Shift, saturate,<br/>threshold] --> OUT[Edge stream]
```

## The idea
An edge is a place where the brightness changes quickly. The Sobel filter measures the change in both directions with two 3x3 kernels:

```
      -1  0  1            -1 -2 -1
Gx =  -2  0  2      Gy =   0  0  0
      -1  0  1             1  2  1
```

The edge strength is the length of the vector (Gx, Gy), and its angle says which way the brightness grows.

## How it works
1. **Line buffers.** Pixels arrive row by row, but the filter needs three rows at once. Two line memories hold the last two rows. When pixel (x, y) arrives, they return (x, y-1) and (x, y-2), and the new pixel takes its place in the same access.
2. **Line 2 works one clock after line 1.** Its write data is the output of line 1, so it is ready exactly then. Each memory needs only one port, and no hazard exists even for an image one pixel wide.
3. **Separable filter.** Each column of three pixels is reduced to two numbers, `s` (sum) and `d` (difference). Then `Gx = s(right) - s(left)` and `Gy = d(left) + 2 d(centre) + d(right)`. Neighbouring windows share this work, so 6 adders do the job of 10.
4. **Borders.** A pixel at the edge has missing neighbours. The nearest real pixel is used instead (replication). Four flags travel with each column: first, last, top and bottom.
5. **The last row.** Nothing comes after it, so nothing would push it out. There are two ways out:
   - The next frame has the same size and is already waiting: its row 0 pushes the old row out. **No clock is lost.**
   - Otherwise the control logic makes W empty columns itself, and `s_ready` is low for W clocks.
6. **Strength without a square root.** With `a` the larger and `b` the smaller of |Gx| and |Gy|, the length is about `max(a, a - a/8 + b/2)`. Only shifts and adds.
7. **Direction without a division.** `b/a <= tan(22.5)` becomes `128 b <= 53 a`.

### Which strength formula?
Measured against `sqrt` over all pairs with a length of at least 64 (`sim/mag.log`):

| Formula | Error | Mean error |
|---|---|---|
| `cfg_l1 = 1`: \|Gx\| + \|Gy\| | 0 to +41.4% | 29.6% |
| `cfg_l1 = 0`: max formula | -3.4% to +2.1% | 1.0% |

The simple sum makes diagonal edges look up to 41% stronger than horizontal ones, so one threshold cannot suit both.

### What sharing saves
`make compare` synthesises only the 3x3 filter in both forms, and proves formally that they always give the same result:

| Form | Cells | Flip-flops |
|---|---|---|
| Direct, nine pixels | 617 | 94 |
| Separable, `s` and `d` | 379 | 75 |

### Settings
All settings are read together with the first pixel of a frame, then travel down the pipeline. This matters: while the last row of one frame leaves, the first row of the next is already entering, possibly with another threshold.

| Port | Meaning |
|---|---|
| `cfg_w`, `cfg_h` | Image size |
| `cfg_thr` | A pixel is an edge if its strength is at least this |
| `cfg_shift` | `m_data` = strength >> shift, limited to the largest pixel value |
| `cfg_l1`, `cfg_bin` | Strength formula. `cfg_bin = 1` makes `m_data` black and white |

`DW` and `MAXW` must be at least 2.

### When the input is broken
| Problem | What happens | `err` bit |
|---|---|---|
| New frame starts too early | The cut frame ends early. The frame before it is still completed | 0 |
| `last` in the wrong place | Reported only. `cfg_w` decides where a line ends | 1 |
| Pixels outside a frame, or an illegal size | Dropped until a legal frame starts | 2 |

## Timing lesson from this project
The first version reached about 63 MHz in the FPGA estimate. The timing report showed one long chain: compare the sizes, decide if a frame starts, *then* select the width, *then* subtract 1 and compare. The fix was to **do every compare for both cases first and use the late signal only to select the answer**, with `w - 1` stored in a register. The strength stage was then the slowest, so it was split in two. Result: about 78 MHz. This is a tool estimate with free pin placement, not a measurement on a board.

## Test plan
The reference model stores whole images and adds nine products per pixel, straight from the kernels. It has no line buffers, columns or flags in common with the RTL.

| Test | What it proves |
|---|---|
| T1, T2 | Ten image types: noise, steps, diagonals, checkerboard, single pixels |
| T3 | Exact timing: no gap between equal frames, latency, W clocks for a flush |
| T4 | Every size from 1x1 to 7x5 |
| T5 | A frame cut after every possible number of pixels, between two good frames |
| T6 | Random frames, sizes and settings at 9 mixes of input and output speed |
| T7 | The same with cut frames, wrong line ends and stray pixels. Errors are counted exactly |
| T8 | Reset at random moments |
| Monitors | Output stable while waiting, no X on control signals, no extra pixels |

The settings inputs carry **random garbage** except with the first pixel of a frame, so a design that reads them later fails at once.

`make image` compares whole pictures with OpenCV, and `make mag` compares strength and direction with `sqrt` and `atan2`. Direction differs from `atan2` in 608 of the 4,165,681 pairs, never more than 0.007 degrees from the sector limit, because 53/128 is not exactly tan(22.5).

## Waveform
A 6 x 4 image. The first output pixel is taken 8 clocks after input pixel (1, 1). After the last pixel, `tail` shows that row 3 is still inside, and `s_ready` drops for 6 clocks while the empty columns push it out. The inputs after that are garbage with `s_valid = 0`.

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # Icarus Verilog, about a minute
make lint      # Verilator
make synth     # Yosys
make mag       # all gradient pairs, Verilator
make image     # needs: pip install opencv-python-headless numpy matplotlib
make bugs      # 30 deliberate bugs
make compare   # direct and separable filter
make fpga      # needs nextpnr-ice40
```

## Interview questions
1. **Why line buffers and not a frame buffer?** A 3x3 filter only needs the last two rows. For 640 x 480 that is 1,280 bytes instead of 307,200.
2. **How many line buffers does an N x N filter need?** N - 1. The newest row comes straight from the input.
3. **What does separable mean?** The 2D kernel is a column vector times a row vector. An N x N filter then needs about 2N operations per pixel instead of N^2.
4. **How wide must Gx be for 8-bit pixels?** The positive weights add up to 4, so Gx is between -1020 and 1020: 11 bits with sign.
5. **What is the largest |Gx| + |Gy|, with |Gx| and |Gy| up to 1020?** An 11-bit field for 8 x 255 = 2040 is always enough. That is why saturation is needed before the 8-bit output.
6. **How do you handle image borders?** Replicate, mirror, fill with zero, or make the output smaller. Zero filling creates a false edge around the whole picture.
7. **Why does the memory read the old value while writing the new one?** In "read first" mode one access does both jobs: it returns the old row and stores the new one. It fits a single-port block RAM.
8. **What happens at the end of a frame?** One row is still inside. Either the next frame or flush cycles must push it out. A design that forgets this works in a back-to-back test and loses the last row of the last frame.
9. **Why compare `128 b <= 53 a` instead of dividing?** A divider is large and slow. Multiplying both sides by constants gives the same decision with shifts and adds.
10. **How is backpressure handled?** `go = !m_valid || m_ready` enables every register and memory. It is simple, but `m_ready` then drives a high fan-out path. A skid buffer at the output would cut it.
11. **How does Sobel fit into the Canny detector?** Canny smooths the image, applies Sobel, keeps only local maxima along the gradient direction (`m_dir` is made for this), and then applies two thresholds.
12. **Why carry the settings through the pipeline?** Two frames can be inside at the same time. A single settings register would apply the new threshold to the old frame's last pixels.

## Extensions to try
Add a Gaussian filter in front and non-maximum suppression behind it to build a Canny detector, process two pixels per clock, make the kernel programmable, or add a skid buffer and measure the new clock speed.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
