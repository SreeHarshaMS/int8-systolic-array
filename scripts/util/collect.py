#!/usr/bin/env python3
"""
collect.py -- gather Genus / power / LEC / Innovus results from
results_cadence/ into CSV tables + summary.json (used by the report).

  python scripts/util/collect.py [results_cadence]

Metric definitions (all reported in the CSV header comments):
  Fmax           = 1 / (T_clk - WNS)  at the best passing period of the sweep
  cell area      = Genus 'Cell Area' (standard cells only, no wiring estimate)
  area / PE      = cell area / N^2
  peak TOPS      = 2 * N^2 * Fmax / 1e12      (1 MAC = 2 ops)
  energy / MAC   = P_total / (N^2 * f)        (100 % utilised workload, K=64)
  TOPS/W         = peak TOPS / P_total        (P at the same f, TT corner)
  TOPS/mm^2      = peak TOPS / area
"""
import csv, glob, gzip, json, os, re, sys

R = sys.argv[1] if len(sys.argv) > 1 else "results_cadence"


def rd(p):
    try:
        return open(p, errors="ignore").read()
    except OSError:
        return ""


def fnum(x):
    try:
        return float(x)
    except (TypeError, ValueError):
        return None


# ---------------------------------------------------------------- Genus
def genus_run(d):
    s = rd(os.path.join(d, "summary.txt"))
    if not s:
        return None
    g = dict(re.findall(r"(\w+)=(\S+)", s))
    r = dict(dir=d.replace("\\", "/"), N=int(g["N"]), period=float(g["PER"]),
             wns_ps=fnum(g.get("WNS")), total_area=fnum(g.get("AREA")),
             cells=int(g["CELLS"]), seq=fnum(g.get("SEQ")),
             dp_rst=int(g["DP_RST"]), out_pipe=int(g["OUT_PIPE"]),
             mac_pipe=int(g.get("MAC_PIPE", 0)), cg=int(g["CG"]))
    a = rd(os.path.join(d, "area.rpt"))
    m = re.search(r"^(sa_top_\S+)\s+(\d+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)", a, re.M)
    if m:
        r["top"] = m.group(1)
        r["cell_area"] = float(m.group(3))
        r["net_area"] = float(m.group(4))
    q = rd(os.path.join(d, "gates.rpt"))
    m = re.search(r"^sequential\s+(\d+)\s+([\d.]+)", q, re.M)
    if m:
        r["seq_area"] = float(m.group(2))
    m = re.search(r"^(?:clock_gating_integrated_cell|timing_model|latch)\S*\s+(\d+)", q, re.M)
    cgr = rd(os.path.join(d, "clock_gating.rpt"))
    m = re.search(r"RC Clock Gating Instances\s*\|\s*(\d+)", cgr) or \
        re.search(r"Clock Gating Instances\s+(\d+)", cgr)
    if m:
        r["cg_cells"] = int(m.group(1))
    m = re.search(r"Gated Flip-flops\s*\|\s*(\d+)", cgr) or re.search(r"Gated[^\n]*?(\d+)\s*\(", cgr)
    if m:
        r["gated_ffs"] = int(m.group(1))
    if r["wns_ps"] is not None:
        r["fmax_mhz"] = 1000.0 / (r["period"] - r["wns_ps"] / 1000.0)
    return r


def power_rpt(p):
    t = rd(p)
    m = re.search(r"Subtotal\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)", t)
    if not m:
        return None
    lk, it, sw, tot = map(float, m.groups())
    cats = {}
    for c in ("register", "logic", "clock", "latch"):
        mm = re.search(rf"^\s*{c}\s+(\S+)\s+(\S+)\s+(\S+)\s+(\S+)", t, re.M)
        if mm:
            cats[c] = float(mm.group(4))
    return dict(leak_w=lk, internal_w=it, switching_w=sw, total_w=tot, by_cat=cats)


def rdz(p):
    for q in (p, p + ".gz"):
        if os.path.exists(q):
            return gzip.open(q, "rt", errors="ignore").read() if q.endswith(".gz") else rd(q)
    return ""


