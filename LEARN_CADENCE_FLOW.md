# Learn the flow: how the systolic-array project was built with Cadence tools

This is a hands-on lab sheet. Type every command yourself on the server, and
compare what you see with the "Check" lines. The practice runs write to new
folders under `results_cadence/learn/`, so they never overwrite your real
results.

---------------------------------------------------------------------------
## 0. The big picture

```
 RTL (pe.v, sa_top.v)      testbench (tb_sa_top.v)
        │                          │
        ├────────── Xcelium ───────┤  1. Is the logic correct?  (PASS, waveform)
        │                          └─> VCD file (switching activity, for power)
        ▼
     Genus  + SDC (clock)          2. Turn RTL into gates. Timing, area, power.
        │  netlist.v                  Sweep the clock to find Fmax.
        ├────── Conformal LEC         3. Is the netlist the same logic as the RTL?
        ▼
     Innovus                       4. Floorplan → place → clock tree → route.
        │                             Real wires: final timing, area, power, layout.
        ▼
   numbers → perf_model.py, compare.py, report
```

The question each tool answers:

| Tool | Input | Output | The question it answers |
|---|---|---|---|
| Xcelium / SimVision | Verilog RTL + TB | PASS/FAIL, waveform, VCD | Does it compute the right answer at the right cycle? |
| Genus | RTL + .lib + SDC | gate netlist, timing/area/power reports | How fast, big and power-hungry is it as gates? |
| Conformal LEC | RTL + netlist | PASS / non-equivalent points | Did synthesis keep the logic exactly the same? |
| Innovus | netlist + LEF + .lib + SDC | layout (DEF/GDS), post-route reports | Does it still meet timing with real wires? Is the layout clean? |

The library is **gsclib045** (45 nm), with three corners:
- `slow.lib` (SS, 1.08 V, 125 °C): used for timing and Fmax (worst case).
- `typical.lib` (TT, 1.2 V, 25 °C): used for power.
- `fast.lib`: used for hold checks.

---------------------------------------------------------------------------
## 1. Log in and set up (every time)

From the Windows terminal, open WSL:
```
ssh cadence                 # type your password
csh
source ~/cshrc_618          # loads xrun, genus, lec, innovus, simvision
cd ~/systolic_mm_run
ls                          # rtl/ tb/ constraints/ scripts/ results_cadence/
mkdir -p results_cadence/learn
```
To open a GUI, the X display must work. If it doesn't, log in with `ssh -X cadence`.

Check that the tools are found:
```
which xrun genus lec innovus simvision
```

---------------------------------------------------------------------------
## 2. LAB 1 — Xcelium simulation (functional verification)

### 2.1 What the testbench does
`tb/tb_sa_top.v` does five things:
1. It makes random INT8 matrices A (N×K) and B (K×N).
2. It computes the golden answer C = A·B itself, as a reference model.
3. It sends A and B into the DUT one beat (one k) per clock, and several tiles back to back.
4. It checks every `out_data` row against the golden answer. It also checks the
   **latency** (K + 2N − 1 cycles) and the **period** between tiles (max(K, N) cycles).
5. At the end it prints `RESULT N=.. : PASS` or a list of errors.

### 2.2 Batch run (no GUI)
```
cd ~/systolic_mm_run
xrun -sv rtl/pe.v rtl/sa_top.v tb/tb_sa_top.v -defparam tb_sa_top.N=4 -access +rwc
```
- `-sv` means SystemVerilog syntax.
- `-defparam tb_sa_top.N=4` sets the array size without editing the file.
- `-access +rwc` gives read/write/connectivity access to all signals, which waveforms need.

**Check:** the last lines show `RESULT N=4 : PASS` with 0 errors.

Repeat for every size:
```
foreach n (2 4 8 16 32)
  xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=$n -access +rwc -l results_cadence/learn/xrun_N$n.log
end
grep RESULT results_cadence/learn/xrun_N*.log
```
xrun runs three steps automatically:
- **xmvlog** compiles the files and reports syntax errors.
- **xmelab** elaborates, connecting the hierarchy and applying the parameters.
- **xmsim** runs the simulation.

The `xcelium.d/` folder is the compiled library it creates.

