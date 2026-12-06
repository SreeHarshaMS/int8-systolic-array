#!/usr/bin/env python3
"""
make_diagrams.py -- block diagrams for the report (matplotlib, PNG)

  python scripts/util/make_diagrams.py [report/figures]

  fig_arch.png   N x N array with skew networks and read-out mux
  fig_pe.png     processing element (with the optional MAC_PIPE register)
  fig_flow.png   design / verification / implementation flow
"""
import os, sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import FancyBboxPatch

F = sys.argv[1] if len(sys.argv) > 1 else "report/figures"
os.makedirs(F, exist_ok=True)
INK, INK2 = "#0b0b0b", "#52514e"
BLUE, BLUE_L = "#2a78d6", "#dce9f9"
ORG, ORG_L = "#eb6834", "#fbe3d8"
AQUA_L, GREY_L = "#d4f1e6", "#efeeea"
plt.rcParams.update({"font.family": "DejaVu Sans", "font.size": 9, "figure.dpi": 200})


def box(ax, x, y, w, h, text, fc=GREY_L, ec=INK2, fs=8, bold=False, r=0.04):
    ax.add_patch(FancyBboxPatch((x, y), w, h, boxstyle=f"round,pad=0,rounding_size={r}",
                                fc=fc, ec=ec, lw=1.0))
    ax.text(x + w / 2, y + h / 2, text, ha="center", va="center", fontsize=fs,
            color=INK, weight="bold" if bold else "normal")


def arrow(ax, x0, y0, x1, y1, color=INK2, lw=1.0):
    ax.annotate("", xy=(x1, y1), xytext=(x0, y0),
                arrowprops=dict(arrowstyle="-|>", color=color, lw=lw, shrinkA=0, shrinkB=0))


def canvas(w, h):
    fig, ax = plt.subplots(figsize=(w, h))
    ax.set_xlim(0, w); ax.set_ylim(0, h); ax.axis("off")
    return fig, ax


# ---------------------------------------------------------------- array
fig, ax = canvas(8.6, 6.2)
n = 4
x0, y0, s, pe = 2.2, 0.9, 1.05, 0.72          # grid origin (bottom-left), pitch, PE size
top = y0 + (n - 1) * s + pe
for i in range(n):                              # rows, i = 0 at top
    for j in range(n):
        x = x0 + j * s
        y = y0 + (n - 1 - i) * s
        box(ax, x, y, pe, pe, f"PE\n({i},{j})", fc=BLUE_L, ec=BLUE, fs=7)
        if j < n - 1:
            arrow(ax, x + pe, y + pe * 0.62, x + s, y + pe * 0.62, BLUE)
        if i < n - 1:
            arrow(ax, x + pe * 0.38, y, x + pe * 0.38, y - (s - pe), ORG)
# A skew (left) and B skew (top)
for i in range(n):
    y = y0 + (n - 1 - i) * s
    box(ax, 0.95, y + 0.12, 0.85, 0.48, f"delay {i}", fc=AQUA_L, fs=7)
    ax.text(0.15, y + 0.36, f"A[{i}][k]", fontsize=7.5, va="center", color=INK)
    arrow(ax, 0.7, y + 0.36, 0.95, y + 0.36)
    arrow(ax, 1.8, y + 0.36, x0, y + pe * 0.62, BLUE)
for j in range(n):
    x = x0 + j * s
    box(ax, x + 0.02, top + 0.35, 0.68, 0.42, f"delay {j}", fc=AQUA_L, fs=7)
    ax.text(x + 0.36, top + 1.12, f"B[k][{j}]", fontsize=7.5, ha="center", color=INK)
    arrow(ax, x + 0.36, top + 0.98, x + 0.36, top + 0.77)
    arrow(ax, x + pe * 0.38, top + 0.35, x + pe * 0.38, top, ORG)
ax.text(1.37, top + 0.3, "skew\n(i / j cycle\ndelay)", fontsize=7, ha="center", color=INK2)
# read-out
mx = x0 + n * s + 0.25
box(ax, mx, y0, 0.95, (n - 1) * s + pe, "one-hot\nAND-OR\nrow\nmux", fc=ORG_L, ec=ORG, fs=7.5, bold=True)
for i in range(n):
    y = y0 + (n - 1 - i) * s + pe * 0.25
    ax.plot([x0 + (n - 1) * s + pe, mx], [y, y], color=ORG, lw=0.8, ls=(0, (3, 2)))
ax.text(mx - 0.13, y0 - 0.32, "results + row_done[i]", fontsize=7, ha="center", color=ORG)
arrow(ax, mx + 0.95, y0 + 1.9, mx + 1.55, y0 + 1.9, ORG, 1.6)
ax.text(mx + 1.62, y0 + 1.9, "out_data\nout_row\nout_valid", fontsize=7.5, va="center", color=INK)
ax.text(4.0, 0.25, "A moves right (blue), B moves down (orange); each PE keeps its own C[i][j].\n"
        "PE(i,j) sees A[i][k] and B[k][j] in cycle k + i + j.", fontsize=7.5, ha="center", color=INK2)
fig.savefig(os.path.join(F, "fig_arch.png"), bbox_inches="tight", facecolor="white")
plt.close(fig); print("wrote fig_arch.png")

