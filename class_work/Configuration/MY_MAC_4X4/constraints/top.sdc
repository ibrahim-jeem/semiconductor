# Create clock (100 MHz)
#create_clock -name SYS_CLOCK -period 10.000 [get_ports SYS_CLOCK]
create_clock -name SYS_CLOCK -period 2.000 [get_ports SYS_CLOCK]

# Define data inputs (exclude clock)
set data_inputs [remove_from_collection [all_inputs] [get_ports SYS_CLOCK]]

# Input delay (same for setup & hold)
set_input_delay 0.0 -clock SYS_CLOCK $data_inputs

# Output delay (same for setup & hold)
set_output_delay 0.0 -clock SYS_CLOCK [all_outputs]

