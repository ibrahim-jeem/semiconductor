#!/bin/chs -f

# check command line arguments
if ($#argv != 3) then
    echo "Usage: csh setup.sh projectname path technology"
    echo "Technology: gpdk045 or sky130"
    exit 1
endif
 
# read user input
set PROJECT_NAME = "$argv[1]"
set BASE_PATH = "$argv[2]"
set TECHNOLOGY = "$argv[3]"

# select technology
switch ("$TECHNOLOGY")
    case "gpdk":
    case "gpdk045":
        set Tech_lib = "/home/eee/rizvi/gpdk045/lib synth/lib
        echo "Copying gpdk045 liberty files to project directory"
        breaksw

    case "sky":
        case "sky130":
        case "sky130_cadence":
        set Tech_lib = "/home/eee/rizvi/sky130_cadence/lib synth/lib"
    
    
