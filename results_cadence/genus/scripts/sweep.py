#!/usr/bin/env python3
"""
sweep.py -- find the best achievable clock period with Genus.

  python3 scripts/genus/sweep.py <tag> <N> <DP_RST> <OUT_PIPE> <MAC_PIPE> <CG> [P0] [CPUS]

Runs Genus (scripts/genus/syn.tcl) at period P, reads WNS, then
  no failing point yet : P <- 0.9 * best passing P      (Genus stops at WNS ~ 0)
  no passing point yet : P <- 1.03 * (P - WNS)          (relax to the real delay)
  otherwise            : bisect between pass/fail on a 0.05 ns grid
and stops once the best passing period P* has a failing neighbour P* - 0.05.  Every run is kept in
results_cadence/genus/<tag>/N<N>_P<P>/ and appended to
results_cadence/genus/<tag>/sweep_N<N>.csv.  Best run -> best_N<N>.txt
"""
import math, os, re, subprocess, sys

tag, N, DPR, OP, MP, CG = sys.argv[1:7]
P = float(sys.argv[7]) if len(sys.argv) > 7 else 3.0
CPUS = sys.argv[8] if len(sys.argv) > 8 else "4"
STEP = 0.05
base = f"results_cadence/genus/{tag}"
os.makedirs(base, exist_ok=True)
csv = f"{base}/sweep_N{N}.csv"
if not os.path.exists(csv):
    open(csv, "w").write("N,period_ns,wns_ps,area_um2,cells,seq,dp_rst,out_pipe,mac_pipe,cg,outdir\n")

def q(x, up):   # quantise to STEP grid
    v = x / STEP
    v = math.ceil(v - 1e-6) if up else math.floor(v + 1e-6)
    return round(v * STEP, 2)

def run(per):
    out = f"{base}/N{N}_P{per:.2f}"
    summ = f"{out}/summary.txt"
    if not os.path.exists(summ):
        env = dict(os.environ, N=N, CLK_PERIOD=f"{per:.2f}", DP_RST=DPR, OUT_PIPE=OP,
                   MAC_PIPE=MP, CG=CG, OUTDIR=out, CPUS=CPUS)
        os.makedirs(out, exist_ok=True)
        subprocess.run(["genus", "-no_gui", "-batch", "-files", "scripts/genus/syn.tcl",
                        "-log", f"{out}/genus"], env=env,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    t = open(summ).read()
    g = lambda k: re.search(k + r"=(\S+)", t).group(1)
    wns = float(g("WNS"))
    with open(csv, "a") as f:
        f.write(f"{N},{per:.2f},{wns},{g('AREA')},{g('CELLS')},{g('SEQ')},{DPR},{OP},{MP},{CG},{out}\n")
    print(f"[sweep {tag} N={N}] P={per:.2f} ns  WNS={wns:.1f} ps  area={g('AREA')}", flush=True)
    return wns

tried = {}
hi = lo = None            # hi: smallest passing period, lo: largest failing period
for it in range(10):
    wns = run(P) / 1000.0          # Genus reports ps
    tried[P] = wns
    if wns >= 0:
        hi = P if hi is None or P < hi else hi
    else:
        lo = P if lo is None or P > lo else lo
    if hi is not None and lo is not None and round(hi - lo, 2) <= STEP:
        break
    if hi is None:                 # never passed yet: relax to measured delay + 3 %
        P = q((P - wns) * 1.03, up=True)
    elif lo is None:               # never failed yet: Genus stops optimising once
        # timing is met (WNS ~ 0), so jump 10 % tighter to find a failing point
        P = min(q(hi * 0.90, up=False), q(P - wns, up=False), round(hi - STEP, 2))
    else:                          # bisect on the 0.05 ns grid
        P = q((hi + lo) / 2.0, up=False)
        if P <= lo:
            P = round(lo + STEP, 2)
        if P >= hi:
            break
    if P in tried:
        break
best = hi
if best is None:
    print("no passing period found"); sys.exit(1)
w = tried[best]
open(f"{base}/best_N{N}.txt", "w").write(
    f"N={N} best_period_ns={best:.2f} wns_ns={w:.4f} fmax_mhz={1000.0/(best - w):.1f} "
    f"dir={base}/N{N}_P{best:.2f}\n")
print(open(f"{base}/best_N{N}.txt").read())
