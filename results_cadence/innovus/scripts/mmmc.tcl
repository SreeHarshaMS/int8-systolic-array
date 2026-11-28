# =============================================================================
# mmmc.tcl -- multi-mode multi-corner setup for Innovus (gsclib045)
#   setup : slow  (SS, 1.08 V, 125 C)
#   hold  : fast  (FF) and typical
#   power : typical (TT, 1.2 V, 25 C)
#   RC    : QRC tech file (typical)
#   SDC   : $::env(PNR_SDC)  (Genus-written constraints)
# =============================================================================
set PDK /home/install/FOUNDRY/digital/45nm/dig

create_library_set -name ss_lib -timing [list $PDK/lib/slow.lib]
create_library_set -name tt_lib -timing [list $PDK/lib/typical.lib]
create_library_set -name ff_lib -timing [list $PDK/lib/fast.lib]

create_rc_corner -name rc_typ -qx_tech_file $PDK/qx/qrcTechFile -T 25

create_delay_corner -name ss_dc -library_set ss_lib -rc_corner rc_typ
create_delay_corner -name tt_dc -library_set tt_lib -rc_corner rc_typ
create_delay_corner -name ff_dc -library_set ff_lib -rc_corner rc_typ

create_constraint_mode -name func -sdc_files [list $::env(PNR_SDC)]

create_analysis_view -name ss_view -constraint_mode func -delay_corner ss_dc
create_analysis_view -name tt_view -constraint_mode func -delay_corner tt_dc
create_analysis_view -name ff_view -constraint_mode func -delay_corner ff_dc

set_analysis_view -setup [list ss_view] -hold [list ff_view tt_view]