### 2.3 Optimised variants (same TB, different parameters)
```
xrun -sv rtl/*.v tb/tb_sa_top.v -access +rwc -defparam tb_sa_top.N=8 \
     -defparam tb_sa_top.MAC_PIPE=1 -defparam tb_sa_top.DP_RST=0
```
**Check:** PASS. The TB adds +1 to the expected latency because MAC_PIPE=1.

### 2.4 Interactive debug in SimVision
```
xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=4 -access +rwc -linedebug +DEMO -gui
```
`+DEMO` sends only 3 small tiles (K = 4), so the waveform is easy to read.
`-linedebug` lets you single-step through the source code.

In SimVision:
1. In the **Design Browser** (left), expand `tb_sa_top` → `dut` → `g_r[0]` → `g_c[0]` → `u_pe`.
2. Select these signals and click **Send to Waveform**:
   - `clk rst_n in_valid in_first in_last a_in b_in` (in `tb_sa_top`)
   - `acc` of `u_pe` in g_r[0].g_c[0] and in g_r[3].g_c[3]
   - `row_done out_valid out_row out_data` (in `dut`)
3. Press **Run** (▶) or type `run` in the console.
4. Select `acc` and `out_data`, then right-click → **Radix → Signed Decimal**.

### 2.5 How to analyse the waveform (N = 4, +DEMO)
Expected values for this testbench (same random seed):

| What to check | Where to look | Expected | What it proves |
|---|---|---|---|
| Input protocol | in_valid, in_first, in_last | in_valid 56–176 ns; first at 56/96/136; last at 86/126/166 | 3 tiles × K = 4 beats sent back to back |
| MAC in one PE | acc of PE(0,0) at 80/90/100/110 ns | 0 → −7686 → −10876 → −10893 | one multiply-add per clock; final value = C[0][0] |
| Systolic skew | acc of PE(0,0) vs PE(3,3) | PE(3,3) starts ~6 clocks later | data needs i+j hops to reach PE(i,j) |
| Read-out | row_done, out_row | row_done = 1,2,4,8; out_row = 0,1,2,3 | one-hot mux, one row per clock |
| Correct result | out_data at 140 ns | −10893, −7336, 901, 18479 | hardware = golden C, row 0 |
| Latency | cursor 55 ns → 165 ns | 110 ns = 11 clocks | K + 2N − 1 = 4 + 8 − 1 |
| Period | cursor 135 ns → 175 ns | 40 ns = 4 clocks | max(K, N) = 4 → PEs 100 % busy |

To split `out_data` into the four 32-bit results:
```
waveform add -signals {tb_sa_top.out_data[31:0] tb_sa_top.out_data[63:32] tb_sa_top.out_data[95:64] tb_sa_top.out_data[127:96]}
```
To measure a time difference, place cursor A, add a second cursor (the "+" cursor
button), and read Δ in the toolbar.

To open the waveform that was saved for the report:
```
cd results_cadence/xcelium/wave_N4 ; simvision -input ../../../scripts/xcelium/wave_view.tcl
```

### 2.6 Making a VCD for power (the testbench at the real clock)
```
cd results_cadence/learn
xrun -sv ../../rtl/*.v ../../tb/tb_sa_top.v -access +rwc +POWER \
     -defparam tb_sa_top.N=8 -defparam tb_sa_top.TCLK=2.35
ls -lh sa_power.vcd
cd ../..
```
`+POWER` runs a long random workload (K = 64, 16 tiles) and dumps every toggle
of the DUT into `sa_power.vcd`. TCLK = 2.35 ns means the toggle rates match the
real 425 MHz clock. Power tools need this file; without it they guess the activity.

---------------------------------------------------------------------------
## 3. LAB 2 — Genus synthesis

### 3.1 The constraint file (`constraints/sa_top.sdc`)
```
create_clock -name clk -period $CLK_PERIOD [get_ports clk]   ;# target clock
set_clock_uncertainty -setup 0.05 ...                         ;# jitter/skew margin
set_input_delay / set_output_delay 20 % of the period         ;# outside logic budget
set_driving_cell BUFX2, set_load 5 fF                         ;# realistic I/O
set_false_path -from rst_n                                    ;# async reset not timed
```
Without an SDC, Genus does not know how fast the design must run.

