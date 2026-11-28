#!/usr/bin/env python3
"""prune_results.py [results_cadence] -- keep only the deliverables locally:
reports/CSV/logs for every run; netlist+SDC+LEC dofile only for the final
designs; Innovus reports, images, post-route netlist and gzipped DEF/GDS.
Removes SDF, tool databases, fv/ data, VCD/SHM; gzips files > 5 MB (netlists)
and logs > 1 MB.  Never touches the server copy."""
import glob, gzip, os, shutil, sys
R = sys.argv[1] if len(sys.argv) > 1 else "results_cadence"
os.chdir(R)
KEEP = {"base/N4_P2.30", "base/N8_P2.35", "base/N16_P2.50", "base/N16_P2.55", "base/N32_P3.00",
        "opt/N4_P1.90", "opt/N8_P1.90", "opt/N16_P2.10", "opt/N32_P2.10",
        "opipe/N8_P2.40", "rst0/N8_P2.35", "cg/N8_P2.25", "macp/N8_P2.05"}
def rm(p):
    if os.path.isdir(p): shutil.rmtree(p)
    elif os.path.exists(p): os.remove(p)
def gz(f):
    with open(f, "rb") as a, gzip.open(f + ".gz", "wb", 6) as b: shutil.copyfileobj(a, b)
    os.remove(f)
for d in glob.glob("genus/*/N*_P*"):
    rel = "/".join(d.replace("\\", "/").split("/")[-2:])
    for f in glob.glob(d + "/*.sdf") + glob.glob(d + "/genus.cmd*") + glob.glob(d + "/*.db"): rm(f)
    rm(d + "/fv")
    if rel not in KEEP:
        for f in ("sa_top_netlist.v", "sa_top_syn.sdc", "rtl2final.lec.do"): rm(os.path.join(d, f))
for d in glob.glob("innovus/*_N*"):
    for f in glob.glob(d + "/*.sdf") + glob.glob(d + "/*.logv") + glob.glob(d + "/innovus.cmd") + \
             glob.glob(d + "/*.enc") + glob.glob(d + "/*.enc.dat"): rm(f)
    for f in glob.glob(d + "/*.def") + glob.glob(d + "/*.gds"): gz(f)
for p in glob.glob("**/xcelium.d", recursive=True) + glob.glob("**/*.shm", recursive=True) + \
         glob.glob("**/*.xwd", recursive=True) + glob.glob("**/*.vcd", recursive=True): rm(p)
for f in glob.glob("**/*.v", recursive=True):
    if os.path.getsize(f) > 5e6: gz(f)
for f in glob.glob("**/*.log", recursive=True):
    if os.path.getsize(f) > 1e6: gz(f)
