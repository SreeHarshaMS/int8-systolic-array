# INT8 Output-Stationary Systolic Array

A parameterised **N×N INT8 systolic-array matrix multiplier**, the core compute block of
neural-network accelerators (as in Google's TPU). It was taken through the complete Cadence digital flow
on the 45 nm **gpdk045 / gsclib045** library:

**RTL → Xcelium simulation → Genus synthesis → Conformal LEC → Innovus place & route**,
with gate-level power from simulated switching activity.

| | |
|---|---|
| **Function** | `C = A · B`, A: N×K, B: K×N, signed 8-bit inputs, 32-bit results |
| **Sizes verified** | N = 2, 4, 8, 16, 32 (all PASS) |
| **Best post-route result** | optimised 16×16: **476 MHz, 0.244 TOPS, 0.76 TOPS/W, 0.44 mm²** |
| **Equivalence** | Conformal LEC PASS for every 8×8 and 16×16 netlist |
| **Layout** | 4 routed designs, DRC / connectivity / antenna clean |

<p align="center">
  <img src="report/figures/layout_opt_N16.png" width="420" alt="Routed layout, optimised 16x16">
  <img src="report/figures/layout_opt_N8.png" width="380" alt="Routed layout, optimised 8x8">
  <br><em>Innovus routed layouts: optimised 16×16 (left) and 8×8 (right)</em>
</p>

---

## Architecture

```
            B[k][0]  B[k][1]  ...  B[k][N-1]      (skewed: column j delayed j cycles)
               ↓        ↓              ↓
A[0][k] →   PE(0,0) → PE(0,1) → ... → PE(0,N-1)
A[1][k] →   PE(1,0) → PE(1,1) → ... → PE(1,N-1)    (row i delayed i cycles)
  ...          ↓        ↓              ↓
A[N-1][k] → PE(N-1,0) → ...    →    PE(N-1,N-1)
                                         │
                     row_done (one-hot) → read-out mux → out_data (one row of C per clock)
```

- **Output-stationary dataflow.** Each PE keeps its own C[i][j] in a 32-bit accumulator.
  Only the 8-bit operands move: A goes right and B goes down. The input skew makes PE(i,j)
  see `A[i][k]` and `B[k][j]` in cycle `k + i + j`.
- **Double buffering.** At the last beat of a tile, each sum is copied into a shadow register
  and the accumulator restarts, so tiles stream back to back with no idle cycles.
- **Analytical timing**, confirmed in simulation:
  - latency (first input beat → last output row) = **K + 2N − 1** cycles
  - a new tile every **max(K, N)** cycles, so the PEs are 100 % busy when K ≥ N

| File | Contents |
|---|---|
| [`rtl/pe.v`](rtl/pe.v) | PE: signed 8×8 multiplier, 32-bit accumulator, shadow result register, systolic forwarding of A/B and the valid/first/last flags |
| [`rtl/sa_top.v`](rtl/sa_top.v) | Input registers, skew networks, the N×N PE grid generated with `generate`, one-hot AND-OR read-out mux |
| [`tb/tb_sa_top.v`](tb/tb_sa_top.v) | Self-checking testbench: random and corner-case tiles plus a golden model. It checks every result, the latency and the tile period |

**Parameters:**
- `N` (array size); `DW` = 8 (input width); `ACC_W` = 32 (accumulator width)
- `MAC_PIPE`: adds a product register inside each PE
- `OUT_PIPE`: adds a register after the read-out mux
- `DP_RST`: whether the data-path registers have a reset

Clock gating is inserted by Genus.

### Interface
```
in_valid, in_first, in_last       one beat per clock, k = 0 .. K-1
a_in[i*8 +: 8]  = A[i][k]         column k of A
b_in[j*8 +: 8]  = B[k][j]         row k of B
out_valid, out_row = i,  out_data[j*32 +: 32] = C[i][j]
```

---

## Verification (Xcelium / SimVision)

<p align="center"><img src="report/figures/simvision_N4.png" width="900" alt="SimVision waveform N=4"></p>

N = 4 with three back-to-back tiles (K = 4):
- PE(0,0) accumulates 0 → −7686 → −10876 → **−10893** = C[0][0].
- `row_done` is one-hot (1, 2, 4, 8), so one row of C is output per clock.
- Measured latency is **11 cycles = K + 2N − 1**, and a new tile starts every **4 cycles = max(K, N)**.

The testbench covers:
- K ∈ {1, 2, N−1, N, N+1, 2N, 3N+5, 64}
- extreme values (−128, 127)
- input bubbles and back-to-back bursts

---

## Results

Timing is checked at the slow corner (SS, 1.08 V, 125 °C). Power is measured at the typical corner
(TT, 1.2 V, 25 °C) from the VCD of a 100 %-utilised random INT8 workload run at each design's own clock.

### Place & route (Innovus)

| Design | Clock | Fmax (MHz) | Core area (mm²) | Cell area (mm²) | Power (mW) | pJ/MAC | TOPS | TOPS/W | Checks |
|---|---|---|---|---|---|---|---|---|---|
| Baseline 8×8 | 2.35 ns | 433.5 | 0.315 | 0.142 | 121 | 4.44 | 0.055 | 0.45 | clean |
| **Optimised 8×8** | 1.90 ns | 526.0 ¹ | 0.244 | 0.119 | 107 | 3.17 | 0.067 | 0.63 | clean |
| Baseline 16×16 | 2.55 ns | 396.5 | 0.904 | 0.509 | 369 | 3.68 | 0.203 | 0.54 | clean |
| **Optimised 16×16** | 2.10 ns | **476.4** | 0.734 | 0.438 | 319 | **2.62** | **0.244** | **0.76** | clean ² |

¹ Setup WNS is −1 ps, so Fmax is quoted as 1/(T − WNS).
² The first route had 7 antenna violations. An ECO re-route with diode insertion fixed them all.

### Synthesis (Genus): scaling with N

| N | Baseline Fmax (MHz) | Optimised Fmax (MHz) | Optimised area/PE (µm²) | Optimised peak TOPS |
|---|---|---|---|---|
| 4 | 434.8 | 526.3 | 2711 | 0.017 |
| 8 | 425.5 | 526.3 | 2673 | 0.067 |
| 16 | 400.0 | 476.2 | 1967 | 0.244 |
| 32 | 333.3 | 476.2 | 2097 | 0.975 |

Fmax barely changes with N because the critical path is inside one PE:
operand register → 8×8 multiplier → 32-bit adder → accumulator.

<p align="center"><img src="report/figures/fig_tops_vs_N_opt.png" width="520" alt="TOPS vs N"></p>

### Optimisation study (N = 8)

Each change was kept only if Xcelium simulation **and** Conformal LEC both passed.

| Variant | Fmax (MHz) | Power at 3.00 ns (mW) | Kept? |
|---|---|---|---|
| Baseline | 425.5 | 107.8 | – |
| + output-mux pipeline (`OUT_PIPE`) | 416.7 | 106.8 | ✗ (read-out is not the critical path) |
| No data-path reset (`DP_RST=0`) | 425.5 | 101.7 (−5.7 %) | ✓ |
| Clock gating (`CG=1`) | 444.4 | 90.6 (−16 %) | ✓ |
| MAC pipeline (`MAC_PIPE=1`) | 487.8 (+14.6 %) | 113.6 | ✓ |
| **Combined** | **526.3 (+23.7 %)** | **95.4 (−11.5 %)** | ✓ |

<p align="center">
  <img src="report/figures/fig_opt_fmax.png" width="400" alt="Fmax per variant">
  <img src="report/figures/fig_opt_energy.png" width="400" alt="Energy per variant">
</p>

### CNN workloads (`model/perf_model.py`)

Every conv/FC layer is mapped onto the array as a tiled GEMM, using the measured Fmax (476 MHz).
The table shows PE utilisation for each network:

| Network | 16×16 | 32×32 |
|---|---|---|
| VGG-16 | 88.9 % | 78.9 % |
| ResNet-50 | 92.4 % | 88.8 % |
| AlexNet | 44.3 % | 27.6 % |
| MobileNet-V1 | 50.9 % | 20.7 % |

AlexNet loses utilisation in its FC layers (batch 1, a single output row). MobileNet-V1 loses it in its
depthwise layers (one channel per group).

### Comparison with published accelerators (normalised to 45 nm)

Every published number is cited in [`comparison/papers.json`](comparison/papers.json). The full table is in
[`results_cadence/comparison/comparison_table.md`](results_cadence/comparison/comparison_table.md).

- **Area efficiency:** 1.10× better than Gemmini, and 1.6–1.7× behind DiP.
- **Energy efficiency:** behind DiP (6.1×) and TPU v1 (1.9×). Reasons:
  - The output-stationary PE has 83 flip-flops, and their clock power dominates.
  - Timing is checked at the slow corner.
  - The library is a teaching library.

<p align="center">
  <img src="report/figures/fig_cmp_tpw.png" width="400" alt="TOPS/W comparison">
  <img src="report/figures/fig_cmp_tpmm2.png" width="400" alt="TOPS/mm2 comparison">
</p>

---

## Tools

| Tool | Version | Used for |
|---|---|---|
| Cadence Xcelium | 23.09 | RTL simulation, VCD for power |
| Cadence SimVision | 15.20 | Waveforms |
| Cadence Genus | 21.14 | Synthesis, Fmax sweep, VCD-based power |
| Cadence Conformal LEC | 23.1 | RTL ↔ netlist equivalence |
| Cadence Innovus | 21.15 | Floorplan, placement, CTS, routing, sign-off checks |
| Python 3, Node.js (`docx`) | – | Result collection, figures, performance model, report |

Library: gpdk045 / gsclib045 (slow, typical and fast corners, 9 metal layers). The foundry files are
**not** included in this repository.

## Reproducing

Run these on a machine with the Cadence tools, from the repository root. The full list of
commands, in order, is in [`results_cadence/RUN_LOG.md`](results_cadence/RUN_LOG.md). A step-by-step
tutorial with expected values is in [`LEARN_CADENCE_FLOW.md`](LEARN_CADENCE_FLOW.md).

```bash
# 1. simulate (any N)
xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=8 -access +rwc

# 2. synthesise at one clock period
N=8 CLK_PERIOD=2.35 OUTDIR=out/genus_N8 genus -no_gui -batch -files scripts/genus/syn.tcl
#    or sweep for Fmax:  sweep.py <tag> <N> <DP_RST> <OUT_PIPE> <MAC_PIPE> <CG> <start_ns> <cpus>
python3 scripts/genus/sweep.py base 8 1 0 0 0 3.0 4

# 3. formal equivalence (dofile written by Genus)
lec -XL -nogui -64 -dofile out/genus_N8/rtl2final.lec.do

# 4. place & route (VCD -> LEC -> Innovus):  chain.sh <tag> <N> <period> <DP_RST> <OUT_PIPE> <MAC_PIPE>
bash scripts/innovus/chain.sh base 8 2.35 1 0 0

# 5. collect results, figures and report (any machine with Python + Node)
python scripts/util/collect.py
python model/perf_model.py results_cadence/model
python scripts/util/compare.py
python scripts/util/make_figures.py results_cadence report/figures
cd report && npm install && node build_report.js
```

The library paths in the scripts point to `/home/install/FOUNDRY/digital/45nm/`. Change them
to match your installation.

## Repository layout

```
rtl/                   pe.v, sa_top.v
tb/                    self-checking testbench
constraints/           sa_top.sdc (clock period from $CLK_PERIOD)
scripts/
  xcelium/             regression, waveform and SimVision scripts
  genus/               syn.tcl, power.tcl, sweep.py
  lec/                 Conformal LEC runner
  innovus/             mmmc.tcl, pnr.tcl, antenna ECO
  power/               VCD -> power batches
  util/                collect, compare, figures, layout rendering
model/                 CNN performance model
comparison/            published-work data with sources
report/                report generator, systolic_mm_report.docx, figures
results_cadence/       all reports, logs, netlists, DEF layouts, screenshots, CSV/JSON
LEARN_CADENCE_FLOW.md  hands-on tutorial of the whole flow
```

## Limitations

- The 32×32 arrays were taken to synthesis and power only (no place & route or LEC).
- Power is for the array core only (no SRAM or I/O), so it is not like-for-like with chip-level
  figures such as TPU v1.
- GDSII files are not included because they derive from the licensed foundry kit. The DEF layouts and
  screenshots are included instead.

## Report

The full write-up, with method, 16 figures, 17 tables and the cited comparison, is in
[`report/systolic_mm_report.docx`](report/systolic_mm_report.docx) ([PDF](report/systolic_mm_report.pdf)).
