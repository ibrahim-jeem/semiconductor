#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
if [[ -f /home/eee/cshrc ]]; then source /home/eee/cshrc; fi
xrun -64bit -sv -access +rwc -timescale 1ns/1ps \
  -f tb/filelist.f -top tb_alu_1c -l tb/xrun.log
