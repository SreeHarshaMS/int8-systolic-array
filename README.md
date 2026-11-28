# systolic_mm — INT8 output-stationary systolic-array matrix multiplier

An N×N array of INT8 multiply-accumulate processing elements (PEs) that
computes `C = A · B` (A: N×K, B: K×N, C: N×N, 32-bit results), as used in
neural-network accelerators. Taken through the full Cadence flow on gpdk045
(gsclib045): Xcelium → Genus → Conformal LEC → Innovus, with gate-level
power from simulated switching activity.

## Architecture (rtl/)

| File | Contents |
|---|---|
| `rtl/pe.v` | PE: signed 8×8 multiplier, 32-bit accumulator, 32-bit shadow (result) register, systolic forwarding of A (→) and B (↓) plus valid/first/last flags |
| `rtl/sa_top.v` | input registers, row/column skew networks, N×N PE grid, row-done pulses, one-hot read-out mux (one row of C per clock) |

* **Dataflow:** output-stationary. A rows enter from the left, B columns from
  the top, both skewed so that PE(i,j) sees `A[i][k]` and `B[k][j]` in cycle
  `k+i+j`.
* **Double buffering:** when the last beat of a tile reaches a PE, its sum is
  copied into a shadow register and the accumulator restarts on the next tile's
  first beat, so tiles can be streamed back to back.
* **Timing:** latency (first input beat → last output row) = **K + 2N − 1**
  cycles; initiation interval (a new tile every …) = **max(K, N)** cycles.
* **Parameters:** `N`, `DW`=8, `ACC_W`=32, plus optimisation switches
  `DP_RST` (reset on data-path registers), `OUT_PIPE` (register after the
  read-out mux, +1 latency), `MAC_PIPE` (product register inside every PE,
  +1 latency). Clock gating is inserted by Genus (`CG=1`) on the enable-based
  registers.

## Interface

```
in_valid, in_first, in_last      one beat per clock, k = 0 .. K-1
a_in[i*8 +: 8] = A[i][k]         column k of A
b_in[j*8 +: 8] = B[k][j]         row k of B
out_valid, out_row = i, out_data[j*32 +: 32] = C[i][j]
```

## Running the flow

All commands are listed, in order, with tool versions and library paths in
[`results_cadence/RUN_LOG.md`](results_cadence/RUN_LOG.md). In short (from the
project root on the server, after `source ~/cshrc_618`):

```
xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=8 -access +rwc     # one size
csh scripts/xcelium/run_xcelium.csh base                                  # N=2..32 + power VCDs
python3 scripts/genus/sweep.py base 8 1 0 0 0 3.0 4                       # Fmax sweep
bash scripts/power/run_power.sh base 8 <genus_run_dir> <period> 1 0 0     # VCD power
csh scripts/lec/run_lec.csh <genus_run_dir> <tag>                         # Conformal LEC
bash scripts/innovus/run_pnr.sh <tag> 8 <genus_run_dir> 0.70 <vcd>       # Innovus P&R
python3 model/perf_model.py                                              # CNN workloads
```

Locally: `python scripts/util/collect.py` → CSV/JSON, `python scripts/util/make_figures.py`
→ figures, `cd report && npm install && node build_report.js` → `report/systolic_mm_report.docx`.

## Folders

`rtl/` RTL · `tb/` self-checking testbench · `constraints/` SDC ·
`scripts/{xcelium,genus,lec,innovus,power,util}` · `model/` performance model ·
`comparison/` published-work data with citations · `report/` report generator ·
`results_cadence/` all logs, reports, netlists, layouts and CSVs.
