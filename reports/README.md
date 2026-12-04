# Vivado reports (Vivado 2025.2, xc7s15ftgb196-2)

## Board A (`top_source`): implemented, bitstream generated

| Metric | Value |
|---|---|
| Timing (100 MHz, `create_clock -period 10`) | **All constraints met.** WNS = +7.100 ns, WHS = +0.121 ns, 0 failing endpoints |
| Slice LUTs | 25 / 8 000 (0.31 %) |
| Slice registers (flip-flops) | 82 / 16 000 (0.51 %) |
| DSP slices | 0 / 20 |
| Bonded IOB | 18 / 100 |
| BUFG | 1 / 16 |
| Routing | 102 / 102 nets fully routed, 0 errors |
| Total on-chip power | 0.036 W (dynamic 0.017 W, static 0.020 W) |
| DRC | 1 warning: CFGBVS-1 (configuration-bank voltage properties not set; standard for this board file) |
| Methodology | TIMING-18: no input/output delays on the 17 asynchronous I/O (switches, DAC, q); expected, all inputs are synchronised |

Files: [`board_a/`](board_a/): `top_source_utilization_placed.rpt`, `top_source_timing_summary_routed.rpt`,
`top_source_power_routed.rpt`, `top_source_drc_routed.rpt`, `top_source_methodology_drc_routed.rpt`,
`top_source_route_status.rpt`, `top_source_utilization_synth.rpt`.

## Board B (`top_plant`): synthesised

| Metric (post-synthesis) | Value |
|---|---|
| Slice LUTs | 120 / 8 000 (1.50 %) |
| Slice registers | 48 / 16 000 (0.30 %) |
| DSP slices | 3 / 20 (the filter's multipliers) |
| Bonded IOB | 16 / 100 |
| BUFG | 1 / 16 |

Implementation status: the first implementation run stopped at placement because the Board B
project's constraint file was an earlier copy without the `closed_loop_switch` (M1) and `Q1` (J12)
lines (UCIO-1 / NSTD-1, "IO placement is infeasible: 2 unplaced ports"). The correct file is
[`constraints/boardB.xdc`](../constraints/boardB.xdc); implementation reports will be added after re-running.

Files: [`board_b/`](board_b/): `top_plant_utilization_synth.rpt`.

## How to regenerate
After implementation, from the Vivado Tcl console:
```tcl
report_utilization    -file utilization.txt
report_timing_summary -file timing.txt
```
or take the reports Vivado writes automatically in `<project>.runs/impl_1/` and `synth_1/`.
