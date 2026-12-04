# Two-Board FPGA RLC System (Spartan-7)

A two-board FPGA system that models a **switched series-RLC circuit** in real time:

- **Board A (source / switch)** generates the switching signal **q**, a 1 kHz PWM gate with
  four duty presets selected by switches, and sends it to Board B over a GPIO wire.
- **Board B (plant)** reads q, forms the switch-node voltage, runs a **fixed-point digital
  model of a series RLC circuit** (2nd-order IIR, 10 kHz) and outputs the capacitor voltage
  on a 12-bit DAC.

The circuit being modelled is a half-bridge (two complementary switches) driving a series
R-L-C, with the output taken across C. This is the switching cell of a buck converter,
so the output settles to **duty x input**, with the RLC's characteristic ringing on every change.

![Two-board simulation](images/simulation/two_board_duty_steps.png)

*Simulation of the complete system: Board A's RTL drives Board B's RTL over the Q1 wire, with
two independent 100 MHz clocks. The duty is switched 50 % -> 70 % -> 30 %; Board B's output
settles at about D x V_in, ringing at the RLC's ~159 Hz resonance.*

---

## Status

| Item | Status |
|---|---|
| RTL for both boards | Complete |
| Module-level verification | Every module simulated against its specification |
| Board-level verification | Self-checking testbenches for both top levels: **all tests pass** in Vivado xsim and Icarus Verilog |
| System-level verification | Board A + Board B simulated together over the GPIO link: **passes** |
| Elaboration | RTL schematics in [`images/vivado/`](images/vivado/) |
| Board A implementation | **Timing met at 100 MHz (WNS +7.1 ns)**, 25 LUTs, 82 FFs, 36 mW, bitstream generated: [`reports/`](reports/) |
| Board B implementation | **Timing met at 100 MHz (WNS +5.8 ns)**, 108 LUTs, 48 FFs, 3 DSP slices, 48 mW, bitstream generated: [`reports/`](reports/) |
| Hardware bring-up | **Pending**: the bench procedure is in [`docs/bringup_plan.md`](docs/bringup_plan.md) |

---

## System overview

```mermaid
flowchart TB
    subgraph A["Board A : source / switch (top_source)"]
        direction LR
        SWA["SW1 mode<br/>SW2, SW3 duty"] --> SYA[sync2]
        SYA --> PWM["pwm_gen<br/>1 kHz, 30/50/70/90 %"]
        SYA --> DOA[dac_out]
        RAMP["ramp_gen<br/>calibration sawtooth"] --> DOA
        PWM --> DOA
        DCA[dac_clk_gen] --> DACA["DAC1"]
        DOA --> DACA
    end
    DOA -- "q  (Q1 pin, header G13)" --> SYB
    subgraph B["Board B : plant (top_plant)"]
        direction LR
        SWB["SW1 mode"] --> SYB[sync2]
        SYB --> IG["input_generator<br/>V_in = q ? 0.999 : 0"]
        IG --> F["Filter.v<br/>series RLC, 10 kHz"]
        SG["samp_gen 10 kHz"] --> F
        IG --> FMT["dac_format<br/>pass-through / filter"]
        F --> FMT
        FMT --> DACB["DAC1"]
        DCB[dac_clk_gen] --> DACB
    end
```

| | Board A (`top_source`) | Board B (`top_plant`) |
|---|---|---|
| Role | switching signal q | series-RLC model |
| SW1 (`closed_loop_switch`) | 0 = PWM levels on DAC1, 1 = calibration ramp | 0 = pass-through (DAC shows V_in), 1 = RLC output |
| SW3, SW2 | duty: 00 = 30 %, 01 = 50 %, 10 = 70 %, 11 = 90 % | not used |
| Q1 (J12, header G13) | **output** q | **input** q |
| DAC1 | PWM levels or ramp | V_in or RLC output, scale `code = 2048 + 1024 * v` |

Hardware: the EPM Lab control card (Xilinx Spartan-7 `xc7s15ftgb196-2`, 100 MHz clock,
two 10-bit ADCs, three 12-bit DACs, analog multiplexers, comparators, 20 digital I/O, 5 switches).

---

## Results (simulation)

| Board A: gate signal q | Board B: step response vs RLC theory |
|---|---|
| ![PWM](images/simulation/board_a_pwm_duty.png) | ![Step](images/simulation/board_b_step_vs_theory.png) |

- **Board A:** every period is exactly 100 000 clocks (1.000 ms), with high times of exactly 30 000 / 50 000 / 70 000 / 90 000 clocks.
  A duty change made mid-period takes effect at the next period, never cutting a pulse short.
