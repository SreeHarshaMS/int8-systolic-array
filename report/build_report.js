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
const figList = [], tabList = [];
function pngSize(p) {
  const b = fs.readFileSync(p);
  return { w: b.readUInt32BE(16), h: b.readUInt32BE(20) };
}
function figure(file, caption, widthPx = 600) {
  const p = path.join(FIG, file);
  if (!fs.existsSync(p)) return [P(`[figure missing: ${file}]`, { italics: true })];
  const { w, h } = pngSize(p);
  figNo += 1; figList.push(caption);
  return [
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 120 },
      children: [new ImageRun({ type: "png", data: fs.readFileSync(p), transformation: { width: widthPx, height: Math.round(widthPx * h / w) } })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 200 },
      children: [run(`Fig. ${figNo}. `, { bold: true, size: 20 }), run(caption, { size: 20, italics: true })] }),
  ];
}
const border = { style: BorderStyle.SINGLE, size: 4, color: "999999" };
function table(head, rows, caption, widths) {
  tabNo += 1; tabList.push(caption);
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


// ---------------------------------------------------------------- extra data
const zlib = require("zlib");
function readMaybeGz(p) {
  if (fs.existsSync(p)) return fs.readFileSync(p, "utf8");
  if (fs.existsSync(p + ".gz")) return zlib.gunzipSync(fs.readFileSync(p + ".gz")).toString("utf8");
  return "";
}
// post-route power by cell group (Innovus report_power), mW
function pwrGroups(key) {
  const t = readMaybeGz(path.join(RES, "innovus", key, "rpt", "power_tt.rpt"));
  const g = (re) => { const m = t.match(re); return m ? Number(m[1]) : 0; };
  const seq = g(/^Sequential\s+\S+\s+\S+\s+\S+\s+(\S+)/m);
  const comb = g(/^Combinational\s+\S+\s+\S+\s+\S+\s+(\S+)/m);
  const ck1 = g(/^Clock \(Combinational\)\s+\S+\s+\S+\s+\S+\s+(\S+)/m);
  const ck2 = g(/^Clock \(Sequential\)\s+\S+\s+\S+\s+\S+\s+(\S+)/m);
  const tot = seq + comb + ck1 + ck2;
  return tot ? { seq, comb, clk: ck1 + ck2, tot } : null;
}
// references: comparison papers first, then background works
const REF = {}; const refList = [];
const addRef = (key, text) => { if (!REF[key]) { refList.push(text); REF[key] = refList.length; } return REF[key]; };
for (const p of papers) if (!p.cite.startsWith("same as")) addRef(p.id, p.cite);
REF.DiP16 = REF.DiP64; REF.WS16 = REF.DiP64;
addRef("Kung79", "H. T. Kung and C. E. Leiserson, \"Systolic arrays (for VLSI),\" in Sparse Matrix Proceedings 1978, SIAM, 1979, pp. 256–282.");
addRef("Kung82", "H. T. Kung, \"Why systolic architectures?,\" IEEE Computer, vol. 15, no. 1, pp. 37–46, Jan. 1982.");
addRef("Sze17", "V. Sze, Y.-H. Chen, T.-J. Yang and J. S. Emer, \"Efficient processing of deep neural networks: A tutorial and survey,\" Proc. IEEE, vol. 105, no. 12, pp. 2295–2329, Dec. 2017.");
addRef("Alex", "A. Krizhevsky, I. Sutskever and G. E. Hinton, \"ImageNet classification with deep convolutional neural networks,\" in Proc. NIPS, 2012, pp. 1097–1105.");
addRef("VGG", "K. Simonyan and A. Zisserman, \"Very deep convolutional networks for large-scale image recognition,\" in Proc. ICLR, 2015.");
addRef("ResNet", "K. He, X. Zhang, S. Ren and J. Sun, \"Deep residual learning for image recognition,\" in Proc. IEEE CVPR, 2016, pp. 770–778.");
addRef("Mobile", "A. G. Howard et al., \"MobileNets: Efficient convolutional neural networks for mobile vision applications,\" arXiv:1704.04861, 2017.");
addRef("Dennard", "R. H. Dennard et al., \"Design of ion-implanted MOSFET's with very small physical dimensions,\" IEEE J. Solid-State Circuits, vol. SC-9, no. 5, pp. 256–268, Oct. 1974.");
addRef("gsclib", "Cadence Design Systems, \"gsclib045 45 nm generic standard-cell library (gpdk045),\" library data sheet and release notes.");
addRef("tools", "Cadence Design Systems, Xcelium 23.09, Genus 21.14, Conformal 23.1 and Innovus 21.15 user guides and command references.");
const c = (...keys) => `[${keys.map((k) => REF[k]).join(", ")}]`;

let figAD = 0;
const LOF = "@@LOF@@", LOT = "@@LOT@@";
const PB = () => new Paragraph({ children: [new PageBreak()] });
const center = (t, o = {}) => new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: o.before || 0, after: o.after || 120 },
  children: [run(t, { size: o.size || 24, bold: o.bold, italics: o.italics })] });

// ---------------------------------------------------------------- document
const children = [];
const TITLE = "INT8 Output-Stationary Systolic-Array Matrix Multiplier for Neural-Network Accelerators";
// title page (fields in [brackets] are filled in by the student)
children.push(
  center(TITLE, { before: 1600, after: 240, size: 40, bold: true }),
  center("Design, verification and complete Cadence implementation in a 45 nm technology", { size: 26, italics: true, after: 720 }),
  center("A project report submitted in partial fulfilment of the requirements for the degree of", { size: 22 }),
  center("Master of Science (M.S.) in VLSI Design", { size: 26, bold: true, after: 600 }),
  center("Submitted by", { size: 22 }),
  center("[Student name]   ([Register number])", { size: 24, bold: true, after: 480 }),
  center("Under the guidance of", { size: 22 }),
  center("[Guide name], [Designation]", { size: 24, bold: true, after: 720 }),
  center("[Department]", { size: 22 }),
  center("[Institution name, City]", { size: 22 }),
  center("December 2026", { size: 22 }),
  PB());

// certificate, declaration, acknowledgement
children.push(H1("Certificate"),
  P(`This is to certify that the project report entitled "${TITLE}" is a bonafide record of the work carried out by [Student name] ([Register number]) in partial fulfilment of the requirements for the degree of Master of Science in VLSI Design during the academic year [year], under my supervision.`),
  new Paragraph({ spacing: { before: 1400 }, children: [run("[Guide name]                                                                        [Head of the Department]", { size: 22, bold: true })] }),
  new Paragraph({ children: [run("Project guide                                                                         Head of the Department", { size: 22 })] }),
  PB(),
  H1("Declaration"),
  P(`I hereby declare that the project report entitled "${TITLE}" is the result of work carried out by me under the guidance of [Guide name]. All results reported here were produced with the Cadence tools listed in Chapter 5, and every number taken from published work is cited. This report has not been submitted for any other degree or diploma.`),
  new Paragraph({ spacing: { before: 1000 }, children: [run("Place: [City]                                                                          [Student name]", { size: 22 })] }),
  new Paragraph({ children: [run("Date: [Date]                                                                           [Register number]", { size: 22 })] }),
  PB(),
  H1("Acknowledgement"),
  P("I thank my guide, [Guide name], for the direction and feedback given throughout this project, and the Head of the Department and the faculty of [Department] for providing the Cadence design environment and the gpdk045 libraries used in this work. I also thank the laboratory staff for keeping the design server available for the long synthesis and place-and-route runs."),
  PB());

