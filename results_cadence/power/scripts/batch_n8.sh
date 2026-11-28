#!/bin/bash
# power + LEC for the N=8 optimisation study (iso-frequency 3.00 ns and own Fmax)
#   bash scripts/cds.sh bash scripts/power/batch_n8.sh
set -- base:1:0:0:2.35 opipe:1:1:0:2.40 rst0:0:0:0:2.35 cg:1:0:0:2.25 macp:1:0:1:2.05
for c in "$@"; do
  IFS=: read tag dpr op mp best <<< "$c"
  bash scripts/power/run_power.sh ${tag}_iso 8 results_cadence/genus/$tag/N8_P3.00 3.00 $dpr $op $mp
  bash scripts/power/run_power.sh $tag 8 results_cadence/genus/$tag/N8_P$best $best $dpr $op $mp
  bash scripts/lec/run_lec.sh results_cadence/genus/$tag/N8_P$best ${tag}_N8
done
echo BATCH-DONE
