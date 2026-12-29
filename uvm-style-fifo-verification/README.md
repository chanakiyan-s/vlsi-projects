# UVM-Style Verification of a FIFO, with the UVM Machinery Built from Scratch (SystemVerilog)

The design here is a small synchronous FIFO. The real subject is the **testbench**: agents, sequences, a scoreboard, a factory, a configuration database and functional coverage, arranged as in an industrial UVM environment.

UVM itself needs a commercial simulator or a recent Verilator. So this project contains its own class library, **mini-UVM** (`tb/mini_uvm_pkg.sv`, about 550 lines), which works the same way and runs on the free Verilator 5.020 from `apt`. After reading it, you know what `uvm_config_db::get` or `start_item` really does.

> This is **not** the Accellera UVM library. Names use `mu_` in place of `uvm_`, and many UVM features are left out. In an interview, call it "a UVM-style environment on a mini-UVM library that I can explain line by line", not "a UVM project".

| Item | Value |
|---|---|
| Design under test | `sync_fifo`: any depth from 2, almost flags, flush, overflow and underflow, standard or first-word fall-through (FWFT) read |
| Regression | 9 tests, 6 FIFO configurations, several seeds: **810 runs, 810 passed** |
| Checks | 74,040,250 checks in 8,277,376 clocks, 851,488 words compared, 0 errors ([sim.log](sim/sim.log)) |
| Functional coverage | 100% of 64 bins in each configuration (43 bins for depth 2) |
| Code coverage of the RTL | 100% line, branch and toggle in two configurations ([code_coverage.log](sim/code_coverage.log)) |
| Bug injection | **26 deliberate bugs, all caught** ([bugs.log](sim/bugs.log)) |
| Library self-test | 36 checks on the mini-UVM library itself |
| Lint | Verilator `-Wall` on the RTL: clean in all 6 configurations |
| Synthesis (Yosys) | 399 generic cells, 152 flip-flops (128 of them are storage) for 16 x 8 bits |

## Block diagram
```mermaid
flowchart TB
  subgraph TEST["test (chosen with +TEST=name)"]
    VS[virtual sequence]
    subgraph ENV[env]
      VSQR[virtual sequencer]
      subgraph WA[write agent]
        WS[sequencer] --> WD[driver]
        WM[monitor]
      end
      subgraph RA[read agent]
        RS[sequencer] --> RD[driver]
        RM[monitor]
      end
      subgraph CA[control agent]
        CS[sequencer] --> CD[driver: flush, reset]
        CM[cycle monitor]
      end
      SB[scoreboard:<br/>words in = words out]
      MOD[reference model:<br/>every output, every clock]
      COV[functional coverage]
    end
  end
  VS --> VSQR
  VSQR --> WS & RS & CS
  WD & RD & CD --> IF[[fifo_if]]
  IF <--> DUT[sync_fifo]
  SVA[bound assertions] -.-> DUT
  IF --> WM & RM & CM
  WM & RM -->|analysis port| SB
  CM -->|analysis port| SB & MOD & COV
```

## Files
| File | Content |
|---|---|
| `rtl/sync_fifo.v` | The design |
| `tb/mini_uvm_pkg.sv` | The class library |
| `tb/env/fifo_items.svh` | Configuration object and transactions |
| `tb/env/fifo_agents.svh` | Drivers, monitors, agents |
| `tb/env/fifo_checkers.svh` | Scoreboard, reference model, coverage |
| `tb/env/fifo_seqs.svh`, `fifo_tests.svh` | Sequences and tests |
| `tb/fifo_sva.sv` | 16 assertion rules, attached with `bind` |
| `tb/lib_selftest.sv` | Tests for the library |