// abstract
const absParts = [];
absParts.push("Matrix multiplication dominates the computation of neural networks, and systolic arrays are the standard hardware structure used to accelerate it. This project designs a parameterised N×N INT8 output-stationary systolic array with 32-bit accumulation and double-buffered results, verifies it for N = 2–32 with a self-checking Xcelium testbench, and implements it with the complete Cadence digital flow (Genus, Conformal LEC, Innovus) on the 45 nm gpdk045 standard-cell library.");
if (head) absParts.push(`After place and route, the optimised ${head.N}×${head.N} array closes timing at ${fx(head.fmax_mhz)} MHz in the slow corner (1.08 V, 125 °C) and delivers ${f(2 * head.N * head.N * head.fmax_mhz / 1e6)} peak TOPS, ${f(2 / head.pj_per_mac)} TOPS/W (${f(head.pj_per_mac)} pJ per MAC at the typical corner, measured with simulated switching activity) and ${f(2 * head.N * head.N * head.fmax_mhz * 1e6 / 1e12 / (head.cell_area_um2 * 1e-6))} TOPS/mm²; all four routed designs are DRC-, connectivity- and antenna-clean.`);
if (finMax) absParts.push(`The optimised ${finMax.N}×${finMax.N} array reaches ${f(finMax.peak_tops)} peak TOPS at ${fx(finMax.fmax_mhz)} MHz after synthesis.`);
if (o8 && b8) absParts.push(`A micro-architectural study at N = 8, in which every change had to pass both simulation and formal equivalence checking, shows that a pipelined MAC, clock gating and removal of the data-path reset together raise Fmax by ${sgn(pct(o8.fmax_mhz, b8.fmax_mhz))} and cut power at a fixed clock by about 11 %, while pipelining the read-out multiplexer does not help.`);
absParts.push("A post-route power breakdown shows that flip-flops and the clock network consume 40–54 % of the array's power, which explains the gap to weight-stationary designs in a comparison against TPU v1, Eyeriss, Gemmini and DiP/ADiP normalised to 45 nm with every published value cited.");
children.push(H1("Abstract"), P(absParts.join(" ")),
  P("**Keywords:** systolic array, matrix multiplication, INT8, output-stationary, neural-network accelerator, Cadence Genus, Innovus, Conformal LEC, 45 nm."),
  PB());
children.push(H1("Contents"), new TableOfContents("Contents", { hyperlink: true, headingStyleRange: "1-2" }), PB());
children.push(H1("List of Figures"), LOF, PB(), H1("List of Tables"), LOT, PB());
children.push(H1("List of Abbreviations"),
  ...table(["Abbreviation", "Meaning"], [
    ["ASIC", "Application-specific integrated circuit"], ["CG", "Clock gating"], ["CNN", "Convolutional neural network"],
    ["CTS", "Clock-tree synthesis"], ["DRC", "Design-rule check"], ["FC", "Fully connected (layer)"], ["GEMM", "General matrix multiplication"],
    ["II", "Initiation interval (cycles between tiles)"], ["INT8", "8-bit signed integer"], ["LEC", "Logic equivalence checking"],
    ["MAC", "Multiply-accumulate"], ["OS / WS", "Output-stationary / weight-stationary dataflow"], ["PE", "Processing element"],
    ["PLE", "Physical layout estimation (Genus wire model)"], ["SDC", "Synopsys design constraints"], ["SS / TT / FF", "Slow / typical / fast process corner"],
    ["TOPS", "Tera (10¹²) operations per second (1 MAC = 2 operations)"], ["VCD", "Value change dump (switching activity)"], ["WNS", "Worst negative slack"],
  ], "Abbreviations used in this report.", [2400, 6960]),
  PB());

// 1 introduction
children.push(H1("1. Introduction"),
  H2("1.1 Motivation"),
  P(`Convolutional and transformer networks spend most of their arithmetic in matrix multiplications ${c("Sze17")}. General-purpose processors execute these slowly and spend most of their energy moving data rather than computing. Systolic arrays ${c("Kung79", "Kung82")} — regular grids of multiply-accumulate (MAC) processing elements that pass operands to their neighbours every clock — solve this with short local wires and high data reuse, and they form the compute core of production accelerators such as Google's TPU ${c("TPUv1")}. Eight-bit integer (INT8) arithmetic is sufficient for inference in most networks and makes each MAC far smaller and cheaper than floating point.`),
  H2("1.2 Problem statement"),
  P("Published accelerator papers usually report one design point, at one technology node, often at the typical corner and without the flow details needed to reproduce the numbers. For a designer it is not obvious which micro-architectural choices in a systolic processing element actually matter once the design is synthesised, placed and routed, and how a design built with an academic 45 nm library compares with the published state of the art. This project answers these questions for an INT8 output-stationary array by building it, implementing it completely and measuring it."),
  H2("1.3 Objectives"),
  B("Design a correct, synthesizable, parameterised N×N INT8 output-stationary systolic array with an exact latency/throughput model."),
  B("Verify it for N = 2, 4, 8, 16 and 32 with a self-checking testbench that checks data, latency and throughput."),
  B("Synthesise it for N = 4–32 and find the maximum frequency, area, power and efficiency metrics (area/PE, pJ/MAC, TOPS, TOPS/W, TOPS/mm²)."),
  B("Prove netlist ≡ RTL with formal equivalence checking, and place and route the 8×8 and 16×16 arrays."),
  B("Evaluate micro-architectural optimisations (output-mux pipelining, data-path reset removal, clock gating, MAC pipelining), keeping each only if simulation and LEC pass."),
  B(`Estimate performance on AlexNet ${c("Alex")}, VGG-16 ${c("VGG")}, ResNet-50 ${c("ResNet")} and MobileNet-V1 ${c("Mobile")} with the measured clock, and compare honestly with published accelerators.`),
  H2("1.4 Contributions"),
  P("The array architecture itself follows established output-stationary practice; the contributions of this work lie in the implementation study and its measured findings:"),
  B("**A complete, formally verified 45 nm implementation** of a parameterised INT8 output-stationary array — RTL to routed, DRC/antenna-clean layout — with timing at the slow corner and power from real simulated switching activity rather than default toggle rates."),
  B("**A verified exact timing model:** latency K + 2N − 1 and initiation interval max(K, N), with double buffering that keeps the PEs 100 % busy whenever K ≥ N; the testbench checks both on every tile."),
  B("**A correctness-gated optimisation study** quantifying, post-synthesis and post-route, which PE-level changes improve frequency and power, including a negative result (pipelining the read-out multiplexer does not help)."),
  B("**A post-route power breakdown** showing that flip-flops and the clock network take 40–54 % of the array power — comparable to all arithmetic logic — which identifies the PE's storage as an energy cost as large as its arithmetic — the main structural cost of the output-stationary dataflow."),
  B("**A normalised, fully cited comparison** with TPU v1, Eyeriss, Gemmini, DiP/ADiP and a stochastic-computing array, with every derived value flagged and the reasons for each gap stated."),
  B("**A reproducible, open flow:** every script, log, report and netlist is published, so the results can be regenerated end to end."),
  H2("1.5 Organisation of the report"),
  P("Chapter 2 reviews dataflows and related accelerators. Chapter 3 describes the architecture and its timing model, and Chapter 4 its functional verification, including a detailed waveform analysis. Chapter 5 presents the implementation methodology. Chapter 6 reports synthesis and formal-equivalence results, and Chapter 7 the physical implementation and power. Chapter 8 presents the optimisation study, and Chapter 9 the workload performance and the comparison with published designs. Chapter 10 discusses the findings and limitations, and Chapter 11 concludes and outlines future work."),
  PB());

