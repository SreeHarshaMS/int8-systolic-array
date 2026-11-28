# =============================================================================
# pnr.tcl -- Innovus (21.1, legacy UI) place & route of sa_top on gsclib045
#
#   Environment variables
#     NETLIST   Genus netlist             PNR_SDC  Genus SDC
#     TOP       top module name           OUTDIR   output directory
#     UTIL      initial core utilisation  (0.70)
#     VCD       RTL VCD for power (scope tb_sa_top/dut), optional
#     CPUS      threads (8)
#
#   xvfb-run -a innovus -files scripts/innovus/pnr.tcl -log <dir>/innovus
#   (GUI mode under a virtual X server so the layout snapshot can be taken)
# =============================================================================
proc envd {name def} { if {[info exists ::env($name)]} { return $::env($name) } { return $def } }
set OUT   $::env(OUTDIR)
set UTIL  [envd UTIL 0.70]
set PDK   /home/install/FOUNDRY/digital/45nm/dig
file mkdir $OUT/rpt

setMultiCpuUsage -localCpu [envd CPUS 8]

# ---- init --------------------------------------------------------------------
set init_verilog    $::env(NETLIST)
set init_top_cell   $::env(TOP)
# dig/lef/gsclib045_tech.lef has no DEFAULT vias (NanoRoute NRDB-158);
# LIBS/lef/gsclib045.fixed2.lef = same tech + 487 cells + 78 DEFAULT vias
set init_lef_file   [list /home/install/FOUNDRY/digital/45nm/LIBS/lef/gsclib045.fixed2.lef]
set init_mmmc_file  [file normalize scripts/innovus/mmmc.tcl]
set init_pwr_net    VDD
set init_gnd_net    VSS
init_design
setDesignMode -process 45

# ---- floorplan + power grid ----------------------------------------------------
floorPlan -site CoreSite -r 1.0 $UTIL 8.0 8.0 8.0 8.0
globalNetConnect VDD -type pgpin -pin VDD -inst * -override
globalNetConnect VSS -type pgpin -pin VSS -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

addRing -nets {VDD VSS} -type core_rings -follow core \
        -layer {top Metal9 bottom Metal9 left Metal8 right Metal8} \
        -width 1.8 -spacing 0.8 -offset 0.8
addStripe -nets {VDD VSS} -layer Metal8 -direction vertical \
        -width 1.0 -spacing 0.8 -set_to_set_distance 40 -start_from left -start_offset 10
addStripe -nets {VDD VSS} -layer Metal9 -direction horizontal \
        -width 1.0 -spacing 0.8 -set_to_set_distance 40 -start_from bottom -start_offset 10
sroute -connect {corePin} -nets {VDD VSS} -corePinTarget {ring stripe}
saveDesign $OUT/fp.enc

# ---- placement ---------------------------------------------------------------
setPlaceMode -place_global_place_io_pins true
setTieHiLoMode -cell {TIEHI TIELO} -maxFanout 8
setOptMode -fixFanoutLoad true -addInstancePrefix PLC_
place_opt_design -out_dir $OUT/rpt/place
addTieHiLo
checkPlace $OUT/rpt/checkPlace.rpt

# ---- CTS -----------------------------------------------------------------------
set_ccopt_property buffer_cells   {CLKBUFX2 CLKBUFX3 CLKBUFX4 CLKBUFX6 CLKBUFX8 CLKBUFX12 CLKBUFX16 CLKBUFX20}
set_ccopt_property inverter_cells {CLKINVX1 CLKINVX2 CLKINVX3 CLKINVX4 CLKINVX6 CLKINVX8 CLKINVX12 CLKINVX16 CLKINVX20}
set_ccopt_property use_inverters auto
# clock-tree targets for the SS corner (the SDC's 0.05 ns ideal clock
# transition is only a pre-CTS model and is too tight for a real tree)
set_ccopt_property target_max_trans 0.15
set_ccopt_property target_skew 0.05
create_ccopt_clock_tree_spec -file $OUT/ccopt.spec
source $OUT/ccopt.spec
ccopt_design -outDir $OUT/rpt/cts
report_ccopt_clock_trees -file $OUT/rpt/clock_trees.rpt
report_ccopt_skew_groups -file $OUT/rpt/skew_groups.rpt
setOptMode -addInstancePrefix CTSH_
optDesign -postCTS -hold -outDir $OUT/rpt/postcts_hold

