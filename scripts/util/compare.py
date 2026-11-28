#!/usr/bin/env python3
"""
compare.py -- comparison of this work with published systolic arrays,
normalised to 45 nm.

  python scripts/util/compare.py [results_cadence] [comparison/papers.json]

Normalisation rule (first-order constant-field / Dennard scaling, supply held
constant), with s = L / 45 nm:
    frequency   f45      = f      * s          (gate delay ~ L)
    area        A45      = A      / s^2        (area ~ L^2)
    throughput  TOPS45   = TOPS   * s          (same array, scaled clock)
    energy/op   E45      = E      / s          (E ~ C V^2, C ~ L, V const)
          ->    TOPS/W45 = TOPS/W * s
    density     TOPS/mm2_45 = TOPS/mm2 * s^3
Real nodes below ~65 nm scale worse than this (voltage no longer scales,
wires dominate), so normalising a 22/28 nm design UP to 45 nm with these
rules is optimistic for us and pessimistic for them by an unknown factor;
the table therefore also reports the raw (as-published) values.
"""
import csv, json, os, sys

R = sys.argv[1] if len(sys.argv) > 1 else "results_cadence"
P = sys.argv[2] if len(sys.argv) > 2 else "comparison/papers.json"
OUT = os.path.join(R, "comparison")
os.makedirs(OUT, exist_ok=True)


def num(*vals):
    for v in vals:
        if v is not None:
            return v
    return None


def norm(row):
    s = row["node_nm"] / 45.0
    f = row.get("freq_mhz")
    row["f45_mhz"] = f * s if f else None
    row["area45"] = row["area_mm2"] / s ** 2 if row.get("area_mm2") else None
    row["tops45"] = row["tops"] * s if row.get("tops") else None
    row["tpw_45"] = row["tpw"] * s if row.get("tpw") else None
    row["tpmm2_45"] = row["tpmm2"] * s ** 3 if row.get("tpmm2") else None
    return row


rows = []
papers = json.load(open(P))["papers"]
for p in papers:
    r = dict(name=p["name"], ours=0, node_nm=p["node_nm"], precision=p["precision"],
             array=p["array"] or "n/s", freq_mhz=p.get("freq_mhz"),
             area_mm2=p.get("area_mm2"), power_w=p.get("power_w"),
             tops=num(p.get("tops"), p.get("tops_derived")),
             tops_derived=int(p.get("tops") is None and p.get("tops_derived") is not None),
             tpw=num(p.get("tops_per_w"), p.get("tpw_derived")),
             tpw_derived=int(p.get("tops_per_w") is None and p.get("tpw_derived") is not None),
             tpmm2=num(p.get("tops_per_mm2"), p.get("tpmm2_derived")),
             tpmm2_derived=int(p.get("tops_per_mm2") is None and p.get("tpmm2_derived") is not None),
             util=p.get("util", ""), level=p["level"], cite=p["cite"], src=p.get("src", ""))
    # TPU v1: TOPS/W from stated 92 TOPS and 40 W busy power (derived)
    if p["id"] == "TPUv1":
        r["tpw"], r["tpw_derived"] = 92 / 40.0, 1
    rows.append(norm(r))

# this work: post-route values if present, else post-synthesis
summ = json.load(open(os.path.join(R, "summary.json")))
inv = summ.get("innovus", {})
for s in summ["synthesis"]:
    if s["tag"] not in ("base", "opt") or int(s["N"]) not in (8, 16, 32):
        continue
    N = int(s["N"])
    key = f"{s['tag']}_N{N}"
    pr = inv.get(key)
    if pr and pr.get("fmax_mhz"):
        f, area, pw, lvl = pr["fmax_mhz"], pr["cell_area_um2"] * 1e-6, pr.get("power_mw"), "post-route (Innovus)"
        pjm = pr.get("pj_per_mac")
    else:
        f, area, pw, lvl = s["fmax_mhz"], s["cell_area"] * 1e-6, s.get("power_tt_mw"), "post-synthesis (Genus)"
        pjm = s.get("pj_per_mac")
    tops = 2 * N * N * f * 1e6 / 1e12
    tpw = (2.0 / pjm) if pjm else None          # TOPS/W = 2 ops / (pJ/MAC)
    label = "This work, " + ("optimised" if s["tag"] == "opt" else "baseline")
    rows.append(norm(dict(name=f"{label} {N}x{N}", ours=1, node_nm=45, precision="INT8 (32-b acc)",
                          array=f"{N}x{N}", freq_mhz=f, area_mm2=area,
                          power_w=(pw / 1e3 if pw else None), tops=tops, tops_derived=0,
                          tpw=tpw, tpw_derived=0, tpmm2=tops / area, tpmm2_derived=0,
                          util="100 % steady state when K >= N (II = max(K,N)); CNN workloads: see Sec. 7.3",
                          level=lvl + ", SS 1.08 V/125 C timing, TT 1.2 V/25 C power",
                          cite="this work", src="results_cadence/")))

keys = ["name", "ours", "node_nm", "precision", "array", "freq_mhz", "area_mm2", "power_w",
        "tops", "tops_derived", "tpw", "tpw_derived", "tpmm2", "tpmm2_derived",
        "f45_mhz", "area45", "tops45", "tpw_45", "tpmm2_45", "util", "level", "cite", "src"]
with open(os.path.join(OUT, "comparison_table.csv"), "w", newline="") as fh:
    w = csv.DictWriter(fh, fieldnames=keys)
    w.writeheader()
    w.writerows(rows)


def fmt(v, d=3, flag=0):
    if v is None:
        return "n/s"
    s = f"{v:.{d}g}"
    return s + ("†" if flag else "")


md = ["# Comparison with published systolic-array accelerators", "",
      "n/s = not stated in the source; † = derived by us from stated values "
      "(peak TOPS = 2 × MACs × f; TOPS/W = TOPS / P; TOPS/mm² = TOPS / A).", "",
      "Normalisation to 45 nm (s = L/45): f·s, A/s², TOPS·s, TOPS/W·s, TOPS/mm²·s³ "
      "(constant-field scaling, V held constant).", "",
      "| Design | Node | Precision | Array | f (MHz) | Area (mm²) | Power (W) | TOPS | TOPS/W | TOPS/mm² | "
      "TOPS/W @45 | TOPS/mm² @45 | Utilisation | Level |",
      "|---|---|---|---|---|---|---|---|---|---|---|---|---|---|"]
for r in rows:
    md.append(f"| {r['name']} | {r['node_nm']} nm | {r['precision']} | {r['array']} | "
              f"{fmt(r['freq_mhz'],4)} | {fmt(r['area_mm2'])} | {fmt(r['power_w'])} | "
              f"{fmt(r['tops'],3,r['tops_derived'])} | {fmt(r['tpw'],3,r['tpw_derived'])} | "
              f"{fmt(r['tpmm2'],3,r['tpmm2_derived'])} | {fmt(r['tpw_45'],3,r['tpw_derived'])} | "
              f"{fmt(r['tpmm2_45'],3,r['tpmm2_derived'])} | {r['util']} | {r['level']} |")
md += ["", "## References", ""]
seen = set()
for r in rows:
    if r["ours"] or r["cite"].startswith("same as") or r["cite"] in seen:
        continue
    seen.add(r["cite"])
    md.append(f"- **{r['name']}** — {r['cite']} (values from: {r['src']})")
open(os.path.join(OUT, "comparison_table.md"), "w", encoding="utf-8").write("\n".join(md) + "\n")
print("\n".join(md[:len(rows) + 8]))
