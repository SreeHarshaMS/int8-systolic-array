# =============================================================================
# syn.tcl -- Genus synthesis of sa_top (gpdk045 / gsclib045, slow corner)
#
#   Environment variables
#     N           array size                        (8)
#     CLK_PERIOD  target clock period in ns         (2.0)
#     DP_RST      1 = reset on data-path registers  (1)
#     OUT_PIPE    1 = register after read-out mux   (0)
#     MAC_PIPE    1 = product register in each PE   (0)
#     CG          1 = insert clock gating           (0)
#     OUTDIR      output directory                  (results_cadence/genus/run)
#
#   genus -no_gui -batch -files scripts/genus/syn.tcl
# =============================================================================
proc envd {name def} { if {[info exists ::env($name)]} { return $::env($name) } { return $def } }

set N        [envd N 8]
set PER      [envd CLK_PERIOD 2.0]
set DPR      [envd DP_RST 1]
set OPIPE    [envd OUT_PIPE 0]
set MPIPE    [envd MAC_PIPE 0]
set CG       [envd CG 0]
set OUTDIR   [envd OUTDIR results_cadence/genus/run]
set ROOT     [pwd]
file mkdir $OUTDIR

set PDK      /home/install/FOUNDRY/digital/45nm/dig
set_db init_lib_search_path [list $PDK/lib $PDK/lef]
set_db init_hdl_search_path [list $ROOT/rtl]
set_db max_cpus_per_server [envd CPUS 4]
set_db information_level 7
set_db hdl_track_filename_row_col true
# per-run formal-verification data (fv_map netlist etc.) for Conformal LEC
set_db verification_directory $OUTDIR/fv

# ---- libraries --------------------------------------------------------------
set_db library     [list slow.lib]
set_db lef_library [list $PDK/lef/gsclib045_tech.lef $PDK/lef/gsclib045_macro.lef]
set_db qrc_tech_file $PDK/qx/qrcTechFile
set_db interconnect_mode ple

# keep the PE hierarchy (VCD name mapping, LEC, per-PE reports)
set_db auto_ungroup none

if {$CG} {
    set_db lp_insert_clock_gating true
}

# ---- read / elaborate -------------------------------------------------------
read_hdl -sv [list pe.v sa_top.v]
elaborate sa_top -parameters [list [list N $N] [list DP_RST $DPR] [list OUT_PIPE $OPIPE] [list MAC_PIPE $MPIPE]]
set top [get_db designs]
set TOP [get_db $top .name]
puts "INFO: elaborated top = $TOP (N=$N DP_RST=$DPR OUT_PIPE=$OPIPE MAC_PIPE=$MPIPE CG=$CG PER=$PER)"
check_design -unresolved > $OUTDIR/check_design.rpt
if {$CG} {
    # gate register banks of >= 4 flops that share an enable (PE operand,
    # accumulator and result registers are enabled only on valid beats)
    set_db $top .lp_clock_gating_min_flops 4
}

set ::env(CLK_PERIOD) $PER
read_sdc $ROOT/constraints/sa_top.sdc
report_timing -lint > $OUTDIR/timing_lint.rpt

# ---- synthesis --------------------------------------------------------------
set_db syn_generic_effort high
set_db syn_map_effort     high
set_db syn_opt_effort     high

syn_generic
syn_map
syn_opt

# ---- reports ----------------------------------------------------------------
report_timing -max_paths 10          > $OUTDIR/timing.rpt
report_timing -max_paths 1 -nworst 1 > $OUTDIR/timing_worst.rpt
report_area                          > $OUTDIR/area.rpt
report_area -min_count 1000 -depth 2 > $OUTDIR/area_hier.rpt
report_gates                         > $OUTDIR/gates.rpt
report_qor                           > $OUTDIR/qor.rpt
report_dp                            > $OUTDIR/datapath.rpt
if {$CG} { report_clock_gating       > $OUTDIR/clock_gating.rpt }
report_power                         > $OUTDIR/power_ss_default.rpt

# numbers for the CSV
if {[catch {set wns [get_db [get_db designs] .slack]}]} { set wns NA }
if {[catch {set area [get_db [get_db designs] .area]}]} { set area NA }
set cells [llength [get_db insts]]
if {[catch {set seqs [llength [get_db insts -if {.is_sequential == true}]]}]} { set seqs NA }
set fp [open $OUTDIR/summary.txt w]
puts $fp "N=$N PER=$PER DP_RST=$DPR OUT_PIPE=$OPIPE MAC_PIPE=$MPIPE CG=$CG WNS=$wns AREA=$area CELLS=$cells SEQ=$seqs"
close $fp
puts "SUMMARY: N=$N PER=$PER WNS=$wns AREA=$area CELLS=$cells SEQ=$seqs"

# ---- outputs ----------------------------------------------------------------
write_hdl > $OUTDIR/sa_top_netlist.v
write_sdc > $OUTDIR/sa_top_syn.sdc
write_sdf -timescale ns > $OUTDIR/sa_top.sdf
write_do_lec -golden_design rtl -revised_design $OUTDIR/sa_top_netlist.v \
             -logfile $OUTDIR/lec.log > $OUTDIR/rtl2final.lec.do
write_db $OUTDIR/sa_top_syn.db
exit
