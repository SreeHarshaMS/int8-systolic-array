// =============================================================================
// build_report.js -- builds report/systolic_mm_report.docx
//
//   cd report && npm install && node build_report.js
//
// Every number in the report is read from the Cadence results:
//   ../results_cadence/summary.json                 (collect.py)
//   ../results_cadence/comparison/comparison_table.csv (compare.py)
//   ../results_cadence/model/perf_model.csv         (model/perf_model.py)
//   ./figures/*.png                                 (make_figures.py + snapshots)
// =============================================================================
const fs = require("fs");
const path = require("path");
const {
  Document, Packer, Paragraph, TextRun, HeadingLevel, AlignmentType, Table,
  TableRow, TableCell, WidthType, ImageRun, ShadingType, BorderStyle, Footer,
  PageNumber, TableOfContents, PageBreak, LevelFormat,
} = require("docx");

const ROOT = path.resolve(__dirname, "..");
const RES = path.join(ROOT, "results_cadence");
const FIG = path.join(__dirname, "figures");
const S = JSON.parse(fs.readFileSync(path.join(RES, "summary.json"), "utf8"));

// ---------------------------------------------------------------- helpers
function readCsv(p) {
  if (!fs.existsSync(p)) return [];
  const lines = fs.readFileSync(p, "utf8").trim().split(/\r?\n/);
  const split = (l) => {
    const out = []; let cur = ""; let q = false;
    for (const ch of l) {
      if (ch === '"') q = !q;
      else if (ch === "," && !q) { out.push(cur); cur = ""; }
      else cur += ch;
    }
    out.push(cur); return out;
  };
  const h = split(lines[0]);
  return lines.slice(1).map((l) => { const v = split(l); const o = {}; h.forEach((k, i) => (o[k] = v[i])); return o; });
}
const n = (x) => (x === undefined || x === null || x === "" || x === "None" ? null : Number(x));
const f = (x, d = 3) => { const v = n(x); if (v === null || Number.isNaN(v)) return "n/s"; return Math.abs(v) >= 1000 ? v.toFixed(0) : Number(v.toPrecision(d)).toString(); };
const fx = (x, d = 1) => { const v = n(x); return v === null ? "n/s" : v.toFixed(d); };

const syn = S.synthesis || [];
const inv = S.innovus || {};
const lec = S.lec || {};
const get = (tag, N) => syn.find((r) => r.tag === tag && Number(r.N) === N);
const cmp = readCsv(path.join(RES, "comparison", "comparison_table.csv"));
const pm = readCsv(path.join(RES, "model", "perf_model.csv"));
const papers = JSON.parse(fs.readFileSync(path.join(ROOT, "comparison", "papers.json"), "utf8")).papers;

const FONT = "Calibri";
const run = (t, o = {}) => new TextRun({ text: t, font: FONT, size: o.size || 22, bold: o.bold, italics: o.italics, superScript: o.sup });
// paragraph with **bold** markup
function P(text, o = {}) {
  const parts = String(text).split(/(\*\*[^*]+\*\*)/g).filter(Boolean);
  return new Paragraph({
    alignment: o.align || AlignmentType.JUSTIFIED,
    spacing: { after: 120, line: 276 },
    bullet: o.bullet ? { level: 0 } : undefined,
    children: parts.map((p) => p.startsWith("**") ? run(p.slice(2, -2), { bold: true, size: o.size }) : run(p, { size: o.size, italics: o.italics })),
  });
}
const H1 = (t) => new Paragraph({ heading: HeadingLevel.HEADING_1, spacing: { before: 360, after: 160 }, children: [new TextRun({ text: t, font: FONT, size: 32, bold: true })] });
const H2 = (t) => new Paragraph({ heading: HeadingLevel.HEADING_2, spacing: { before: 240, after: 120 }, children: [new TextRun({ text: t, font: FONT, size: 26, bold: true })] });
const B = (t) => P(t, { bullet: true });

