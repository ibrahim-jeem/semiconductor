#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TECH="${1:?Usage: $0 gpdk045|sky130 [liberty-file]}"
LIB_OVERRIDE="${2:-}"
case "$TECH" in
  gpdk045) DEFAULT_LIB_DIR="/home/eee/rizvi/gpdk045/lib" ;;
  sky130|sky130_cadence) DEFAULT_LIB_DIR="/home/eee/rizvi/sky130_cadence/lib" ;;
  *) echo "Unsupported technology: $TECH" >&2; exit 2 ;;
esac
mkdir -p "$ROOT/synth/lib" "$ROOT/synth/reports" "$ROOT/synth/outputs"
if [[ -n "$LIB_OVERRIDE" ]]; then
  export LIB_FILES="$LIB_OVERRIDE"
else
  # Keep the project self-contained by copying the selected technology tree.
  if ! find "$ROOT/synth/lib" -type f \( -name "*.lib" -o -name "*.lib.gz" \) -print -quit | grep -q .; then
    if [[ ! -d "$DEFAULT_LIB_DIR" ]]; then
      echo "Technology library directory not found: $DEFAULT_LIB_DIR" >&2
      exit 3
    fi
    cp -a "$DEFAULT_LIB_DIR/." "$ROOT/synth/lib/"
  fi
fi
cd "$ROOT/synth"
if [[ -f /home/eee/cshrc ]]; then source /home/eee/cshrc; fi
genus -files genus_script.tcl -log "$ROOT/synth/reports/genus_${TECH}.log"
