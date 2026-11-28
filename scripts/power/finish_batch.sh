#!/bin/bash
# finish_batch.sh -- remaining items: opt 8x8 P&R, opt 16x16 antenna repair, 32x32 power
#   bash scripts/cds.sh bash scripts/power/finish_batch.sh
( CPUS=6 bash scripts/innovus/run_pnr.sh opt 8 results_cadence/genus/opt/N8_P1.90 0.75 results_cadence/power/opt_N8/sa_power.vcd; echo OPT8-PNR-DONE ) &
( bash scripts/innovus/run_fix_antenna.sh opt 16; echo ANT16-DONE ) &
( bash scripts/power/run_power.sh opt 32 results_cadence/genus/opt/N32_P2.10 2.10 0 0 1; echo OPT32-PWR-DONE ) &
( bash scripts/power/run_power.sh base 32 results_cadence/genus/base/N32_P3.00 3.00 1 0 0; echo BASE32-PWR-DONE ) &
wait
echo FINISH-DONE
