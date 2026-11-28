#!/bin/bash
# chain.sh <tag> <N> <period> <DP_RST> <OUT_PIPE> <MAC_PIPE> [util]
#   power VCD + Genus power -> Conformal LEC -> Innovus P&R for one netlist
#   bash scripts/cds.sh bash scripts/innovus/chain.sh opt 16 2.10 0 0 1
tag=$1; N=$2; per=$3; dpr=$4; op=$5; mp=$6; util=${7:-0.70}
run=results_cadence/genus/$tag/N${N}_P$per
bash scripts/power/run_power.sh $tag $N $run $per $dpr $op $mp
bash scripts/lec/run_lec.sh $run ${tag}_N$N
CPUS=${CPUS:-8} bash scripts/innovus/run_pnr.sh $tag $N $run $util results_cadence/power/${tag}_N$N/sa_power.vcd
echo CHAIN-DONE