## How it works, step by step
1. **Registration.** Every class has a line like `` `mu_component_utils(fifo_wr_driver) ``. It creates a small proxy object that adds itself to the factory before time 0. So the factory can build a class when it is given only its name as text.
2. **`run_test`.** `tb_top` puts the configuration (with the virtual interface) into the config database and calls `run_test("random_test")`. The factory builds that test.
3. **Build phase, top-down.** The test creates the env, the env creates the agents, the agents create their drivers and monitors. A parent must exist before its children can.
4. **Connect phase, bottom-up.** Each driver gets its sequencer, and each monitor's analysis port gets its listeners.
5. **Run phase, all in parallel.** Every component's `run_phase` is its own process. The test *raises an objection*, starts its virtual sequence, and *drops the objection* at the end. When none is left, the run phase is over.
6. **One item's journey:**

```mermaid
sequenceDiagram
  participant S as Sequence
  participant Q as Sequencer
  participant D as Driver
  participant P as DUT pins
  D->>Q: get_next_item (waits)
  S->>Q: start_item (asks for a turn)
  Q-->>S: granted: driver is ready and you won
  S->>S: randomise the item
  S->>Q: finish_item (sends it)
  Q-->>D: item
  D->>P: drives wr_en and wdata for one clock
  D->>Q: item_done
  Q-->>S: finish_item returns
```

7. **Monitors watch the pins**, never the driver's items. They must report what really happened, also when no driver exists.
8. **Check and report phases** look for words that never came out, print the result, and write the coverage file.

### Mini-UVM and real UVM
| Here | In UVM | Note |
|---|---|---|
| `mu_component`, `mu_object` | `uvm_component`, `uvm_object` | A component lives in the tree for the whole run. Objects come and go |
| `` `mu_component_utils(T) `` and `T::type_id::create("x", this)` | the same with `uvm_` | `new` would work, but it could not be overridden |
| `mu_factory::set_type_override("a", "b")` | `set_type_override_by_name` | An instance override with a path is also here |
| `mu_config_db #(T)::set / get` | `uvm_config_db` | Same path rules with `*`; the last matching `set` wins here (UVM also gives priority to higher components during build) |
| `get_next_item`, `item_done`, `start_item`, `finish_item` | the same | |
| `lock`, priorities | the same, plus `grab` and more arbitration modes | |
| `mu_analysis_port`, `mu_analysis_fifo` | `uvm_analysis_port`, `uvm_tlm_analysis_fifo` | |
| `raise_objection()` | `phase.raise_objection(this)` | There is no phase object here |
| `mu_coverpoint` | `covergroup` | See below |
| `do_randomize()` | `constraint` and `randomize()` | See below |

### What you would write in a commercial simulator
Verilator 5.020 has no covergroups and ignores constraints, so both are written out as ordinary code. In a full simulator they would look like this (shown for learning, not compiled here):
```systemverilog
constraint c_data  { data dist { 0 := 10, '1 := 10, [1:254] :/ 80 }; }

covergroup cg;
  cp_level : coverpoint count { bins empty = {0}; bins one = {1}; bins middle = {[2:14]};
                                bins full_m1 = {15}; bins full = {16}; }
  cp_op    : coverpoint {wr_en, rd_en};
  x_level_op : cross cp_level, cp_op;
endgroup
```

## Three checkers, and what each one is good for
The same traffic is checked in three independent ways:

| Checker | Sees | Trusts | Bugs found |
|---|---|---|---|
| Scoreboard | Words in, words out | The DUT's `full`, `empty` and `rvalid` | 16 of 26 |
| Assertions (SVA) | Control signals only, no data | Nothing, but knows no data | 15 of 26 |
| Cycle-accurate model | All inputs, predicts all outputs | Nothing | 26 of 26 |

Some of the planted bugs (full list in `bugs.log`):

| Bug | Scoreboard | Model | SVA |
|---|---|---|---|
| `full` one word too early | **missed** | caught | caught |
| `full` never raised | caught | caught | caught |
| `almost_full` uses `>` in place of `>=` | **missed** | caught | caught |
| Overflow not raised if a read comes too | **missed** | caught | caught |
| Flush does not clear the read pointer | caught | caught | **missed** |
| One data bit stuck at 0 | caught | caught | **missed** |
| `rdata` changes between reads | **missed** | caught | **missed** |
| Reset is synchronous, not asynchronous | **missed** | caught | **missed** |

