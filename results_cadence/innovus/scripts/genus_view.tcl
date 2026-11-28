# open a synthesised Genus database in the GUI:  genus -gui -files scripts/gui/genus_view.tcl
#   env GEN_DB = results_cadence/genus/<tag>/N<N>_P<T>/sa_top_syn.db
read_db $::env(GEN_DB)
gui_show
report_timing -max_paths 1
report_area
