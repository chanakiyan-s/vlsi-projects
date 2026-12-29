# SDRAM Controller with Bank Look-ahead (Verilog)

SDRAM is cheap and large, but awkward: it must be woken up in a fixed order, its rows must be opened and closed, and it forgets everything unless it is refreshed. This controller hides all of that behind a simple request port. It also **looks ahead**: while one burst is running, it already opens the row that a later request needs.

| Item | Value |
|---|---|
| Default chip | 256 Mbit, 4 banks x 8192 rows x 512 columns x 16 bits, 100 MHz, CAS latency 2 |
| Adjustable | Clock, chip size, 8/16/32 data pins, burst 1/2/4/8, CAS latency 2/3, look-ahead depth, open or closed page, address map |
| Speed | 99% of the clocks carry data in sequential traffic, 74% in fully random reads (burst 4) |
| Simulation | **1,013,800 checks, 0 errors**, 12 configurations from 50 to 167 MHz |
| Chip model | Own model with 20 rules in nanoseconds, itself tested with 58 hand-made checks |
| Bug injection | 28 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean in 12 configurations |
| Synthesis (Yosys) | 2,761 generic cells, 702 of them flip-flops (look-ahead depth 4) |

## Block diagram
```mermaid
flowchart LR
    H[Host<br/>req_valid, req_ready] --> Q[sdram_queue<br/>waiting requests]
    Q --> S{scheduler<br/>one command per clock}
    B[4 x sdram_bank<br/>open row, timers] <--> S
    R[sdram_refresh<br/>counts refreshes due] --> S
    I[sdram_init<br/>power-up] --> S
    S --> P[command pins] --> C[(SDRAM chip)]
    Q --> D[sdram_data<br/>write and read bursts]
    D <--> C
    D --> O[rsp_valid, rsp_rdata]
```

| File | What it is |
|---|---|
| `rtl/sdram_ctrl.v` | Top: address split, scheduler, command pins |
| `rtl/sdram_bank.v` | State and timers of one bank |
| `rtl/sdram_queue.v` | Request queue whose entries are all visible |
| `rtl/sdram_refresh.v` | Counts how many refreshes are due |
| `rtl/sdram_init.v` | Power-up sequence |
| `rtl/sdram_data.v` | Wide word to write burst, read burst to wide word |

## SDRAM in one minute
A bit is a tiny capacitor. Reading a cell empties it, so the chip works on a whole **row** at a time:

| Command | What happens |
|---|---|
| ACTIVATE (ACT) | Copies one row into the sense amplifiers of its bank. The row is now "open" |
| READ / WRITE (RD, WR) | Moves a burst of words from or to the open row |
| PRECHARGE (PRE) | Closes the row, so that another one can be opened |
| AUTO REFRESH (REF) | Recharges one row. 8192 of these are needed every 64 ms |
| LOAD MODE REGISTER (LMR) | Sets burst length and CAS latency |

The four **banks** work independently, but share the command pins and the data pins.

A request therefore meets one of three situations. With `hit` = 2 + CAS latency + burst length clocks:

| Situation | Commands | Clocks from request to answer (100 MHz, burst 4) |
|---|---|---|
| Row hit: the right row is open | RD | hit = 8 |
| Bank closed | ACT, RD | hit + tRCD = 10 |
| Row conflict: a wrong row is open | PRE, ACT, RD | hit + tRP + tRCD = 12 |

The testbench checks these numbers exactly.

## The timing rules
Values of the Micron MT48LC16M16A2, speed grade -75, turned into clocks at 100 MHz:

| Rule | Time | Clocks | Meaning |
|---|---|---|---|
| tRCD | 20 ns | 2 | ACT to RD/WR |
| tRP | 20 ns | 2 | PRE to ACT or REF |
| tRAS | 44 ns | 5 | ACT to PRE |
| tRC | 66 ns | 7 | ACT to ACT, same bank |
| tRRD | 15 ns | 2 | ACT to ACT, other bank |
| tRFC | 66 ns | 7 | REF to the next command |
| tWR | 15 ns | 2 | Last written word to PRE |
| tREFI | 7.81 us | 781 | Average distance between refreshes |

**Round in the right direction.** A minimum time is rounded *up* to whole clocks. The refresh interval is a maximum, so it is rounded *down*.

