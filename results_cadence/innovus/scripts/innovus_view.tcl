# open a finished Innovus database in the GUI:  innovus -files scripts/gui/innovus_view.tcl
#   env INV_DIR = results_cadence/innovus/<run>   INV_TOP = top cell name
restoreDesign $::env(INV_DIR)/final.enc.dat $::env(INV_TOP)
win
fit
puts "Opened $::env(INV_DIR)"