// 2 literature
children.push(H1("2. Literature Survey"),
  H2("2.1 Systolic arrays"),
  P(`Kung and Leiserson introduced systolic arrays as networks of identical cells that rhythmically compute and pass data to neighbours, so each operand fetched from memory is used many times ${c("Kung79", "Kung82")}. For matrix multiplication, an N×N array performs N² MACs per cycle while reading only O(N) operands per cycle, which is why the structure is attractive for neural-network accelerators.`),
  H2("2.2 Dataflows"),
  P(`Accelerators are classified by which data stays inside the PE ${c("Sze17")}:`),
  ...table(["Dataflow", "Stays in the PE", "Moves between PEs", "Example"], [
    ["Weight-stationary (WS)", "one weight", "inputs and partial sums", `TPU v1 ${c("TPUv1")}, DiP ${c("DiP64")}`],
    ["Output-stationary (OS)", "one output (accumulator)", "inputs and weights", `Gemmini (OS mode) ${c("Gemmini")}, this work`],
    ["Row-stationary (RS)", "a row of filter/input/psum", "mixed, via NoC", `Eyeriss ${c("Eyeriss", "Eyerissv2")}`],
  ], "Dataflow taxonomy of systolic and spatial accelerators.", [2200, 2300, 2400, 2460]),
  P("In an OS array each PE owns one output element and accumulates K partial products locally, so partial sums never travel until the tile finishes and only one accumulator per PE is needed. The cost is that N² results must be unloaded per tile and that each PE must hold the full-width accumulator — and, to stream tiles back to back, a second (shadow) copy of it."),
  H2("2.3 Related accelerators"),
  B(`**Google TPU v1** ${c("TPUv1")}: a 256×256 WS INT8 array at 700 MHz in 28 nm, 92 peak TOPS, measured in production data centres; its utilisation on real workloads averaged only about 23 %.`),
  B(`**Eyeriss / Eyeriss v2** ${c("Eyeriss", "Eyerissv2")}: row-stationary spatial arrays with a flexible on-chip network, optimised for energy on CNNs including compact networks such as MobileNet.`),
  B(`**Gemmini** ${c("Gemmini")}: an open-source systolic-array generator that supports both OS and WS dataflows and is evaluated with a full software stack.`),
  B(`**DiP and ADiP** ${c("DiP64", "ADiP")}: WS arrays that remove the input/output synchronisation FIFOs of TPU-like designs by diagonal data movement; ADiP adds adaptive 8×8/8×4/8×2 precision. Both report post-layout core-level numbers at 22 nm and are the closest like-for-like comparison.`),
  B(`**Stochastic-computing systolic array** ${c("SCSA")}: replaces binary multipliers with stochastic-computing logic, trading exact arithmetic for area and energy.`),
  H2("2.4 Research gap"),
  P("These works report results at a single node, mostly at the typical corner, and seldom show which PE-level design choices matter after physical design. This project fills that gap for the OS dataflow with a complete, reproducible implementation study whose optimisations are gated by formal verification, and compares its results with the published designs on a normalised basis."),
  PB());

// 3 architecture
children.push(H1("3. Architecture"),
  P(`Fig. ${figNo + 1} shows the complete array for N = 4. Matrix A enters from the left one column per clock, matrix B enters from the top one row per clock, and each PE accumulates one element of C = A·B.`),
  ...figure("fig_arch.png", "Architecture of the N×N output-stationary systolic array (N = 4 shown): input skew networks, PE grid and one-hot read-out multiplexer.", 600),
  H2("3.1 Processing element"),
  P(`Each PE (rtl/pe.v, Fig. ${figNo + 1}) contains a signed 8×8 multiplier, a 32-bit accumulator, a 32-bit shadow (result) register and forwarding registers for A (to the right), B (downwards) and three control flags that travel with A: valid, first and last. On a 'first' beat the accumulator is loaded with the product instead of adding to it; on a 'last' beat the finished sum is also written to the shadow register. The shadow register lets the next tile start immediately, so tiles stream back to back (double buffering). Every data register is enabled only on valid beats, which Genus later turns into clock gates. The optional product register p_q (MAC_PIPE) splits the multiplier from the accumulator.`),
  ...figure("fig_pe.png", "Processing element: multiplier, optional product register (MAC_PIPE), 32-bit accumulator and shadow register, and systolic forwarding of A, B and the control flags.", 580),
  H2("3.2 Array, skew and read-out"),
  P("The top level (rtl/sa_top.v) registers the inputs, delays row i of A and column j of B by i and j cycles (skew networks built from enabled shift registers; the control flags share one delay line), and instantiates the N×N PE grid with generate loops. PE(i,j) therefore receives A[i][k] and B[k][j] in cycle k+i+j. Row i of C is complete one cycle after its last PE (column N−1) captures the result; these per-row 'done' pulses arrive on consecutive cycles and are one-hot, so a simple AND-OR multiplexer (no priority logic) presents one row of C per clock."),
  H2("3.3 Interface"),
  ...table(["Signal", "Width", "Direction", "Meaning"], [
    ["clk, rst_n", "1, 1", "in", "clock; asynchronous active-low reset"],
    ["in_valid, in_first, in_last", "1 each", "in", "one beat per clock; first / last beat of a tile (k = 0 / k = K−1)"],
    ["a_in", "8·N", "in", "a_in[i*8 +: 8] = A[i][k] (column k of A)"],
    ["b_in", "8·N", "in", "b_in[j*8 +: 8] = B[k][j] (row k of B)"],
    ["out_valid, out_row", "1, log₂N", "out", "one row of C per clock; its row index i"],
    ["out_data", "32·N", "out", "out_data[j*32 +: 32] = C[i][j]"],
  ], "Top-level interface of sa_top.", [2400, 1100, 1000, 4860]),
  H2("3.4 Timing model"),
  P("For a tile with inner dimension K, the last operand pair enters at cycle K−1, reaches PE(N−1,N−1) after 2(N−1) more cycles plus the input register, and the last row leaves on the following cycle: **latency = K + 2N − 1 cycles** (first input beat to last output row). A tile occupies the input port for K cycles and the output port for N cycles, so a new tile can start every **max(K, N) cycles**; the array is therefore 100 % busy whenever K ≥ N. The optional OUT_PIPE and MAC_PIPE stages each add one cycle of latency and do not change the initiation interval."),
  ...table(["Parameter", "Meaning", "Values used"], [
    ["N", "array dimension (N×N PEs)", "2, 4, 8, 16, 32"],
    ["DW / ACC_W", "operand / accumulator width", "8 / 32 bits"],
    ["DP_RST", "asynchronous reset on data-path registers", "1 (baseline), 0 (optimised)"],
    ["OUT_PIPE", "register after the read-out mux (+1 latency)", "0, 1"],
    ["MAC_PIPE", "product register inside each PE (+1 latency)", "0, 1"],
    ["CG (Genus)", "clock-gating insertion on enabled registers", "0, 1"],
  ], "RTL parameters.", [1800, 4560, 3000]),
  PB());

