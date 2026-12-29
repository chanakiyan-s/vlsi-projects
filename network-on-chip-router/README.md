# Network-on-Chip Router and Mesh (Verilog)

A five-port router with virtual channels, wormhole switching and credit flow control, and a mesh of any size built from it. The project also shows a real **routing deadlock**: it makes one happen in the RTL, explains it with a graph, and fixes it.

| Item | Value |
|---|---|
| Ports | Local, North, East, South, West |
| Defaults | 2 virtual channels (VCs), 5 flits of buffer per VC, 32 data bits per flit |
| Latency | 3 clocks per router on an empty network |
| Speed | 1 flit per clock on every port, all five at once |
| Routing | XY, YX, or both mixed safely on separate VCs (O1TURN) |
| `make sim` (Icarus) | **2,862,001 checks, 0 errors**: 7 router configurations and a 3x2 mesh |
| `make long` (Verilator) | **16,606,520 checks, 0 errors**: the same routers and 9 meshes |
| `make load` (8x8 mesh) | 9,987,676 packets measured in 360 runs, all flits checked, 0 errors |
| Bug injection | 24 deliberate bugs, all caught |
| Lint | Verilator `-Wall`: clean for router and mesh in 6 configurations |
| Synthesis (Yosys) | 9,522 generic cells, 2,185 of them flip-flops (default router) |

## Why a network on a chip?
A shared bus carries one transfer at a time, so it gets slower for everyone as cores are added. In a mesh, every link works at the same time. AI accelerators, many-core processors and large FPGAs use such networks.

## Block diagram
```mermaid
flowchart LR
    subgraph IN[Input port, 5 of them]
      F0[VC 0 FIFO] --> S0[Route, state]
      F1[VC 1 FIFO] --> S1[Route, state]
    end
    LINK[Link in<br/>valid, vc, flit] --> F0
    LINK --> F1
    S0 --> VA[VC allocation<br/>who gets a free VC<br/>on the next link?]
    S1 --> VA
    VA --> SA[Switch allocation<br/>1: one VC per input<br/>2: one input per output]
    SA --> XB[5x5 crossbar] --> OR[Output register] --> OUT[Link out]
    CR[Credit counters<br/>free slots in the next router] --> SA
    OUT -.credit returns.-> CR
    F0 -.credit to the previous router.-> LINK
```

| File | Job |
|---|---|
| `flit_fifo.v` | Buffer of one VC |
| `route_compute.v` | Which output port? |
| `input_port.v` | FIFOs, and the state of each VC |
| `output_port.v` | Credits, free VCs, output register |
| `rr_arb.v` | Round-robin arbiter |
| `noc_router.v`, `noc_mesh.v` | The router, and a mesh of them |

## Words you need
- **Packet and flit.** A packet is cut into flits, one per clock on a link. The **head** flit carries the destination. The **tail** flit ends the packet. A flit is `{tail, head, data}`. A packet with one flit is head and tail at once.
- **Wormhole switching.** A router forwards the head at once and doesn't wait for the whole packet. A long packet stretches over several routers, so buffers can be smaller than a packet.
- **Virtual channel.** Several buffers share one physical link. If the packet in VC 0 is blocked, a packet in VC 1 can still pass.
- **Credit.** The sender counts the free slots in the next buffer. Sending takes one credit, and a freed slot gives it back. The buffer can never overflow.

Head data: bits `[XW-1:0]` destination x, then `YW` bits destination y, then one bit `yx` (routing order). The rest is yours.

## How it works, clock by clock
1. **Buffer write.** The flit goes into the FIFO of its VC.
2. **Route and VC allocation.** Only for the head. The route comes from comparing coordinates. Then the packet reserves a free VC on the output link. It keeps this VC until its tail has left, so two packets never mix inside one VC.
3. **Switch allocation and crossbar.** Each input port proposes one VC that has a flit *and* a credit. Each output then picks one of the proposing inputs. The winner goes through the crossbar into the output register.

So a head on the input wires is on the output wires 3 clocks later. The next flits follow with one per clock.

**A detail in stage 1.** The priority of the input's arbiter moves on only if the proposal also wins stage 2. Otherwise a VC could lose its turn without having sent anything.

**Broken senders.** A flit without a head in front of it is thrown away and its credit is returned, so it can't block a VC for ever.

