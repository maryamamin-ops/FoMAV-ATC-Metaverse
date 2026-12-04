# FoMAV: Formal Modelling and Verification of Metaverse Applications — ATC case study

Supplementary material for:

> M. Amin, U. Noor, Z. Rashid, J. Altmann. *[Title of the IJSEKE paper]*. International Journal of Software Engineering and Knowledge Engineering, 20XX.

This folder contains everything needed to reproduce the verification results in the paper:
- the Hierarchical Coloured Petri Net (HCPN) models of the Air Traffic Control (ATC) Metaverse
- the state-space queries (CPN ML and ASK-CTL)
- the expected results

## Contents

| Path | Description |
|---|---|
| `models/ATC_v1_original.cpn` | Initial HCPN design of the ATC Metaverse: 7 pages, layered following the FoMAV architecture |
| `models/ATC_v2_revised.cpn` | Revised design after verification: addressee-based routing in the B5G Network, a session lock in the Virtual Environment, and a corrected `Prepare Loading` guard |
| `models/ATC_Operations.cpn` | ATC Operations subnet (Physical World layer refinement): conflict detection, advisory, runway clearance |
| `queries/metaverse_queries.sml` | Properties P1–P3 and the clean-termination check for v1 and v2 |
| `queries/atc_operations_queries.sml` | Properties P4–P6 and the mutation (sensitivity) check |
| `results/expected_results.md` | Expected values for every model, input and property |
| `results/*.csv` | Per-input statistics, properties and place bounds |
| `results/original_reports/` | CPN Tools state-space reports of v1 for inputs 0–3 |
| `results/cpn_tools_reports/` | CPN Tools state-space reports for every model and input used in the paper (v1 inputs 0–4, v2 inputs 0–4, ATC Operations and its mutant) |
| `results/cpn_tools_query_logs/` | Property results for v2 inputs 1–4, written automatically by `queries/run_and_log_metaverse.sml` |
| `queries/run_and_log_*.sml` | Scripts that run all checks and write the results to a text file |

## Requirements

[CPN Tools](https://cpntools.org) 4.0 or later (Windows). ASK-CTL ships with CPN Tools.

## Reproducing the results

1. Open a model in CPN Tools.
2. Select the input *k* (0–4): on page **ATC Metaverse**, set the initial marking of both `p1` and `p2` to `1`("ATC","DATA",k)`.
3. From the **State Space** tool palette, apply *Enter State Space*, *Calculate State Space*, *Calculate SCC Graph* and *Save Report*.
4. Paste the blocks from the matching `.sml` file into auxiliary text boxes and evaluate them (*Evaluate ML*).
5. Compare your output with `results/expected_results.md`.

## Properties

| ID | Type | Informal statement |
|---|---|---|
| P1 | Safety (invariant) | Initialisation of the virtual environment and refreshing of the view are never active together |
| P2 | Safety (precedence) | The Cloud Server makes predictions only after the Metaverse Engine has loaded the parameters |
| P3 | Liveness | From every reachable state the session can still be closed |
| P4 | Safety (invariant) | At most one aircraft occupies the runway |
| P5 | Safety | An aircraft in conflict is never cleared to land before an advisory is issued |
| P6 | Liveness | From every reachable state all aircraft can still land |

## Licence

- Models and data: CC BY 4.0
- Query scripts: MIT

See `LICENSE`.

## Citation

Please cite the paper above when using these models.