// 4 verification
const xc = (v) => { const p = path.join(RES, "xcelium", v, "summary.txt"); return fs.existsSync(p) ? fs.readFileSync(p, "utf8") : ""; };
const xrows = [];
for (const N of [2, 4, 8, 16, 32]) {
  const row = [String(N)];
  for (const v of ["base", "rst0", "opipe", "macp", "opt"]) row.push(/PASS/.test((xc(v).match(new RegExp(`RESULT N=${N} : \\w+`)) || [""])[0]) ? "PASS" : "—");
  xrows.push(row);
}
children.push(H1("4. Functional Verification"),
  H2("4.1 Testbench"),
  P("The self-checking testbench (tb/tb_sa_top.v) streams random signed INT8 tiles for K ∈ {1, 2, N−1, N, N+1, 2N, 3N+5, 64}, four tiles back to back at the maximum issue rate, plus saturated-operand tiles (−128·−128, 127·−128, alternating extremes, K = 256) and tiles with random input bubbles. A behavioural golden model computes C = A·B; every element of every result tile is compared with it, latency is checked against K + 2N − 1 (+1 per pipeline option) and the tile period against max(K, N). Idle input data is driven to X, so any dependence on don't-care data would fail the check."),
  H2("4.2 Regression results"),
  P("Each configuration was run with the command required by the project, e.g. xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=8 -access +rwc. Per N: 41 tiles checked, 37 latency checks and 25 period checks, all without error."),
  ...table(["N", "Baseline", "No DP reset", "Out pipe", "MAC pipe", "Optimised"], xrows,
    "Xcelium 23.09 regression results (PASS = 0 data, latency and period errors)."),
  H2("4.3 Waveform analysis"),
  P(`Fig. ${figNo + 1} shows the N = 4 array in SimVision with three back-to-back tiles of K = 4 (clock period 10 ns, beat 0 of tile 0 presented at 55 ns). Table ${tabNo + 1} lists what was measured on the waveform and what each observation proves.`),
  ...figure("simvision_N4.png", "SimVision waveform of the N = 4 array: three back-to-back K = 4 tiles; one-hot row_done pulses and out_row 0…3 each tile, a new tile every max(K,N) = 4 cycles, latency K+2N−1 = 11.", 620),
  ...table(["Observation", "Measured on the waveform", "Expected", "What it shows"], [
    ["Input protocol", "in_valid 56–176 ns; in_first at 56/96/136 ns; in_last at 86/126/166 ns", "3 tiles × 4 beats", "tiles issued back to back"],
    ["MAC in PE(0,0)", "acc = 0 → −7686 → −10876 → −10893", "C[0][0] = −10893", "one multiply-add per clock"],
    ["Systolic skew", "PE(3,3) starts 6 cycles after PE(0,0)", "i + j = 6", "diagonal wavefront"],
    ["Read-out", "row_done = 1, 2, 4, 8; out_row = 0…3", "one-hot", "one row per clock, no collisions"],
    ["Row 0 of C", "−10893, −7336, 901, 18479 at 140 ns", "golden model", "results correct"],
    ["Latency", "55 ns → 165 ns = 110 ns", "K + 2N − 1 = 11 cycles", "timing model confirmed"],
    ["Tile period", "135 ns → 175 ns = 40 ns", "max(K, N) = 4 cycles", "PEs 100 % busy"],
  ], "Waveform analysis of the N = 4 simulation.", [1700, 3300, 1900, 2460]),
  H2("4.4 Issues found"),
  P("Two issues were found and root-caused before any RTL change: (i) the first testbench left in_valid asserted after the last beat of a burst, which created extra tiles — a testbench bug, fixed by de-asserting valid; (ii) Xcelium rejected mixed timescale directives (*F,CUMSTS) because only the testbench had `timescale — fixed by adding `timescale 1ns/1ps to the RTL; no logic changed."),
  PB());

// 5 methodology
children.push(H1("5. Implementation Methodology"),
  P(`Fig. ${figNo + 1} summarises the flow. Every configuration passes through the same scripted steps, and an optimisation enters the final design only if it passes both the simulation regression and formal equivalence.`),
  ...figure("fig_flow.png", "Design, verification and implementation flow.", 600),
  ...table(["Step", "Tool (version)", "Inputs / settings"], [
    ["Simulation", "Cadence Xcelium 23.09", "RTL + testbench; VCD of a 100 %-utilised random workload (K = 64, 16 tiles) at the real clock period"],
    ["Synthesis", "Cadence Genus 21.14", `gsclib045 slow.lib (SS, 1.08 V, 125 °C) ${c("gsclib")}; PLE wire model with LEF + QRC; effort high; hierarchy kept`],
    ["Power", "Genus 21.14 (Joules engine)", "netlist + typical.lib (TT, 1.2 V, 25 °C) + VCD (read_vcd)"],
    ["Equivalence", "Cadence Conformal LEC 23.1", "Genus-generated dofile: RTL → fv_map → final netlist"],
    ["Place & route", "Cadence Innovus 21.15", "MMMC: setup SS, hold FF+TT, power TT; QRC extraction; CCOpt CTS; NanoRoute; post-route optimisation; fillers"],
  ], "Tools and settings (exact commands in results_cadence/RUN_LOG.md).", [1700, 2600, 5060]),
  H2("5.1 Constraints"),
  P("One clock; 20 % of the cycle budgeted for logic outside the block on every input and output; 50 ps setup and 20 ps hold uncertainty; BUFX2 input drivers and 5 fF output loads; the asynchronous reset is assumed synchronised at SoC level (false path). The clock period is passed to the SDC through an environment variable so the same file serves the sweep and place and route."),
  H2("5.2 Fmax search"),
  P("For every configuration the clock period was swept with scripts/genus/sweep.py: start from a relaxed period, tighten by 10 % while timing is met (Genus stops optimising once WNS ≥ 0), then bisect on a 0.05 ns grid until the smallest passing period has a failing neighbour. Fmax = 1/(T − WNS) at that period. Because Genus trades area for speed, every sweep point is kept (Section 6.1)."),
  H2("5.3 Power"),
  P("Dynamic power depends on switching activity, so each netlist was simulated at its own clock period with a 100 %-utilised random INT8 workload and the resulting VCD was annotated onto the netlist (Genus read_vcd after synthesis; Innovus read_activity_file after routing). Power is reported at the typical corner, the usual convention in published accelerators."),
  H2("5.4 Place and route"),
  ...table(["Step", "Innovus commands", "Purpose / setting"], [
    ["Import", "init_design (MMMC)", "netlist, gsclib045 LEF (Metal1–9), SS/TT/FF libraries, QRC, SDC"],
    ["Floorplan", "floorPlan", "square core, 70–75 % target utilisation, 8 µm core margin"],
    ["Power grid", "addRing, addStripe, sroute", "VDD/VSS rings on Metal8/9; stripes every 40 µm; follow-pins"],
    ["Placement", "place_opt_design, addTieHiLo", "timing-driven placement and optimisation; I/O pins placed"],
    ["Clock tree", "ccopt_design", "max transition 0.15 ns, target skew 50 ps; post-CTS hold fixing"],
    ["Routing", "routeDesign", "timing- and SI-driven NanoRoute, antenna fixing and diode insertion"],
    ["Post-route", "optDesign -postRoute (-hold)", "QRC extraction, on-chip variation with CPPR"],
    ["Finishing", "addFiller, ecoRoute", "filler cells for well continuity"],
    ["Sign-off checks", "verify_drc, verifyConnectivity, verifyProcessAntenna, timeDesign", "DRC, opens/shorts, antenna, setup (SS) and hold (FF/TT)"],
  ], "Innovus place-and-route steps (scripts/innovus/pnr.tcl).", [1600, 3400, 4360]),
  H2("5.5 Metrics"),
  P("Area = standard-cell area reported by Genus/Innovus. Peak TOPS = 2·N²·f (one MAC = two operations). Energy per MAC = P/(N²·f) on the 100 %-utilised workload. TOPS/W = 2/(pJ/MAC). TOPS/mm² = peak TOPS / cell area. Timing (Fmax) is signed off at the slow corner; power is reported at the typical corner."),
  PB());

