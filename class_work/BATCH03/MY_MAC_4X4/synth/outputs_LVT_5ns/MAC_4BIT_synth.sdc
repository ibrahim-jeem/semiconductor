# ####################################################################

#  Created by Genus(TM) Synthesis Solution 21.18-s082_1 on Sat Dec 19 12:43:08 +06 2026

# ####################################################################

set sdc_version 2.0

set_units -capacitance 1000fF
set_units -time 1000ps

# Set the current design
current_design MAC_4BIT

create_clock -name "SYS_CLOCK" -period 5.0 -waveform {0.0 2.5} [get_ports SYS_CLOCK]
set_clock_gating_check -setup 0.0 
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports SRST]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Ain[3]}]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Ain[2]}]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Ain[1]}]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Ain[0]}]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Bin[3]}]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Bin[2]}]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Bin[1]}]
set_input_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Bin[0]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[7]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[6]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[5]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[4]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[3]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[2]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[1]}]
set_output_delay -clock [get_clocks SYS_CLOCK] -add_delay 0.0 [get_ports {Y[0]}]
set_wire_load_mode "enclosed"
