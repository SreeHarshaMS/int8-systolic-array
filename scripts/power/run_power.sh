#!/bin/bash
# =============================================================================
# run_power.sh <tag> <N> <genus_run_dir> <period_ns> <DP_RST> <OUT_PIPE> <MAC_PIPE>
#
#   1. Xcelium: random-INT8 workload (K=64, 16 back-to-back tiles, 100 %
#      array utilisation) with the clock period set to <period_ns> so that the
#      VCD toggle rates correspond to the real operating frequency.
#   2. Genus power.tcl on the synthesised netlist at the TT corner
#      (typical.lib, 1.2 V, 25 C) and at the SS corner (slow.lib) for reference.
#   Results -> results_cadence/power/<tag>_N<N>/
#   Run with the Cadence environment loaded:
#     bash scripts/cds.sh bash scripts/power/run_power.sh ...
# =============================================================================
set -u
tag=$1; N=$2; run=$3; per=$4; dpr=$5; op=$6; mp=$7
root=$(pwd)
out=$root/results_cadence/power/${tag}_N${N}
mkdir -p "$out"
cd "$out"

xrun -sv "$root"/rtl/*.v "$root"/tb/tb_sa_top.v -access +rwc +POWER \
     -defparam tb_sa_top.N=$N -defparam tb_sa_top.DP_RST=$dpr \
     -defparam tb_sa_top.OUT_PIPE=$op -defparam tb_sa_top.MAC_PIPE=$mp \
     -defparam tb_sa_top.TCLK=$per -l xrun_power.log > /dev/null 2>&1
grep "POWER workload" xrun_power.log

cd "$root"
top=$(grep -m1 -oE "^module sa_top_N[A-Za-z0-9_]+" "$run"/sa_top_netlist.v | awk '{print $2}')
for lib in typical slow; do
  NETLIST=$run/sa_top_netlist.v TOP=$top CLK_PERIOD=$per VCD=$out/sa_power.vcd \
  LIB=$lib OUTDIR=$out \
    genus -no_gui -batch -files scripts/genus/power.tcl -log $out/genus_power_$lib > /dev/null 2>&1
  grep -A0 "Subtotal" $out/power_$lib.rpt | sed "s/^/$lib /"
done
# the VCD is large; keep it on the server only
echo "tag=$tag N=$N run=$run period=$per" > $out/info.txt