## How it works, step by step
1. **Power-up.** Wait 100 us, close all banks, refresh 8 times, load the mode register.
2. **Accept.** A request is one whole burst. It is split into row, bank and column and joins the queue.
3. **Bank timers.** Each bank has three down-counters: clocks until ACT, until RD/WR and until PRE are allowed. A new rule can only raise a counter, so the longest wait always wins.
4. **Schedule.** Each clock sends at most one command, the first of these that is legal:
   1. RD or WR for the *oldest* request, so data always stays in order
   2. ACT for *any* waiting request whose bank is closed
   3. PRE for *any* waiting request whose bank has the wrong row open

   Steps 2 and 3 skip a request if an older one still needs the same bank.
5. **Share the data pins.** Bursts may follow each other without a gap. Only when the bus turns from read to write is one clock left empty, so that the two sides never drive against each other.
6. **Refresh.** Every 781 clocks one more refresh is due. Up to `REF_MAX` of them wait for an idle moment, then they are all done in one go. This closes the rows once instead of four times.

### Open page or closed page?
- **Open page** leaves the row open and hopes that the next request needs it too.
- **Closed page** uses *auto precharge* (address pin A10 = 1 on RD/WR): the chip closes the row by itself after each burst.

## Measured speed
`make perf` measures the share of all clocks in which the data bus carries data, refresh included. 100% at 100 MHz with 16 pins is 200 MB/s.

| MHz | Burst | Page | Depth | Seq. read | Seq. write | Random read | Random, mixed | One bank, new row each time |
|---|---|---|---|---|---|---|---|---|
| 100 | 4 | open | 1 | 98.6 | 98.5 | 61.4 | 58.4 | 49.6 |
| 100 | 4 | open | 2 | 99.0 | 99.0 | 73.8 | 67.5 | 49.6 |
| 100 | 4 | open | 4 | 99.0 | 99.0 | 74.1 | 67.5 | 49.6 |
| 100 | 4 | closed | 4 | 49.7 | 44.2 | **78.4** | **68.7** | 49.5 |
| 100 | 1 | open | 4 | 99.1 | 99.1 | 26.2 | 25.5 | 14.2 |
| 100 | 2 | open | 4 | 99.1 | 99.1 | 49.9 | 46.4 | 28.3 |
| 100 | 8 | open | 4 | 99.0 | 99.0 | 87.9 | 81.8 | 66.1 |
| 167 | 4 | open | 1 | 98.6 | 98.5 | 47.0 | 46.3 | 39.7 |
| 167 | 4 | open | 2 | 99.0 | 99.1 | 66.3 | 59.1 | 39.7 |
| 167 | 4 | open | 4 | 99.1 | 99.1 | 65.1 | 59.1 | 39.7 |

What it shows:
- **You can check the last column by hand.** One bank, always a new row: tRCD + burst + tRP = 2 + 4 + 2 = 8 clocks for 4 words is 50%. Refresh takes the rest.
- **Look-ahead pays off more at a high clock.** The waiting times are fixed in nanoseconds, so a faster clock means more clocks to hide: random reads go from 47% to 66% at 167 MHz.
- **Depth 4 is no better than depth 2.** I expected more. Data stays in order, and one random request in four hits the bank that is busy right now. Nothing can be prepared then. Going further needs *reordering*, not a deeper queue. Depth 2 also saves a quarter of the cells (2,054 instead of 2,761).
- **Closed page wins for random, loses badly for sequential traffic.** Know your traffic before you choose.

## Test plan
`tb/sdram_model.v` stands in for the chip. It is written from the datasheet and shares nothing with the controller: it remembers *when* things happened, in nanoseconds, and compares with the datasheet times. The controller counts clocks. A rounding mistake can't hide in both.

The model is also strict about data. Read data is only valid from tAC after one clock edge until tOH after the next. Outside this window the pins are X.

| Test | What it proves |
|---|---|
| Model check | 58 checks with hand-made commands, every rule broken at least once. For most rules: the first legal clock is accepted, one clock earlier is reported |
| Refresh counter | 200,000 clocks alone, 391 times a refresh falls due in the clock in which another is done |
| Address lines | Each address bit alone set and alone cleared, all with different data |
| Random traffic | Row hits, conflicts, bursts, gaps, byte masks, 12 configurations |
| Look-ahead monitor | Every ACT and PRE must serve the oldest waiting request of its bank |
| Exact latency | Hit, closed bank, conflict, other bank |
| Reset | While idle (the data must survive) and in the middle of traffic |
| Coverage | The test **fails** if a difficult case never happened |

