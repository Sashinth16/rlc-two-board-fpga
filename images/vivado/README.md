# Vivado screenshots (Vivado 2025.2, behavioural simulation and elaborated design)

## Board A (`top_source`)

**Testbench result**: all checks pass in Vivado xsim.

![Board A console](board_a_tb_console.png)

**Waveform** (22 ms): the duty select steps through 00 → 01 → 10 → 11; `last_high` reads
30 000 / 50 000 / 70 000 / 90 000 clocks with `last_period` = 100 000. From ~11 ms the switch
selects ramp mode and `dac_data` sweeps 0 → 4095. (`sw_duty` is shown in signed radix, so 10 and 11 appear as −2 and −1.)

![Board A waveform](board_a_waveform.png)

**RTL schematic** (elaborated design): `sync2` → `pwm_gen`, `ramp_gen` → `dac_out` → `Vo[11:0]` and `Q1`; `dac_clk_gen` → `dac_clk`.

![Board A schematic](board_a_rtl_schematic.png)

## Board B (`top_plant`)

**Testbench result**: all checks pass in Vivado xsim (102.3 ms simulated).

![Board B console](board_b_tb_console.png)

**Waveform** (102 ms): pass-through window (`dmin`/`dmax` = 2048/3071), then filter mode at
50 % duty (2468…2594, average v = 0.467) and 70 % duty (2689…2803, average v = 0.683).
The analog trace `Vo[11:0]` is Board B's DAC code: it shows the RLC ringing at ~159 Hz settling
after start-up and again after the duty change at ~52 ms. (It is displayed with a signed
fixed-point radix, so the numeric values are offset; the shape is what matters.)

![Board B waveform](board_b_waveform.png)

**RTL schematic** (elaborated design): `Q1` and `closed_loop_switch` → `sync2` → `input_generator`
→ `Filter` (clocked by `samp_gen`) → `dac_format` → `Vo[11:0]`; `dac_clk_gen` → `dac_clk`.

![Board B schematic](board_b_rtl_schematic.png)

The wave configuration files used are in [`sim/vivado_wave/`](../../sim/vivado_wave/).