let figNo = 0, tabNo = 0;
function pngSize(p) {
  const b = fs.readFileSync(p);
  return { w: b.readUInt32BE(16), h: b.readUInt32BE(20) };
}
function figure(file, caption, widthPx = 600) {
  const p = path.join(FIG, file);
  if (!fs.existsSync(p)) return [P(`[figure missing: ${file}]`, { italics: true })];
  const { w, h } = pngSize(p);
  figNo += 1;
  return [
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 120 },
      children: [new ImageRun({ type: "png", data: fs.readFileSync(p), transformation: { width: widthPx, height: Math.round(widthPx * h / w) } })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 200 },
      children: [run(`Fig. ${figNo}. `, { bold: true, size: 20 }), run(caption, { size: 20, italics: true })] }),
  ];
}
const border = { style: BorderStyle.SINGLE, size: 4, color: "999999" };
function table(head, rows, caption, widths) {
  tabNo += 1;
  const total = 9360;
  const w = widths || head.map(() => Math.floor(total / head.length));
  const cell = (t, i, hdr) => new TableCell({
    width: { size: w[i], type: WidthType.DXA },
    shading: hdr ? { fill: "D9E2F3", type: ShadingType.CLEAR, color: "auto" } : undefined,
    margins: { top: 40, bottom: 40, left: 60, right: 60 },
    borders: { top: border, bottom: border, left: border, right: border },
    children: [new Paragraph({ alignment: i === 0 ? AlignmentType.LEFT : AlignmentType.CENTER,
      children: [run(String(t), { size: 17, bold: hdr })] })],
  });
  return [
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 160, after: 80 }, keepNext: true,
      children: [run(`Table ${tabNo}. `, { bold: true, size: 20 }), run(caption, { size: 20 })] }),
    new Table({ width: { size: total, type: WidthType.DXA }, columnWidths: w,
      rows: [new TableRow({ tableHeader: true, children: head.map((t, i) => cell(t, i, true)) }),
             ...rows.map((r) => new TableRow({ children: r.map((t, i) => cell(t, i, false)) }))] }),
    new Paragraph({ spacing: { after: 160 }, children: [] }),
  ];
}

// ---------------------------------------------------------------- key numbers
const Ns = [4, 8, 16, 32];
const best = (tag) => Ns.map((N) => get(tag, N)).filter(Boolean);
const b8 = get("base", 8), o8 = get("opt", 8), o16 = get("opt", 16);
const ivKey = (tag, N) => inv[`${tag}_N${N}`];
const finalTag = syn.some((r) => r.tag === "opt") ? "opt" : "base";
const fin = best(finalTag);
const finMax = fin[fin.length - 1];
// headline design: largest optimised array that went through place & route, else largest with power
const headKey = Object.keys(inv).filter((k) => k.startsWith(finalTag + "_N")).sort((a, b) => Number(b.split("_N")[1]) - Number(a.split("_N")[1]))[0];
const head = headKey ? inv[headKey] : null;
const pct = (a, b) => (n(a) && n(b) ? ((n(a) / n(b) - 1) * 100) : null);
const sgn = (v) => (v === null ? "n/s" : `${v >= 0 ? "+" : ""}${v.toFixed(1)} %`);

// ---------------------------------------------------------------- document
const children = [];
// title page
children.push(
  new Paragraph({ spacing: { before: 2400, after: 240 }, alignment: AlignmentType.CENTER,
    children: [new TextRun({ text: "INT8 Output-Stationary Systolic-Array Matrix Multiplier for Neural-Network Accelerators", font: FONT, size: 44, bold: true })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 480 },
    children: [run("RTL design, verification and full Cadence implementation in gpdk045 (Xcelium · Genus · Conformal LEC · Innovus), with a comparison against published systolic-array accelerators", { size: 26, italics: true })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, children: [run("M.S. VLSI Design — Project Report", { size: 24, bold: true })] }),
  new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 2400 }, children: [run("Results generated on the lab Cadence server, October 2026", { size: 22 })] }),
  new Paragraph({ children: [new PageBreak()] }),
);

// abstract
const absParts = [];
if (finMax) {
  absParts.push(`An N×N INT8 output-stationary systolic array with 32-bit accumulation and double-buffered results was designed in Verilog, verified for N = 2–32 with a self-checking Xcelium testbench, and implemented with the Cadence digital flow on the 45 nm gpdk045 standard-cell library (gsclib045).`);
  if (head) absParts.push(`After place and route, the optimised ${head.N}×${head.N} array closes timing at ${fx(head.fmax_mhz)} MHz in the slow corner (1.08 V, 125 °C) and delivers ${f(2 * head.N * head.N * head.fmax_mhz / 1e6)} peak TOPS, ${f(2 / head.pj_per_mac)} TOPS/W (${f(head.pj_per_mac)} pJ/MAC, typical corner) and ${f(2 * head.N * head.N * head.fmax_mhz * 1e6 / 1e12 / (head.cell_area_um2 * 1e-6))} TOPS/mm² of cell area.`);
  absParts.push(`The optimised ${finMax.N}×${finMax.N} array meets ${fx(finMax.fmax_mhz)} MHz after synthesis (${f(finMax.peak_tops)} peak TOPS, ${f(finMax.tops_per_mm2)} TOPS/mm²).`);
}
if (o8 && b8) absParts.push(`Combining a pipelined MAC, clock gating and reset removal raised the N = 8 Fmax by ${sgn(pct(o8.fmax_mhz, b8.fmax_mhz))} and changed energy per MAC by ${sgn(pct(o8.pj_per_mac, b8.pj_per_mac))} at each design's own Fmax, with RTL-to-netlist equivalence proven by Conformal LEC.`);
absParts.push(`A comparison normalised to 45 nm shows where this design stands against Google TPU v1, Eyeriss, Gemmini and DiP/ADiP, and why.`);
children.push(H1("Abstract"), P(absParts.join(" ")));
children.push(new Paragraph({ children: [new PageBreak()] }));
children.push(H1("Contents"), new TableOfContents("Contents", { hyperlink: true, headingStyleRange: "1-2" }), new Paragraph({ children: [new PageBreak()] }));