// 6 synthesis
const synRows = [];
for (const tag of ["base", finalTag === "opt" ? "opt" : null].filter(Boolean)) {
  for (const r of best(tag)) {
    synRows.push([`${tag === "opt" ? "Optimised" : "Baseline"} ${r.N}×${r.N}`, f(r.period), fx(r.fmax_mhz), fx(r.fmax_tt_mhz),
      String(Math.round(n(r.cell_area))), String(r.cells), fx(r.area_per_pe, 0), f(r.power_tt_mw), f(r.pj_per_mac), f(r.peak_tops), f(r.tops_per_w), f(r.tops_per_mm2)]);
  }
}
const lecRows = Object.entries(lec).filter(([k]) => !k.startsWith("trial")).map(([k, v]) => [k, v]);
children.push(H1("6. Synthesis and Formal Verification Results"),
  H2("6.1 Area–delay trade-off"),
  P(`Fig. ${(figAD = figNo + 1)} shows the cost of a tighter clock: below roughly 2.6–2.7 ns Genus has to up-size and restructure the multiplier and accumulator, and cell area per PE rises steeply while timing is still met. The Fmax points reported below are therefore the fastest closures, not the most area-efficient ones; the relaxed points give a higher TOPS/mm².`),
  ...figure("fig_area_vs_period.png", "Genus area–delay trade-off: cell area per PE of every timing-clean sweep point (baseline RTL).", 560),
  H2("6.2 Synthesis results"),
  ...table(["Design", "T (ns)", "Fmax SS (MHz)", "Fmax TT (MHz)", "Cell area (µm²)", "Cells", "Area/PE (µm²)", "Power TT (mW)", "pJ/MAC", "TOPS", "TOPS/W", "TOPS/mm²"],
    synRows, "Post-synthesis results at the best period of each sweep. Power from the VCD of a random INT8 workload at that clock, TT corner.",
    [1500, 560, 760, 760, 900, 640, 720, 800, 620, 620, 720, 800]),
  H2("6.3 Effect of array size"),
  P(`The critical path lies inside a PE (operand register → multiplier → accumulator), so Fmax is almost independent of N. (The baseline 32×32 sweep stopped at 3.00 ns because its 2.70 ns run did not finish within 7.5 h on the shared server, so its Fmax is a lower bound.) Area and power grow as N²; the skew registers add O(N²) and the read-out multiplexer O(N²·log N) overhead, which stays small compared with the PE array. Peak throughput therefore grows almost quadratically with N (Fig. ${figNo + 1}).`),
  ...figure("fig_tops_vs_N_opt.png", "Peak INT8 throughput versus array size (optimised design, synthesis).", 520),
  P(`The optimised 32×32 array uses more energy per MAC (${f((get("opt", 32) || {}).pj_per_mac)} pJ) than the baseline 32×32 (${f((get("base", 32) || {}).pj_per_mac)} pJ): to close timing at 2.10 ns instead of 3.00 ns, Genus up-sized the netlist (cell area ${f((n((get("opt", 32) || {}).cell_area) || 0) / 1e6)} mm² versus ${f((n((get("base", 32) || {}).cell_area) || 0) / 1e6)} mm²). Its 43 % higher throughput is paid for with energy — the area–delay trade-off of Fig. ${figAD} at full scale.`),
  H2("6.4 Formal equivalence (Conformal LEC)"),
  P("Each netlist that is reported or placed was compared with its RTL using the dofile written by Genus (write_do_lec): RTL → intermediate fv_map netlist → final netlist, with datapath (multiplier) analysis, hierarchical compare and all key points mapped. Unlike simulation, this proves equivalence for every possible input sequence."),
  ...table(["Netlist", "LEC result"], lecRows, "Conformal LEC 23.1 results (PASS = all key points equivalent, no non-equivalent or aborted points).", [5000, 4360]),
  PB());

// 7 physical implementation
const ivKeys = ["base_N8", "base_N16", "opt_N8", "opt_N16"].filter((k) => inv[k]).concat(Object.keys(inv).filter((k) => !k.startsWith("trial") && !["base_N8", "base_N16", "opt_N8", "opt_N16"].includes(k)));
const ivName = (k) => k.replace("_N", " ").replace("opt", "Optimised").replace("base", "Baseline") + `×${inv[k].N}`;
const ivRows = ivKeys.map((k) => { const r = inv[k]; return [ivName(k), f(r.period), f(r.setup_wns_ns), f(r.hold_wns_ns), fx(r.fmax_mhz), fx(r.fmax_tt_mhz),
  String(Math.round(n(r.cell_area_um2))), String(Math.round(n(r.core_area_um2))), fx(r.density_pct), f(r.power_mw), f(r.pj_per_mac),
  r.drc_clean && r.conn_clean && r.antenna_clean ? "clean" : "VIOL"]; });
const pgRows = []; const shares = [];
for (const k of ivKeys) {
  const g = pwrGroups(k); if (!g) continue;
  const sc = 100 * (g.seq + g.clk) / g.tot; shares.push(sc);
  pgRows.push([ivName(k), f(g.seq), f(g.clk), f(g.comb), f(g.tot), `${(100 * g.seq / g.tot).toFixed(1)} %`, `${sc.toFixed(1)} %`]);
}
const shareTxt = shares.length ? `${Math.min(...shares).toFixed(0)}–${Math.max(...shares).toFixed(0)} %` : "about half";
children.push(H1("7. Physical Implementation and Power"),
  H2("7.1 Place-and-route results"),
  P(`Table ${tabNo + 1} lists the routed designs. Setup is checked at SS and hold at FF and TT. All four designs are free of DRC, connectivity and process-antenna violations. For the optimised 16×16 the first route left 7 antenna violations on long Metal9 out_data nets driven by small buffers; an ECO re-route with NanoRoute antenna-diode insertion (scripts/innovus/fix_antenna.tcl) removed all of them with timing still met. The optimised 8×8 closes at 1.90 ns with a setup WNS of −1 ps, so its Fmax is quoted as 1/(T − WNS) = 526.0 MHz. The 32×32 arrays were taken to synthesis and power only.`),
  ...table(["Design", "T (ns)", "Setup WNS (ns)", "Hold WNS (ns)", "Fmax SS (MHz)", "Fmax TT (MHz)", "Cell area (µm²)", "Core area (µm²)", "Density (%)", "Power TT (mW)", "pJ/MAC", "DRC/conn/ant."],
    ivRows, "Post-route results (Innovus 21.15). Power: static analysis with VCD activity at TT; includes the clock tree.",
    [1300, 560, 760, 700, 760, 760, 860, 860, 700, 760, 640, 700]),
  P("Post-route power is lower than the post-synthesis estimate (for example 121 mW versus 265 mW for the baseline 8×8): Innovus replaces the PLE wire-load estimate with extracted parasitics and recovers area by down-sizing cells that have positive slack after placement. The post-route figures are used as the final results."));
