#!/bin/bash
# iso-frequency (3.00 ns) points for the MAC-pipe and combined designs, N=8
#   bash scripts/cds.sh bash scripts/power/iso_n8_extra.sh
for c in macp:1:0:1:0 opt:0:0:1:1; do
  IFS=: read tag dpr op mp cg <<< "$c"
  d=results_cadence/genus/$tag/N8_P3.00
  mkdir -p $d
  N=8 CLK_PERIOD=3.00 DP_RST=$dpr OUT_PIPE=$op MAC_PIPE=$mp CG=$cg CPUS=4 OUTDIR=$d \
    genus -no_gui -batch -files scripts/genus/syn.tcl -log $d/genus > /dev/null 2>&1
  cat $d/summary.txt
  bash scripts/power/run_power.sh ${tag}_iso 8 $d 3.00 $dpr $op $mp
done
echo ISO-DONE
