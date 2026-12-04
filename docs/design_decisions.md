# Design decisions and development log

## 1. Why two boards

The original RLC_1DAC design generated its "switch" signal internally. Moving the switch
to a second board puts the switching signal on a physical wire between a source and a plant
model. That is the basic structure of hardware-in-the-loop (HIL) testing, and the next step is
to replace Board A's fixed PWM with a real controller.

## 2. Board-to-board link: DAC → ADC first, then GPIO

**First design:** Board A's DAC1 drove Board B's ADC1 (through analog MUX channel A0).
Board B ran a 10 MHz ADC clock, captured the data in the I/O pads 70 ns after each clock edge,
and fed the 10-bit code to the filter as Q1.10. A calibration ramp on Board A was planned
to measure the DAC and ADC ranges and coding.

**Change:** the board's ADC input range is only **±1 V**. For a PWM signal, which only ever
takes two values, a single digital wire is simpler and exact. It has no conversion delay,
noise or calibration, and it is what a real gate signal looks like. q is now sent on the
**Q1** pin (J12, header G13) and read by Board B on the same pin as an input.

The ADC modules were kept (`rtl/adc_reserved/`, both verified) for future work that needs
analog feedback. The MUX select pins are named `S[3:0]` in the lab's constraint file;
`S1 S0 = 00` selects channel A0.

## 3. Constraint file

The lab's control-card constraint file is used **unchanged**: lines are only commented in or
out. The top-level port names therefore follow that file (`closed_loop_switch`, `Vo`, `Q1`, …)
even where the name describes a different experiment. Only the Phase-1 `Q1` line (J12) is
enabled; the second `Q1` line (Phase-3, L3) stays commented.

## 4. Issues found in the original design

| # | Issue | Effect | Resolution here |
|---|---|---|---|
| 1 | `f_in` = 25 kHz but `f_samp` = 10 kHz | the filter sampled the input alternately high and low, so it only ever saw a single step of ~0.5 at power-up, followed by a flat DC output | input now comes from Board A at 1 kHz, well below the 10 kHz sampling rate |
| 2 | DAC slice kept only the fraction bits (±1) | outputs above 1 (the step peaks at 1.85) wrapped around on the DAC | `dac_format` uses ±2 full scale |
| 3 | truncation in the feedback path | output dead band, e.g. settles at 0.45 instead of 0.5 | documented; fix planned (higher-precision state) |
| 4 | `counter1 == 4` with the reset placed before the increment | `dac_clk` is actually ÷4 = 25 MHz, not ÷5 | kept at 25 MHz (known to work with the DAC) |
| 5 | `f_in` changed on the same clock edge as `f_samp` rose | race between input and sampling | `f_samp` now aligned away from input changes; q is synchronised |
| 6 | `f_samp` generated in logic and used as a clock | works at 10 kHz, but not good practice | kept for the unchanged `Filter.v`; clock enable planned |

## 5. Why 1 kHz switching

At 1 kHz the switching frequency is about 6x the RLC resonance, so the circuit averages the
input (output ≈ D x V_in), which is buck-converter behaviour. Because the filter samples at
10 kHz, it sees 10 samples per switching period; duties are therefore restricted to multiples
of 10 % (30/50/70/90 %).

## 6. Synchronisation across boards

The two boards run from independent oscillators. q is passed through a 2-flip-flop
synchroniser on Board B. The two-board simulation uses clocks of 10.000 ns and 10.006 ns to
exercise this.

## 7. Bugs caught during development (by simulation)

| Module | Bug | How it showed up |
|---|---|---|
| `pwm_gen` (first version) | `cnt` had no initial value | `cnt` stayed `x` forever in simulation |
| `pwm_gen` | `period = 1000000` and an 18-bit counter | compare never true: counter wrapped at 262 144 (381 Hz), duty never updated (stuck at 11 %) |
| `pwm_gen` | `cnt <= 0` overridden by a later `cnt <= cnt + 1` in the same block | reset never took effect (last non-blocking assignment wins) |
| `pwm_gen` | blocking `=` for `gate` in a clocked block | worked, but replaced by `<=` as a rule |
| `pwm_gen` | duty table in `always @(*)` | in simulation, never evaluated if the switches never change, so `duty_cnt` stayed `x`. Changed to a continuous `assign` |
| `adc_clk_gen` | extra `endmodule` | syntax error |
| `ramp_gen` | 21-bit counter with only 20 bits used, output without an initial value | cosmetic; fixed |
| top levels | old port names after the switch to the lab constraint names | elaboration errors ("cannot find port 'Vo'"), fixed by replacing the top files |
| Board B project | older constraint file without the M1 / J12 lines | implementation stopped at placement ("2 unplaced IO ports"); fixed by using `constraints/boardB.xdc` |

## 8. Verification approach

1. Each module was simulated on its own against its specification, including edge cases
   (mid-period duty change, garbage on ADC pins, parameter overrides).
2. Self-checking testbenches for both top levels print PASS/FAIL (`sim/`).
3. A two-board simulation connects the real `top_source` and `top_plant` over the Q1 wire
   with independent clocks (`scripts/trace/trace_system.v`).
4. A bit-accurate Python model of `Filter.v` was used to predict the expected outputs
   (step peak 1.80, 0.47 at 50 % duty, dead band) before checking them in RTL.
