# =============================================================================
# power.tcl -- gate-level power of a synthesised sa_top netlist (Genus)
#
#   Environment variables
#     NETLIST     synthesised netlist (from syn.tcl)
#     TOP         top module name in the netlist
#     CLK_PERIOD  clock period (ns) -- must match the VCD's clock
#     VCD         Xcelium VCD of the random-data workload (scope tb_sa_top.dut)
#     LIB         typical | slow                              (typical)
#     OUTDIR      output directory
#
#   Power is reported at the given corner with switching activity annotated
#   from the RTL simulation VCD (registers + ports; internal nets propagated).
#   Timing at the same corner is also reported (TT Fmax).
# =============================================================================
proc envd {name def} { if {[info exists ::env($name)]} { return $::env($name) } { return $def } }

set NETLIST $::env(NETLIST)
set TOP     $::env(TOP)
set PER     $::env(CLK_PERIOD)
set VCD     $::env(VCD)
set LIB     [envd LIB typical]
set OUTDIR  $::env(OUTDIR)
set ROOT    [pwd]
file mkdir $OUTDIR

set PDK /home/install/FOUNDRY/digital/45nm/dig
set_db init_lib_search_path [list $PDK/lib $PDK/lef]
set_db library     [list $LIB.lib]
set_db lef_library [list $PDK/lef/gsclib045_tech.lef $PDK/lef/gsclib045_macro.lef]
set_db qrc_tech_file $PDK/qx/qrcTechFile
set_db interconnect_mode ple

read_netlist $NETLIST
set_top_module $TOP
set ::env(CLK_PERIOD) $PER
read_sdc $ROOT/constraints/sa_top.sdc

# switching activity from simulation
read_vcd -vcd_scope tb_sa_top.dut $VCD

report_timing -max_paths 1 > $OUTDIR/timing_$LIB.rpt
report_power                > $OUTDIR/power_$LIB.rpt
report_power -by_hierarchy -levels 2 > $OUTDIR/power_${LIB}_hier.rpt

if {[catch {set wns [get_db [get_db designs] .slack]}]} { set wns NA }
set fp [open $OUTDIR/power_${LIB}_summary.txt w]
puts $fp "LIB=$LIB PER=$PER WNS=$wns VCD=$VCD"
close $fp
exit
