#!/usr/bin/env bash
# demo_cadence.sh -- live demo on the Cadence server (run from the project root,
# after sourcing your site's Cadence setup). Pick one step:
#
#   bash scripts/demo/demo_cadence.sh sim     # Xcelium + SimVision waveform, N=4
#   bash scripts/demo/demo_cadence.sh regr    # full self-checking regression (text)
#   bash scripts/demo/demo_cadence.sh layout  # Innovus GUI with the routed opt_N16 design
set -euo pipefail
case "${1:-sim}" in
  sim)
    xrun -sv rtl/pe.v rtl/sa_top.v tb/tb_sa_top.v -defparam tb_sa_top.N=4 \
         -access +rwc -linedebug +DEMO -gui ;;
  regr)
    for n in 2 4 8 16; do
      xrun -sv rtl/pe.v rtl/sa_top.v tb/tb_sa_top.v -defparam tb_sa_top.N=$n -q \
        | grep -E "PASS|FAIL|errors"
    done ;;
  layout)
    DB=results_cadence/innovus/opt_N16/final.enc.dat
    [ -d "$DB" ] || { echo "$DB not found (run the opt_N16 Innovus flow first)"; exit 1; }
    echo "restoreDesign $DB sa_top_N16_DP_RST0_OUT_PIPE0_MAC_PIPE1; fit" > /tmp/demo_layout.tcl
    innovus -files /tmp/demo_layout.tcl ;;
  *) echo "usage: $0 sim|regr|layout"; exit 1 ;;
esac
