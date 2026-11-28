#!/bin/bash
# final runs: optimised N=8 chain, missing power points, optimised N=32 power + P&R
#   bash scripts/cds.sh bash scripts/power/final_batch.sh
CPUS=8 bash scripts/innovus/chain.sh opt 8 1.90 0 0 1 0.75 &
bash scripts/power/run_power.sh base 4  results_cadence/genus/base/N4_P2.30  2.30 1 0 0
bash scripts/power/run_power.sh opt  4  results_cadence/genus/opt/N4_P1.90   1.90 0 0 1
bash scripts/power/run_power.sh base 16 results_cadence/genus/base/N16_P2.50 2.50 1 0 0
wait
echo FINAL-SMALL-DONE
bash scripts/power/run_power.sh opt 32 results_cadence/genus/opt/N32_P2.10 2.10 0 0 1
CPUS=12 bash scripts/innovus/run_pnr.sh opt 32 results_cadence/genus/opt/N32_P2.10 0.75 results_cadence/power/opt_N32/sa_power.vcd
echo FINAL-N32-DONE