### 3.2 Run it step by step in the GUI (N = 4, so it is fast)
```
setenv N 4
setenv CLK_PERIOD 2.30
genus -gui
```
Type these at the `@genus:root>` prompt one block at a time, and watch what happens:
```
set PDK /home/install/FOUNDRY/digital/45nm/dig
set_db init_lib_search_path [list $PDK/lib $PDK/lef]
set_db init_hdl_search_path rtl
set_db library slow.lib                        ;# timing at the worst corner
set_db lef_library [list $PDK/lef/gsclib045_tech.lef $PDK/lef/gsclib045_macro.lef]
set_db interconnect_mode ple                   ;# wire estimate from LEF
set_db auto_ungroup none                       ;# keep PE hierarchy visible

read_hdl -sv {pe.v sa_top.v}
elaborate sa_top -parameters {{N 4}}           ;# RTL -> generic logic
check_design -unresolved                       ;# must report no unresolved modules
read_sdc constraints/sa_top.sdc

syn_generic                                    ;# RTL -> generic gates + optimisation
syn_map                                        ;# generic -> real gsclib045 cells
syn_opt                                        ;# timing/area optimisation

report_timing                                  ;# slack of the worst path
report_area
report_gates
report_power
gui_show                                       ;# schematic of the mapped design
```
How to read the reports:
- **report_timing:** the critical path goes start-point → cells → end-point. The bottom line
  is **Slack = required − arrival**. Positive slack means timing is met at this period.
  In this design the critical path is inside a PE: operand register (b_out) → 8×8 multiplier →
  adder → accumulator register.
- **report_area:** total cell area in µm². Divide it by N² to get area per PE.
- **report_gates:** how many cells of each type are used, plus the sequential and inverter counts.
- **report_power:** internal, switching and leakage power. Without a VCD, these use default activity.

### 3.3 Batch run (this is how every result was produced)
```
setenv N 8 ; setenv CLK_PERIOD 2.35 ; setenv OUTDIR results_cadence/learn/genus_N8
genus -no_gui -batch -files scripts/genus/syn.tcl
cat results_cadence/learn/genus_N8/summary.txt
```
**Check:** WNS (worst slack) is ≥ 0 ps and AREA is about 207 000 µm².

### 3.4 Finding Fmax (the sweep)
Fmax is the fastest clock at which slack stays ≥ 0. The procedure:
1. Start at a relaxed period, for example 3.0 ns, where slack is clearly positive.
2. Lower the period by about 10 % per run until slack becomes negative.
3. Bisect between the last passing and the first failing period, in 0.05 ns steps.
4. Fmax = 1 / (T − WNS) at the best passing point.

`scripts/genus/sweep.py` does this automatically. Try it by hand with three periods:
```
foreach p (2.50 2.35 2.20)
  setenv CLK_PERIOD $p ; setenv OUTDIR results_cadence/learn/sweep_N8_P$p
  genus -no_gui -batch -files scripts/genus/syn.tcl
end
cat results_cadence/learn/sweep_N8_P*/summary.txt
```
**Check:** 2.35 ns passes and 2.20 ns fails (negative WNS). So baseline 8×8 Fmax ≈ 425 MHz.

The optimised version uses the same script with switches:
```
setenv MAC_PIPE 1 ; setenv DP_RST 0 ; setenv CG 1 ; setenv CLK_PERIOD 1.90
```
- **MAC_PIPE** adds a register after the multiplier, which shortens the critical path.
- **DP_RST=0** removes the reset from the data registers, giving smaller flip-flops.
- **CG** inserts clock gating, so idle registers stop toggling and use less power.

Afterwards, run `unsetenv MAC_PIPE DP_RST CG` to go back to the baseline.