A FIFO that calls itself full at 15 words is a perfect FIFO in the eyes of the scoreboard: no word is lost. It only wastes a word. **A scoreboard that trusts the DUT's flags cannot check the flags.**

So why not use only the model? It must match the design clock by clock, so any harmless timing change (one more pipeline stage) breaks it. The scoreboard would survive. Real projects use scoreboards for data and assertions for signal rules, and build a cycle-accurate model only for small blocks.

`smoke_test` alone finds 14 of the 26 bugs. Each of the random tests finds all 26, but see the next section.

## Which test style reaches coverage fastest?
Average of 20 seeds for the random styles (`make curve`):

![coverage curves](docs/coverage.png)

| DEPTH = 16, after | 1,000 clocks | 10,000 clocks | 100,000 clocks |
|---|---|---|---|
| Uniform random | 59.2% | 82.2% | 95.2% |
| Random with moods | 58.4% | 78.1% | 97.6% |
| Directed tests | 57.8% | 100.0% | 100.0% |

| DEPTH = 64, after | 1,000 clocks | 10,000 clocks | 100,000 clocks |
|---|---|---|---|
| Uniform random | 49.2% | 61.6% | 63.4% |
| Random with moods | 38.0% | 65.8% | 86.7% |
| Directed tests | 53.1% | 57.8% | 100.0% |

- **Uniform random** gives each signal a fair coin on every clock. Reads and writes then balance out, and a flush comes about every 64 clocks. A 64-word FIFO almost never fills up, so the curve goes flat. **More simulation time hardly helps.**
- **Random with moods** plays episodes: a fast writer with a slow reader, then the opposite, and so on. This pushes the FIFO to both ends. In a UVM project you do the same with constraints and `dist` weights.
- **Directed tests** reach every bin, because I wrote them with the bins in mind. That is also their weakness: they only find what somebody thought of.

The usual flow is to run constrained random first, look at the holes in the coverage report, and close the last ones with directed sequences.

## Test plan
| Test | What it does |
|---|---|
| `smoke_test` | Polite traffic: any overflow or underflow is an error |
| `fill_drain_test` | Past full, past empty, several laps |
| `streaming_test` | Read and write in the same clock at every fill level |
| `boundary_test` | Read and write collide at full and at empty |
| `flush_test`, `reset_test` | Clear at 5 fill levels with idle, read, write and both |
| `random_test` | Random episodes with flushes and resets in the middle |
| `override_test` | `random_test`, but the factory swaps the write item for one with corner-case data (0, all ones, 55, AA, single bits). No other line changes |
| `uniform_test` | Fair-coin traffic, for comparison |

| Configuration | Why |
|---|---|
| 16 x 8, standard and FWFT | The normal cases |
| 5 x 32 and 7 x 13 | Depth is not a power of two, so pointers must wrap by hand |
| 2 x 1 | Smallest FIFO: "one word" and "one free place" are the same level |
| 64 x 16 | Deep: hard to fill by luck |

## Waveform
`fill_drain_test`: 19 writes go to a 16-word FIFO. `full` rises, the last three are refused, and `overflow` is high for three clocks. Then come 19 reads: 16 words in the same order, then `underflow` for three clocks. Inputs change on the falling edge, far away from the rising edge where the DUT samples them.

![waveform](docs/waveform.png)