def innovus_run(d):
    rp = os.path.join(d, "rpt")
    if not os.path.isdir(rp):
        return None
    r = dict(dir=d.replace("\\", "/"))
    info = rd(os.path.join(d, "info.txt"))
    m = re.search(r"N=(\d+)", info)
    r["N"] = int(m.group(1)) if m else None
    m = re.search(r"period=([\d.]+)", info)
    r["period"] = float(m.group(1)) if m else None
    def wns(txt):
        m = re.search(r"WNS \(ns\):\|\s*(-?[\d.]+)", txt)
        t = re.search(r"TNS \(ns\):\|\s*(-?[\d.]+)", txt)
        return (float(m.group(1)) if m else None, float(t.group(1)) if t else None)
    r["setup_wns_ns"], r["setup_tns_ns"] = wns(rdz(os.path.join(rp, "time_setup", "final.summary")))
    hold = rdz(os.path.join(rp, "time_hold", "final_hold.summary"))
    r["hold_wns_ns"], r["hold_tns_ns"] = wns(hold)
    m = re.search(r"Density:\s*([\d.]+)%", hold)
    r["density_pct"] = float(m.group(1)) if m else None
    r["tt_wns_ns"], _ = wns(rdz(os.path.join(rp, "time_setup_tt", "final_tt.summary")))
    g = rd(os.path.join(rp, "gate_count.rpt"))
    m = re.search(r"Gates=\s*(\d+)\s+Cells=\s*(\d+)\s+Area=\s*([\d.]+)", g)
    if m:
        r["nand2_gates"], r["cells"], r["cell_area_um2"] = int(m.group(1)), int(m.group(2)), float(m.group(3))
    u = rd(os.path.join(rp, "util.rpt"))
    m = re.search(r"alloc_area\s+\d+\s+sites\s+\(([\d.]+)\s*um\^2\)", u)
    if m:
        r["core_area_um2"] = float(m.group(1))
    p = rd(os.path.join(rp, "power_tt.rpt"))
    m = re.search(r"Total Power:\s*([\d.eE+-]+)", p)
    if m:
        r["power_mw"] = float(m.group(1))
    for k, pat in (("internal_mw", r"Total Internal Power:\s*([\d.eE+-]+)"),
                   ("switching_mw", r"Total Switching Power:\s*([\d.eE+-]+)"),
                   ("leakage_mw", r"Total Leakage Power:\s*([\d.eE+-]+)")):
        m = re.search(pat, p)
        if m:
            r[k] = float(m.group(1))
    lg = rdz(os.path.join(d, "innovus.log"))
    m = re.search(r"Total annotation coverage for all files of type VCD:\s*(\d+)/(\d+)", lg)
    if m:
        r["vcd_annot"] = f"{m.group(1)}/{m.group(2)}"
    r["drc_clean"] = "No DRC violations were found" in rd(os.path.join(rp, "verify_drc.rpt"))
    r["conn_clean"] = "Found no problems or warnings" in rd(os.path.join(rp, "verify_conn.rpt"))
    ant = rd(os.path.join(rp, "verify_antenna.rpt"))
    r["antenna_clean"] = "No Violations Found" in ant
    m = re.search(r"Total number of process antenna violations:\s*(\d+)", ant)
    r["antenna_viol"] = int(m.group(1)) if m else 0
    if r["period"] and r["setup_wns_ns"] is not None:
        r["fmax_mhz"] = 1000.0 / (r["period"] - min(r["setup_wns_ns"], 1e9))
        if r.get("power_mw") and r["N"]:
            r["pj_per_mac"] = r["power_mw"] * 1e-3 / (r["N"] ** 2 * 1e9 / r["period"]) * 1e12
    if r["period"] and r["tt_wns_ns"] is not None:
        r["fmax_tt_mhz"] = 1000.0 / (r["period"] - r["tt_wns_ns"])
    return r