## How deep must the buffers be?
A slot can be used again only after a full trip: sent (1), on the wire (2), forwarded (3), credit on the wire (4). That is **4 clocks**, so with fewer than 4 slots the link must pause. The testbench measures it from the spacing of the flits:

| Buffer per VC | One long stream across the mesh | Why |
|---|---|---|
| 1 | 0.24 flits per clock | about 1 flit in 4 clocks |
| 2 | 0.42 | about 2 in 4 |
| 3 | 0.59 | less than 3 in 4 |
| 4 | 0.80 | see below |
| 5 | 0.94 (= 16/17) | full speed for 16-flit packets, with one gap between packets |

My first estimate said that 4 slots are enough. The test failed, and the test was right to: a *head* spends one more clock on VC allocation, so its slot takes 5 clocks. The delays add up over the routers on the way. That's why the default depth is 5.

(The depths were measured on meshes of different sizes, from 2x2 to 5x3, so compare them as a trend.)

## The deadlock experiment
XY routing sends every packet along X first, then Y. On some traffic this overloads a few links. An obvious improvement: let each packet choose XY or YX at random. I tried that with all packets sharing the same VCs:

| 8x8 mesh, uniform traffic, 10 seeds each | Load 0.1 | Load 0.6 |
|---|---|---|
| 1 VC, shared | 0 of 10 locked up | **10 of 10**, at clock 120 to 215 |
| 2 VCs, shared | 0 of 10 | **10 of 10**, at clock 244 to 355 |
| 4 VCs, shared | 0 of 10 | **10 of 10**, at clock 521 to 701 |
| 2 VCs, XY and YX separate (O1TURN) | not run | 0 of 10 in 20,000 clocks |
| 4 VCs, XY and YX separate (O1TURN) | not run | 0 of 10 in 20,000 clocks |

Three lessons:
1. **At light load the bug is invisible.** A test with friendly traffic passes.
2. **More VCs only delay it.** They help only if they are *separated by rule*.
3. **A simulation that passes can't prove there is no deadlock.** A graph can.

**The graph.** Make each link a node. Draw an arrow from link a to link b if some packet can hold a while it waits for b. If the graph has no cycle, a deadlock is impossible (Dally and Seitz). `make graph` builds it for the 8x8 mesh:

| Routing | Result |
|---|---|
| XY only | No cycle |
| XY and YX, shared VCs | **Cycle**, for example (0,0) > (0,1) > (1,1) > (1,0) > (0,0) |
| XY and YX, separate VCs | No cycle |

Four packets, each holding one side of a square and waiting for the next side: nobody can move. The graph checks the *routing rule*. The testbench checks that the RTL *follows* the rule, by watching every turn in every router.

## Measured performance
![latency](docs/latency.png)

8x8 mesh, 4-flit packets, 5 flits per VC, 20,000 clocks per point. Loads are in flits per node per clock.

- **Empty network:** 22 clocks on average. By hand: about 5.3 hops, so 6.3 routers x 3 clocks, plus 3 clocks for the other flits of the packet.
- **More VCs carry more traffic.** Uniform traffic saturates near 0.23 with 1 VC, 0.36 with 2 and 0.39 with 4. The limit of an 8x8 mesh is 0.5: half of all packets must cross the 16 links (8 each way) in the middle.
- **Bad patterns hurt XY.** On transpose traffic, extra VCs hardly help: XY saturates between 0.12 and 0.15, because all packets of a row turn at the diagonal. The busiest link carries 7 flows, so each gets at most 1/7 = 0.14. O1TURN with 4 VCs still works at 0.28.
- **O1TURN is not free.** With 2 VCs, each packet kind has only one. On uniform traffic it saturates at 0.32 instead of 0.36.

Cost of one router (`make area`, generic cells):

| VCs (5 flits each) | Cells | Flip-flops |
|---|---|---|
| 1 | 5,522 | 1,185 |
| 2 | 9,531 | 2,185 |
| 2, O1TURN | 9,737 | 2,185 |
| 4 | 18,573 | 4,210 |

Most flip-flops are buffers. From 2 to 4 VCs the router doubles in size and uniform traffic gains only about 10 %. (Yosys gives 9,522 cells in `make synth` and 9,531 here for the same router, because the parameters are set in a different way.)

## Waveform
Two packets arrive together, A on Local and B on West, and both go East. A gets VC 0 and B gets VC 1. They share the link flit by flit (`A006, B006, A001, B001, ...`), 3 clocks after they arrived. The credit counters go down when a flit leaves and up after a credit returns. When both happen in the same clock, the counter stays the same.

