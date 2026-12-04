# Project 1C — 4-bit, 16-operation registered ALU

## Specification

Implements the Project #1C requirements in `ProjectNo1_Batch3_V1_Sent.pdf`:
4-bit A/B operands, 4-bit operation control, registered inputs, combinational
ALU, registered Y output with synchronous active-high reset, eight status flags,
Xcelium verification, Genus synthesis, and a 5 ns SYS_CLOCK constraint.

## Operation map

| ALU_CONT | Operation |
|---|---|
| 0000 | Add |
| 0001 | Subtract |
| 0010 | Increment A |
| 0011 | Decrement A |
| 0100 | Logical left shift A by 1 |
| 0101 | Logical right shift A by 1 |
| 0110 | Rotate B left by 1 |
| 0111 | Rotate B right by 1 |
| 1000 | NOT A |
| 1001 | NOT B |
| 1010 | AND |
| 1011 | OR |
| 1100 | NAND |
| 1101 | NOR |
| 1110 | XOR |
| 1111 | XNOR |

All results are 4-bit; arithmetic wraps modulo 16. Shift operations insert zero.
Rotate operations wrap the bit shifted out back into the opposite end.

## Pipeline behavior

At rising edge N, `Ain`, `Bin`, and `CONTin` are captured into A, B, and
ALU_CONT. The combinational ALU then evaluates those registered values. At
rising edge N+1, the result is captured into Y. `SRST` synchronously clears Y.
The input registers are not reset because the handout specifies reset for Y.

## Status flags

`Zero`, `Pos`, `Neg`, `GT`, `LT`, `EQ`, `GTS`, and `LTS` are internal signals,
consistent with the handout's required top-level I/O list. Pos/Neg interpret
ALU_OUT as signed 4-bit two's complement. GT/LT/EQ are unsigned comparisons;
GTS/LTS are signed comparisons. The handout's Table 2 labels LTS as unsigned,
which conflicts with its LTS name and the paired GTS flag; this implementation
uses signed less-than for LTS. Confirm this interpretation with the instructor.

## Verification

The self-checking testbench exhausts all 16 x 16 x 16 = 4096 combinations of
A, B, and ALU_CONT, and includes a synchronous-reset check and a status-flag
check. Run on the Cadence lab machine:

```bash
./scripts/run_xcelium.sh
```

The expected functional summary is 4096 vectors and zero errors. This is an
expected result, not a claim that the Cadence simulator has already been run.

## Synthesis

The SDC defines a 5.000 ns clock. Run each technology separately:

```bash
./scripts/run_genus.sh gpdk045
./scripts/run_genus.sh sky130
```

If the PDK Liberty file is not found automatically, pass its exact path:

```bash
./scripts/run_genus.sh gpdk045 /absolute/path/to/typical_corner.lib
./scripts/run_genus.sh sky130 /absolute/path/to/typical_corner.lib
```

Genus reports are written to `synth/reports/`; mapped netlist, SDC, and SDF
are written to `synth/outputs/`. Use the same timing constraints and appropriate
PDK typical-corner library for a fair comparison. Record WNS, CPD, fmax,
leakage power, switching power, and area in the comparison table below.

| Metric | gpdk045 | sky130_cadence |
|---|---:|---:|
| WNS | To be measured | To be measured |
| CPD = 5 ns - WNS | To be calculated | To be calculated |
| fmax = 1 / CPD | To be calculated | To be calculated |
| Leakage power | To be measured | To be measured |
| Switching power | To be measured | To be measured |
| Area | To be measured | To be measured |

Do not fill these cells with estimates: they must come from actual Genus reports.

## Attribution

The RTL and testbench here are an original implementation of the supplied
Project #1C specification. Existing course examples in the parent coursework
repository credit Dr. Shahriyar Masud Rizvi where those example sources are used.
