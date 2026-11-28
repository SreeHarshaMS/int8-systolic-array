#!/bin/bash
# launch_sweeps.sh "<tag N DPR OP MP CG P0 CPUS>" ...   (each arg = one detached sweep)
mkdir -p results_cadence/genus/logs
for job in "$@"; do
  set -- $job
  nohup bash scripts/cds.sh python3 scripts/genus/sweep.py $job \
        > results_cadence/genus/logs/sweep_$1_N$2.log 2>&1 < /dev/null &
  echo "launched: $job"
done
