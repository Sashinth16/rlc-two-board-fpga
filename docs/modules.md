# Module reference

All modules run on the 100 MHz system clock unless noted. Registers have initial values
(supported by Xilinx FPGAs through the bitstream), so no reset input is needed.
Clocked logic uses non-blocking assignments only, except inside the lab's original `Filter.v`.

| Module | Board | File | Source |
|---|---|---|---|
| `sync2` | A, B | `rtl/common/sync2.v` | new |
| `dac_clk_gen` | A, B | `rtl/common/dac_clk_gen.v` | new (same clock as the original design) |
| `pwm_gen` | A | `rtl/board_a/pwm_gen.v` | new |
| `ramp_gen` | A | `rtl/board_a/ramp_gen.v` | new |
| `dac_out` | A | `rtl/board_a/dac_out.v` | new |
| `top_source` | A | `rtl/board_a/top_source.v` | new (top level) |
| `samp_gen` | B | `rtl/board_b/samp_gen.v` | new (counter3 of the original `clock_generator`) |
| `input_generator` | B | `rtl/board_b/input_generator.v` | lab original, unchanged |
| `Filter` | B | `rtl/board_b/Filter.v` | lab original, unchanged |
| `dac_format` | B | `rtl/board_b/dac_format.v` | new |
| `top_plant` | B | `rtl/board_b/top_plant.v` | new (top level) |
| `adc_clk_gen`, `adc_capture` | none | `rtl/adc_reserved/` | new, verified, not instantiated |

---

## `sync2`: 2-flip-flop synchroniser

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | 100 MHz |
| `d` | in | `W` | asynchronous inputs (switches, q from the other board) |
| `q` | out | `W` | synchronised copy, 2–3 clock edges later |

Parameter `W` (default 3): Board A uses 3 (SW1–SW3), Board B uses 2 (SW1 and q).

- Two registers in series, `ff1 <= d; ff2 <= ff1; q = ff2`. The first flop may go
  metastable when an input changes near a clock edge; the second gives it a full period (10 ns) to settle.
- `(* ASYNC_REG = "TRUE" *)` makes Vivado place both flops close together and keeps
  them from being optimised away.
- **Verified:** q follows d after 2–3 edges, changes only on clock edges, bits independent.

## `dac_clk_gen`: 25 MHz DAC clock

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | 100 MHz |
| `dac_clk` | out (reg) | 1 | 25 MHz, 50 % duty |

- 2-bit counter that wraps by itself (0→1→2→3→0); `dac_clk` = 1 for counts 0 and 1.
  2 bits is exactly 4 states, so no compare/reset logic is needed.
- The output is registered so the DAC never sees a glitch as an extra clock edge.
- **Verified:** 249 consecutive periods, all exactly 40 ns, 20 ns high.

## `pwm_gen`: 1 kHz PWM with four duty presets

| Parameter | Value | Why |
|---|---|---|
| `PERIOD` | 100 000 | 100 MHz / 1 kHz |
| `CNT_W` | 17 | must hold 99 999 (2^17 − 1 = 131 071; 16 bits only reach 65 535) |

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | 100 MHz |
| `dut_sel` | in | 2 | duty preset (synchronised SW3, SW2) |
| `gate` | out (reg) | 1 | PWM output |
| `cnt` | out (reg) | 17 | period counter (sawtooth), exposed for future use |

| `dut_sel` | duty count | duty |
|---|---|---|
| 00 | 30 000 | 30 % |
| 01 | 50 000 | 50 % |
| 10 | 70 000 | 70 % |
| 11 | 90 000 | 90 % |

- Counter 0 … 99 999. 100 000 is not a power of two, so it needs an explicit compare and reset.
- The duty table is a continuous assignment written as `(PERIOD/10)*k`, so changing
  `PERIOD` rescales every preset. Using `assign` rather than `always @(*)` also means the
  value is evaluated at time 0 in simulation.
- **Shadow register:** `duty_active` loads the table value only when `cnt == PERIOD-1`.
  Without it, a switch change in mid-period could produce a pulse of the wrong length.
- `gate <= (cnt < duty_active)`.
- **Verified:** every period 100 000 clocks; high time exactly 30 000 / 50 000 / 70 000 /
  90 000 clocks; a duty change made mid-period applies from the next period.

## `ramp_gen`: calibration sawtooth

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | 100 MHz |
| `ramp` | out (reg) | 12 | 0 … 4095 |

- Free-running 20-bit counter; `ramp <= cnt[19:8]`. The low 8 bits set how long each code is
  held (256 clocks); the top 12 bits sweep the DAC. Period 2^20 clocks = 10.49 ms (≈95 Hz).
- Purpose: when the boards are linked through an analog path, a ramp passes through every
  code once, which exposes clipping, coding errors and wiring faults that a square wave would hide.
