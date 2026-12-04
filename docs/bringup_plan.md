# Hardware bring-up plan

Status: **not yet performed.** This is the planned bench procedure.

## Equipment
- 2 x EPM Lab control card (Spartan-7)
- ±5 V bench supply for each card (3-pin connector: +5V / GND / −5V)
- JTAG programmer for the 6-pin JTAG header (VDD, GND, TCK, TDO, TDI, TMS)
- Oscilloscope (2 channels minimum), jumper wires

Notes about the card:
- The design is loaded into FPGA RAM over JTAG, so it is lost at power-off; reprogram after every power cycle.
- The **DONE** LED lights once the FPGA is configured.
- DAC1's analog output is the round pad labelled **DAC1**; digital I/O G0–G21 are on the bottom header.

## Procedure

**1. Board A alone.** Program `top_source.bit`. Scope CH1 = DAC1 pad, CH2 = header G13.

| SW1 | SW3 SW2 | Expected |
|---|---|---|
| 1 | any | sawtooth on DAC1, period ≈ 10.5 ms |
| 0 | 00 / 01 / 10 / 11 | 1 kHz square on G13 and DAC1, high time 300 / 500 / 700 / 900 µs |

**2. Program Board B before wiring.** Program `top_plant.bit` first, so that pin J12 is
an input before anything drives it. A previous design on the card might drive J12 as an output.

**3. Wire the boards.** Board A G13 → Board B G13, and GND → GND (both 3.3 V LVCMOS).

**4. Board B pass-through (SW1 = 0).** CH1 = A-G13 (trigger), CH2 = B DAC1 pad.
CH2 should be a square wave copying q, between mid-scale and about three-quarters of the DAC range.

**5. Board B RLC (SW1 = 1).** Timebase 10 ms/div. CH2 settles at about duty x input
with a small 1 kHz ripple. Changing Board A's SW2/SW3 should make it step to a new level
and ring at ~159 Hz (peaks about 6.3 ms apart), as in `images/simulation/two_board_duty_steps.png`.

## Troubleshooting

| Symptom | Check |
|---|---|
| Programmer finds no device | JTAG cable orientation (VDD = square pad), supply on, cable seated |
| No DAC output on Board A | probe N10 for the 25 MHz `dac_clk`; DAC supply |
| Duty does not change | switch positions; pins L2/L1 enabled in `boardA.xdc` |
| Board B output noisy or jumping | missing common ground |
| Board B output flat at mid-scale | q not arriving: G13 wiring, `Q1` line enabled in `boardB.xdc` |
| No ringing on duty change | Board B SW1 still at 0, or Board A in ramp mode |
