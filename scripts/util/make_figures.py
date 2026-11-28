#!/usr/bin/env python3
"""
make_figures.py -- report figures from results_cadence/ (matplotlib, PNG)

  python scripts/util/make_figures.py [results_cadence] [report/figures]

Palette: validated categorical slots 1-3 (blue, orange, aqua) of the
reference data-viz palette; text in neutral ink; one y-axis per chart.
"""
import csv, json, os, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

R = sys.argv[1] if len(sys.argv) > 1 else "results_cadence"
F = sys.argv[2] if len(sys.argv) > 2 else "report/figures"
os.makedirs(F, exist_ok=True)

C1, C2, C3 = "#2a78d6", "#eb6834", "#1baf7a"
INK, INK2, GRID = "#0b0b0b", "#52514e", "#e4e3df"
plt.rcParams.update({
    "font.family": "DejaVu Sans", "font.size": 9, "axes.edgecolor": INK2,
    "axes.labelcolor": INK, "xtick.color": INK2, "ytick.color": INK2,
    "axes.spines.top": False, "axes.spines.right": False,
    "axes.grid": True, "grid.color": GRID, "grid.linewidth": 0.6,
    "axes.titleweight": "bold", "axes.titlesize": 10, "figure.dpi": 200,
    "legend.frameon": False,
})


def rcsv(p):
    if not os.path.exists(p):
        return []
    return list(csv.DictReader(open(p)))


