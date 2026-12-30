# FSM Set: Traffic Light, Vending Machine and Elevator (Verilog)

Three classic state machine questions, built the way a real product needs them: with a safety monitor, coins that can run out, and passengers who must arrive.

| Item | Value |
|---|---|
| Traffic light | Two roads, pedestrians, emergency priority, night mode, binary or one-hot states, independent lamp monitor |
| Vending machine | 5, 10 and 20 rupee coins, 4 items, change from the coins really inside, refund on motor jam |
| Elevator | Number of floors is a parameter (simulated with 2 to 8), collective control, door safety, fire recall, fault detection |
| Simulation | **24,877,769** checks in 6 runs, 0 errors |
| Formal | 11 unbounded proofs for small sizes, for example "no elevator call waits for ever"; 3 limits shown to be exact; 4 planted bugs found |
| Bug injection | 47 deliberate bugs, all caught |
| Upset experiment | State bits flipped in the gate netlists; one machine can die because of the synthesis tool |
| Lint | Verilator `-Wall`: clean (declaration-filename message is off) |
| Synthesis (Yosys) | Traffic light with monitor 396 cells, 47 flops; vending machine 864 cells, 92 flops; elevator (6 floors) 758 cells, 54 flops |

## Block diagram
```mermaid
flowchart LR
    subgraph T[traffic_top]
        A[cars, buttons,<br/>emergency, night] --> B[traffic_light<br/>8 states + timer]
        B -->|lamps| M[conflict_monitor]
        B --> O[lamps, or flashing red]
        M -->|fault| O
    end
    subgraph V[vending_machine]
        C[coin acceptor] --> D[FSM: 4 states]
        E[buttons] --> D
        D <--> F[credit, coin tubes, stock]
        D --> G[item motor]
        D -->|valid / ready| H[change hopper]
    end
    subgraph L[elevator_ctrl]
        I[hall and car buttons] --> J[call memory]
        J --> K[FSM: 7 states]
        S[floor and door sensors] --> K
        K --> N[motor, door, arrows]
    end
```

## The common recipe
1. **Draw the states first.** A state is something the machine *does* for a while: "main green", "door closing". A number such as "12 seconds left" is not a state. It belongs in a counter next to the FSM.
2. **FSM plus datapath.** The vending machine has 4 states, not one state per amount of money. The money is a register.
3. **Remember short requests.** A button press lasts a moment. A flop holds it until it is served.
4. **Moore outputs.** Lamps and motors depend on the state, not directly on buttons. The one exception is deliberate: the door contact cuts the elevator motor in plain logic.
5. **Decide in one place.** The traffic light picks the next road only at the end of "all red". That makes it easy to prove.

All inputs are expected to be synchronised and debounced already.

## 1. Traffic light
```mermaid
stateDiagram-v2
    [*] --> ALLRED
    ALLRED --> MAIN_G: nobody else, or its turn
    ALLRED --> WALK: button, after main
    ALLRED --> SIDE_G: side car
    ALLRED --> FLASH: night
    MAIN_G --> MAIN_Y: min time and someone waits
    MAIN_Y --> ALLRED
    SIDE_G --> SIDE_Y: min time and no more cars
    SIDE_Y --> ALLRED
    WALK --> CLEAR
    CLEAR --> ALLRED
    FLASH --> ALLRED
```
- A green lasts at least its minimum. It gets longer while cars arrive, up to a maximum if somebody else waits.
- The order is main, pedestrians, side road. With this fixed order the longest wait can be calculated: 36 ticks for a side car and 41 for a pedestrian.
- An emergency vehicle gets green through the normal way: yellow and all-red are never skipped. "Walk" can be cut short, but the time to finish crossing can't.
- `conflict_monitor` sees only the lamps. Two open roads, a dark signal, two lamps on one signal or a missing or short yellow give flashing red until reset. Real crossings have such a separate unit.

![Traffic light](docs/waveform.png)

`main_o` and `side_o` are {red, yellow, green}: 4 is red, 2 yellow, 1 green. One press at 205 ns starts yellow (state 2) after the minimum green. Then come all red (0), walk (5), clear (6), all red and side green (3).

## 2. Vending machine
| State | Job |
|---|---|
| IDLE | Take coins, wait for a button, refund after 30 idle ticks |
| CHECK | One clock: sold out? enough money? can the change be paid? |
| VEND | Motor runs until the drop sensor sees the item, or 8 ticks |
| PAY | Return the remaining credit coin by coin |