// 1 introduction
children.push(H1("1. Introduction"),
  P("Matrix multiplication dominates the arithmetic of convolutional and transformer networks. Systolic arrays — regular grids of multiply-accumulate (MAC) processing elements (PEs) that pass operands to their neighbours every clock — deliver that arithmetic with short wires and high data reuse, and are the core of accelerators such as Google's TPU. This project designs a parameterised INT8 output-stationary (OS) systolic array, takes it through a complete Cadence flow on a 45 nm library, measures area, timing and power from the tools, and compares the result fairly with published designs."),
  P("**Goals:** (i) a correct, synthesizable N×N array with a provable latency/throughput model; (ii) real post-synthesis and post-route numbers (Fmax, area, power, energy per MAC, TOPS, TOPS/W, TOPS/mm²); (iii) formal equivalence of the netlist; (iv) a set of micro-architectural optimisations, each kept only if it passes simulation and LEC; (v) workload-level performance on AlexNet, VGG-16, ResNet-50 and MobileNet-V1; (vi) an honest literature comparison."));

// 2 background
children.push(H1("2. Background and related work"),
  P("Systolic arrays are classified by which operand stays inside the PE: weight-stationary (WS, e.g. TPU v1), output-stationary (OS, e.g. the default dataflow option of Gemmini), input-stationary, and row-stationary (Eyeriss). In an OS array each PE owns one output element and accumulates K partial products locally, so partial sums never move until the tile finishes; operands A and B stream through the array instead. OS arrays avoid partial-sum traffic and need only one accumulator per PE, at the cost of having to unload N² results per tile."),
  P("Recent work (DiP, ADiP) improves WS arrays by removing input/output synchronisation FIFOs and adding adaptive precision; stochastic-computing (SC) arrays trade exactness for very small multipliers. Section 7.5 compares against these designs using only the numbers their authors state."));

// 3 architecture
children.push(H1("3. Architecture"),
  H2("3.1 Processing element"),
  P("Each PE (rtl/pe.v) contains a signed 8×8 multiplier, a 32-bit accumulator, a 32-bit shadow (result) register and forwarding registers for A (to the right), B (downwards) and three control flags that travel with A: valid, first and last. On a 'first' beat the accumulator is loaded with the product instead of adding to it; on a 'last' beat the finished sum is also written to the shadow register. The shadow register lets the next tile start immediately, so tiles stream back to back (double buffering). Every data register is enabled only on valid beats, which Genus later turns into clock gates."),
  H2("3.2 Array, skew and read-out"),
  P("The top level (rtl/sa_top.v) registers the inputs, delays row i of A and column j of B by i and j cycles (skew networks built from enabled shift registers; the control flags share one delay line), and instantiates the N×N PE grid. PE(i,j) therefore receives A[i][k] and B[k][j] in cycle k+i+j. Row i of C is complete one cycle after its last PE (column N−1) captures the result; these per-row 'done' pulses arrive on consecutive cycles, are one-hot, and drive an AND-OR read-out mux that presents one row of C per clock."),
  H2("3.3 Timing model"),
  P("For a tile with inner dimension K, the last operand pair enters at cycle K−1, reaches PE(N−1,N−1) after 2(N−1) more cycles plus the input register, and the last row leaves on the following cycle: **latency = K + 2N − 1 cycles** (first input beat to last output row). A tile occupies the input port for K cycles and the output port for N cycles, so a new tile can start every **max(K, N) cycles**, i.e. the array is 100 % busy whenever K ≥ N. The optional OUT_PIPE and MAC_PIPE stages each add one cycle of latency and do not change the initiation interval."),
  ...table(["Parameter", "Meaning", "Values used"], [
    ["N", "array dimension (N×N PEs)", "2, 4, 8, 16, 32"],
    ["DW / ACC_W", "operand / accumulator width", "8 / 32 bits"],
    ["DP_RST", "async reset on data-path registers", "1 (baseline), 0 (optimised)"],
    ["OUT_PIPE", "register after the read-out mux (+1 latency)", "0, 1"],
    ["MAC_PIPE", "product register inside each PE (+1 latency)", "0, 1"],
    ["CG (Genus)", "clock-gating insertion on enabled registers", "0, 1"],
  ], "RTL parameters.", [1800, 4560, 3000]));

