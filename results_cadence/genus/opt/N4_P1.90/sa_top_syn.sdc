# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.14-s082_1 on Fri Oct 23 08:07:18 IST 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design sa_top_N4_DP_RST0_OUT_PIPE0_MAC_PIPE1

create_clock -name "clk" -period 1.9 -waveform {0.0 0.95} [get_ports clk]
set_clock_transition 0.05 [get_clocks clk]
set_load -pin_load 0.005 [get_ports out_valid]
set_load -pin_load 0.005 [get_ports {out_row[1]}]
set_load -pin_load 0.005 [get_ports {out_row[0]}]
set_load -pin_load 0.005 [get_ports {out_data[127]}]
set_load -pin_load 0.005 [get_ports {out_data[126]}]
set_load -pin_load 0.005 [get_ports {out_data[125]}]
set_load -pin_load 0.005 [get_ports {out_data[124]}]
set_load -pin_load 0.005 [get_ports {out_data[123]}]
set_load -pin_load 0.005 [get_ports {out_data[122]}]
set_load -pin_load 0.005 [get_ports {out_data[121]}]
set_load -pin_load 0.005 [get_ports {out_data[120]}]
set_load -pin_load 0.005 [get_ports {out_data[119]}]
set_load -pin_load 0.005 [get_ports {out_data[118]}]
set_load -pin_load 0.005 [get_ports {out_data[117]}]
set_load -pin_load 0.005 [get_ports {out_data[116]}]
set_load -pin_load 0.005 [get_ports {out_data[115]}]
set_load -pin_load 0.005 [get_ports {out_data[114]}]
set_load -pin_load 0.005 [get_ports {out_data[113]}]
set_load -pin_load 0.005 [get_ports {out_data[112]}]
set_load -pin_load 0.005 [get_ports {out_data[111]}]
set_load -pin_load 0.005 [get_ports {out_data[110]}]
set_load -pin_load 0.005 [get_ports {out_data[109]}]
set_load -pin_load 0.005 [get_ports {out_data[108]}]
set_load -pin_load 0.005 [get_ports {out_data[107]}]
set_load -pin_load 0.005 [get_ports {out_data[106]}]
set_load -pin_load 0.005 [get_ports {out_data[105]}]
set_load -pin_load 0.005 [get_ports {out_data[104]}]
set_load -pin_load 0.005 [get_ports {out_data[103]}]
set_load -pin_load 0.005 [get_ports {out_data[102]}]
set_load -pin_load 0.005 [get_ports {out_data[101]}]
set_load -pin_load 0.005 [get_ports {out_data[100]}]
set_load -pin_load 0.005 [get_ports {out_data[99]}]
set_load -pin_load 0.005 [get_ports {out_data[98]}]
set_load -pin_load 0.005 [get_ports {out_data[97]}]
set_load -pin_load 0.005 [get_ports {out_data[96]}]
set_load -pin_load 0.005 [get_ports {out_data[95]}]
set_load -pin_load 0.005 [get_ports {out_data[94]}]
set_load -pin_load 0.005 [get_ports {out_data[93]}]
set_load -pin_load 0.005 [get_ports {out_data[92]}]
set_load -pin_load 0.005 [get_ports {out_data[91]}]
set_load -pin_load 0.005 [get_ports {out_data[90]}]
set_load -pin_load 0.005 [get_ports {out_data[89]}]
set_load -pin_load 0.005 [get_ports {out_data[88]}]
set_load -pin_load 0.005 [get_ports {out_data[87]}]
set_load -pin_load 0.005 [get_ports {out_data[86]}]
set_load -pin_load 0.005 [get_ports {out_data[85]}]
set_load -pin_load 0.005 [get_ports {out_data[84]}]
set_load -pin_load 0.005 [get_ports {out_data[83]}]
set_load -pin_load 0.005 [get_ports {out_data[82]}]
set_load -pin_load 0.005 [get_ports {out_data[81]}]
set_load -pin_load 0.005 [get_ports {out_data[80]}]
set_load -pin_load 0.005 [get_ports {out_data[79]}]
set_load -pin_load 0.005 [get_ports {out_data[78]}]
set_load -pin_load 0.005 [get_ports {out_data[77]}]
set_load -pin_load 0.005 [get_ports {out_data[76]}]
set_load -pin_load 0.005 [get_ports {out_data[75]}]
set_load -pin_load 0.005 [get_ports {out_data[74]}]
set_load -pin_load 0.005 [get_ports {out_data[73]}]
set_load -pin_load 0.005 [get_ports {out_data[72]}]
set_load -pin_load 0.005 [get_ports {out_data[71]}]
set_load -pin_load 0.005 [get_ports {out_data[70]}]
set_load -pin_load 0.005 [get_ports {out_data[69]}]
set_load -pin_load 0.005 [get_ports {out_data[68]}]
set_load -pin_load 0.005 [get_ports {out_data[67]}]
set_load -pin_load 0.005 [get_ports {out_data[66]}]
set_load -pin_load 0.005 [get_ports {out_data[65]}]
set_load -pin_load 0.005 [get_ports {out_data[64]}]
set_load -pin_load 0.005 [get_ports {out_data[63]}]
set_load -pin_load 0.005 [get_ports {out_data[62]}]
set_load -pin_load 0.005 [get_ports {out_data[61]}]
set_load -pin_load 0.005 [get_ports {out_data[60]}]
set_load -pin_load 0.005 [get_ports {out_data[59]}]
set_load -pin_load 0.005 [get_ports {out_data[58]}]
set_load -pin_load 0.005 [get_ports {out_data[57]}]
set_load -pin_load 0.005 [get_ports {out_data[56]}]
set_load -pin_load 0.005 [get_ports {out_data[55]}]
set_load -pin_load 0.005 [get_ports {out_data[54]}]
set_load -pin_load 0.005 [get_ports {out_data[53]}]
set_load -pin_load 0.005 [get_ports {out_data[52]}]
set_load -pin_load 0.005 [get_ports {out_data[51]}]
set_load -pin_load 0.005 [get_ports {out_data[50]}]
set_load -pin_load 0.005 [get_ports {out_data[49]}]
set_load -pin_load 0.005 [get_ports {out_data[48]}]
set_load -pin_load 0.005 [get_ports {out_data[47]}]
set_load -pin_load 0.005 [get_ports {out_data[46]}]
set_load -pin_load 0.005 [get_ports {out_data[45]}]
set_load -pin_load 0.005 [get_ports {out_data[44]}]
set_load -pin_load 0.005 [get_ports {out_data[43]}]
set_load -pin_load 0.005 [get_ports {out_data[42]}]
set_load -pin_load 0.005 [get_ports {out_data[41]}]
set_load -pin_load 0.005 [get_ports {out_data[40]}]
set_load -pin_load 0.005 [get_ports {out_data[39]}]
set_load -pin_load 0.005 [get_ports {out_data[38]}]
set_load -pin_load 0.005 [get_ports {out_data[37]}]
set_load -pin_load 0.005 [get_ports {out_data[36]}]
set_load -pin_load 0.005 [get_ports {out_data[35]}]
set_load -pin_load 0.005 [get_ports {out_data[34]}]
set_load -pin_load 0.005 [get_ports {out_data[33]}]
set_load -pin_load 0.005 [get_ports {out_data[32]}]
set_load -pin_load 0.005 [get_ports {out_data[31]}]
set_load -pin_load 0.005 [get_ports {out_data[30]}]
set_load -pin_load 0.005 [get_ports {out_data[29]}]
set_load -pin_load 0.005 [get_ports {out_data[28]}]
set_load -pin_load 0.005 [get_ports {out_data[27]}]
set_load -pin_load 0.005 [get_ports {out_data[26]}]
set_load -pin_load 0.005 [get_ports {out_data[25]}]
set_load -pin_load 0.005 [get_ports {out_data[24]}]
set_load -pin_load 0.005 [get_ports {out_data[23]}]
set_load -pin_load 0.005 [get_ports {out_data[22]}]
set_load -pin_load 0.005 [get_ports {out_data[21]}]
set_load -pin_load 0.005 [get_ports {out_data[20]}]
set_load -pin_load 0.005 [get_ports {out_data[19]}]
set_load -pin_load 0.005 [get_ports {out_data[18]}]
set_load -pin_load 0.005 [get_ports {out_data[17]}]
set_load -pin_load 0.005 [get_ports {out_data[16]}]
set_load -pin_load 0.005 [get_ports {out_data[15]}]
set_load -pin_load 0.005 [get_ports {out_data[14]}]
set_load -pin_load 0.005 [get_ports {out_data[13]}]
set_load -pin_load 0.005 [get_ports {out_data[12]}]
set_load -pin_load 0.005 [get_ports {out_data[11]}]
set_load -pin_load 0.005 [get_ports {out_data[10]}]
set_load -pin_load 0.005 [get_ports {out_data[9]}]
set_load -pin_load 0.005 [get_ports {out_data[8]}]
set_load -pin_load 0.005 [get_ports {out_data[7]}]
set_load -pin_load 0.005 [get_ports {out_data[6]}]
set_load -pin_load 0.005 [get_ports {out_data[5]}]
set_load -pin_load 0.005 [get_ports {out_data[4]}]
set_load -pin_load 0.005 [get_ports {out_data[3]}]
set_load -pin_load 0.005 [get_ports {out_data[2]}]
set_load -pin_load 0.005 [get_ports {out_data[1]}]
set_load -pin_load 0.005 [get_ports {out_data[0]}]
set_false_path -from [get_ports rst_n]
group_path -weight 1.000000 -name cg_enable_group_clk -through [list \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/enable}]  \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/enable}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/enable}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/enable}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/enable}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/enable}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/enable}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/enable}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/enable}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/enable}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/enable}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/RC_CGIC_INST/E}]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/enable}]  \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/enable}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/enable}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/enable}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/enable}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/enable}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/enable}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/enable}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/enable}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/enable}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/enable}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/RC_CGIC_INST/E}]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/enable}]  \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/enable}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/enable}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/enable}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/enable}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/enable}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/enable}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/enable}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/enable}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/enable}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/enable}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/RC_CGIC_INST/E}]  \
  [get_pins RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11087/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11087/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11087/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11088/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11088/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11088/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11089/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11089/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11089/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11090/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11090/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11090/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11091/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11091/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11091/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11092/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11092/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11092/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11093/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11093/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11093/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11094/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11094/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11094/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11095/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11095/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11095/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11096/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11096/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11096/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11097/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11097/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11097/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11098/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11098/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11098/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11099/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11099/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11099/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11100/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11100/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11100/RC_CGIC_INST/E]  \
  [get_pins RC_CG_HIER_INST0/enable]  \
  [get_pins RC_CG_HIER_INST0/RC_CGIC_INST/E]  \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/enable}]  \
  [get_pins {g_r[0].g_c[0].u_pe/RC_CG_HIER_INST5/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/enable}]  \
  [get_pins {g_r[0].g_c[1].u_pe/RC_CG_HIER_INST8/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/enable}]  \
  [get_pins {g_r[0].g_c[2].u_pe/RC_CG_HIER_INST11/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST13/RC_CGIC_INST/E}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/enable}]  \
  [get_pins {g_r[0].g_c[3].u_pe/RC_CG_HIER_INST14/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/enable}]  \
  [get_pins {g_r[1].g_c[0].u_pe/RC_CG_HIER_INST17/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/enable}]  \
  [get_pins {g_r[1].g_c[1].u_pe/RC_CG_HIER_INST20/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/enable}]  \
  [get_pins {g_r[1].g_c[2].u_pe/RC_CG_HIER_INST23/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST25/RC_CGIC_INST/E}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/enable}]  \
  [get_pins {g_r[1].g_c[3].u_pe/RC_CG_HIER_INST26/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/enable}]  \
  [get_pins {g_r[2].g_c[0].u_pe/RC_CG_HIER_INST29/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/enable}]  \
  [get_pins {g_r[2].g_c[1].u_pe/RC_CG_HIER_INST32/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/enable}]  \
  [get_pins {g_r[2].g_c[2].u_pe/RC_CG_HIER_INST35/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST37/RC_CGIC_INST/E}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/enable}]  \
  [get_pins {g_r[2].g_c[3].u_pe/RC_CG_HIER_INST38/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST40/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/enable}]  \
  [get_pins {g_r[3].g_c[0].u_pe/RC_CG_HIER_INST42/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/enable}]  \
  [get_pins {g_r[3].g_c[1].u_pe/RC_CG_HIER_INST43/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/enable}]  \
  [get_pins {g_r[3].g_c[2].u_pe/RC_CG_HIER_INST46/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST49/RC_CGIC_INST/E}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/enable}]  \
  [get_pins {g_r[3].g_c[3].u_pe/RC_CG_HIER_INST50/RC_CGIC_INST/E}]  \
  [get_pins RC_CG_DECLONE_HIER_INST/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11087/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11087/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11088/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11088/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11089/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11089/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11090/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11090/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11091/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11091/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11092/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11092/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11093/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11093/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11094/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11094/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11095/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11095/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11096/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11096/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11097/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11097/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11098/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11098/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11099/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11099/RC_CGIC_INST/E]  \
  [get_pins RC_CG_DECLONE_HIER_INST11100/enable]  \
  [get_pins RC_CG_DECLONE_HIER_INST11100/RC_CGIC_INST/E] ]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports in_valid]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports in_first]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports in_last]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[31]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[30]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[29]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[28]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[27]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[26]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[25]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[24]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[23]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[22]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[21]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[20]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[19]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[18]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[17]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[16]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[15]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[14]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[13]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[12]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[11]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[10]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[9]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[8]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[7]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[6]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[5]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[4]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[3]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[2]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[1]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {a_in[0]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[31]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[30]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[29]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[28]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[27]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[26]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[25]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[24]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[23]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[22]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[21]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[20]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[19]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[18]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[17]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[16]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[15]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[14]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[13]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[12]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[11]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[10]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[9]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[8]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[7]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[6]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[5]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[4]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[3]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[2]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[1]}]
