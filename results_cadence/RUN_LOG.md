# RUN_LOG — every command used to produce `results_cadence/`

Server: `cadence-server` (RHEL 8.4, Xeon Gold 5220R, 24 cores, shared lab
machine), account `user`, work directory `~/systolic_mm_run`.
Client: Windows 11 + WSL (Ubuntu), `ssh cadence` (OpenSSH ControlMaster, the
user typed the password once; all later commands reuse that connection).

## Tool versions

| Tool | Version | Path |
|---|---|---|
| Xcelium (xrun) | 23.09-s007 | /home/install/XCELIUM2309/tools.lnx86/bin/xrun |
| SimVision | 15.20-s086 (INCISIVE152) | /home/install/INCISIVE152/tools/bin/simvision |
| Genus | 21.14-s082_1 | /home/install/GENUS211/bin/genus |
| Conformal LEC | 23.1 (CONFRML231) | /home/install/CONFRML231/bin/lec |
| Innovus | 21.15-s110_1 | /home/install/INNOVUS211/bin/innovus |
| Python (server / client) | 3.6 (no numpy) / 3.11.8 | |
| Node.js + docx | 24.11.1 + docx 9.5.1 | report generator (client) |
| KLayout | (WSL package) | DEF rendering for layout figures (client) |

Licence server: `<port>@<license-server>`. Environment: `source ~/cshrc_618`.

## Library (gpdk045 / gsclib045) paths

| Item | Path |
|---|---|
| Liberty, slow (SS 1.08 V 125 °C) — synthesis & setup | /home/install/FOUNDRY/digital/45nm/dig/lib/slow.lib |
| Liberty, typical (TT 1.2 V 25 °C) — power & TT timing | /home/install/FOUNDRY/digital/45nm/dig/lib/typical.lib |
| Liberty, fast (FF) — hold | /home/install/FOUNDRY/digital/45nm/dig/lib/fast.lib |
| LEF used by Genus (PLE) | dig/lef/gsclib045_tech.lef + dig/lef/gsclib045_macro.lef |
| LEF used by Innovus | /home/install/FOUNDRY/digital/45nm/LIBS/lef/gsclib045.fixed2.lef (tech + 487 cells + 78 DEFAULT vias; the dig/ tech LEF has no default vias → NanoRoute NRDB-158) |
| QRC tech file | /home/install/FOUNDRY/digital/45nm/dig/qx/qrcTechFile |
| Note | `slow_vdd1v0_basicCells.lib` does not exist on this server; the installed gsclib045 corners above were used. The cap table in dig/captable is a 28 nm file and was not used. |

## 0. Setup (client, WSL)

```
ssh cadence                               # user enters password (ControlMaster keeps it)
ssh cadence 'mkdir -p ~/systolic_mm_run'
rsync -a --exclude results_cadence /mnt/c/dvd_pbl/systolic_mm/ cadence:systolic_mm_run/
```
All server commands below run in `~/systolic_mm_run`. `scripts/cds.sh` sources
`~/cshrc_618` (csh) and runs the given command in that environment.

## 1. Xcelium — functional regression, waveforms, VCD

```
# the required command, N = 2,4,8,16,32 (inside run_xcelium.sh)
xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=<N> -access +rwc
bash scripts/cds.sh bash scripts/xcelium/run_xcelium.sh base     # + power VCDs (K=64)
bash scripts/cds.sh bash scripts/xcelium/run_xcelium.sh rst0
bash scripts/cds.sh bash scripts/xcelium/run_xcelium.sh opipe
bash scripts/cds.sh bash scripts/xcelium/run_xcelium.sh macp
bash scripts/cds.sh bash scripts/xcelium/run_xcelium.sh opt
# N=4 waveform: SHM database + SimVision on Xvfb, frame-buffer grab
bash scripts/cds.sh bash scripts/xcelium/wave_N4.sh
python scripts/util/xwd2png.py simvision_N4.xwd simvision_N4.png      # client
```
Root-caused issues: (1) testbench kept `in_valid` high after a burst → extra
tiles (TB bug, fixed in TB); (2) `xmelab *F,CUMSTS` timescale mismatch → added
`` `timescale 1ns/1ps`` to the RTL (no logic change).

## 2. Genus — Fmax sweeps

```
# sweep.py <tag> <N> <DP_RST> <OUT_PIPE> <MAC_PIPE> <CG> <P0> <CPUS>
# each point:  genus -no_gui -batch -files scripts/genus/syn.tcl  (env N, CLK_PERIOD, ...)
bash scripts/genus/launch_sweeps.sh \
  "base 4 1 0 0 0 3.0 3" "base 8 1 0 0 0 3.0 3" "opipe 8 1 1 0 0 3.0 3" \
  "rst0 8 0 0 0 0 3.0 3" "cg 8 1 0 0 1 3.0 3" "macp 8 1 0 1 0 2.0 3"
