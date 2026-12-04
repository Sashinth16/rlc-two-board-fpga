# Vivado setup

Tested with Vivado 2025.2. Device: Spartan-7 **`xc7s15ftgb196-2`**.

If opening the original lab project fails with *"Project part 'xc7s15ftgb196-2' is not
available"*, add Spartan-7 support: Help → Add Design Tools or Devices → Production Devices →
7 Series → Spartan-7.

## Project structure

Two projects, one per board, each with its own top level, constraint file and bitstream:

```
C:/FPGA/RLC_HIL/
 ├─ board_a/   board_a.xpr   top: top_source   constraints: boardA.xdc
 └─ board_b/   board_b.xpr   top: top_plant    constraints: boardB.xdc
```

## Creating a project

1. Create Project → name `board_a` (or `board_b`), RTL Project, "Do not specify sources at this time".
2. Part: Family Spartan-7, Package ftgb196, Speed -2 → `xc7s15ftgb196-2`.
3. Settings → General: target language and simulator language = Verilog.

## Sources

| Project | Design sources | Simulation source | Constraints |
|---|---|---|---|
| board_a | `rtl/common/*.v`, `rtl/board_a/*.v` | `sim/tb_top_source.v` | `constraints/boardA.xdc` |
| board_b | `rtl/common/*.v`, `rtl/board_b/*.v` | `sim/tb_top_plant.v` | `constraints/boardB.xdc` |

- Shared files (`sync2.v`, `dac_clk_gen.v`) can be added to Board B with **Add Files** and
  "Copy sources into project" **unticked**, so both projects use one copy.
- `rtl/adc_reserved/*` is not part of either build.
- Check that the top module is shown in bold, with the expected instances underneath:
  - `top_source`: `u_sync`, `u_pwm`, `u_ramp`, `u_dac`, `u_dclk`
  - `top_plant`: `u_sync`, `IN`, `u_samp`, `FILTER`, `u_fmt`, `u_dclk`

## Running the testbenches

1. Simulation Sources → right-click the testbench → Set as Top.
2. Run Simulation → Run Behavioral Simulation.
3. In the Tcl console: `run all`. The testbench stops itself and prints PASS/FAIL lines.
   Board B simulates about 102 ms and can take a few minutes.
4. To view the RLC output: add `dac_data` (or `dut/Vo`), then Waveform Style → Analog, Radix → Unsigned.

## Bitstream and reports

Generate Bitstream runs synthesis and implementation. Expected warnings: `pwm_cnt` unused
(Board A); `f_samp` used as a clock (Board B). Reports, from the Tcl console after implementation:

```tcl
report_utilization    -file C:/FPGA/RLC_HIL/board_a/utilization_board_a.txt
report_timing_summary -file C:/FPGA/RLC_HIL/board_a/timing_board_a.txt
```
(and the same for board_b). Copies are kept in [`reports/`](../reports/).