### 3.5 Power with the real activity (VCD from Lab 1, typical corner)
```
setenv NETLIST results_cadence/learn/genus_N8/sa_top_netlist.v
setenv TOP `grep -m1 "^module sa_top" $NETLIST | awk '{print $2}'`
setenv VCD results_cadence/learn/sa_power.vcd
setenv LIB typical ; setenv OUTDIR results_cadence/learn/power_N8
genus -no_gui -batch -files scripts/genus/power.tcl
grep -i total results_cadence/learn/power_N8/power_typical.rpt
```
Then compute the efficiency numbers:
- **pJ/MAC** = P / (N² × f). Example: 264 mW / (64 × 425.5 MHz) = 9.7 pJ.
- **TOPS** = 2 × N² × f (one MAC counts as 2 operations).
- **TOPS/W** = 2 / pJ-per-MAC.
- **TOPS/mm²** = TOPS / area.

---------------------------------------------------------------------------
## 4. LAB 3 — Conformal LEC (formal equivalence)

Simulation tests some input patterns. LEC proves mathematically that the netlist
equals the RTL for every input. Genus already wrote the script you need
(`write_do_lec` → `rtl2final.lec.do`).

### 4.1 GUI run (so you can see it)
```
lec -XL -gui -dofile results_cadence/learn/genus_N8/rtl2final.lec.do
```
What the dofile does, in two stages:
1. It reads the **golden** design (the RTL) and the **revised** design (the netlist), plus slow.lib.
2. **Mapping:** it pairs up the key points, meaning every flip-flop and every output in both designs.
3. **Compare:** for each pair it proves that the logic cones are equivalent. A multiplier
   is hard for a SAT solver, so it uses datapath analysis.
4. Stage 1 compares RTL to the intermediate `fv_map` netlist. Stage 2 compares `fv_map` to the final netlist.

### 4.2 Batch run and check
```
lec -XL -nogui -64 -dofile results_cadence/learn/genus_N8/rtl2final.lec.do | tee results_cadence/learn/lec_N8.log
grep -E "Compare Results|Equivalent|Non-equiv|Abort" results_cadence/learn/lec_N8.log
```
**Check:** `Compare Results: PASS` twice, with 0 non-equivalent and 0 aborted points.
If you ever see Non-equivalent, use `report_compare_data -class nonequivalent` and
the **Debug** window, which shows a counter-example input.

---------------------------------------------------------------------------
## 5. LAB 4 — Innovus place & route

Inputs:
- the Genus netlist
- the LEF: `LIBS/lef/gsclib045.fixed2.lef` (cell shapes, Metal1–Metal9 and vias)
- `scripts/innovus/mmmc.tcl` (the slow/typical/fast .lib files, the QRC file and the SDC)

### 5.1 Run interactively (N = 4 is quick)
First make an N = 4 netlist (Lab 2 batch with `N 4`, `CLK_PERIOD 2.30`,
`OUTDIR results_cadence/learn/genus_N4`). Then:
```
setenv CLK_PERIOD 2.30
setenv NETLIST results_cadence/learn/genus_N4/sa_top_netlist.v
setenv TOP `grep -m1 "^module sa_top" $NETLIST | awk '{print $2}'`
setenv OUTDIR results_cadence/learn/pnr_N4
mkdir -p $OUTDIR/rpt
innovus
```
Paste the steps from `scripts/innovus/pnr.tcl` one group at a time, and look at the
layout window after each group:

| Step | Commands | What you see / why |
|---|---|---|
| 1. Import | `set init_verilog ...` … `init_design` | empty core outline |
| 2. Floorplan | `floorPlan -site CoreSite -r 1.0 0.70 8 8 8 8` | square core, 70 % utilisation, 8 µm margin |
| 3. Power | `globalNetConnect`, `addRing`, `addStripe`, `sroute` | VDD/VSS ring on Metal8/9, stripes every 40 µm, followpins on rows |
| 4. Place | `place_opt_design` | cells placed and timing optimised; I/O pins placed |
| 5. CTS | `create_ccopt_clock_tree_spec`, `ccopt_design` | clock buffers inserted; skew ≤ 50 ps |
| 6. Hold fix | `optDesign -postCTS -hold` | delay buffers on short paths |
| 7. Route | `setNanoRouteMode ...`, `routeDesign -globalDetail` | real metal wires on Metal1–9 |
| 8. Post-route opt | `setExtractRCMode ...`, `optDesign -postRoute` (+ `-hold`) | timing with extracted RC |
| 9. Filler | `addFiller`, `ecoRoute` | gaps filled so the wells are continuous |
| 10. Verify | `verify_drc`, `verifyConnectivity`, `verifyProcessAntenna` | must report 0 violations |
| 11. Reports | `timeDesign -postRoute`, `report_power` | final slack, area, power |

