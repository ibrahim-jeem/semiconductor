# ==========================================
# Project 1C - ALU Synthesis
# Technology: Sky130
# Corner: Slow (SS, 1.62V, 125C)
# ==========================================

# Library and RTL search paths
set_db init_lib_search_path lib/
set_db init_hdl_search_path ../../rtl/

# Read slow-corner standard cell library
read_libs lib/slow_lib/sky130_ss_1.62_125_nldm.lib

# Read and elaborate RTL
read_hdl -sv ../../rtl/alu_1c.sv
elaborate

# Read timing constraints
read_sdc ../../constraints/alu_1c.sdc

# Synthesis effort
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium

# Synthesis
syn_generic
syn_map
syn_opt

# Reports
report_timing > reports/report_timing.rpt
report_power  > reports/report_power.rpt
report_area   > reports/report_area.rpt
report_qor    > reports/report_qor.rpt
report_gates -power > reports/report_gates.rpt

# Output files
write_hdl > outputs/alu_1c_netlist.v
write_sdc > outputs/alu_1c_sdc.sdc
write_sdf -timescale ns -nonegchecks -recrem split -edges check_edge -setuphold split > outputs/alu_1c_delays.sdf

gui_show