- **Money is taken only when the item falls.** If the motor jams, the full credit is returned and the item counts as sold out.
- **Change can be impossible.** Two 20s in, 35 to pay and no 5 inside: the machine says "no change" *before* it sells. The customer can then press cancel.
- **Largest coin first is enough** because 5 divides 10 and 10 divides 20. With coins of 1, 3 and 4 it would fail: 6 = 3 + 3, but the rule starts with a 4.
- **A refund is always possible.** Accepted coins go into the same tubes that give change. A tube holds 31 coins and the credit limit is 20 units, so a full tube is never a problem. The formal proof shows this.
- **Nothing is lost in one clock.** A coin that arrives together with a button is counted, because CHECK looks at the credit one clock later.

![Vending machine](docs/vending.png)

Amounts are in units of 5 rupees. Two 20s give a credit of 8. The item costs 7. When `drop` comes, 1 unit is left, and `pay_valid` waits for `pay_ready`.

## 3. Elevator
**The rule (LOOK):** keep going while there are calls ahead. On the way, stop for car calls and for hall calls in the *same* direction. Then turn round.

1. **HOME.** After reset the position is unknown. The car goes down until it sees a floor sensor.
2. **MOVE.** At each new floor the controller asks: car call here? hall call in my direction? nothing ahead? Any "yes" stops the car.
3. **OPENING, OPEN, CLOSING.** The arrow shows which direction is served. Only that hall call is cleared; people who want the other direction keep their lamp.
4. **Door closed: what next?** First calls ahead, then the opposite call at this floor, then calls behind. Each step changes something, so nobody can keep the lift at one floor.
5. **FAULT.** Motor on but no sensor for too long, impossible sensors, or a door that opens during travel. The motor stays off until reset.

Small rules that matter in practice:
- Only a **new** press counts. A stuck button makes one call, not an endless one.
- After 12 ticks, tapping buttons no longer holds the door. The light barrier and overload always do.
- The close button works only after 2 ticks, so that people can get out.

![Elevator](docs/elevator.png)

Calls at 2050 ns: up at floor 1, down at floor 2, car call to floor 3. The lift stops at 1, **passes 2** because that call goes down, turns at 3 and then serves 2.

## Test plan
| Test | How it is checked | Result |
|---|---|---|
| Traffic light | Reference timetable without RTL states, every lamp on every clock, binary and one-hot side by side, two sets of times, emergency and night at every second of a cycle, 6 kinds of lamp fault | 6,530,482 checks, 0 errors |
| Vending machine | An accountant that finds change by trying every combination; money inside is added up every clock; coins, buttons and service in the same clock; jams; empty and full tubes | 1,861,202 checks, 0 errors |
| Elevator, 2, 6, 8 floors | Passengers with a home floor and a destination; own list of calls; every stop and every passed floor judged; fire in every clock around an arrival; 4 kinds of fault | 16,486,085 checks, 16,488 passengers, 0 errors |

The elevator test was also run with 3 seeds and 2, 3, 4 and 6 floors: 12 runs, 0 errors. `make sim` uses only the first seed.

### Real bugs found while building this
- **Monitor, night mode.** Leaving night mode ended a flashing yellow early, and the monitor called it "yellow too short". Only a yellow after a green is measured now.
- **Monitor, one clock.** The lamps are one clock behind the state, but the monitor got the tick at once. When ticks came close together, a full yellow was counted one tick short.
- **Elevator, lost press.** A button pressed in the very clock in which the door started to close was cleared without being served.
- **Elevator, close button.** Someone pressed "close" two clocks after the door opened, and a passenger was carried away from his floor. No signal-level check saw this. The passenger did.
- **Two holes in the tests.** Planted bugs showed that two situations of one clock were never reached: the lost press above, and fire during an arrival. Both now have their own directed test.

### Formal proofs
```
PROVED     never two roads open, people only with red, green then yellow, no false alarm
PROVED     binary and one-hot version give the same lamps for ever
PROVED     a side car waits 38 ticks at most, measured on the lamps
FOUND      the same limit one tick lower (in clock 47)
PROVED     a pedestrian waits 41 ticks at most
FOUND      the same limit one tick lower (in clock 58)
PROVED     4 floors: stays in the shaft, moves only with a closed door, opens only at a floor
PROVED     4 floors: every call is answered after 6 floor arrivals at most
PROVED     4 floors: at most one second opening while somebody waits elsewhere
PROVED     credit can always be paid back, coins exist, no money appears or disappears
```
The full list is in `sim/formal.log`.
- The waiting times hold while there is no emergency and no night mode. Seen from outside, on the lamps, the side car limit is 38 in place of the calculated 36, because the outputs are registered.
- The elevator proofs use 3 and 4 floors and short door times. The solver chooses the speed of car and door. They count floor arrivals, not seconds: a person can block the door for ever.
- "2(N-1) floor arrivals" is the exact worst case: a call just missed, up to the top, down to the bottom and back.
- One early proof passed with **0 flip-flops** in it. Yosys did not connect a signal name that pointed inside the design, so it became a loose wire and the property was about nothing. The script now stops on that warning. Always check that a proof can fail: every kind of proof here also has a planted bug.

