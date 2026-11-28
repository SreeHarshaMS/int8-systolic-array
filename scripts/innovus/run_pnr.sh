#!/bin/bash
# =============================================================================
# run_pnr.sh <tag> <N> <genus_run_dir> [util] [vcd]
#   Innovus place & route (GUI mode on a virtual X server for the snapshot)
#   Results -> results_cadence/innovus/<tag>_N<N>/
#   bash scripts/cds.sh bash scripts/innovus/run_pnr.sh ...
# =============================================================================
tag=$1; N=$2; run=$3; util=${4:-0.70}; vcd=${5:-}
root=$(pwd)
out=$root/results_cadence/innovus/${tag}_N${N}
mkdir -p "$out"
export NETLIST=$root/$run/sa_top_netlist.v
export PNR_SDC=$root/$run/sa_top_syn.sdc
export TOP=$(grep -m1 -oE "^module sa_top_N[A-Za-z0-9_]+" "$NETLIST" | awk '{print $2}')
export OUTDIR=$out UTIL=$util CPUS=${CPUS:-8}
[ -n "$vcd" ] && export VCD=$root/$vcd
cd "$root"
xvfb-run -a -s "-screen 0 1600x1200x24" \
  innovus -files scripts/innovus/pnr.tcl -log $out/innovus -overwrite > $out/innovus_console.log 2>&1
per=$(grep -m1 -oE "create_clock.*-period [0-9.]+" "$PNR_SDC" | grep -oE "[0-9.]+$")
echo "done tag=$tag N=$N top=$TOP util=$util period=$per" | tee $out/info.txt