def fl(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


def save(fig, name):
    fig.tight_layout()
    fig.savefig(os.path.join(F, name), bbox_inches="tight")
    plt.close(fig)
    print("wrote", name)


# 1. area vs clock period trade-off (Genus sweep points, baseline)
pts = rcsv(f"{R}/genus/all_sweep_points.csv")
if pts:
    fig, ax = plt.subplots(figsize=(6.2, 3.4))
    for N, c in zip(("4", "8", "16"), (C1, C2, C3)):
        p = sorted([(fl(r["period"]), fl(r["cell_area"]) / int(N) ** 2) for r in pts
                    if r["tag"] == "base" and r["N"] == N and fl(r["wns_ps"]) is not None
                    and fl(r["wns_ps"]) >= 0 and fl(r["cell_area"])])
        if p:
            ax.plot([a for a, _ in p], [b for _, b in p], "-o", color=c, lw=2, ms=4,
                    label=f"N={N}")
    ax.set_xlabel("Target clock period (ns), SS corner, timing met")
    ax.set_ylabel("Cell area per PE (µm²)")
    ax.set_title("Synthesis area–delay trade-off (Genus, gsclib045 slow)")
    ax.legend()
    save(fig, "fig_area_vs_period.png")

# 2. optimisation comparison at N=8 (cell area and power)
best = rcsv(f"{R}/genus/synthesis_results.csv")
order = [("base", "Baseline"), ("opipe", "+Out pipe"), ("rst0", "No DP reset"),
         ("cg", "Clock gating"), ("macp", "MAC pipe"), ("opt", "Combined")]
b8 = {r["tag"]: r for r in best if r["N"] == "8"}
labels = [lab for t, lab in order if t in b8]
if len(labels) >= 2:
    for key, ylab, fname, col in (
            ("fmax_mhz", "Fmax, SS corner (MHz)", "fig_opt_fmax.png", C1),
            ("area_per_pe", "Cell area per PE (µm²)", "fig_opt_area.png", C2),
            ("pj_per_mac", "Energy per MAC, TT (pJ)", "fig_opt_energy.png", C3)):
        vals = [fl(b8[t].get(key)) for t, _ in order if t in b8]
        if not any(v for v in vals if v):
            continue
        fig, ax = plt.subplots(figsize=(6.2, 2.8))
        bars = ax.bar(labels, [v or 0 for v in vals], color=col, width=0.6)
        for b_, v in zip(bars, vals):
            if v:
                ax.text(b_.get_x() + b_.get_width() / 2, b_.get_height(), f"{v:.3g}",
                        ha="center", va="bottom", color=INK, fontsize=8)
        ax.set_ylabel(ylab)
        ax.set_title(f"N=8 optimisation study: {ylab.split(',')[0]}")
        ax.grid(axis="x", visible=False)
        save(fig, fname)

# 3. scaling with N (best configuration): area per PE and Fmax
for tag in ("base", "opt"):
    rows = sorted([r for r in best if r["tag"] == tag], key=lambda r: int(r["N"]))
    if len(rows) >= 2:
        fig, ax = plt.subplots(figsize=(6.2, 2.8))
        ax.plot([int(r["N"]) for r in rows], [fl(r["peak_tops"]) for r in rows], "-o",
                color=C1, lw=2, ms=5)
        for r in rows:
            ax.annotate(f"{fl(r['peak_tops']):.3f}", (int(r["N"]), fl(r["peak_tops"])),
                        textcoords="offset points", xytext=(4, 4), fontsize=8, color=INK)
        ax.set_xscale("log", base=2)
        ax.set_yscale("log")
        ax.set_xticks([int(r["N"]) for r in rows])
        ax.set_xticklabels([f"{r['N']}×{r['N']}" for r in rows])
        ax.set_xlabel("Array size")
        ax.set_ylabel("Peak throughput (TOPS)")
        ax.set_title(f"Peak INT8 throughput vs array size ({tag})")
        save(fig, f"fig_tops_vs_N_{tag}.png")

# 4. workload performance (perf model)
pm = rcsv(f"{R}/model/perf_model.csv")
if pm:
    nets = ["AlexNet", "VGG-16", "ResNet-50", "MobileNet-V1"]
    Ns = sorted({int(r["N"]) for r in pm})
    fig, ax = plt.subplots(figsize=(6.2, 3.0))
    w = 0.8 / len(Ns)
    cols = [C1, C2, C3, "#eda100"]
    for i, N in enumerate(Ns):
        v = [100 * fl(next(r["util"] for r in pm if r["net"] == n and int(r["N"]) == N))
             for n in nets]
        ax.bar([j + (i - (len(Ns) - 1) / 2) * w for j in range(len(nets))], v, width=w * 0.9,
               color=cols[i % 4], label=f"{N}×{N}")
    ax.set_xticks(range(len(nets)))
    ax.set_xticklabels(nets)
    ax.set_ylabel("Array utilisation (%)")
    ax.set_ylim(0, 105)
    ax.set_title("Modelled PE utilisation on CNN workloads (batch 1)")
    ax.legend(ncol=len(Ns), loc="upper center", bbox_to_anchor=(0.5, -0.12))
    ax.grid(axis="x", visible=False)
    save(fig, "fig_workload_util.png")

# 5. comparison: normalised TOPS/W and TOPS/mm^2 (bars, one metric per chart)
cmp_rows = rcsv(f"{R}/comparison/comparison_table.csv")
if cmp_rows:
    for key, ylab, fname, col in (
            ("tpw_45", "TOPS/W normalised to 45 nm", "fig_cmp_tpw.png", C1),
            ("tpmm2_45", "TOPS/mm² normalised to 45 nm", "fig_cmp_tpmm2.png", C2)):
        rows = [r for r in cmp_rows if fl(r.get(key))]
        if len(rows) < 2:
            continue
        fig, ax = plt.subplots(figsize=(6.2, 0.45 * len(rows) + 1.0))
        names = [r["name"] for r in rows]
        vals = [fl(r[key]) for r in rows]
        colors = [C3 if r.get("ours") == "1" else col for r in rows]
        ax.barh(names, vals, color=colors, height=0.6)
        for i, v in enumerate(vals):
            ax.text(v, i, f" {v:.3g}", va="center", fontsize=8, color=INK)
        ax.invert_yaxis()
        ax.set_xscale("log")
        from matplotlib.ticker import LogLocator, FuncFormatter
        ax.xaxis.set_major_locator(LogLocator(base=10, subs=(1.0, 2.0, 5.0)))
        ax.xaxis.set_major_formatter(FuncFormatter(lambda v, _: f"{v:g}"))
        ax.xaxis.set_minor_formatter(FuncFormatter(lambda v, _: ""))
        ax.set_xlabel(ylab + " (log scale)")
        ax.set_title(ylab + "  (this work in aqua)")
        ax.grid(axis="y", visible=False)
        save(fig, fname)
