# Expected verification results

All values below were obtained by an independent re-implementation of the CPN firing rule and checked against the original CPN Tools reports, which they reproduce exactly (see "Validation"). Running the queries in CPN Tools 4.x should give identical numbers. **The values to report in the paper are the ones CPN Tools produces.**

Input *k* = initial marking `1`("ATC","DATA",k)` on both `p1` and `p2`:

| k | Command |
|---|---------|
| 0 | Create virtual environment |
| 1 | Update virtual environment |
| 2 | Get recommendations (deep neural network) |
| 3 | Get tutorials |
| 4 | Sensor-data command |

`p3` always holds `1`("PW","SDATA",4)`.

## 1. State-space statistics

| Input | v1 nodes | v1 arcs | v2 nodes | v2 arcs | Reduction (nodes) |
|---|---|---|---|---|---|
| 0 | 2235 | 7571 | 1576 | 4513 | 29.5 % |
| 1 | 1515 | 4754 | 1087 | 2993 | 28.3 % |
| 2 | 2235 | 7061 | 1612 | 4481 | 27.9 % |
| 3 | 1305 | 4083 | 934 | 2561 | 28.4 % |
| 4 | 2010 | 7151 | 934 | 2561 | 53.5 % |

For every model and input:
- The SCC graph has as many nodes as the state space, so the model is acyclic and terminating ("No infinite occurrence sequences").
- There is exactly one dead marking, and it is also the unique home marking.
- There are no live transition instances, which is expected for a terminating model.

**Validation.** For inputs 0–3, the v1 numbers match the CPN Tools reports in `results/original_reports/` exactly: nodes, arcs, dead transition instances and best integer bounds.

## 2. Behavioural properties (Metaverse model)

| Property | v1 (original) | v2 (revised) |
|---|---|---|
| P1 mutual exclusion: initialising and refreshing never overlap | **Violated** for input 0 (15 states); holds for inputs 1–4 | Holds, all inputs |
| P2 precedence: predictions only after parameters are loaded | Holds | Holds |
| P3 proper termination: AG EF session closed | Holds for inputs 0–3; **violated for input 4** | Holds, all inputs |
| Clean termination: undelivered packets in the dead marking | **19 / 19 / 25 / 19 / 21** (inputs 0–4) | **0**, all inputs |
| Sensor packets delivered to the virtual environment | Never | Always (1 packet) |

### Design flaws found in v1, and their fixes in v2

1. **F1: broadcast routing (message leakage).** `B5G Network'Transmit Signals` copies every packet to all four outgoing interfaces. Copies whose guard never matches stay in the network forever, which leaves 19–25 orphan packets in the terminal marking.
   *Fix:* addressee-based routing. Each output arc carries `if <addressee condition> then 1`(s,d,t) else empty`:
   - Cloud Server: `s="CS"`
   - Metaverse Engine commands: `s="ME" andalso t<>4`
   - Metaverse Engine sensor path: `s="ME" andalso t=4`
   - Virtual Environment: `s="VE"`
2. **F2: overlapping initialisation and refresh (violates P1).** With input 0, one packet can be refreshing the view while another is still initialising the connection.
   *Fix:* a `session lock` place (colour set UNIT, initial marking `1`()`).
   - The lock is taken by `Initiate Connection`, `Prepare Loading` and `Create Ecosystem`.
   - It is released by `Enter Virtual Environment` and `Update Virtual Environment`.
   - The guard of `Prepare Loading` becomes `[s="VE" andalso t<>0]`, so a create command (t = 0) always goes through initialisation.
3. **F3: undeliverable sensor data (violates P3 for input 4).** Sensor packets (t = 4) reach `Metaverse Engine'processing request`, where no transition accepts them. With input 4 the session can never be closed.
   *Fix:* this is resolved by the routing fix (F1), which sends t = 4 packets to `Get Sensor Data`, combined with the new `Prepare Loading` guard.

## 3. Dead transition instances (v2)

| Input | Dead transition instances |
|---|---|
| 0 | Cloud Offloading, Process Results, Caching, Execute Intensive Computations, Get Recommendations, Get Tutorials |
| 1 | As input 0, plus the five Virtual Environment initialisation transitions (Initiate Connection, Enter VE, Create Avatar, Create Digital Twin, Create Ecosystem) |
| 2 | Caching, Get Tutorials, Load Data, Process Motion, plus the five VE initialisation transitions |
| 3 | Cloud Offloading, Process Results, Execute Intensive Computations, Get Recommendations, Load Data, Process Motion, plus the five VE initialisation transitions |
| 4 | Every transition except the sensor path (Get Sensor Data → Preprocess Data → Execute Local Computation) and the VE refresh path (Prepare Loading → Update VE) |

Each dead transition belongs to a service the selected command does not use, so all of them are dead by design.

**Note on the published table.** The preprint's Table 5 lists "nil" for the Virtual Environment in input 3. The CPN Tools report for input 3 shows that the five VE initialisation transitions are dead.

## 4. Best integer upper bounds

See `bounds_metaverse.csv`. In v2, every network interface place holds at most 3 tokens; in v1 the bound is up to 8. `session lock` is 1-bounded in every input, which is what enforces P1.

## 5. ATC Operations subnet (ATC_Operations.cpn, 2 aircraft)

| Model | Nodes | Arcs | P4 runway separation | P5 advisory before clearance | P6 AG EF all landed |
|---|---|---|---|---|---|
| ATC_Operations | 60 | 96 | Holds | Holds | Holds |
| Mutant: `Runway Free` removed | 64 | 112 | **Violated (4 states)** | Holds | Holds |

With 3 aircraft: 432 nodes and 972 arcs; P4–P6 all hold. In the mutant, P4 is violated in 80 states.