Or run the whole script in batch, which is what the project did:
```
innovus -no_gui -files scripts/innovus/pnr.tcl -log $OUTDIR/innovus
```
(N = 8 takes about 30–45 min and N = 16 about 2–3 h on this server.)

### 5.2 How to analyse the Innovus results
```
cd results_cadence/innovus/opt_N16/rpt
zcat time_setup/final.summary.gz      # setup WNS/TNS per path group (SS corner)
zcat time_hold/final_hold.summary.gz  # hold WNS (must be >= 0)
# (on the server these files are not gzipped: use cat instead of zcat)
cat verify_drc.rpt verify_conn.rpt verify_antenna.rpt
grep -i "total power" power_tt.rpt
cat area.rpt util.rpt
```
| Item | Good value | Your opt 16×16 |
|---|---|---|
| Setup WNS (SS) | ≥ 0 | +0.001 ns at 2.10 ns → 476 MHz |
| Hold WNS | ≥ 0 | +0.022 ns |
| DRC / connectivity / antenna | 0 | 0 / 0 / 0 (antenna fixed by ECO 7 → 0) |
| Density | 50–70 % | 59.7 % |
| Power (TT, real VCD) | – | 319 mW → 2.6 pJ/MAC → 0.76 TOPS/W |

To view the finished layout:
```
innovus
restoreDesign results_cadence/innovus/opt_N16/final.enc.dat sa_top_N16_DP_RST0_OUT_PIPE0_MAC_PIPE1
```
In the GUI:
- Toggle layers in the right panel.
- Use **Tools → Timing Debug** to see the worst paths drawn on the layout.
- Use **Clock → CCOpt Clock Tree Debugger** to see the clock tree.

Why the post-route numbers differ from Genus: real wires replace the PLE
estimate, and Innovus resizes cells and recovers area. That is why the baseline 8×8
was 264 mW in Genus but 121 mW after routing.

---------------------------------------------------------------------------
## 6. From numbers to the report

These run on the Windows PC in `C:\dvd_pbl\systolic_mm`:
```
python scripts/util/collect.py          # reads every report -> CSV + summary.json
python model/perf_model.py results_cadence/model   # CNN layers on the array at measured Fmax
python scripts/util/compare.py          # 45 nm-normalised comparison with papers
python scripts/util/make_figures.py results_cadence report/figures
cd report ; node build_report.js        # -> systolic_mm_report.docx
```
**Performance model:** each conv or FC layer becomes a GEMM, C = A·B. It is cut into N×N
tiles. Each tile takes max(K, N) cycles, and the pipeline adds a fill time of K + 2N − 1.
Time = cycles / Fmax, and utilisation = useful MACs / (N² × cycles).

**Normalising to 45 nm:** with scale s = L / 45 for a design built at L nm:
- frequency × s
- area ÷ s²
- TOPS/W × s

---------------------------------------------------------------------------
## 7. Viva questions you should be able to answer

1. Why is latency K + 2N − 1?
   - K beats are accumulated.
   - The skew delays the last PE by (N − 1) + (N − 1) cycles.
   - The read-out takes 1 more cycle per row.
2. Why is the period max(K, N)?
   - Each tile needs K beats of input.
   - The read-out needs N cycles (one row per clock).
   - The shadow register lets these two overlap.
3. Why use output-stationary? The 32-bit accumulators never move, so only 8-bit operands travel between PEs.
4. What limits Fmax? The 8×8 multiplier and the 32-bit adder inside the PE. MAC_PIPE splits that path.
5. Why is timing checked at slow.lib but power at typical.lib? This is the usual convention: worst case
   for timing, nominal for power.
6. What does LEC prove that simulation does not? Equivalence for **all** inputs, not only the tested ones.
7. What is an antenna violation? A long metal wire collects charge during manufacturing, which can damage
   the gate it connects to. It is fixed with a diode or a jump to a higher metal layer.
8. Why use a VCD for power? Dynamic power = α·C·V²·f. The VCD gives the real switching
   activity α instead of a guess.