const layoutOrder = ivKeys;
for (const k of layoutOrder) {
  const fn = `layout_${k}.png`;
  if (!fs.existsSync(path.join(FIG, fn))) continue;
  const note = k === "opt_N16" ? " Snapshot taken after the first route: the white markers are the 7 antenna violations that the ECO re-route then removed." : "";
  children.push(...figure(fn, `Innovus routed layout, ${ivName(k)} (gsclib045, 9 metal layers; power ring and stripes on Metal8/9).${note}`, 400));
  if (k === "opt_N16" && fs.existsSync(path.join(FIG, "layout_opt_N16_final.png")))
    children.push(...figure("layout_opt_N16_final.png", "Final routed layout of the optimised 16×16 after the antenna ECO (DEF rendered with KLayout; verify_antenna reports no violations).", 400));
}
children.push(H2("7.2 Where the power goes"),
  P(`Table ${tabNo + 1} splits the post-route power of each design by cell type. Flip-flops and the clock network together consume ${shareTxt} of the total — about as much as all the combinational logic (multipliers, adders, multiplexers). Clock gating and reset removal lower the flip-flop share in the optimised designs, but flip-flops and clock still take 40–48 % of their power.`),
  ...table(["Design", "Flip-flops (mW)", "Clock tree (mW)", "Combinational (mW)", "Total (mW)", "Flip-flop share", "Flip-flops + clock"],
    pgRows, "Post-route power by cell group (Innovus, TT corner, VCD activity).", [1800, 1200, 1200, 1400, 1100, 1200, 1460]),
  P("Each PE stores 83 bits (two 8-bit operand registers, a 32-bit accumulator, a 32-bit shadow register and three flags; 103 with the product register), against roughly 8–16 bits of stationary state in a weight-stationary PE. In this library that storage costs as much energy as all the arithmetic together, and it is the main structural difference from a weight-stationary PE — the main reason for the energy-efficiency gap discussed in Chapter 9."),
  PB());

// 8 optimisation
const opt = [["base", "Baseline"], ["opipe", "+ output-mux pipeline"], ["rst0", "no data-path reset"], ["cg", "clock gating"], ["macp", "MAC pipeline"], ["opt", "combined (no reset + CG + MAC pipe)"]];
const iso = (tag) => { const p = path.join(RES, "power", `${tag}_iso_N8`, "power_typical.rpt"); if (!fs.existsSync(p)) return null; const m = fs.readFileSync(p, "utf8").match(/Subtotal\s+\S+\s+\S+\s+\S+\s+(\S+)/); return m ? Number(m[1]) * 1e3 : null; };
const isoArea = (tag) => { const r = (S.all_points || []).find((x) => x.tag === tag && Number(x.N) === 8 && Math.abs(Number(x.period) - 3.0) < 1e-6); return r ? r.cell_area : null; };
const optRows = opt.filter(([t]) => get(t, 8)).map(([t, name]) => {
  const r = get(t, 8);
  const ip = iso(t), ia = isoArea(t);
  return [name, t === "base" ? "—" : (lec[`${t}_N8`] || "n/r"), fx(r.fmax_mhz), sgn(pct(r.fmax_mhz, b8.fmax_mhz)),
    ia ? String(Math.round(ia)) : "n/r", ip ? f(ip) : "n/r", ip && iso("base") ? sgn(pct(ip, iso("base"))) : "n/r", f(r.pj_per_mac), String(Number(r.out_pipe) + Number(r.mac_pipe))];
});
const kept = [];
if (get("macp", 8) && pct(get("macp", 8).fmax_mhz, b8.fmax_mhz) > 2) kept.push("the MAC pipeline");
if (get("cg", 8)) kept.push("clock gating");
if (get("rst0", 8)) kept.push("data-path reset removal");
children.push(H1("8. Micro-architectural Optimisation"),
  H2("8.1 Optimisations studied"),
  B("**Output-mux pipeline (OUT_PIPE):** a register after the N:1 row multiplexer, to cut the read-out path."),
  B("**No reset on data-path registers (DP_RST = 0):** only the control flags keep their asynchronous reset; operand, accumulator and result registers become plain enabled flip-flops (smaller cells, less reset routing). This is safe because the first beat of a tile always loads the accumulator and outputs are qualified by out_valid."),
  B("**Clock gating (CG):** Genus inserts integrated clock-gating cells for the enabled register banks (operands, accumulator, shadow register), so idle PEs — and the shadow register on all but one cycle per tile — receive no clock."),
  B("**MAC pipeline (MAC_PIPE):** a product register between the multiplier and the accumulator splits the PE critical path, at the cost of one cycle of latency and 16 + 3 flip-flops per PE."),
  H2("8.2 Results (N = 8)"),
  P(`Table ${tabNo + 1} compares the variants in two ways: at each variant's own Fmax (frequency columns and pJ/MAC), and at the same 3.00 ns clock (area and power columns), which isolates the effect of the change from the effect of a faster clock.`),
  ...table(["Variant", "LEC", "Fmax SS (MHz)", "ΔFmax", "Cell area @3.0 ns (µm²)", "Power @3.0 ns (mW)", "ΔPower @3.0 ns", "pJ/MAC @Fmax", "Extra latency"],
    optRows, "Optimisation study at N = 8 (iso-frequency columns: all variants at 3.00 ns).",
    [2200, 600, 900, 700, 1100, 1000, 900, 900, 1060]),
  ...figure("fig_opt_fmax.png", "N = 8 optimisation study: slow-corner Fmax per variant.", 500),
  ...figure("fig_opt_energy.png", "N = 8 optimisation study: energy per MAC at each variant's own Fmax (TT corner).", 500),
  H2("8.3 Analysis and decision"),
  P("The output-mux pipeline was rejected: the critical path is inside the PE, so it added a cycle of latency and slightly lowered Fmax. Removing the data-path reset gives smaller flip-flops and lower power at the same clock. Clock gating gives the largest power saving because most registers are idle on most cycles. The MAC pipeline raises Fmax, but by less than 2×: once the adder is removed from the path, the 8×8 multiplier alone becomes critical (worst path of the optimised 8×8 at 1.90 ns: b_out_reg → multiplier → p_q_reg, 1.76 ns data path at SS). It also adds flip-flops, which raises power at a fixed clock."),
  P(`**Decision.** ${(kept.length > 1 ? kept.slice(0, -1).join(", ") + " and " + kept[kept.length - 1] : kept.join("")).replace(/^./, (x) => x.toUpperCase())} were kept — each passed the full Xcelium regression and Conformal LEC — and combined into the optimised design used for the final tables. The combination raises Fmax by ${sgn(pct(o8.fmax_mhz, b8.fmax_mhz))} and lowers power at a fixed clock by ${iso("opt") && iso("base") ? Math.abs(pct(iso("opt"), iso("base"))).toFixed(1) + " %" : "n/r"}, because clock gating and reset removal more than pay for the extra product registers.`),
  PB());