### Bugs the first testbench missed
My first bug-injection run missed three bugs, and the second one two. Each miss was a hole in the *testbench*:
1. **Look-ahead closes a row that an older request still needs.** The row is simply opened again. The data is right, only slower, so a data check alone will never notice. The look-ahead monitor now does.
2. **A refresh is lost if a new one falls due in the same clock.** This almost never happens in normal traffic. A small test of the counter alone makes it happen 391 times.
3. **Two bugs lock the controller up.** The testbench waited politely for ever and reported nothing. Now a watchdog reports it.

## Waveform
Two writes to banks 0 and 1, both read back, then a read from another row of bank 0:
- ACT for bank 1 is sent at 335 ns, while bank 0 is still receiving A0 to A3. This is the look-ahead: B0 follows A3 without a gap.
- `PRE, ACT, RD` at 455 to 495 ns is the row conflict. Part of it is hidden behind the burst that is still running.
- The last answer is X, because that row was never written.
- `dq` shows the narrow valid window of the read data.

![waveform](docs/waveform.png)

## On a real board
Simulation passes, but these points need care on hardware:
- **The capture window is narrow.** At 167 MHz with CAS latency 3, data becomes valid 2 x 6 + 5.4 = 17.4 ns after the READ edge, plus 0.5 ns wire delay in my model. It is captured at 18 ns, which leaves 0.1 ns. The input flip-flop needs more setup time than that. Boards solve this by shifting the clock of the SDRAM with a PLL. The right shift comes from timing analysis, and this project doesn't do that step.
- **Put the pin registers into the I/O cells.** All outputs come straight from flip-flops for this reason.
- **`dq` must become one bidirectional pin:** `assign dq = oe ? dq_o : 'z`.
- **A reset during traffic** leaves a row open while the power-up wait runs again, longer than the 120 us that the datasheet allows (tRAS maximum). Don't rely on the memory contents after that.

## Run it
```bash
make sim       # about 2 minutes
make lint
make synth
make perf      # about 2 minutes, the speed table
make bugs      # several minutes
```

## Interview questions
1. **SRAM or DRAM?** SRAM keeps a bit in a 6-transistor latch: fast, large, no refresh. DRAM uses one transistor and a capacitor: small and cheap, but it needs refresh, and reading destroys the cell content until the row is written back.
2. **Why must a row be opened first?** The cell's charge is too small to drive a data pin. Sense amplifiers read a whole row, amplify it, and write it back at the same time.
3. **What do tRCD, CL and tRP mean?** Open a row, read from an open row, close a row. A "2-2-2" memory needs 2 clocks for each.
4. **What is a row hit, and why does it matter?** The row is already open, so only RD is needed. In this design a hit answers in 8 clocks and a conflict in 12.
5. **Why is the address map row, bank, column?** Sequential traffic then moves to another *bank* at the end of a row, and look-ahead can open it in time.
6. **How often is refresh needed, and what does it cost?** 8192 times in 64 ms, so every 7.81 us. Each takes 7 clocks plus closing and reopening rows, about 1% at 100 MHz.
7. **Can refresh be postponed?** Yes, as long as each row is refreshed within 64 ms. Waiting for an idle moment hides the cost, but doing several in one go makes the worst-case latency longer.
8. **Why an empty clock between read and write?** The chip needs a few nanoseconds to release the bus. Without the gap both sides drive it, which wastes power and can damage the drivers.
9. **What does DQM do?** It masks single bytes. For writes it acts at once, for reads two clocks later.
10. **What is special about A10?** During PRE it means "all banks", during RD/WR it means auto precharge. That is why it is never a column bit.
11. **How would you check a memory controller?** With a chip model that checks every timing rule independently, a data scoreboard, and measured speed. Bad scheduling gives correct but slow results.
12. **How is DDR different?** Data on both clock edges, a strobe (DQS) that travels with the data, more banks, on-die termination, and training to find the capture window. The commands and most timing names are the same.

## Extensions to try
Reorder requests (first-ready, first-come-first-served), add an AXI4 port, add self refresh and power-down, or merge small writes into full bursts.

Timing values are from the [Micron MT48LC16M16A2 datasheet](https://xdevs.com/doc/_Datasheets/RAM.SDRAM/MT48LC16M16A2P.pdf). The RTL and the chip model are my own code.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
