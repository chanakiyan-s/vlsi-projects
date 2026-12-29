# VGA Controller with Test Patterns, Text and Video Input (Verilog)

Drives a monitor in seven standard modes from 640x480 to 1920x1080, or in any custom timing. It draws nine test patterns without a multiplier, a divider or a frame memory, shows a line of text, and can display an external video stream that is allowed to fail.

| Item | Value |
|---|---|
| Modes | 640x480, 800x600, 1024x768, 1280x720, 1280x1024, 1440x900, 1920x1080, all 60 Hz, plus custom |
| Outputs | HSYNC, VSYNC, data enable, 1 to 8 bits per colour (`CW`) |
| Video input | AXI4-Stream (`user` = first pixel of a frame, `last` = end of a line) with error recovery |
| Simulation | **6,408,647 clocks compared, 0 errors** (Icarus), and 49,550,687 more in 5 configurations (Verilator) |
| Real modes | All timing numbers equal to `edid-decode`, **71,755,520 pixels equal to a numpy model** |
| Formal | Timing generator proved for every legal 12-bit timing and any change between them |
| Bug injection | 37 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean for 1, 4 and 8-bit colour |
| Synthesis (Yosys) | 4,479 generic cells, 726 of them flip-flops, no memory, no multiplier |
| FPGA estimate (iCE40 HX8K, 4-bit colour) | 1,613 logic cells, about 98 MHz: enough for the modes up to 1280x720 |

![patterns](docs/screens.png)

All ten pictures were computed by the RTL and rebuilt from the output signals.

## Block diagram
```mermaid
flowchart LR
    CFG[Settings<br/>cfg_load] --> SH[Shadow<br/>registers] -->|only at the<br/>end of a frame| ACT[Active<br/>settings]
    ROM[Mode ROM] --> SH
    ACT --> TG[vga_timing<br/>counters, sync]
    TG -->|frame_end| ACT
    TG -->|x, y| PG[vga_pattern<br/>9 patterns]
    TG -->|x, y| TX[vga_text<br/>font ROM]
    ST[AXI4-Stream<br/>video] --> SI[vga_stream_in<br/>lock and recover] --> PG
    PG --> MX[Text over picture,<br/>black in blanking] --> OUT[RGB]
    TX --> MX
    TG -->|delayed 4 clocks| SY[HSYNC, VSYNC, DE]
```

## The idea
A monitor receives no addresses. It gets a colour, and two pulses that say "next line" and "next picture". Between them the signal must be black, because the old tubes needed time to move the beam back. That is the **blanking** time, and its parts are:

```
|<------- active ------->|<- front porch ->|<- sync ->|<- back porch ->|
0                       640               656        752              800     640x480, one line
```

`pixel clock = clocks per line x lines per frame x frames per second`. For 640x480: 800 x 525 x 59.94 = 25.175 MHz.

| Mode (`cfg_mode`) | Pixel clock | Clocks per line | Lines | HSYNC, VSYNC | Measured refresh |
|---|---|---|---|---|---|
| 0: 640x480 | 25.175 MHz | 800 | 525 | -, - | 59.940 Hz |
| 1: 800x600 | 40.000 MHz | 1056 | 628 | +, + | 60.317 Hz |
| 2: 1024x768 | 65.000 MHz | 1344 | 806 | -, - | 60.004 Hz |
| 3: 1280x720 | 74.250 MHz | 1650 | 750 | +, + | 60.000 Hz |
| 4: 1280x1024 | 108.000 MHz | 1688 | 1066 | +, + | 60.020 Hz |
| 5: 1440x900 | 106.500 MHz | 1904 | 934 | -, + | 59.887 Hz |
| 6: 1920x1080 | 148.500 MHz | 2200 | 1125 | +, + | 60.000 Hz |
| 7: custom | yours | from `cfg_custom` | | | |

The pixel clock comes from outside, normally from a PLL. "Measured refresh" is the pixel clock divided by the counted clocks per frame.

## How it works
1. **Counters from 1.** `h` counts 1 to `htot`. Then `h == hact` means "last active pixel". Every event is one equality compare against a stored number, with no "minus 1". The mode table stores positions (active, sync start, sync end, total), like a Linux modeline, so no porches have to be added.
2. **VSYNC moves together with HSYNC.** VESA draws the edge of VSYNC at the *leading edge of HSYNC*, not at the start of a line. Many simple designs change VSYNC when the line counter changes, which is early or late by a part of a line.
3. **Shadow registers.** `cfg_load` may come at any time. The settings wait (`cfg_busy`) until the last clock of the frame. A timing that cannot work is refused with `cfg_err`.
4. **Pipeline.** A pixel needs 4 clocks. HSYNC, VSYNC and DE are delayed by the same 4 clocks, or the picture would be shifted.
5. **Black in blanking.** The monitor measures its black level there. Colour in blanking makes the whole picture too dark.

