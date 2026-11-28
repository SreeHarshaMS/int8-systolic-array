#!/bin/bash
# open_all.sh -- launch SimVision, Innovus, Genus and Conformal GUIs on the results
cd ~/systolic_mm_run
G="bash scripts/gui/cds_gui.sh"
( cd results_cadence/xcelium/wave_N4 && nohup bash ~/systolic_mm_run/scripts/gui/cds_gui.sh simvision waves.shm -input ~/systolic_mm_run/scripts/xcelium/wave_view.tcl > /tmp/user_simv.log 2>&1 & )
INV_DIR=results_cadence/innovus/opt_N16 INV_TOP=sa_top_N16_DP_RST0_OUT_PIPE0_MAC_PIPE1 \
  nohup $G innovus -files scripts/gui/innovus_view.tcl -log /tmp/user_inv_gui > /dev/null 2>&1 &
GEN_DB=results_cadence/genus/opt/N8_P1.90/sa_top_syn.db \
  nohup $G genus -gui -files scripts/gui/genus_view.tcl -log /tmp/user_gen_gui > /dev/null 2>&1 &
grep -v "^exit" results_cadence/lec/base_N8/rtl2final.lec.do > /tmp/user_lec_gui.do
nohup $G lec -XL -gui -dofile /tmp/user_lec_gui.do > /dev/null 2>&1 &
sleep 5
ps -u user -o etime,args | grep -E "simvision|innovus -files scripts/gui|genus -gui|lec -XL -gui" | grep -v grep | cut -c1-100