### Upset experiment
What if radiation flips one bit of the state register? `make upset` does this in the synthesised netlists:

| Machine | Flips | Carried on | Stopped safely by the monitor | Dead until reset |
|---|---|---|---|---|
| Traffic light, binary | 300 | 201 | 99 | 0 |
| Traffic light, one-hot | 800 | 536 | 264 | 0 |
| Vending machine, codes as written | 8 | 8 | - | 0 |
| Vending machine, default synthesis | 16 | 12 | - | **4** |

The vending machine has 4 states in 2 bits, so the RTL has no illegal state. But Yosys recognised the FSM and **recoded it to one-hot** with 4 flops. If the only 1 is flipped to 0, no state is active and the machine never reacts again. `synth -nofsm` keeps the codes from the RTL. "I wrote a `default` branch" says nothing about the gates; look at the synthesis report.

"Carried on" doesn't mean "correct". A flip can jump to another legal state, for example from IDLE to VEND, and give an item without a check.

## What is not covered
- Synchronisers and debouncing for buttons and sensors.
- Real elevator needs: smooth speed control, relevelling, mechanical brakes and a certified safety chain. This is a learning project, not a safety product.
- The formal proofs don't cover 6 or 8 floors, and don't cover fault recovery.
- The upset experiment flips only state bits, not timers or lamps.

## Run it
```bash
make sim      # all testbenches, about 4 minutes
make upset    # flip state bits in the gate netlists
make lint
make synth
make bugs     # planted bugs, about 5 minutes
make formal   # needs Z3: pip install z3-solver
make png      # redraw the waveforms
```

## Interview questions
**1. Moore or Mealy?**
Moore outputs depend only on the state, so they change after a clock edge. Mealy outputs also depend on inputs, so they react one clock earlier and may need fewer states, but input glitches pass through. For lamps and motors use Moore, best with output registers.

**2. One, two or three always blocks?**
Two or three: state register, next-state logic, outputs. It is easier to read, and each part can be checked alone. One block works too, but all outputs become registered and one clock late, which people forget.

**3. How do you avoid latches in the next-state block?**
Give every output a default value at the top (`next = state;`), then change it in the case branches.

**4. Binary, one-hot or Gray?**
Binary uses the fewest flops. One-hot uses one flop per state and often faster decoding, and suits FPGAs. Gray changes one bit per step, but only if the machine walks in a fixed order. Measure it: here the one-hot traffic light was *larger*, 552 cells against 396.

**5. Does a `default` branch make an FSM safe?**
Not by itself. A synthesis tool may treat unused codes as unreachable, or recode the states. Use the tool's safe-FSM option, an illegal-state detector or a watchdog, and test the netlist.

**6. How do you build a 30-second state without 30 states?**
One state and a counter that is cleared when the state changes. Leave when the count reaches T-1. With T in place of T-1 you get one tick too many.

**7. How do you guarantee that yellow is never skipped?**
Give green only one exit: yellow. Give yellow only one exit: all red. Emergency and night mode influence *when* green ends, never where it goes.

**8. When does "largest coin first" fail?**
When coin values don't divide each other. With 4, 3 and 1, the amount 6 gives 4+1+1 instead of 3+3. With a limited number of coins it can even find no answer although one exists: 6 with one 4 and two 3s.

**9. A coin and a button arrive in the same clock. What happens?**
Decide it, write it down and test it. Here the coin is added and the check happens one clock later, so it counts.

**10. Why does the elevator not serve the nearest call first?**
Then a busy pair of floors could keep the lift for ever and a far floor would starve. LOOK gives every call a limit of 2(N-1) floor arrivals.

**11. How do you verify "every request is served in the end"?**
Turn it into a limit: count something while the request waits and assert that the count stays below a number. That is a safety property, which simulation and formal tools handle well.

**12. How do you protect the motor from a wrong door state?**
Two layers: the FSM never leaves CLOSING before the door contact says "closed", and the same contact also gates the motor output directly.

## Extensions
- Add synchronisers and debouncers and run the three machines on an FPGA board.
- Green wave: let two crossings talk to each other.
- Add coins of 1 and 2 rupees, or a banknote reader. Does "largest first" still work?
- Two elevators with shared hall calls: which car should go?
- Add a parity bit or a watchdog to the state register and repeat the upset experiment.

---
**Chanakiyan S**, M.Tech VLSI Design, Amrita Vishwa Vidyapeetham, Coimbatore