![waveform](docs/waveform.png)

## Test plan
The reference model is a scoreboard. Each packet is stored when it is created, with a route that is worked out in a different way from the RTL. Every flit that comes out must match.

| Test | What it proves |
|---|---|
| T1 | All 25 input to output paths, every VC: exactly 3 clocks |
| T2 | All five ports busy: 1 flit per clock with 2 or more VCs, exactly 4/5 with 1 VC and 4-flit packets. Exact credit loop timing |
| T3 | Five inputs want one output: each gets the same share |
| T4 | Blocked output: exactly 2 x D flits are taken, and another VC still gets past |
| T5 | Flits without a head are dropped, and their credits return |
| T6 | Random packets, lengths, loads and receiver speeds |
| T7 | Reset in the middle of heavy traffic |
| M1 | Every node to every node: exactly 3 clocks per router |
| M2 | Credit loop between two real routers is exactly 4 clocks |
| M3, M4 | Random, hot spot and opposite corner traffic, and reset under load |
| Always | No overflow, no extra credit, no mixed packets, no forbidden turn. At the end every credit is back and every VC is free |

The last check matters. A lost credit doesn't corrupt data. It only makes the network a little slower, until one day it stops. Both injected wiring bugs in the mesh were found this way.

**Order.** With 1 VC, packets between two nodes stay in order, and the test checks this. With more VCs a packet can overtake an older one. The test counts these cases (7 to 18 % under heavy traffic). The receiver must sort them if order matters.

## Run it
```bash
make sim      # Icarus Verilog, about 2.5 minutes
make lint     # Verilator
make synth    # Yosys
make graph    # deadlock test on the dependency graph
make long     # larger meshes, more traffic (needs Verilator 5)
make load     # latency curves and the deadlock experiment (builds for several minutes)
make bugs     # bug injection
```

## Limits
- A destination outside the mesh is not allowed. Such a packet gets stuck at the border.
- With `O1TURN = 0`, all packets must use the same `yx` value. The router doesn't check this.
- With `O1TURN = 1`, the sender must put XY packets on the lower half of the VCs and YX packets on the upper half.
- If a receiver stops taking flits for ever, the network fills up. Network deadlock freedom assumes that every node keeps receiving.
- The numbers come from simulation and generic synthesis. There is no clock frequency from a real cell library here.

## Interview questions
1. **Wormhole or store-and-forward?** Store-and-forward waits for the whole packet in each router: latency is about hops x packet length. Wormhole forwards the head at once: about hops x router delay + packet length. It also needs smaller buffers.
2. **What does a virtual channel solve?** Head-of-line blocking: a blocked packet no longer blocks the link for others. If the VCs are separated by a rule, they can also break deadlock cycles.
3. **Why is XY routing free of deadlock?** A packet never turns from Y back to X. So a circle of packets that wait for each other can't close.
4. **Deadlock, livelock, starvation?** Deadlock: nobody moves. Livelock: packets move for ever but never arrive (impossible here, because every hop brings the packet closer). Starvation: one packet waits for ever while others pass (round-robin arbiters prevent it).
5. **Why credits and not ready/valid?** With a registered link, `ready` arrives too late: flits are already on the way and need spare room. A credit counter always knows how much room is left, and it works with links of any delay.
6. **How do you size the buffer?** At least the credit round trip times the bandwidth. Here: 4 clocks x 1 flit, plus 1 for the head.
7. **Why does one VC reach only 4/5 of the speed with 4-flit packets?** The VC is free only after the tail has left. The next head then needs a clock for VC allocation. That's one empty clock per packet: 4 of 5. With 2 VCs another packet fills the gap.
8. **How would you make the router faster?** Fewer stages: compute the route one router earlier (look-ahead routing), or do VC and switch allocation in the same clock and cancel wrong guesses (speculation). Higher clock: give the crossbar its own stage.
9. **How can a protocol deadlock happen although the routing is safe?** A memory can't take a new request until it has sent a response, but the responses are stuck behind requests. Fix: separate VCs for requests and responses. AXI's separate channels solve the same problem.

## Extensions to try
Look-ahead routing, a network interface with AXI4-Stream ports, separate VCs for requests and responses, priorities, a torus with a dateline VC, or adaptive routing with an escape VC.

---
Author: **Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
