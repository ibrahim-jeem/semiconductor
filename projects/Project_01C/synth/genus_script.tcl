# Run from the synth directory, or set PROJECT_ROOT before launching Genus.
set PROJECT_ROOT [file normalize [file join [file dirname [info script]] ..]]
set RTL_FILE "$PROJECT_ROOT/rtl/alu_1c.sv"
set SDC_FILE "$PROJECT_ROOT/constraints/alu_1c.sdc"
set REPORT_DIR "$PROJECT_ROOT/synth/reports"
set OUTPUT_DIR "$PROJECT_ROOT/synth/outputs"
file mkdir $REPORT_DIR
file mkdir $OUTPUT_DIR

# LIB_FILES may be supplied by the launch environment. Otherwise search the
# technology's copied library tree for a typical-corner .lib file.
if {[info exists ::env(LIB_FILES)] && $::env(LIB_FILES) ne ""} {
    set LIB_FILES $::env(LIB_FILES)
} else {
    set LIB_FILES [concat \
        [glob -nocomplain "$PROJECT_ROOT/synth/lib/typ_lib/*.lib"] \
        [glob -nocomplain "$PROJECT_ROOT/synth/lib/*tt*.lib"] \
        [glob -nocomplain "$PROJECT_ROOT/synth/lib/*typ*.lib"] \
        [glob -nocomplain "$PROJECT_ROOT/synth/lib/*.lib"]]
}
if {[llength $LIB_FILES] == 0} {
    error "No Liberty .lib file found. Set LIB_FILES to the PDK typical-corner Liberty file."
}

set_db init_lib_search_path [list [file dirname [lindex $LIB_FILES 0]]]
read_libs $LIB_FILES
read_hdl -sv $RTL_FILE
elaborate alu_1c
read_sdc $SDC_FILE

set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium
syn_generic
syn_map
syn_opt

report_timing > "$REPORT_DIR/report_timing.rpt"
report_power  > "$REPORT_DIR/report_power.rpt"
report_area   > "$REPORT_DIR/report_area.rpt"
report_qor    > "$REPORT_DIR/report_qor.rpt"
report_gates -power > "$REPORT_DIR/report_gates.rpt"

write_hdl > "$OUTPUT_DIR/alu_1c_netlist.v"
write_sdc > "$OUTPUT_DIR/alu_1c_mapped.sdc"
write_sdf -timescale ns -nonegchecks -recrem split -edges check_edge -setuphold split > "$OUTPUT_DIR/alu_1c_delays.sdf"
