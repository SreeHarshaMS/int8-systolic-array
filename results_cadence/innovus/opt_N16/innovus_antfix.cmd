#######################################################
#                                                     
#  Innovus Command Logging File                     
#  Created on Wed Oct 28 17:12:17 2026                
#                                                     
#######################################################

#@(#)CDS: Innovus v21.15-s110_1 (64bit) 09/23/2022 13:08 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: NanoRoute 21.15-s110_1 NR220912-2004/21_15-UB (database version 18.20.592) {superthreading v2.17}
#@(#)CDS: AAE 21.15-s039 (64bit) 09/23/2022 (Linux 3.10.0-693.el7.x86_64)
#@(#)CDS: CTE 21.15-s038_1 () Sep 20 2022 11:42:13 ( )
#@(#)CDS: SYNTECH 21.15-s012_1 () Sep  5 2022 10:25:51 ( )
#@(#)CDS: CPE v21.15-s076
#@(#)CDS: IQuantus/TQuantus 21.1.1-s867 (64bit) Sun Jun 26 22:12:54 PDT 2022 (Linux 3.10.0-693.el7.x86_64)

set_global _enable_mmmc_by_default_flow      $CTE::mmmc_default
suppressMessage ENCEXT-2799
getVersion
getVersion
getVersion
setMultiCpuUsage -localCpu 8
restoreDesign results_cadence/innovus/opt_N16/final.enc.dat sa_top_N16_DP_RST0_OUT_PIPE0_MAC_PIPE1
verifyProcessAntenna -report results_cadence/innovus/opt_N16/rpt/verify_antenna_before_fix.rpt
deleteFiller -prefix FILLER
setNanoRouteMode -drouteFixAntenna true -routeInsertAntennaDiode true -routeAntennaCellName ANTENNA
setNanoRouteMode -routeWithTimingDriven true -routeWithSiDriven true
routeDesign
setExtractRCMode -engine postRoute -effortLevel medium
setAnalysisMode -analysisType onChipVariation -cppr both
setOptMode -addInstancePrefix ANT_
optDesign -postRoute -outDir results_cadence/innovus/opt_N16/rpt/postroute_antfix
optDesign -postRoute -hold -outDir results_cadence/innovus/opt_N16/rpt/postroute_antfix_hold
addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER
ecoRoute
verify_drc -limit 100000 -report results_cadence/innovus/opt_N16/rpt/verify_drc.rpt
verifyConnectivity -type all -error 100000 -report results_cadence/innovus/opt_N16/rpt/verify_conn.rpt
verifyProcessAntenna -report results_cadence/innovus/opt_N16/rpt/verify_antenna.rpt
timeDesign -postRoute -outDir results_cadence/innovus/opt_N16/rpt/time_setup -prefix final
timeDesign -postRoute -hold -outDir results_cadence/innovus/opt_N16/rpt/time_hold -prefix final
report_timing -max_paths 10 > $OUT/rpt/timing_setup_ss.rpt
summaryReport -noHtml -outfile results_cadence/innovus/opt_N16/rpt/summary.rpt
reportGateCount -level 0 -outfile results_cadence/innovus/opt_N16/rpt/gate_count.rpt
report_area > results_cadence/innovus/opt_N16/rpt/area.rpt
checkFPlan -reportUtil > results_cadence/innovus/opt_N16/rpt/util.rpt
set_analysis_view -setup [list tt_view] -hold [list ff_view]
timeDesign -postRoute -outDir results_cadence/innovus/opt_N16/rpt/time_setup_tt -prefix final_tt
set_analysis_view -setup [list ss_view] -hold [list ff_view tt_view]
set_power_analysis_mode -reset
set_power_analysis_mode -method static -analysis_view tt_view -corner max
read_activity_file -format VCD -scope tb_sa_top/dut results_cadence/power/opt_N16/sa_power.vcd
report_power -outfile results_cadence/innovus/opt_N16/rpt/power_tt.rpt
saveNetlist results_cadence/innovus/opt_N16/sa_top_pnr.v
defOut -floorplan -netlist -routing results_cadence/innovus/opt_N16/sa_top.def
streamOut results_cadence/innovus/opt_N16/sa_top.gds -units 2000 -mode ALL
saveDesign results_cadence/innovus/opt_N16/final.enc