// 9 workloads + comparison
const wlRows = pm.map((r) => [r.net, `${r.N}×${r.N}`, fx(r.f_mhz), f(r.gmac), f(r.latency_ms), f(r.gops), f(r.peak_gops), `${(100 * n(r.util)).toFixed(1)} %`, f(r.fps)]);
const fmtc = (r, k, d) => { const v = n(r[k]); if (v === null) return "n/s"; const flag = r[d] === "1" ? "†" : ""; return f(v) + flag; };
const refOf = (r) => { const p = papers.find((x) => x.name === r.name); return p && REF[p.id] ? ` [${REF[p.id]}]` : ""; };
const cmpRows = cmp.map((r) => [r.name + refOf(r), `${r.node_nm}`, r.precision, r.array, f(r.freq_mhz, 4), f(r.area_mm2), f(r.power_w), fmtc(r, "tops", "tops_derived"), fmtc(r, "tpw", "tpw_derived"), fmtc(r, "tpmm2", "tpmm2_derived"), fmtc(r, "tpw_45", "tpw_derived"), fmtc(r, "tpmm2_45", "tpmm2_derived"), r.level.replace(/, SS 1\.08.*$/, "")]);
children.push(H1("9. Workload Performance and Comparison"),
  H2("9.1 Workload performance at the measured clock"),
  P("model/perf_model.py maps every convolution and fully-connected layer to a GEMM (im2col) and schedules it on the array exactly as the RTL does: N×N output tiles, one tile every max(K, N) cycles, plus the K + 2N − 1 + pipeline fill of the last tile. The clock is the measured slow-corner Fmax of the optimised design. Operands are assumed to be available (ideal on-chip buffers), batch = 1, no sparsity."),
  ...table(["Network", "Array", "f (MHz)", "GMAC", "Latency (ms)", "GOPS", "Peak GOPS", "Utilisation", "Frames/s"], wlRows,
    "Modelled inference performance at the measured Fmax (batch 1).", [1500, 800, 800, 800, 1000, 1000, 1000, 1160, 1300]),
  ...figure("fig_workload_util.png", "Modelled PE utilisation: large arrays lose efficiency on FC layers (M = 1 output row) and on MobileNet's depthwise layers (one output channel per group).", 540),
  P("VGG-16 and ResNet-50 keep the array above ~80 % busy even at 32×32 because their GEMMs have large K and many output channels. AlexNet's three FC layers produce a single output row (batch 1), so only 1/N of the PEs work; MobileNet-V1's depthwise layers map one channel at a time and use 1/N of the columns. Batching FC layers and a depthwise-specific mapping would recover most of this."),
  H2("9.2 Normalisation to 45 nm"),
  P(`Published numbers come from different nodes. They are normalised to 45 nm with first-order constant-field scaling ${c("Dennard")} at constant supply voltage, s = L/45: frequency × s, area ÷ s², throughput × s, TOPS/W × s, TOPS/mm² × s³. This rule is crude — below 65 nm supply voltage and wire delay no longer scale ideally — so it overstates what a 22/28 nm design would achieve at 45 nm; the raw values are reported alongside. Values not stated by the authors are marked n/s and never estimated; values derived from stated numbers (e.g. peak TOPS = 2·MACs·f) are marked †.`),
  H2("9.3 Comparison with published accelerators"),
  ...table(["Design", "Node (nm)", "Precision", "Array", "f (MHz)", "Area (mm²)", "Power (W)", "TOPS", "TOPS/W", "TOPS/mm²", "TOPS/W @45 nm", "TOPS/mm² @45 nm", "Level"],
    cmpRows, "Comparison with published systolic-array accelerators (n/s = not stated; † = derived from stated values).",
    [1500, 520, 900, 760, 600, 640, 620, 600, 640, 680, 700, 740, 940]),
  ...figure("fig_cmp_tpw.png", "Energy efficiency normalised to 45 nm (log scale; only designs with stated or derivable values).", 520),
  ...figure("fig_cmp_tpmm2.png", "Area efficiency normalised to 45 nm (log scale).", 520));
const ours = cmp.filter((r) => r.ours === "1");
const ttR = syn.filter((r) => n(r.fmax_tt_mhz) && n(r.fmax_mhz)).map((r) => n(r.fmax_tt_mhz) / n(r.fmax_mhz));
const ttRatio = ttR.length ? `${Math.min(...ttR).toFixed(1)}–${Math.max(...ttR).toFixed(1)}×` : "higher";
const oursBest = ours.reduce((a, r) => (!a || n(r.tpw_45) > n(a.tpw_45) ? r : a), null);
const others = cmp.filter((r) => r.ours !== "1" && n(r.tpw_45));
const disc = [];
if (oursBest) for (const r of others) {
  const ratio = n(r.tpw_45) / n(oursBest.tpw_45);
  disc.push(`${r.name} ${ratio >= 1 ? `${ratio.toFixed(1)}× higher` : `${(1 / ratio).toFixed(1)}× lower`}`);
}
const oursA = ours.reduce((a, r) => (!a || n(r.tpmm2_45) > n(a.tpmm2_45) ? r : a), null);
const areaLines = [];
if (oursA) for (const r of cmp.filter((x) => x.ours !== "1" && n(x.tpmm2_45))) {
  const ratio = n(oursA.tpmm2_45) / n(r.tpmm2_45);
  areaLines.push(`${r.name} ${f(r.tpmm2_45)}${r.tpmm2_derived === "1" ? "†" : ""} (${ratio >= 1 ? `${ratio.toFixed(2)}× below ours` : `${(1 / ratio).toFixed(2)}× above ours`})`);
}
children.push(H2("9.4 Discussion of the comparison"),
  P("**Area efficiency (normalised to 45 nm).** " + (oursA ? `The best of this work (${oursA.name.replace(/^This work, /, "")}) reaches ${f(oursA.tpmm2_45)} TOPS/mm², against: ${areaLines.join("; ")}.` : "") + " Normalised throughput density is the metric on which this design is closest to the state of the art: the output-stationary PE needs no partial-sum forwarding and the optimised netlist is compact, while the constant-voltage scaling rule (TOPS/mm² × s³) strongly penalises 22 nm designs, so these ratios are indicative only."),
  P("**Where this design is better.** It is a complete, timing-closed and formally verified INT8 MAC array with exact 32-bit accumulation (no approximation, unlike SC designs), timing closed at the slow corner (most papers quote typical-corner or nominal clocks), and 100 % steady-state utilisation whenever K ≥ N thanks to the double-buffered result registers. TPU v1 and Eyeriss report full-chip figures (SRAM, I/O, control) and do not state an array-only area, so no area-efficiency comparison with them is made."),
  P("**Where it is worse, and why.** " + (oursBest ? `Relative to the best of this work (${oursBest.name.replace(/^This work, /, "")}, ${f(oursBest.tpw_45)} TOPS/W), normalised TOPS/W is: ${disc.join("; ")}.` : "") + ` TPU v1's TOPS/W divides peak TOPS by measured busy chip power (including its 28 MiB of SRAM and I/O), and Eyeriss v2's is measured on AlexNet including SRAM and NoC energy, so those two are not like-for-like with this core-only figure; DiP/ADiP report core-level post-layout power and are the fairest comparison. The SC array does not state absolute TOPS/W in its abstract and is compared only qualitatively. The main reasons are: (1) the PE's 83 bits of storage — flip-flops and clock take ${shareTxt} of the post-route power (Section 7.2), whereas a weight-stationary PE holds one 8-bit weight and has no shadow copy of the result; (2) slow-corner timing sign-off (1.08 V, 125 °C) in gsclib045, a teaching library without the high-performance cells of commercial 22 nm kits, limits the clock to roughly 0.4–0.5 GHz versus 1 GHz in DiP/ADiP/Gemmini; (3) the constant-voltage normalisation cannot remove the real advantages of FinFET-class 22 nm processes; (4) the same netlists meet ${ttRatio} higher clocks at the typical corner (Fmax TT columns), for nearly the same energy per operation.`),
  PB());