# ---- routing -------------------------------------------------------------------
setNanoRouteMode -routeWithTimingDriven true -routeWithSiDriven true \
                 -routeTopRoutingLayer 9 -routeBottomRoutingLayer 1
# process-antenna repair: layer hopping + ANTENNA diode insertion
setNanoRouteMode -drouteFixAntenna true -routeInsertAntennaDiode true \
                 -routeAntennaCellName ANTENNA
routeDesign -globalDetail
# QRC tech file only (no cap table) -> medium effort (integrated TQuantus)
setExtractRCMode -engine postRoute -effortLevel medium
setAnalysisMode -analysisType onChipVariation -cppr both
setOptMode -addInstancePrefix PR_
optDesign -postRoute -outDir $OUT/rpt/postroute
setOptMode -addInstancePrefix PRH_
optDesign -postRoute -hold -outDir $OUT/rpt/postroute_hold

# ---- fillers + checks ------------------------------------------------------------
addFiller -cell {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} -prefix FILLER
ecoRoute
verify_drc -limit 100000 -report $OUT/rpt/verify_drc.rpt
verifyConnectivity -type all -error 100000 -report $OUT/rpt/verify_conn.rpt
verifyProcessAntenna -report $OUT/rpt/verify_antenna.rpt

# ---- signoff-style reports ----------------------------------------------------
timeDesign -postRoute -outDir $OUT/rpt/time_setup -prefix final
timeDesign -postRoute -hold -outDir $OUT/rpt/time_hold -prefix final
report_timing -max_paths 10 > $OUT/rpt/timing_setup_ss.rpt
summaryReport -noHtml -outfile $OUT/rpt/summary.rpt
reportGateCount -level 0 -outfile $OUT/rpt/gate_count.rpt
report_area > $OUT/rpt/area.rpt
checkFPlan -reportUtil > $OUT/rpt/util.rpt

# timing at the typical corner (for TT Fmax)
set_analysis_view -setup [list tt_view] -hold [list ff_view]
timeDesign -postRoute -outDir $OUT/rpt/time_setup_tt -prefix final_tt
report_timing -max_paths 3 > $OUT/rpt/timing_setup_tt.rpt
set_analysis_view -setup [list ss_view] -hold [list ff_view tt_view]

# ---- power (typical corner, VCD activity) -------------------------------------
set_power_analysis_mode -reset
set_power_analysis_mode -method static -analysis_view tt_view -corner max \
                        -create_binary_db false -write_static_currents false
if {[info exists ::env(VCD)] && [file exists $::env(VCD)]} {
    read_activity_file -format VCD -scope tb_sa_top/dut $::env(VCD)
}
report_power -outfile $OUT/rpt/power_tt.rpt
report_power -hierarchy 1 -outfile $OUT/rpt/power_tt_hier.rpt

# ---- outputs -------------------------------------------------------------------
saveNetlist $OUT/sa_top_pnr.v
write_sdf -view ss_view $OUT/sa_top_pnr_ss.sdf
defOut -floorplan -netlist -routing $OUT/sa_top.def
streamOut $OUT/sa_top.gds -units 2000 -mode ALL
saveDesign $OUT/final.enc

# ---- layout snapshot (needs a display; run under xvfb-run) --------------------
if {[catch {
    win
    fit
    setLayerPreference allM -isVisible 1
    dumpToGIF $OUT/layout.gif
    setLayerPreference allM -isVisible 0
    setLayerPreference node_layer -isVisible 0
    dumpToGIF $OUT/layout_placement.gif
} err]} { puts "SNAPSHOT-FAILED: $err" }
exit