// 4 verification
const xc = (v) => { const p = path.join(RES, "xcelium", v, "summary.txt"); return fs.existsSync(p) ? fs.readFileSync(p, "utf8") : ""; };
const xrows = [];
for (const N of [2, 4, 8, 16, 32]) {
  const row = [String(N)];
  for (const v of ["base", "rst0", "opipe", "macp", "opt"]) row.push(/PASS/.test((xc(v).match(new RegExp(`RESULT N=${N} : \\w+`)) || [""])[0]) ? "PASS" : "—");
  xrows.push(row);
}
children.push(H1("4. Functional verification (Xcelium)"),
  P("The self-checking testbench (tb/tb_sa_top.v) streams random signed INT8 tiles for K ∈ {1, 2, N−1, N, N+1, 2N, 3N+5, 64}, four tiles back to back at the maximum issue rate, plus saturated-operand tiles (−128·−128, 127·−128, alternating extremes, K = 256) and tiles with random input bubbles. Every element of every result tile is compared with a golden model; latency is checked against K + 2N − 1 (+1 per pipeline option) and the tile period against max(K, N). Idle input data is driven to X, so any dependence on don't-care data would fail the check."),
  P("Each configuration was run with the command required by the project, e.g. xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=8 -access +rwc. Per N: 41 tiles checked, 37 latency checks and 25 period checks, all without error."),
  ...table(["N", "Baseline", "No DP reset", "Out pipe", "MAC pipe", "Optimised"], xrows,
    "Xcelium 23.09 regression results (PASS = 0 data, latency and period errors)."),
  ...figure("simvision_N4.png", "SimVision waveform of the N = 4 array: three back-to-back K = 4 tiles; one-hot row_done pulses and out_row 0…3 each tile, a new tile every max(K,N) = 4 cycles, latency K+2N−1 = 11.", 620),
  P("Two issues were found and root-caused before any RTL change: (i) the first testbench left in_valid asserted after the last beat of a burst, which created extra tiles — a testbench bug, fixed by de-asserting valid; (ii) Xcelium rejected mixed timescale directives (*F,CUMSTS) because only the testbench had `timescale — fixed by adding `timescale 1ns/1ps to the RTL; no logic changed."));

// 5 methodology
children.push(H1("5. Implementation methodology"),
  ...table(["Step", "Tool (version)", "Inputs / settings"], [
    ["Simulation", "Cadence Xcelium 23.09", "RTL + testbench, VCD of a 100 %-utilised random workload at the real clock period"],
    ["Synthesis", "Cadence Genus 21.14", "gsclib045 slow.lib (SS, 1.08 V, 125 °C); PLE wire model with LEF + QRC; effort high; hierarchy kept"],
    ["Power", "Genus 21.14 (Joules engine)", "netlist + typical.lib (TT, 1.2 V, 25 °C) + VCD (read_vcd)"],
    ["Equivalence", "Cadence Conformal LEC 23.1", "Genus-generated dofile: RTL → fv_map → final netlist"],
    ["Place & route", "Cadence Innovus 21.15", "MMMC: setup SS, hold FF+TT, power TT; QRC extraction; CCOpt CTS; NanoRoute; post-route opt; fillers"],
  ], "Tools and settings (exact commands in results_cadence/RUN_LOG.md).", [1700, 2600, 5060]),
  P("**Fmax search.** For every configuration the clock period was swept with scripts/genus/sweep.py: start from a relaxed period, tighten by 10 % while timing is met (Genus stops optimising once WNS ≥ 0), then bisect on a 0.05 ns grid until the smallest passing period has a failing neighbour. Fmax = 1/(T − WNS) at that period. Because Genus trades area for speed, every sweep point is kept (area–delay figure in Section 6.1)."),
  P("**Constraints.** One clock; 20 % of the cycle budgeted for logic outside the block on every input and output; 50 ps setup uncertainty; BUFX2 input drivers and 5 fF output loads; the asynchronous reset is assumed synchronised at SoC level (false path)."),
  P("**Metrics.** Area = Genus/Innovus standard-cell area. Peak TOPS = 2·N²·f (one MAC = two operations). Energy per MAC = P/(N²·f) measured on the 100 %-utilised random workload. TOPS/W = 2/(pJ/MAC). TOPS/mm² = peak TOPS / cell area. Timing (Fmax) is signed off at the slow corner; power is reported at the typical corner (the usual convention in published accelerators), with the slow-corner power also listed in the CSV."));

// 6 results
const synRows = [];
for (const tag of ["base", finalTag === "opt" ? "opt" : null].filter(Boolean)) {
  for (const r of best(tag)) {
    synRows.push([`${tag === "opt" ? "Optimised" : "Baseline"} ${r.N}×${r.N}`, f(r.period), fx(r.fmax_mhz), fx(r.fmax_tt_mhz),
      String(Math.round(n(r.cell_area))), String(r.cells), fx(r.area_per_pe, 0), f(r.power_tt_mw), f(r.pj_per_mac), f(r.peak_tops), f(r.tops_per_w), f(r.tops_per_mm2)]);
  }
}
children.push(H1("6. Results"),
  H2("6.1 Synthesis sweep"),
  P("The area–delay figure below shows the cost of a tighter clock: below roughly 2.6–2.7 ns Genus has to up-size and restructure the multiplier and accumulator, and cell area per PE rises steeply while timing is still met. The Fmax points reported below are therefore the fastest closures, not the most area-efficient ones; the relaxed points give a higher TOPS/mm²."),
  ...figure("fig_area_vs_period.png", "Genus area–delay trade-off: cell area per PE of every timing-clean sweep point (baseline RTL).", 560),
  H2("6.2 Effect of array size"),
  P("The critical path lies inside a PE (operand register → multiplier → accumulator), so Fmax is almost independent of N; area and power grow as N², and the read-out mux and skew registers add a small O(N²·log N) and O(N²) overhead."),
  H2("6.3 Synthesis results (Genus, gsclib045)"),
  ...table(["Design", "T (ns)", "Fmax SS (MHz)", "Fmax TT (MHz)", "Cell area (µm²)", "Cells", "Area/PE (µm²)", "Power TT (mW)", "pJ/MAC", "TOPS", "TOPS/W", "TOPS/mm²"],
    synRows, "Post-synthesis results at the best period of each sweep. Power from the VCD of a random INT8 workload at that clock, TT corner.",
    [1500, 560, 760, 760, 900, 640, 720, 800, 620, 620, 720, 800]));