### Patterns without multiplier or divider
| `cfg_pattern` | What it finds on a real monitor | Trick |
|---|---|---|
| 0 solid | dead pixels | |
| 1 colour bars | swapped or missing colour wires | the top 3 bits of the ramp level |
| 2 ramps | missing colour bits, banding | `floor(256 x / width)` with Bresenham's method: add 256, subtract the width when it fits |
| 3 checker, 32 pixels | contrast | one XOR |
| 4 checker, 1 pixel | wrong sampling phase of an analog input | one XOR |
| 5 border and grid | cut or shifted picture | |
| 6 moving box | tearing, lost frames | adds 4 pixels per frame, turns at the wall |
| 7 rings | scaling errors, aliasing | `(x+1)² - x² = 2x + 1`: squares by adding |
| 8 noise | bit errors: a receiver can calculate the same bits | PRBS-23 from ITU-T O.150, 24 bits per clock |
| 9 stream | your video | |

The rings need `(x - c)² = x² - 2cx + c²`. The part `c²` is the same for all pixels, so it only shifts the phase of the rings and can be left out. That removes the last multiplication.

### A monitor cannot wait
Everywhere else in a chip, a slow source simply makes the receiver wait. A monitor needs a pixel in every clock. `vga_stream_in` has two states:

```mermaid
stateDiagram-v2
    HUNT: HUNT - throw pixels away until a frame start, then hold it
    RUN: RUN - one pixel per active clock
    HUNT --> RUN: raster at (0,0) and a frame start is waiting
    RUN --> HUNT: frame complete
    RUN --> HUNT: no pixel in time, or user/last in the wrong place
```

After an error the rest of the frame is black, and the next frame is whole again. A lost pixel can shift the rest of its own line only, because `last` then arrives at the wrong place. Without this check, one lost pixel would shift all later pictures for ever.

## Settings
| Port | Meaning |
|---|---|
| `cfg_load` | One clock high: take all `cfg_*` inputs |
| `cfg_custom` | `{hact, hss, hse, htot, vact, vss, vse, vtot, hpol, vpol}`, 12 bits each, polarity 1 = positive |
| `cfg_color` | Colour of patterns 0, 3 and 6 |
| `cfg_osd` | Show the text line: mode, pattern, frame number |
| `pix_ce` | Tie to 1 if `clk` is the pixel clock. On a 100 MHz board, one pulse every 4 clocks gives 25 MHz, close enough to 25.175 MHz for nearly all monitors |

Custom timings need at least 256 x 4 pixels, and each position must be larger than the one before. Settings loaded before the first `pix_ce` are used from the first frame. Changing the mode also needs another pixel clock. Reset the block, or hold `pix_ce` low, while the PLL settles.

## Timing lesson from this project
The first version reached 73 MHz in the FPGA estimate, too slow for 1280x720. The longest path was `x < box + 64`: an adder followed by a compare. But `box + 64` changes once per *frame*. All such sums (`box + 64`, `width - 1`, `256 - width`) now sit in registers that are filled during blanking. Result: 98 MHz with the same tool settings (94 to 99 MHz over three placement seeds). **Look for values that change slowly and calculate them early.** These are tool estimates after routing, not measurements on a board.

## Test plan
The reference model has no line or pixel counters. It takes the number `n` of the clock inside the frame, and calculates each output with division, modulo and multiplication. Every output is compared in every clock.

| Test | What it proves |
|---|---|
| T1 | Reset values and one full 640x480 frame |
| T2 | All pattern codes, random sizes from 256x4 to 460x44, all four polarities |
| T3 | Box at every wall, also with a wall distance that is not a multiple of the step. Frame number carries |
| T4 | Eight illegal timings, each wrong by exactly one. Loads in the clocks around the end of a frame |
| T5 | `pix_ce` high in 1 of 4 clocks and at random |
| T6 | A healthy stream: no lost clock |
| T7 | Lost and doubled pixels, cut frames, extra lines, wrong `last`, wrong `user`, pauses |
| T8, T9 | Resets at random moments, random settings at random moments |