bash scripts/genus/launch_sweeps.sh "base 16 1 0 0 0 3.0 4" "base 32 1 0 0 0 3.0 6"
bash scripts/genus/launch_sweeps.sh "opt 4 0 0 1 1 2.05 3" "opt 8 0 0 1 1 2.05 4" "opt 16 0 0 1 1 2.10 6"
# single points (runtime): opt N=16 @2.00 ns, opt N=32 @2.10 ns
bash scripts/cds.sh env N=16 CLK_PERIOD=2.00 DP_RST=0 OUT_PIPE=0 MAC_PIPE=1 CG=1 OUTDIR=results_cadence/genus/opt/N16_P2.00 genus -no_gui -batch -files scripts/genus/syn.tcl
bash scripts/cds.sh env N=32 CLK_PERIOD=2.10 DP_RST=0 OUT_PIPE=0 MAC_PIPE=1 CG=1 OUTDIR=results_cadence/genus/opt/N32_P2.10 genus -no_gui -batch -files scripts/genus/syn.tcl
```

## 3. Power (Xcelium VCD at the real clock → Genus, TT corner)

```
bash scripts/cds.sh bash scripts/power/run_power.sh <tag> <N> <genus_dir> <period> <DP_RST> <OUT_PIPE> <MAC_PIPE>
bash scripts/cds.sh bash scripts/power/batch_n8.sh     # N=8 study: iso 3.00 ns + own Fmax, + LEC
```

## 4. Conformal LEC

```
bash scripts/cds.sh bash scripts/lec/run_lec.sh <genus_dir> <tag>
#   = lec -XL -nogui -64 -dofile <genus_dir>/rtl2final.lec.do   (dofile written by Genus write_do_lec)
```

## 5. Innovus

```
bash scripts/cds.sh bash scripts/innovus/chain.sh <tag> <N> <period> <DP_RST> <OUT_PIPE> <MAC_PIPE> [util]
#   power VCD -> LEC -> run_pnr.sh:
#   xvfb-run -a innovus -files scripts/innovus/pnr.tcl -log <dir>/innovus
```

## 6. Client-side post-processing

```
rsync results back (scripts: pull, excluding *.vcd, *.shm, *.enc.dat)
python scripts/util/collect.py            # -> genus/all_sweep_points.csv, genus/synthesis_results.csv, summary.json
python model/perf_model.py results_cadence/model     # F_HZ = measured Fmax
python scripts/util/compare.py            # -> comparison/comparison_table.{csv,md}
python scripts/util/make_figures.py results_cadence report/figures
klayout -zz -r scripts/util/klayout_render.py -rd def=<def> -rd lef=<lef> -rd out=<png>   # layout figures
cd report && npm install && node build_report.js     # -> report/systolic_mm_report.docx
```

## 7. Runs used for the final tables

| Design | Genus run (best period) | Power | LEC | Innovus |
|---|---|---|---|---|
| baseline 4×4 | genus/base/N4_P2.30 | power/base_N4 | – | – |
| baseline 8×8 | genus/base/N8_P2.35 | power/base_N8 | lec/base_N8 PASS | innovus/base_N8 (clean) |
| baseline 16×16 | genus/base/N16_P2.50 (P&R/LEC on N16_P2.55) | power/base_N16 | lec/base_N16 PASS | innovus/base_N16 (clean) |
| baseline 32×32 | genus/base/N32_P3.00 (2.70 ns run stopped after 7.5 h) | power/base_N32 | – | – |
| optimised 4×4 | genus/opt/N4_P1.90 | power/opt_N4 | – | – |
| optimised 8×8 | genus/opt/N8_P1.90 | power/opt_N8 | lec/opt_N8 PASS | innovus/opt_N8 (clean; setup WNS −1 ps → 526.0 MHz) |
| optimised 16×16 | genus/opt/N16_P2.10 (2.00 ns fails, −13 ps) | power/opt_N16 | lec/opt_N16 PASS | innovus/opt_N16 (clean after antenna ECO: 7 → 0) |
| optimised 32×32 | genus/opt/N32_P2.10 (single run, timing met) | power/opt_N32 | – | – |
| N=8 study | genus/{opipe,rst0,cg,macp}/N8_* and */N8_P3.00 | power/*_N8, power/*_iso_N8 | lec/{opipe,rst0,cg,macp}_N8 PASS | – |

## 8. Final batch (10-28) and what was not done

```
bash scripts/cds.sh bash scripts/power/finish_batch.sh   # log: power/finish_batch.log
#   opt N8 chain (VCD -> LEC -> Innovus), opt N16 antenna ECO (fix_antenna.tcl),
#   opt N32 + base N32 power (run_power.sh)
```
* Optimised 16×16 antenna repair: NanoRoute ECO with diode insertion; verify_antenna
  7 violations (rpt/verify_antenna_before_fix.rpt) → 0, setup still met.
* Optimised 8×8 P&R: DRC/conn/antenna clean, setup WNS −1 ps at 1.90 ns (quoted Fmax 526.0 MHz).
* Not done: 32×32 place & route (6–10 h each on the shared server; user: no sign-off needed);
  32×32 LEC; baseline 32×32 sweep below 3.00 ns (2.70 ns run stopped after 7.5 h).

## 9. GUI review (X-forwarded, `ssh -X`)

```
bash scripts/gui/open_all.sh        # SimVision (N=4 waves), Innovus (opt 16x16), Genus (opt 8x8 db), Conformal (N=8 LEC)
```

## 10. Local copy

Only deliverables were copied back (`scripts/util/prune_results.py`): reports/CSV/logs
for every run, netlist + SDC + LEC dofile for the final designs, Innovus reports,
screenshots, post-route netlist and gzipped DEF/GDS. SDF files, tool databases,
`fv/` data, VCD and SHM waveform databases remain on the server in
`~/systolic_mm_run/results_cadence/`.