def main():
    runs = [genus_run(d) for d in glob.glob(f"{R}/genus/*/N*_P*")]
    runs = [r for r in runs if r]
    for r in runs:
        r["tag"] = r["dir"].split("/")[-2]

    # all sweep points
    keys = ["tag", "N", "period", "wns_ps", "fmax_mhz", "cell_area", "net_area",
            "total_area", "cells", "seq", "dp_rst", "out_pipe", "mac_pipe", "cg", "dir"]
    runs.sort(key=lambda r: (r["tag"], r["N"], r["period"]))
    os.makedirs(f"{R}/genus", exist_ok=True)
    with open(f"{R}/genus/all_sweep_points.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=keys, extrasaction="ignore")
        w.writeheader()
        w.writerows(runs)

    # best (smallest passing period) per tag / N, plus power if available
    best = {}
    for r in runs:
        if r["wns_ps"] is None or r["wns_ps"] < 0 or r["tag"] in ("trial", "cg_failed_attr"):
            continue
        k = (r["tag"], r["N"])
        if k not in best or r["period"] < best[k]["period"]:
            best[k] = r
    rows = []
    for (tag, N), r in sorted(best.items()):
        r = dict(r)
        npe = N * N
        f = r["fmax_mhz"] * 1e6
        r["area_per_pe"] = r.get("cell_area", 0) / npe
        r["peak_tops"] = 2 * npe * f / 1e12
        r["tops_per_mm2"] = r["peak_tops"] / (r["cell_area"] * 1e-6) if r.get("cell_area") else None
        pw = power_rpt(f"{R}/power/{tag}_N{N}/power_typical.rpt")
        pinfo = rd(f"{R}/power/{tag}_N{N}/info.txt")
        mp = re.search(r"period=([\d.]+)", pinfo)
        if pw and (not mp or abs(float(mp.group(1)) - r["period"]) > 1e-6):
            pw = None          # power run belongs to a different netlist/period
        if pw:
            # power was simulated at the clock period of this run (T = period)
            fp = 1e9 / r["period"]
            r["power_tt_mw"] = pw["total_w"] * 1e3
            r["leak_tt_mw"] = pw["leak_w"] * 1e3
            r["pj_per_mac"] = pw["total_w"] / (npe * fp) * 1e12
            r["tops_per_w"] = 2 * npe * fp / pw["total_w"] / 1e12
            r["power_cats_mw"] = {k: v * 1e3 for k, v in pw["by_cat"].items()}
        pws = power_rpt(f"{R}/power/{tag}_N{N}/power_slow.rpt")
        if pws:
            r["power_ss_mw"] = pws["total_w"] * 1e3
        tt = rd(f"{R}/power/{tag}_N{N}/power_typical_summary.txt")
        m = re.search(r"WNS=(\S+)", tt)
        if m and fnum(m.group(1)) is not None:
            r["fmax_tt_mhz"] = 1000.0 / (r["period"] - float(m.group(1)) / 1000.0)
        rows.append(r)
    bkeys = ["tag", "N", "period", "wns_ps", "fmax_mhz", "fmax_tt_mhz", "cell_area",
             "area_per_pe", "cells", "seq", "power_tt_mw", "leak_tt_mw", "power_ss_mw",
             "pj_per_mac", "peak_tops", "tops_per_w", "tops_per_mm2",
             "dp_rst", "out_pipe", "mac_pipe", "cg", "dir"]
    with open(f"{R}/genus/synthesis_results.csv", "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=bkeys, extrasaction="ignore")
        w.writeheader()
        w.writerows(rows)

    # LEC
    lec = {}
    for d in glob.glob(f"{R}/lec/*"):
        s = rdz(os.path.join(d, "lec_console.log"))
        if not s:
            continue
        if not os.path.exists(os.path.join(d, "lec_summary.txt")):
            lec[os.path.basename(d)] = "running"      # run_lec.sh not finished yet
            continue
        # the Genus dofile runs two compares (RTL->fv_map, fv_map->netlist);
        # both must pass and no FAIL may appear
        n_pass = len(re.findall(r"Compare Results:\s+PASS", s))
        bad = re.search(r"Compare Results:\s+FAIL", s)
        lec[os.path.basename(d)] = "PASS" if n_pass >= 2 and not bad else f"FAIL ({n_pass} pass)"

    inv = {}
    for d in sorted(glob.glob(f"{R}/innovus/*_N*")):
        r = innovus_run(d)
        if r and r.get("setup_wns_ns") is not None:
            inv[os.path.basename(d)] = r
    json.dump(inv, open(f"{R}/innovus/innovus_results.json", "w"), indent=1) if inv else None
    for k, r in inv.items():
        print(f"INNOVUS {k}: T={r['period']} WNS={r['setup_wns_ns']} hold={r['hold_wns_ns']} "
              f"Fmax={r.get('fmax_mhz',0):.1f} area={r.get('cell_area_um2')} core={r.get('core_area_um2')} "
              f"dens={r.get('density_pct')} P={r.get('power_mw')}mW drc={r['drc_clean']} "
              f"conn={r['conn_clean']} ant={r['antenna_clean']}")
    summary = dict(synthesis=rows, lec=lec, innovus=inv,
                   all_points=[{k: r.get(k) for k in keys} for r in runs])
    json.dump(summary, open(f"{R}/summary.json", "w"), indent=1, default=str)
    for r in rows:
        print(f"{r['tag']:7s} N={r['N']:2d} T={r['period']:.2f} Fmax={r['fmax_mhz']:6.1f} "
              f"cellA={r.get('cell_area',0):10.0f} A/PE={r['area_per_pe']:7.1f} "
              f"P={r.get('power_tt_mw', float('nan')):7.2f}mW "
              f"pJ/MAC={r.get('pj_per_mac', float('nan')):.3f} TOPS={r['peak_tops']:.3f} "
              f"TOPS/W={r.get('tops_per_w', float('nan')):.3f} TOPS/mm2={r['tops_per_mm2'] or 0:.3f}")
    print("LEC:", lec)


if __name__ == "__main__":
    main()