- **Board B:** the fixed-point filter follows the continuous-time series-RLC step response
  (wn = 1000 rad/s, zeta = 0.05): peak 1.80, ringing at ~159 Hz. Near the end it settles
  slightly early; that is the truncation dead band explained in
  [`docs/fixed_point_filter.md`](docs/fixed_point_filter.md).
![Ripple zoom](images/simulation/two_board_ripple_zoom.png)

- **Two boards together:** the output settles at v = 0.470 (50 % duty) and 0.671 (70 % duty),
  i.e. about D x 0.999, as expected from a buck-type switching cell.

Testbench output (`sim/results/`):

```
Board A: duty 00/01/10/11 -> 30/50/70/90 % (period 1 ms) | dac_clk 25 MHz | PWM levels match Q1 | ramp 0..4095   ALL TESTS PASSED
Board B: dac_clk 25 MHz | pass-through 2048/3071 | filter 50 % -> v = 0.467 | filter 70 % -> v = 0.683            ALL TESTS PASSED
```

### Vivado

| Board A: testbench in Vivado xsim | Board B: testbench in Vivado xsim |
|---|---|
| ![A console](images/vivado/board_a_tb_console.png) | ![B console](images/vivado/board_b_tb_console.png) |

| Board A: RTL schematic | Board B: RTL schematic |
|---|---|
| ![A schematic](images/vivado/board_a_rtl_schematic.png) | ![B schematic](images/vivado/board_b_rtl_schematic.png) |

More waveforms and captions: [`images/vivado/`](images/vivado/).

---

## Hardware

![Bench setup](images/hardware/bench_setup.jpg)

*Bench in the EPM Lab: three Spartan-7 control cards, a mixed-domain oscilloscope and a
triple-channel DC supply. More photos and a description of the card: [`images/hardware/`](images/hardware/).*

---

## Repository layout

```
rtl/
  common/        sync2.v, dac_clk_gen.v                  (used by both boards)
  board_a/       top_source.v, pwm_gen.v, ramp_gen.v, dac_out.v
  board_b/       top_plant.v, samp_gen.v, dac_format.v, Filter.v*, input_generator.v*
  adc_reserved/  adc_clk_gen.v, adc_capture.v            (verified, not used in this version)
constraints/     boardA.xdc, boardB.xdc                  (lab constraint file, lines only commented in/out)
sim/             tb_top_source.v, tb_top_plant.v, run_sim.sh, results/, vivado_wave/ (.wcfg)
scripts/         trace testbenches + make_plots.py (regenerates images/simulation/)
docs/            architecture, modules, fixed-point filter, design decisions, Vivado setup, bring-up plan
reports/         Vivado utilization and timing reports
images/          simulation figures, Vivado screenshots, hardware photos
```
\* `Filter.v` and `input_generator.v` are the EPM Lab's original RLC_1DAC modules, used unchanged.

---

## Running the simulations

**Icarus Verilog** (from the repository root):
```bash
./sim/run_sim.sh            # both testbenches, prints PASS/FAIL, logs to sim/results/
python3 scripts/make_plots.py   # regenerate figures (after running scripts/trace/*.v)
```

**Vivado:** two projects (one per board), part `xc7s15ftgb196-2`; see
[`docs/vivado_setup.md`](docs/vivado_setup.md). Run Behavioral Simulation with
`tb_top_source` / `tb_top_plant` as the simulation top, then `run all` in the Tcl console.

---

## Documentation

| Document | Contents |
|---|---|
| [`docs/architecture.md`](docs/architecture.md) | System and per-board block diagrams, clocks, signal flow, pin usage |
| [`docs/modules.md`](docs/modules.md) | Every module: ports, bit widths and why, behaviour, verification |
| [`docs/fixed_point_filter.md`](docs/fixed_point_filter.md) | The RLC filter: Q formats, coefficients, link to R, L, C, overflow and dead-band analysis |
| [`docs/design_decisions.md`](docs/design_decisions.md) | Why a GPIO link instead of DAC -> ADC, why 10 kHz, issues found in the original design, bugs fixed during development |
| [`docs/vivado_setup.md`](docs/vivado_setup.md) | Project setup, shared files, running the testbenches, generating bitstreams |
| [`docs/bringup_plan.md`](docs/bringup_plan.md) | Step-by-step bench procedure and troubleshooting |

---

## Acknowledgements

Carried out at the **EPM Lab, Department of Electrical Engineering, IIT Kharagpur**, under
**Prof. Santanu Kapat**, with guidance from **Sidham Jain** (PhD scholar). The original RLC model
(`Filter.v`, `input_generator.v`) and the control-card constraint file are from the lab's
RLC_1DAC project and are used here with permission.

**Author:** Sashinth M K, B.Tech (Hons.) Electrical Engineering, IIT Kharagpur.