## Mistakes I made here that are worth knowing
1. **My test could hang, and one seed did not show it.** In `boundary_test`, some words could be left in the FIFO after a round. The next round then waited for 16 free places that never came. With seed 1 it passed. With other seeds, about one run in four hung. The FIFO was fine; the test was wrong. Now each test runs with several seeds, and the watchdog ends any run that hangs.
2. **A high-priority sequence lost its turn.** After `item_done`, my driver asked for the next item at once, before the high-priority sequence could ask again. So the low-priority one won. The library self-test found it. UVM has a step for this, `wait_for_sequences()`, and now the mini library has one too.
3. **An impossible coverage bin.** "A run of 2 to DEPTH-1 writes" cannot exist when DEPTH is 2. A bin that can never be hit must be ignored *with a reason*, not chased and not silently deleted.
4. **Three monitors, one clock edge, no fixed order.** If the scoreboard acted at once, the result would depend on which monitor ran first. So it collects everything into analysis fifos and handles it at the falling edge in a fixed order: reads, flush, writes.

### Verilator 5.020 notes
- Driving DUT inputs directly through a virtual interface stopped with "Input combinational region did not converge" when combinational logic used them. Here the drivers write `*_drv` signals and `tb_top` moves them to the pins at the falling edge.
- Clocking blocks cannot be used through a virtual interface, and `#0` inside a class task crashes.
- With default settings the C++ build took almost 2 minutes. Making one big file (`--output-split 0`, see `tools/build.sh`) cut that to about 26 seconds.
- Verilator has only 0 and 1. A missing reset that would show X in another simulator shows a 0 here.

## Run it
You need Verilator 5.020 or newer, Yosys, Python 3 and matplotlib.
```bash
make sim       # everything, about 4 minutes
make quick     # one configuration, all tests
make run TEST=flush_test SEED=7 VERBOSITY=200    # one test, prints the component tree
make run CFG="32 5 4 1 0" TEST=random_test       # after "make clean": another FIFO (DW DEPTH AF AE FWFT)
make lint
make synth
make bugs      # 26 bugs x 9 tests, about 6 minutes
make curve     # coverage curves
make codecov   # code coverage of the RTL
make png       # redraw the waveform
```

## Interview questions
1. **Why use the factory and not `new`?** So a test can swap a class without touching the environment. `override_test` changes the write data in one line.
2. **Difference between `uvm_object` and `uvm_component`?** A component has a parent, a place in the tree and phases, and lives for the whole simulation. An object (item, sequence, configuration) is created and thrown away at any time.
3. **Why is build top-down and connect bottom-up?** Children are created inside the parent's build phase, so the parent must run first. Connect needs all of them to exist already. Its order rarely matters.
4. **What happens between `start_item` and `finish_item`?** `start_item` returns when the driver is ready and the sequence has won arbitration. The item is randomised then, as late as possible, so it can use the newest state. `finish_item` hands it over and waits for `item_done`.
5. **Why does the monitor not take the data from the driver?** Then a driver bug would also be in the "expected" data. And a passive agent, for example at chip level, has no driver.
6. **What is an analysis port?** A one-to-many broadcast with `write()`. It takes no time, and it works with zero listeners. The monitor does not know who listens.
7. **What is a virtual sequence for?** It coordinates several agents, for example "fill to 15 words, then start a read, a write and a flush in the same clock".
8. **What happens if nobody raises an objection?** In UVM the run phase ends at time 0. The test "passes" after doing nothing. The scoreboard here reports an error if no word was compared.
9. **Code coverage is 100%. Are we done?** No. It says each line ran, not that the result was checked, or that the interesting combinations happened. Functional coverage answers the second question, and bug injection helps with the first.
10. **How can functional coverage be 100% with a bug left?** If nobody wrote a bin for that situation, or if no checker looked at the result.
11. **What does `bind` do?** It puts the assertion module inside the DUT from another file, so the RTL stays unchanged.
12. **Why is a write refused at full, even if a read frees a place in the same clock?** Accepting it would make a path from `rd_en` to the write logic. Refusing is simpler and faster, but costs one clock at the boundary. Both are valid: it must be written down, and tested.

## Extensions to try
Add response items from the driver to the sequence, `grab()` in the sequencer, a passive agent, or a register interface with a small register model. With access to a commercial simulator (EDA Playground has free ones), port the environment to real UVM: the structure stays, and the `mu_` names map as in the table above.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