# ---------------------------------------------------------------- PE
fig, ax = canvas(8.0, 4.4)
box(ax, 0.2, 2.9, 1.1, 0.55, "a_in reg", fc=AQUA_L, fs=7.5)
box(ax, 0.2, 1.6, 1.1, 0.55, "b_in reg", fc=AQUA_L, fs=7.5)
box(ax, 0.2, 0.35, 1.1, 0.55, "flags\nv / f / l", fc=AQUA_L, fs=7)
ax.text(0.0, 3.55, "from left", fontsize=7, color=INK2)
box(ax, 2.0, 2.1, 1.2, 0.9, "signed\n8 × 8\nmultiplier", fc=BLUE_L, ec=BLUE, fs=7.5, bold=True)
box(ax, 3.7, 2.25, 0.9, 0.6, "p_q reg\n(MAC_PIPE)", fc=GREY_L, ec=INK2, fs=6.5)
box(ax, 5.0, 2.1, 0.9, 0.9, "+\n32-bit", fc=BLUE_L, ec=BLUE, fs=8, bold=True)
box(ax, 6.3, 2.2, 1.1, 0.7, "acc\n32-bit reg", fc=ORG_L, ec=ORG, fs=7.5)
box(ax, 6.3, 0.85, 1.1, 0.7, "shadow\n32-bit reg", fc=ORG_L, ec=ORG, fs=7.5)
arrow(ax, 1.3, 3.17, 2.0, 2.75, BLUE)
arrow(ax, 1.3, 1.87, 2.0, 2.35, ORG)
arrow(ax, 3.2, 2.55, 3.7, 2.55)
arrow(ax, 4.6, 2.55, 5.0, 2.55)
arrow(ax, 5.9, 2.55, 6.3, 2.55)
ax.plot([7.4, 7.65, 7.65, 5.45, 5.45], [2.55, 2.55, 3.55, 3.55, 3.0], color=INK2, lw=1.0)
ax.text(6.55, 3.65, "feedback (0 on 'first' beat)", fontsize=6.5, ha="center", color=INK2)
arrow(ax, 6.85, 2.2, 6.85, 1.55, ORG)
ax.text(6.95, 1.85, "load on 'last'", fontsize=6.5, color=INK2)
arrow(ax, 7.4, 1.2, 7.9, 1.2, ORG)
ax.text(7.45, 0.75, "result → row\nread-out", fontsize=6.5, color=INK)
arrow(ax, 1.3, 3.17, 1.3 + 0.0, 4.05, BLUE)
ax.text(1.4, 4.0, "a_out → right neighbour", fontsize=6.5, color=BLUE)
arrow(ax, 0.75, 1.6, 0.75, 1.1, ORG)
ax.text(0.85, 1.25, "b_out ↓", fontsize=6.5, color=ORG)
arrow(ax, 1.3, 0.62, 2.0, 0.62)
ax.text(2.05, 0.62, "flags → right (with A); control acc / shadow", fontsize=6.5, va="center", color=INK2)
fig.savefig(os.path.join(F, "fig_pe.png"), bbox_inches="tight", facecolor="white")
plt.close(fig); print("wrote fig_pe.png")

# ---------------------------------------------------------------- flow
fig, ax = canvas(8.4, 3.3)
ax.set_ylim(0.6, 3.3)
steps = [("RTL\npe.v, sa_top.v", AQUA_L), ("Xcelium\nsimulation", BLUE_L), ("Genus\nsynthesis", BLUE_L),
         ("Conformal\nLEC", BLUE_L), ("Innovus\nP&R", BLUE_L), ("Analysis\n& report", AQUA_L)]
w, h, gap = 1.12, 0.85, 0.27
for k, (t, c) in enumerate(steps):
    x = 0.15 + k * (w + gap)
    box(ax, x, 1.75, w, h, t, fc=c, ec=BLUE if c == BLUE_L else INK2, fs=7.5, bold=True)
    if k < len(steps) - 1:
        arrow(ax, x + w, 2.17, x + w + gap, 2.17, INK, 1.2)
notes = ["parameterised\nN, MAC_PIPE,\nOUT_PIPE, DP_RST",
         "self-checking TB\nN = 2…32 PASS\nVCD for power",
         "slow.lib, SDC\nFmax sweep\nVCD power (TT)",
         "RTL ≡ netlist\nfor all inputs",
         "floorplan, CTS,\nroute, DRC/antenna\npost-route power",
         "perf model,\n45 nm comparison"]
for k, t in enumerate(notes):
    x = 0.15 + k * (w + gap)
    ax.text(x + w / 2, 1.55, t, fontsize=6.5, ha="center", va="top", color=INK2)
ax.annotate("", xy=(0.15 + 2 * (w + gap) + w / 2, 2.6), xytext=(0.15 + 3 * (w + gap) + w / 2, 2.6),
            arrowprops=dict(arrowstyle="-|>", color=ORG, lw=1.0, connectionstyle="arc3,rad=0.5"))
ax.text(0.15 + 2.5 * (w + gap) + w / 2, 3.12, "optimisation kept only if\nsimulation + LEC pass", fontsize=6.5,
        ha="center", color=ORG)
fig.savefig(os.path.join(F, "fig_flow.png"), bbox_inches="tight", facecolor="white")
plt.close(fig); print("wrote fig_flow.png")
