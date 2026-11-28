# =============================================================================
# fix_antenna.tcl -- repair process-antenna violations on a finished database
#   env INV_DIR (run directory), INV_TOP (top cell)
#   innovus -nowin -files scripts/innovus/fix_antenna.tcl
# Removes fillers, re-routes with antenna diode insertion / layer hopping,
# re-inserts fillers and regenerates every sign-off report of pnr.tcl.
# =============================================================================
set OUT $::env(INV_DIR)
setMultiCpuUsage -localCpu 8
restoreDesign $OUT/final.enc.dat $::env(INV_TOP)
verifyProcessAntenna -report $OUT/rpt/verify_antenna_before_fix.rpt
deleteFiller -prefix FILLER
setNanoRouteMode -drouteFixAntenna true -routeInsertAntennaDiode true -routeAntennaCellName ANTENNA
setNanoRouteMode -routeWithTimingDriven true -routeWithSiDriven true
routeDesign
setExtractRCMode -engine postRoute -effortLevel medium
setAnalysisMode -analysisType onChipVariation -cppr both
setOptMode -addInstancePrefix ANT_
optDesign -postRoute -outDir $OUT/rpt/postroute_antfix
optDesign -postRoute -hold -outDir $OUT/rpt/postroute_antfix_hold
addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER
ecoRoute
verify_drc -limit 100000 -report $OUT/rpt/verify_drc.rpt
verifyConnectivity -type all -error 100000 -report $OUT/rpt/verify_conn.rpt
verifyProcessAntenna -report $OUT/rpt/verify_antenna.rpt
timeDesign -postRoute -outDir $OUT/rpt/time_setup -prefix final
timeDesign -postRoute -hold -outDir $OUT/rpt/time_hold -prefix final
report_timing -max_paths 10 > $OUT/rpt/timing_setup_ss.rpt
summaryReport -noHtml -outfile $OUT/rpt/summary.rpt
reportGateCount -level 0 -outfile $OUT/rpt/gate_count.rpt
report_area > $OUT/rpt/area.rpt
checkFPlan -reportUtil > $OUT/rpt/util.rpt
set_analysis_view -setup [list tt_view] -hold [list ff_view]
timeDesign -postRoute -outDir $OUT/rpt/time_setup_tt -prefix final_tt
set_analysis_view -setup [list ss_view] -hold [list ff_view tt_view]
set_power_analysis_mode -reset
set_power_analysis_mode -method static -analysis_view tt_view -corner max
if {[info exists ::env(VCD)] && [file exists $::env(VCD)]} {
    read_activity_file -format VCD -scope tb_sa_top/dut $::env(VCD)
}
report_power -outfile $OUT/rpt/power_tt.rpt
saveNetlist $OUT/sa_top_pnr.v
defOut -floorplan -netlist -routing $OUT/sa_top.def
streamOut $OUT/sa_top.gds -units 2000 -mode ALL
saveDesign $OUT/final.enc
exit
