#!/bin/bash
# run_fix_antenna.sh <tag> <N>  -- bash scripts/cds.sh bash scripts/innovus/run_fix_antenna.sh opt 16
d=results_cadence/innovus/$1_N$2
export INV_DIR=$d VCD=results_cadence/power/$1_N$2/sa_power.vcd
export PNR_SDC=$(pwd)/results_cadence/genus/$1/$(grep -oE "N[0-9]+_P[0-9.]+" $d/info.txt 2>/dev/null | head -1)/sa_top_syn.sdc
export INV_TOP=$(grep -oE "top=[A-Za-z0-9_]+" $d/info.txt | cut -d= -f2)
innovus -nowin -files scripts/innovus/fix_antenna.tcl -log $d/innovus_antfix -overwrite > $d/antfix_console.log 2>&1
tail -3 $d/rpt/verify_antenna.rpt; echo ANTFIX-DONE