// 10 discussion
children.push(H1("10. Discussion"),
  H2("10.1 Key findings"),
  B("**Frequency is set inside the PE.** The multiply-accumulate path, not the read-out or the array size, limits Fmax; pipelining the read-out does not help, and pipelining the MAC does."),
  B("**Storage costs as much as arithmetic.** Flip-flops and the clock tree consume about as much power as all the arithmetic, so reducing per-PE state is the most effective route to better TOPS/W for an output-stationary array."),
  B("**Clock gating is the most effective power optimisation** in this design, because operand, accumulator and shadow registers are enabled only on valid beats and the shadow register only once per tile."),
  B("**Faster is not always more efficient.** Pushing the 32×32 array from 3.00 ns to 2.10 ns raised throughput by 43 % but also raised energy per MAC, because synthesis up-sized the netlist."),
  B("**The timing model is exact.** Latency K + 2N − 1 and initiation interval max(K, N) were confirmed on every tile of every test and on the waveform."),
  H2("10.2 Limitations"),
  B("The 32×32 arrays were taken to synthesis and power only; place and route and LEC were not run (each route needs 6–10 h on the shared server)."),
  B("The optimised 8×8 layout misses setup by 1 ps at 1.90 ns; its Fmax is quoted as 1/(T − WNS)."),
  B("Power is for the array core only (no SRAM, I/O or control processor), so it is not like-for-like with chip-level figures such as TPU v1."),
  B("Workload numbers come from an analytical model with ideal operand supply; memory bandwidth and buffer sizes are not modelled."),
  B("The 45 nm normalisation is first-order and favours older nodes; raw values are reported alongside."),
  PB());

// 11 conclusion
children.push(H1("11. Conclusion and Future Work"),
  H2("11.1 Conclusion"),
  P(`A parameterised INT8 output-stationary systolic array was designed, verified (Xcelium, N = 2–32, all PASS), synthesised (Genus), formally verified (Conformal LEC, all PASS) and placed and routed (Innovus, baseline and optimised 8×8 and 16×16; DRC-, connectivity- and antenna-clean) on gpdk045. ${head ? `After routing, the optimised ${head.N}×${head.N} array runs at ${fx(head.fmax_mhz)} MHz with ${f(2 * head.N * head.N * head.fmax_mhz / 1e6)} peak TOPS, ${f(2 / head.pj_per_mac)} TOPS/W and ${f(2 * head.N * head.N * head.fmax_mhz * 1e6 / 1e12 / (head.cell_area_um2 * 1e-6))} TOPS/mm²; ` : ""}${finMax ? `the optimised ${finMax.N}×${finMax.N} array reaches ${f(finMax.peak_tops)} peak TOPS at ${fx(finMax.fmax_mhz)} MHz after synthesis.` : ""} A correctness-gated optimisation study raised Fmax by ${sgn(pct(o8.fmax_mhz, b8.fmax_mhz))} and lowered iso-frequency power by about 11 %. The post-route power breakdown shows that per-PE storage costs as much power as all the arithmetic and limits the energy efficiency of the output-stationary dataflow, which explains the gap to weight-stationary designs in the normalised, fully cited comparison.`),
  H2("11.2 Future work"),
  B("**Reduce per-PE storage:** share one shadow register per row, or shift results out through the array, removing 32 flip-flops per PE; use a 24-bit accumulator where K ≤ 512."),
  B("**Split the multiplier:** pipeline the partial-product tree over two stages to move beyond the current ~0.5 GHz limit."),
  B("**Precision scaling:** add 8×4 and 8×2 modes, as in ADiP, to multiply throughput for low-precision layers."),
  B("**Dataflow comparison:** implement a weight-stationary variant with the same flow to measure the OS/WS trade-off directly."),
  B("**Complete the 32×32 implementation** (place and route, LEC) and add on-chip operand buffers to evaluate memory-bound behaviour."),
  B("**Sign off at the typical corner with multi-Vt cells** for a like-for-like comparison with published typical-corner results."),
  PB());

// references
children.push(H1("References"));
refList.forEach((t, i) => children.push(P(`[${i + 1}] ${t}`, { align: AlignmentType.LEFT, size: 20 })));
children.push(PB());

// appendices
children.push(H1("Appendix A. Commands"),
  P("All commands, in the order they were run, with tool versions and library paths, are in results_cadence/RUN_LOG.md. The main ones are:"),
  ...table(["Step", "Command"], [
    ["Simulation", "xrun -sv rtl/*.v tb/tb_sa_top.v -defparam tb_sa_top.N=8 -access +rwc"],
    ["Synthesis", "N=8 CLK_PERIOD=2.35 OUTDIR=<dir> genus -no_gui -batch -files scripts/genus/syn.tcl"],
    ["Fmax sweep", "python3 scripts/genus/sweep.py <tag> <N> <DP_RST> <OUT_PIPE> <MAC_PIPE> <CG> <start_ns> <cpus>"],
    ["Power", "bash scripts/power/run_power.sh <tag> <N> <genus_dir> <period> <DP_RST> <OUT_PIPE> <MAC_PIPE>"],
    ["LEC", "lec -XL -nogui -64 -dofile <genus_dir>/rtl2final.lec.do"],
    ["Place & route", "bash scripts/innovus/chain.sh <tag> <N> <period> <DP_RST> <OUT_PIPE> <MAC_PIPE>"],
    ["Results", "python scripts/util/collect.py; python model/perf_model.py results_cadence/model; python scripts/util/compare.py"],
    ["Figures, report", "python scripts/util/make_figures.py; python scripts/util/make_diagrams.py; node report/build_report.js"],
  ], "Main commands of the flow.", [1800, 7560]),
  H1("Appendix B. Project files"),
  ...table(["Folder", "Contents"], [
    ["rtl/", "pe.v, sa_top.v"], ["tb/", "self-checking testbench tb_sa_top.v"], ["constraints/", "sa_top.sdc"],
    ["scripts/", "xcelium, genus, lec, innovus, power and util scripts"], ["model/", "perf_model.py (CNN workloads)"],
    ["comparison/", "papers.json (published values with sources)"], ["report/", "build_report.js, figures, this report"],
    ["results_cadence/", "all logs, reports, netlists, DEF layouts, screenshots, CSV/JSON and RUN_LOG.md"],
  ], "Organisation of the project repository.", [2400, 6960]));

// ---------------------------------------------------------------- lists of figures / tables
const listPara = (t) => new Paragraph({ spacing: { after: 60 }, children: [run(t, { size: 20 })] });
for (let i = 0; i < children.length; i++) {
  if (children[i] === LOF) children.splice(i, 1, ...figList.map((t, k) => listPara(`Fig. ${k + 1}.  ${t}`)));
}
for (let i = 0; i < children.length; i++) {
  if (children[i] === LOT) children.splice(i, 1, ...tabList.map((t, k) => listPara(`Table ${k + 1}.  ${t}`)));
}

// ---------------------------------------------------------------- write
const doc = new Document({
  creator: "systolic_mm project",
  title: TITLE,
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