set_input_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {b_in[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports out_valid]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_row[1]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_row[0]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[127]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[126]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[125]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[124]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[123]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[122]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[121]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[120]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[119]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[118]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[117]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[116]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[115]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[114]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[113]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[112]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[111]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[110]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[109]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[108]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[107]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[106]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[105]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[104]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[103]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[102]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[101]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[100]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[99]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[98]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[97]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[96]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[95]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[94]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[93]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[92]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[91]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[90]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[89]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[88]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[87]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[86]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[85]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[84]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[83]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[82]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[81]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[80]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[79]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[78]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[77]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[76]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[75]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[74]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[73]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[72]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[71]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[70]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[69]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[68]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[67]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[66]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[65]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[64]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[63]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[62]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[61]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[60]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[59]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[58]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[57]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[56]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[55]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[54]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[53]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[52]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[51]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[50]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[49]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[48]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[47]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[46]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[45]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[44]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[43]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[42]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[41]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[40]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[39]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[38]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[37]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[36]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[35]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[34]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[33]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[32]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[31]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[30]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[29]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[28]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[27]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[26]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[25]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[24]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[23]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[22]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[21]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[20]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[19]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[18]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[17]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[16]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[15]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[14]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[13]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[12]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[11]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[10]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[9]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[8]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[7]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[6]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[5]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[4]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[3]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[2]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[1]}]
set_output_delay -clock [get_clocks clk] -add_delay 0.38 [get_ports {out_data[0]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports in_valid]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports in_first]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports in_last]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[31]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[30]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[29]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[28]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[27]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[26]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[25]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[24]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[23]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[22]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[21]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[20]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[19]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[18]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[17]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[16]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[15]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[14]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[13]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[12]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[11]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[10]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[9]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[8]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[7]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[6]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[5]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[4]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[3]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[2]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[1]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {a_in[0]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[31]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[30]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[29]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[28]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[27]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[26]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[25]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[24]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[23]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[22]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[21]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[20]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[19]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[18]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[17]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[16]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[15]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[14]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[13]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[12]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[11]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[10]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[9]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[8]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[7]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[6]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[5]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[4]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[3]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[2]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[1]}]
set_driving_cell -lib_cell BUFX2 -library slow -pin "Y" [get_ports {b_in[0]}]
set_clock_uncertainty -setup 0.05 [get_clocks clk]
set_clock_uncertainty -hold 0.02 [get_clocks clk]
