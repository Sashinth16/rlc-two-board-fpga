# The fixed-point RLC filter (`Filter.v`)

`Filter.v` is the lab's original model of a series RLC circuit. This page explains how it
works, why every word length is what it is, and the limitations found during analysis.

## 1. Q-format notation

**Qm.n** = m integer bits (including the sign bit) and n fraction bits; width = m + n;
value = signed integer / 2^n; range −2^(m−1) … 2^(m−1) − 2^(−n).

| Format | Width | Range | 1 LSB | Used for |
|---|---|---|---|---|
| Q1.10 | 11 | −1 … 0.999 | 0.00098 | input `V_in` |
| Q1.12 | 13 | −1 … 0.99976 | 0.000244 | coefficients x0, x1, x2, y2 |
| Q2.12 | 14 | −2 … 1.99976 | 0.000244 | coefficient y1 |
| Q5.11 | 16 | −16 … 15.9995 | 0.00049 | output `Vo` and stored outputs |
| Q7.22 | 29 | −64 … 63.99… | 2.4e−7 | accumulator `Vo_temp` |

Rules used throughout: a product Qa.b x Qc.d is Q(a+c).(b+d), with width equal to the sum of the
widths. Operands of an addition must have the same number of fraction bits and the same width
(aligned by shifting, widened by sign extension). Top bits may only be dropped when they are
copies of the sign.

## 2. The difference equation

```
y[n] = b0·x[n] + b1·x[n−1] + b2·x[n−2] − a1·y[n−1] − a2·y[n−2]
```

| Coefficient | Name in code | Stored integer | Value | Nominal |
|---|---|---|---|---|
| b0 | `x0` | 10 | 10/4096 = 0.002441 | 0.0025 |
| b1 | `x1` | 20 | 0.004883 | 0.005 |
| b2 | `x2` | 10 | 0.002441 | 0.0025 |
| a1 | `y1` | −8111 | −1.980225 | −1.9802 |
| a2 | `y2` | 4055 | 0.989990 | 0.9901 |

The integers are chosen so that 10 + 20 + 10 = 40 and 4096 − 8111 + 4055 = 40, which gives
a **DC gain of exactly 1**.

## 3. Link to the physical circuit

For a series RLC with the output across C:

```
H(s) = wn² / (s² + 2·zeta·wn·s + wn²),   wn = 1/sqrt(L·C),   zeta = (R/2)·sqrt(C/L)
```

The coefficients match a **bilinear (Tustin) discretisation** with **wn ≈ 1000 rad/s
(≈159 Hz), zeta ≈ 0.05, T = 100 µs**. Recomputing them gives b0 = 0.00248,
a1 = −1.98015, a2 = 0.99007. One matching circuit is L = 1 mH, C = 1 mF, R = 0.1 Ω.

- Poles at radius √0.98999 = 0.995, angle 0.099 rad → 157.5 Hz at fs = 10 kHz.
- Resonant gain Q ≈ 1/(2·zeta) ≈ 10. A full-scale sine at resonance drives the output to 9.83.
- **The sample rate is part of the model.** At another f_samp the same coefficients
  represent a different circuit (the resonance scales with f_samp). That is why `samp_gen` is fixed at 10 kHz.

To use other R, L, C values: compute wn and zeta, discretise with T = 1/f_samp
(MATLAB: `c2d(tf(wn^2,[1 2*z*wn wn^2]), 1e-4, 'tustin')`), multiply by 4096 and round, and
adjust by ±1 LSB so that b0 + b1 + b2 = 4096 + a1 + a2 (DC gain 1). Check that |a1| < 2,
that the poles stay inside the unit circle, and that 1/(2·zeta) still fits in ±16.

## 4. Word lengths, and why