- **Verified:** all 4096 codes visited, +1 steps only, period exactly 1 048 576 clocks.

## `dac_out`: Board A DAC1 select and gate output

| Parameter | Default | Description |
|---|---|---|
| `LOW_CODE` | 0 | DAC code for q = 0 |
| `HIGH_CODE` | 4095 | DAC code for q = 1 |

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | 100 MHz |
| `mode` | in | 1 | 0 = PWM levels, 1 = ramp |
| `gate` | in | 1 | from `pwm_gen` |
| `ramp` | in | 12 | from `ramp_gen` |
| `dac_data` | out (reg) | 12 | to DAC1 |
| `trig` | out (reg) | 1 | registered gate, routed to the Q1 pin as q |

- `dac_data <= mode ? ramp : (gate ? HIGH_CODE : LOW_CODE)`, `trig <= gate`.
- Both outputs are registered with the same one-clock delay, so the DAC edge and the q edge line up.
- **Verified** with default and overridden parameters.

## `top_source`: Board A top level

Ports use the lab constraint-file names: `clk`, `closed_loop_switch` (SW1),
`load_transient_switch` (SW2), `ref_transient_switch` (SW3), `dac_clk`, `Vo[11:0]`, `Q1`.
Instances: `sync2 #(3)`, `pwm_gen`, `ramp_gen`, `dac_out`, `dac_clk_gen`.
Switch packing: `{SW3, SW2, SW1}` → `sw_sync[2:0]`; `sw_sync[0]` = mode, `sw_sync[2:1]` = duty.

---

## `samp_gen`: 10 kHz filter clock

| Port | Dir | Width | Description |
|---|---|---|---|
| `clk` | in | 1 | 100 MHz |
| `f_samp` | out (reg) | 1 | 10 kHz, 50 % |

- 14-bit counter 0 … 9 999 (2^13 = 8 192 is too small). 10 kHz is fixed by the filter
  coefficients (T = 100 µs); see [`fixed_point_filter.md`](fixed_point_filter.md).

## `input_generator` (lab original)

`V_in = f_in ? 11'sb0_1111111111 : 11'sb0_0000000000`, i.e. 0.999 or 0 in Q1.10.
In this design `f_in` is the synchronised q from Board A, so this module is the switch node.

## `Filter` (lab original)

Second-order IIR model of the series RLC, clocked by `f_samp`. Input `V_in` (Q1.10), output `Vo`
(Q5.11). It uses blocking assignments on purpose: the multiplies must use the previous samples
before the delay line shifts. Full analysis in [`fixed_point_filter.md`](fixed_point_filter.md).

## `dac_format`: Board B DAC scaling

| Port | Dir | Width | Format | Description |
|---|---|---|---|---|
| `clk` | in | 1 | | 100 MHz |
| `mode` | in | 1 | | 0 = pass-through, 1 = filter |
| `v_in` | in | 11 | Q1.10 | filter input |
| `vo_filt` | in | 16 | Q5.11 | filter output |
| `dac_code` | out (reg) | 12 | offset binary | to DAC1 |

```verilog
pass = { ~v_in[10],    v_in[10], v_in[9:0] };   // sign-extend (÷2) and invert MSB
filt = { ~vo_filt[15], vo_filt[11:1] };          // keep +-2 range, 10 fraction bits, invert MSB
dac_code <= mode ? filt : pass;                  // code = 2048 + 1024 * v
```

| Value v | Code |
|---|---|
| −2 | 0 |
| −1 | 1024 |
| 0 | 2048 |
| +1 | 3072 |
| +1.85 (RLC peak) | 3942 |

**Verified** at all of the above, plus the extremes (+1.9995 → 4095, −2 → 0).

## `top_plant`: Board B top level

Ports: `clk`, `closed_loop_switch` (SW1), `Q1` (input), `dac_clk`, `Vo[11:0]`.
Instances: `sync2 #(2)`, `input_generator`, `samp_gen`, `Filter`, `dac_format`, `dac_clk_gen`.

---

## Reserved: ADC interface (`rtl/adc_reserved/`)

Written and verified for an earlier version in which Board A's DAC fed Board B's ADC. That
path was dropped because the ADC input range is ±1 V; see [`design_decisions.md`](design_decisions.md).

- `adc_clk_gen`: 10 MHz ADC clock (÷10) and a one-clock capture strobe 70 ns after each ADC clock edge.
- `adc_capture`: input register in the I/O pads (`IOB = "TRUE"`) followed by a capture
  register, with an optional two's-complement-to-binary conversion (`TWOS_COMP`).
  It was tested against an ADC model that drives random data for 25 ns after every clock edge:
  none of it reached the output.
