# =============================================================================
# sa_top.sdc -- timing constraints for the systolic-array top level
#   The clock period is taken from the CLK_PERIOD environment variable (ns)
#   so the same file is used for the Genus period sweep and for Innovus.
# =============================================================================
if {[info exists ::env(CLK_PERIOD)]} {
    set CLK_PERIOD $::env(CLK_PERIOD)
} else {
    set CLK_PERIOD 2.0
}

create_clock -name clk -period $CLK_PERIOD [get_ports clk]
set_clock_uncertainty -setup 0.05 [get_clocks clk]
set_clock_uncertainty -hold  0.02 [get_clocks clk]
set_clock_transition 0.05 [get_clocks clk]

# I/O: the array is a block inside an SoC; budget 20 % of the cycle for the
# logic outside the block on each side.
set in_ports [remove_from_collection [all_inputs] [get_ports {clk rst_n}]]
set_input_delay  [expr {0.2 * $CLK_PERIOD}] -clock clk $in_ports
set_output_delay [expr {0.2 * $CLK_PERIOD}] -clock clk [all_outputs]

set_driving_cell -lib_cell BUFX2 -pin Y $in_ports
set_load 0.005 [all_outputs]

# asynchronous reset: assumed synchronised outside the block (reset
# synchroniser + timed recovery at SoC level)
set_false_path -from [get_ports rst_n]
