add_search_path ./lib_gpdk045/lib ./lib_gpdk045/lib_hvt ./lib_gpdk045/lib_lvt -library -both
read_library -liberty -both \
    /home/B3_Ibrahim/BATCH03/MY_MAC_4X4/synth/lib_gpdk045/lib/slow_vdd1v0_basicCells.lib \
    /home/B3_Ibrahim/BATCH03/MY_MAC_4X4/synth/lib_gpdk045/lib_hvt/slow_vdd1v0_basicCells_hvt.lib \
    /home/B3_Ibrahim/BATCH03/MY_MAC_4X4/synth/lib_gpdk045/lib_lvt/slow_vdd1v0_basicCells_lvt.lib