A second check for T6 to T9 knows nothing about the design. Each source pixel carries its frame number and position, so the test sees directly if a picture is shifted or mixed.

**`make monitor`** acts like a real monitor. It finds the picture from HSYNC and VSYNC alone, in all 7 real modes. The expected timing comes from `edid-decode`, the Linux tool that knows the VESA tables, and the expected pictures from numpy.

**`make formal`** makes the settings free variables. From *any* state that fits the formulas, the next state must fit again. Together with the reset state, this proves the timing generator for all legal timings and unlimited time, in two seconds.

### A lesson about random tests
Two long runs with different seeds gave exactly the same number of stream pixels. The reason: Verilator 5.020 does not update the variable in `$random(seed)`, and the "random" numbers were nearly constant (`0fffffff 07ffffff 03ffffff ...`). All tests passed, but they tested little. The testbench now has its own generator (xorshift32). **Always look at coverage numbers, not only at PASSED.**

### A bug that no test can find
One injected bug was not caught at first: the remainder of the ramp was not cleared between lines. The reason is arithmetic. After a whole line the remainder is `256 x width mod width = 0`, with or without clearing. Such a change is called an **equivalent mutant**. A missed bug is either a hole in the tests or a piece of redundant logic, and it is worth finding out which.

## Waveform
Top: the first pixels after reset. `hde` belongs to the counters, and `vga_de` follows 4 clocks later. Bottom: lines 488 to 492 (`y` = 1E8 to 1EC). VSYNC falls with the falling edge of HSYNC, in the middle of what the counter calls line 489.

![waveform](docs/waveform.png)

## Run it
```bash
make sim       # Icarus Verilog, about 4 minutes
make soak      # the same in Verilator with 5 configurations
make monitor   # needs: apt install edid-decode, pip install numpy pillow
make formal    # Yosys
make bugs      # deliberate bugs, about 15 minutes
make lint
make synth
make fpga      # needs nextpnr-ice40
```

## Interview questions
1. **What are the front porch and the back porch?** Black time before and after the sync pulse. They separate the picture from the pulse and give the monitor time to settle.
2. **How do you calculate the pixel clock?** Total clocks per line x total lines x refresh rate. The totals include blanking.
3. **Why 59.94 Hz and not 60?** 640x480 comes from the NTSC television rate, 60/1.001. With a 25.2 MHz clock the same mode gives exactly 60 Hz.
4. **Why does sync have a polarity?** Old monitors used the four combinations to recognise the mode. Today it is part of the standard timing, and a wrong polarity may move the picture.
5. **What happens if you delay RGB by a pipeline but not the sync signals?** The picture moves to the right by the number of stages, and its last pixels fall into blanking.
6. **What is tearing, and how do shadow registers prevent it here?** Tearing is a picture made from parts of two frames. Changing settings or frame buffers only in vertical blanking avoids it.
7. **How large is a frame buffer?** 640 x 480 x 24 bits is 921,600 bytes. At 60 Hz the monitor reads 55 MB/s, without the blanking.
8. **How do you connect a frame buffer in another clock domain?** With an asynchronous FIFO, filled well before it is needed. Because blanking has no reads, the FIFO can refill there. The memory's average speed may be close to the pixel rate, but its longest pause must be covered by the FIFO.
9. **What should happen on underflow?** Never stop the raster: the monitor would lose sync. Show black, report the error, and lock again at the next frame start.
10. **Why should `s_ready` not depend on `s_valid`?** AXI allows it, but it makes a combinational path from the source through this block and back to the source. Here a one-entry register ends that path. The other direction, VALID waiting for READY, is forbidden.
11. **How do you divide by the picture width in every pixel without a divider?** Keep a remainder. Add 256 per pixel, and when it reaches the width, subtract the width and increase the result.
12. **What does DVI or HDMI need in addition?** TMDS encoding, three serial channels at 10 times the pixel clock, and the DE signal, which this design has.
13. **Why prove the timing generator formally when all seven modes are simulated?** Custom timings: 8 numbers of 12 bits cannot be simulated completely. Induction needs one step from any good state.

## Extensions to try
Add an asynchronous FIFO in front of the stream input (see [async-fifo-cdc](../async-fifo-cdc)), show the output of the [Sobel edge detector](../sobel-edge-detector), which uses the same stream signals, add dithering for 4-bit colour, or write a TMDS encoder for DVI.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