| Signal | Width | Format | Why |
|---|---|---|---|
| `V_in` | 11 | Q1.10 | 10-bit ADC code + sign (the board's ADCs are 10-bit) |
| `x0, x1, x2, y2` | 13 | Q1.12 | values below 1; 12 fraction bits |
| `y1` | 14 | Q2.12 | needs ±2 for −1.98 |
| `m1, m2, m3` | 24 | Q2.22 | 13 + 11 bits, full product |
| `m4` | 30 | Q7.23 | 14 + 16 bits |
| `m5` | 29 | Q6.23 | 13 + 16 bits |
| `Vo_temp` | 29 | Q7.22 | worst-case sum ≈ 0.01 + 31.7 + 15.9 = 47.6 needs ±64 (Q7) |
| `Vo` | 16 | Q5.11 | ±16 covers the resonant gain of ~10; sign + 11 fraction bits matches a 12-bit DAC; fits one DSP48 multiplier |

**Why 12 fraction bits in the coefficients:** the poles are very close to the unit circle,
so they are very sensitive: one LSB (1/4096) on `y2` changes the damping by about 2.5 %.
With 8 fraction bits b0 would be 56 % wrong and the filter could become unstable.

**Why the accumulator has guard bits:** if `Vo_temp` had only 6 integer bits, a large
sum would wrap around (+40 → −24). The wrapped value looks in range, so the saturation
check would miss it and the output would jump.

## 5. The datapath, line by line

```verilog
Vo_temp = {6×m1[22], m1[22:0]} + {6×m2[22], m2[22:0]} + {6×m3[22], m3[22:0]}
        - {m4[28], m4[28:1]}   - {m5[27], m5[27], m5[27:1]};       // all Q7.22
```

- `m1..m3`: |b·x| < 0.0025, so bit 23 only repeats the sign. Bit 22 is used as the sign,
  and the term is sign-extended to 29 bits. The fraction is already .22.
- `m4`: drop bit 0 (.23 → .22) and bit 29 (|a1·y| < 32 fits Q6), then sign-extend by 1.
- `m5`: drop bit 0 and bit 28 (|a2·y| < 16 fits Q5), then sign-extend by 2.
- Concatenations are unsigned in Verilog. This works only because every term is exactly
  29 bits. Any edit that changes a width should wrap the terms in `$signed()`.

```verilog
if (Vo_temp > Vmax) Vo_temp = Vmax; else if (Vo_temp < Vmin) Vo_temp = Vmin;   // saturate to ±16
Vo = {Vo_temp[28], Vo_temp[25:11]};                                          // Q7.22 -> Q5.11
```

Saturation prevents overflow oscillation. The final slice keeps the sign, 4 integer bits and
11 fraction bits; bits 10:0 are **truncated** (rounded towards −∞).

The delay-line updates come after the multiplies and rely on **blocking** assignments in
that order: the products must use the previous samples.

## 6. Limitations found

### 6.1 Truncation dead band
The output is truncated to 11 fraction bits, and that truncated value is fed back. Because the
poles are so close to 1, the loop amplifies the rounding loss by about
1/(1 + a1 + a2) ≈ 100. The output can therefore stop anywhere inside a band around the
correct value:

| Constant input | Settles at | Error |
|---|---|---|
| 0.999 | 0.999 | 0 |
| 0.5 | 0.450 | −10 % |
| −0.5 | −0.500 | 0 |

It is also visible in the step-response figure, where the RTL settles slightly earlier than the
continuous model. **Fix (future):** keep the stored outputs at higher precision (for example
Q5.22 from `Vo_temp`) and truncate only the copy sent to the DAC.

### 6.2 Output range at the DAC
`Vo` can reach about ±10 at resonance and 1.85 on a full step. The original top level sent
only the fraction bits to the DAC (±1 range), so anything beyond ±1 wrapped around.
`dac_format` uses a ±2 range, which covers the step and 1 kHz switching cases used here.

### 6.3 Sample-clock generated in logic
`f_samp` is a register output used as a clock. That works at 10 kHz, but a clock enable on the
100 MHz clock is the cleaner method.
