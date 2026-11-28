#!/bin/bash
# =============================================================================
# run_xcelium.sh [variant] -- functional regression (N=2..32) + power VCDs
#   variant  base  : DP_RST=1 OUT_PIPE=0 MAC_PIPE=0   (default)
#            rst0  : DP_RST=0
#            opipe : OUT_PIPE=1
#            macp  : MAC_PIPE=1
#            opt   : DP_RST=0 MAC_PIPE=1  (final optimised RTL; clock gating
#                    is inserted by Genus and needs no RTL change)
#   bash scripts/cds.sh bash scripts/xcelium/run_xcelium.sh opt
# =============================================================================
root=$(pwd)
var=${1:-base}
case $var in
  base)  P="" ;;
  rst0)  P="-defparam tb_sa_top.DP_RST=0" ;;
  opipe) P="-defparam tb_sa_top.OUT_PIPE=1" ;;
  macp)  P="-defparam tb_sa_top.MAC_PIPE=1" ;;
  opt)   P="-defparam tb_sa_top.DP_RST=0 -defparam tb_sa_top.MAC_PIPE=1" ;;
esac
out=$root/results_cadence/xcelium/$var
mkdir -p "$out"
xrun -version > "$out/versions.txt" 2>&1

for n in 2 4 8 16 32; do
  mkdir -p "$out/N$n"; cd "$out/N$n"
  xrun -sv "$root"/rtl/*.v "$root"/tb/tb_sa_top.v -defparam tb_sa_top.N=$n $P \
       -access +rwc -l xrun_N$n.log > /dev/null 2>&1
  grep -E "RESULT" xrun_N$n.log
  cd "$root"
done
# power VCDs at the default 10 ns clock (re-run at the real period by run_power.sh)
if [ "$var" = base ]; then
  for n in 4 8 16 32; do
    mkdir -p "$out/power_N$n"; cd "$out/power_N$n"
    xrun -sv "$root"/rtl/*.v "$root"/tb/tb_sa_top.v -defparam tb_sa_top.N=$n $P \
         -access +rwc +POWER -l xrun_power_N$n.log > /dev/null 2>&1
    grep POWER xrun_power_N$n.log; cd "$root"
  done
fi
grep -h "RESULT" "$out"/N*/xrun_N*.log > "$out/summary.txt"