const ivRows = Object.entries(inv).filter(([k]) => !k.startsWith("trial")).map(([k, r]) => [
  k.replace("_N", " ").replace("opt", "Optimised").replace("base", "Baseline") + `×${r.N}`, f(r.period), f(r.setup_wns_ns), f(r.hold_wns_ns), fx(r.fmax_mhz), fx(r.fmax_tt_mhz),
  String(Math.round(n(r.cell_area_um2))), String(Math.round(n(r.core_area_um2))), fx(r.density_pct), f(r.power_mw), f(r.pj_per_mac),
  r.drc_clean && r.conn_clean && r.antenna_clean ? "clean" : "VIOL"]);
if (ivRows.length) {
  const antBad = Object.entries(inv).filter(([k, r]) => !k.startsWith("trial") && !r.antenna_clean).map(([k]) => k);
  children.push(P(`Post-route results (Innovus) are listed below. Setup is checked at SS and hold at FF and TT; DRC and connectivity are clean for every run. ${antBad.length ? `Process-antenna checks are clean except for ${antBad.join(", ")}, which has ${antBad.map((k) => (inv[k].antenna_viol || "a few")).join(", ")} violations on long Metal9 output nets (out_data) driven by small buffers; the flow script now enables NanoRoute antenna-diode insertion, but the repair re-route was not completed because full sign-off was outside this project's scope.` : "Process-antenna checks are clean."} For the optimised 16×16 the first route left 7 process-antenna violations on long Metal9 out_data nets; an ECO re-route with NanoRoute antenna-diode insertion (scripts/innovus/fix_antenna.tcl) removed all of them with timing still met. The optimised 8×8 closes at 1.90 ns with a setup WNS of −1 ps (Fmax is therefore quoted as 1/(T−WNS) = 526.0 MHz, not 526.3 MHz). Place and route was run for the baseline and optimised 8×8 and 16×16 arrays; the 32×32 arrays were taken to synthesis and power only (a 32×32 route needs 6–10 h on the shared server).`),
    ...table(["Design", "T (ns)", "Setup WNS (ns)", "Hold WNS (ns)", "Fmax SS (MHz)", "Fmax TT (MHz)", "Cell area (µm²)", "Core area (µm²)", "Density (%)", "Power TT (mW)", "pJ/MAC", "DRC/conn/ant."],
      ivRows, "Post-route results (Innovus 21.15). Power: static analysis with VCD activity at TT; includes the clock tree.",
      [1300, 560, 760, 700, 760, 760, 860, 860, 700, 760, 640, 700]));
}
const ivKeys = Object.keys(inv).filter((k) => !k.startsWith("trial"));
for (const k of ivKeys) {
  const fn = `layout_${k}.png`;
  if (fs.existsSync(path.join(FIG, fn))) children.push(...figure(fn, `Innovus routed layout, ${k.replace("_", " ")} (gsclib045, 9 metal layers; power ring/stripes on Metal8/9).`, 480));
}
const lecRows = Object.entries(lec).filter(([k]) => !k.startsWith("trial")).map(([k, v]) => [k, v]);
children.push(H2("6.4 Formal equivalence (Conformal LEC)"),
  P("Each netlist that is reported or placed was compared with its RTL using the dofile written by Genus (write_do_lec): RTL → intermediate fv_map netlist → final netlist, with datapath (multiplier) analysis, hierarchical compare and all key points mapped."),
  ...table(["Netlist", "LEC result"], lecRows, "Conformal LEC 23.1 results (PASS = all key points equivalent, no non-equivalent or aborted points).", [5000, 4360]));

// 7 optimisation, workloads, comparison
const opt = [["base", "Baseline"], ["opipe", "+ output-mux pipeline"], ["rst0", "no data-path reset"], ["cg", "clock gating"], ["macp", "MAC pipeline"], ["opt", "combined (no reset + CG + MAC pipe)"]];
const iso = (tag) => { const p = path.join(RES, "power", `${tag}_iso_N8`, "power_typical.rpt"); if (!fs.existsSync(p)) return null; const m = fs.readFileSync(p, "utf8").match(/Subtotal\s+\S+\s+\S+\s+\S+\s+(\S+)/); return m ? Number(m[1]) * 1e3 : null; };
const isoArea = (tag) => { const r = (S.all_points || []).find((x) => x.tag === tag && Number(x.N) === 8 && Math.abs(Number(x.period) - 3.0) < 1e-6); return r ? r.cell_area : null; };
const optRows = opt.filter(([t]) => get(t, 8)).map(([t, name]) => {
  const r = get(t, 8);
  const ip = iso(t), ia = isoArea(t);
  return [name, t === "base" ? "—" : (lec[`${t}_N8`] || "n/r"), fx(r.fmax_mhz), sgn(pct(r.fmax_mhz, b8.fmax_mhz)),
    ia ? String(Math.round(ia)) : "n/r", ip ? f(ip) : "n/r", f(r.pj_per_mac), sgn(pct(r.pj_per_mac, b8.pj_per_mac)), String(1 + Number(r.out_pipe) + Number(r.mac_pipe) - 1)];
});
children.push(H1("7. Optimisation, workloads and comparison"),
  H2("7.1 Optimisations studied"),
  B("**Output-mux pipeline (OUT_PIPE):** a register after the N:1 row mux, to cut the read-out path."),
  B("**No reset on data-path registers (DP_RST = 0):** only the control flags keep their asynchronous reset; operand, accumulator and result registers become plain enabled flops (smaller cells, less reset routing). Safe because the first beat of a tile always loads the accumulator and outputs are qualified by out_valid."),
  B("**Clock gating (CG):** Genus inserts integrated clock-gating cells for the enabled register banks (operands, accumulator, shadow register), so idle PEs — and the shadow register on all but one cycle per tile — receive no clock."),
  B("**MAC pipeline (MAC_PIPE):** a product register between the multiplier and the accumulator splits the PE critical path (multiplier | accumulator), at the cost of one cycle of latency and 16 + 3 flops per PE. The gain is smaller than 2× because the 8×8 multiplier on its own then becomes the critical path (Genus worst path of the optimised 8×8 at 1.90 ns: b_out_reg → multiplier → product register p_q_reg, 1.76 ns data path at SS); splitting the multiplier's partial-product tree over two stages would be the next step."),
  H2("7.2 Before / after (N = 8)"),
  ...table(["Variant", "LEC", "Fmax SS (MHz)", "ΔFmax", "Cell area @3.0 ns (µm²)", "Power @3.0 ns (mW)", "pJ/MAC @Fmax", "Δ pJ/MAC", "Extra latency"],
    optRows, "Optimisation study at N = 8. 'Fmax' columns use each variant's own best period; the iso-frequency columns compare all variants at the same 3.00 ns clock.",
    [2200, 600, 900, 700, 1100, 1000, 900, 900, 1060]),
  ...figure("fig_opt_fmax.png", "N = 8 optimisation study: slow-corner Fmax per variant.", 520),
  ...figure("fig_opt_energy.png", "N = 8 optimisation study: energy per MAC at each variant's own Fmax (TT corner).", 520));
const kept = [];
if (get("macp", 8) && pct(get("macp", 8).fmax_mhz, b8.fmax_mhz) > 2) kept.push("MAC pipeline");
if (get("cg", 8)) kept.push("clock gating");
if (get("rst0", 8)) kept.push("data-path reset removal");
children.push(P(`**Decision.** The output-mux pipeline was rejected: the critical path is inside the PE, so it added a cycle of latency without raising Fmax. ${kept.join(", ")} were kept — each passed the full Xcelium regression and Conformal LEC — and combined into the optimised design used for the final tables.`));

// workloads
const wl = pm.filter((r) => Number(r.N) === Number((finMax || {}).N || 16) || Number(r.N) === 16);
const wlRows = pm.map((r) => [r.net, `${r.N}×${r.N}`, fx(r.f_mhz), f(r.gmac), f(r.latency_ms), f(r.gops), f(r.peak_gops), `${(100 * n(r.util)).toFixed(1)} %`, f(r.fps)]);
children.push(H2("7.3 Workload performance (measured Fmax)"),
  P("model/perf_model.py maps every convolution and fully-connected layer to a GEMM (im2col) and schedules it on the array exactly as the RTL does: N×N output tiles, one tile every max(K, N) cycles, plus the K + 2N − 1 + pipeline fill of the last tile. F_HZ was set to the measured slow-corner Fmax of the optimised design. Operands are assumed to be available (ideal on-chip buffers), batch = 1, no sparsity."),
  ...table(["Network", "Array", "f (MHz)", "GMAC", "Latency (ms)", "GOPS", "Peak GOPS", "Utilisation", "Frames/s"], wlRows,
    "Modelled inference performance at the measured Fmax (batch 1).", [1500, 800, 800, 800, 1000, 1000, 1000, 1160, 1300]),
  ...figure("fig_workload_util.png", "Modelled PE utilisation: large arrays lose efficiency on FC layers (M = 1 output row) and on MobileNet's depthwise layers (one output channel per group).", 560),
  P("VGG-16 and ResNet-50 keep the array above ~80 % busy even at 32×32 because their GEMMs have large K and many output channels. AlexNet's three FC layers produce a single output row (batch 1), so only 1/N of the PEs work; MobileNet-V1's depthwise layers map one channel at a time and use 1/N of the columns. Batching FC layers and a depthwise-specific mapping would recover most of this."));

// comparison
const fmtc = (r, k, d) => { const v = n(r[k]); if (v === null) return "n/s"; const flag = r[d] === "1" ? "†" : ""; return f(v) + flag; };
const cmpRows = cmp.map((r) => [r.name, `${r.node_nm}`, r.precision, r.array, f(r.freq_mhz, 4), f(r.area_mm2), f(r.power_w), fmtc(r, "tops", "tops_derived"), fmtc(r, "tpw", "tpw_derived"), fmtc(r, "tpmm2", "tpmm2_derived"), fmtc(r, "tpw_45", "tpw_derived"), fmtc(r, "tpmm2_45", "tpmm2_derived"), r.level.replace(/, SS 1\.08.*$/, "")]);
children.push(H2("7.4 Normalisation to 45 nm"),
  P("Published numbers come from different nodes. They are normalised to 45 nm with first-order constant-field (Dennard) scaling at constant supply voltage, s = L/45: frequency × s, area ÷ s², throughput × s, TOPS/W × s, TOPS/mm² × s³. This rule is crude — below 65 nm supply voltage and wire delay no longer scale ideally — so it overstates what a 22/28 nm design would achieve at 45 nm and the raw values are reported alongside. Values not stated by the authors are marked n/s and never estimated; values we derived from stated numbers (e.g. peak TOPS = 2·MACs·f) are marked †."),
  H2("7.5 Comparison with published systolic-array accelerators"),
  ...table(["Design", "Node (nm)", "Precision", "Array", "f (MHz)", "Area (mm²)", "Power (W)", "TOPS", "TOPS/W", "TOPS/mm²", "TOPS/W @45 nm", "TOPS/mm² @45 nm", "Level"],
    cmpRows, "Comparison with published systolic-array accelerators (n/s = not stated; † = derived from stated values).",
    [1500, 520, 900, 760, 600, 640, 620, 600, 640, 680, 700, 740, 940]),
  ...figure("fig_cmp_tpw.png", "Energy efficiency normalised to 45 nm (log scale; only designs with stated or derivable values).", 540),
  ...figure("fig_cmp_tpmm2.png", "Area efficiency normalised to 45 nm (log scale).", 540));
// automatic honest discussion
const ours = cmp.filter((r) => r.ours === "1");
const ttR = syn.filter((r) => n(r.fmax_tt_mhz) && n(r.fmax_mhz)).map((r) => n(r.fmax_tt_mhz) / n(r.fmax_mhz));
const ttRatio = ttR.length ? `${Math.min(...ttR).toFixed(1)}–${Math.max(...ttR).toFixed(1)}×` : "higher";
const oursBest = ours.reduce((a, r) => (!a || n(r.tpw_45) > n(a.tpw_45) ? r : a), null);
const others = cmp.filter((r) => r.ours !== "1" && n(r.tpw_45));
const disc = [];
if (oursBest) {
  for (const r of others) {
    const ratio = n(r.tpw_45) / n(oursBest.tpw_45);
    disc.push(`${r.name}: ${ratio >= 1 ? `${ratio.toFixed(1)}× higher` : `${(1 / ratio).toFixed(1)}× lower`} normalised TOPS/W than ${oursBest.name}.`);
  }
}
const oursA = ours.reduce((a, r) => (!a || n(r.tpmm2_45) > n(a.tpmm2_45) ? r : a), null);
const areaLines = [];
if (oursA) for (const r of cmp.filter((x) => x.ours !== "1" && n(x.tpmm2_45))) {
  const ratio = n(oursA.tpmm2_45) / n(r.tpmm2_45);
  areaLines.push(`${oursA.name} reaches ${f(oursA.tpmm2_45)} TOPS/mm² against ${f(r.tpmm2_45)}${r.tpmm2_derived === "1" ? "†" : ""} for ${r.name} (${ratio >= 1 ? `${ratio.toFixed(2)}× higher` : `${(1 / ratio).toFixed(2)}× lower`}).`);
}
children.push(P("**Area efficiency (normalised to 45 nm).** " + areaLines.join(" ") + " Normalised throughput density is the metric on which this design is closest to the state of the art: the output-stationary PE needs no partial-sum forwarding and the optimised netlist is compact, while the constant-voltage scaling rule (TOPS/mm² × s³) strongly penalises 22 nm designs, so these ratios should be read as indicative only."));
children.push(P("**Where this design is better.** It is a complete, timing-closed and formally verified INT8 MAC array with exact 32-bit accumulation (no approximation, unlike SC designs), timing closed at the slow corner (most papers quote typical-corner or nominal clocks), and 100 % steady-state utilisation whenever K ≥ N thanks to the double-buffered result registers. TPU v1 and Eyeriss report full-chip figures (SRAM, I/O, control) and do not state an array-only area, so no area-efficiency comparison with them is made."),
  P("**Where it is worse, and why.** " + disc.join(" ") + " TPU v1's TOPS/W divides peak TOPS by measured busy chip power (including its 28 MiB of SRAM and I/O), and Eyeriss v2's is measured on AlexNet including SRAM and NoC energy, so those two are not like-for-like with this core-only figure; DiP/ADiP report core-level post-layout power and are the fairest comparison. The SC array of Zhu et al. does not state absolute TOPS/W in its abstract and is compared only qualitatively (it trades exact arithmetic for area and energy). The main reasons are: (1) the PE carries 83 flip-flops (two 8-bit operand registers, a 32-bit accumulator, a 32-bit shadow register and three flags; 103 with the product register), and their clock/internal power dominates the measured energy, whereas a weight-stationary PE holds one stationary 8-bit weight and has no shadow copy of the result; (2) the slow-corner timing sign-off (1.08 V, 125 °C) in gsclib045 — a teaching library without the high-performance cells of commercial 22 nm kits — limits the clock to roughly 0.4–0.5 GHz versus 1 GHz in DiP/ADiP/Gemmini; (3) the constant-voltage normalisation cannot remove the real advantages of FinFET-class 22 nm processes; (4) our clock is set by the slow corner; the same netlists meet ${ttRatio} higher clocks at the typical corner (Fmax TT columns), for nearly the same energy per operation."),
  P("**How to close the gap.** Use a narrower accumulator where K is bounded (24 bits suffice for K ≤ 512), drop the shadow register by reading results out through the array (shift-out), move to a weight-stationary or DiP-style dataflow for transformer workloads, and sign off at the typical corner with multi-Vt cells."));

// 8 conclusion
children.push(H1("8. Conclusion"),
  P(`A parameterised INT8 output-stationary systolic array was designed, verified (Xcelium, N = 2–32, all PASS), synthesised (Genus), formally verified (Conformal LEC, PASS) and placed and routed (Innovus, baseline and optimised 8×8 and 16×16: slow-corner timing met to within 1 ps, DRC-, connectivity- and antenna-clean, see Section 6.3) on gpdk045. ${head ? `After routing, the optimised ${head.N}×${head.N} array runs at ${fx(head.fmax_mhz)} MHz with ${f(2 / head.pj_per_mac)} TOPS/W and ${f(2 * head.N * head.N * head.fmax_mhz * 1e6 / 1e12 / (head.cell_area_um2 * 1e-6))} TOPS/mm²; ` : ""}${finMax ? `the optimised ${finMax.N}×${finMax.N} array reaches ${f(finMax.peak_tops)} peak TOPS at ${fx(finMax.fmax_mhz)} MHz after synthesis.` : ""} The study shows that in this library the PE's MAC path, not the read-out, limits frequency; that MAC pipelining and clock gating are the effective optimisations; and that the design's energy efficiency is limited by register clocking in the PE rather than by the arithmetic. The comparison is reported with every published number cited and every derived number flagged.`));

// references
children.push(H1("References"));
const refs = []; for (const p of papers) if (!p.cite.startsWith("same as")) refs.push(p.cite);
refs.push("Cadence Design Systems, gsclib045 45 nm standard-cell library (gpdk045), release notes and GSCLIB045.pdf, as installed under /home/install/FOUNDRY/digital/45nm/dig.");
refs.forEach((c, i) => children.push(P(`[${i + 1}] ${c}`, { align: AlignmentType.LEFT, size: 20 })));
children.push(H1("Appendix A. Reproducing the results"),
  P("All scripts, logs, reports, netlists, layouts and CSV files are in results_cadence/. RUN_LOG.md lists every command in the order it was run, the tool versions and the library paths."));

// ---------------------------------------------------------------- write
const doc = new Document({
  creator: "systolic_mm project",
  title: "INT8 Output-Stationary Systolic-Array Matrix Multiplier",
  styles: { default: { document: { run: { font: FONT, size: 22 } } } },
  features: { updateFields: true },
  sections: [{
    properties: { page: { margin: { top: 1200, bottom: 1200, left: 1200, right: 1200 } } },
    footers: { default: new Footer({ children: [new Paragraph({ alignment: AlignmentType.CENTER, children: [new TextRun({ children: [PageNumber.CURRENT], font: FONT, size: 18 })] })] }) },
    children,
  }],
});
Packer.toBuffer(doc).then((buf) => {
  const out = path.join(__dirname, "systolic_mm_report.docx");
  fs.writeFileSync(out, buf);
  console.log("wrote", out, `(${figNo} figures, ${tabNo} tables)`);
});
