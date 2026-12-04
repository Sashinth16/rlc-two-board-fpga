"""Builds the simulation figures in images/simulation/ from the CSV traces
written by scripts/trace/*.v (Icarus Verilog). Run from the repository root:
    python3 scripts/make_plots.py
"""
import csv, math, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

T = "scripts/trace/"
OUT = "images/simulation/"
os.makedirs(OUT, exist_ok=True)
plt.rcParams.update({"font.size": 10, "axes.grid": True, "grid.alpha": 0.3,
                     "axes.spines.top": False, "axes.spines.right": False})
BLUE, ORANGE, GRAY, GREEN = "#1f6fb4", "#d9822b", "#888888", "#2e8b57"

def read(name):
    with open(T + name) as f:
        r = csv.reader(f); next(r)
        return [list(map(float, row)) for row in r]

def code_to_v(c):           # dac_format scale: code = 2048 + 1024 * v
    return (c - 2048.0) / 1024.0

# ---------- 1. Board A: gate signal q at the four duty settings ----------
d = read("trace_pwm.csv")
t = [r[0] for r in d]; q = [r[1] for r in d]
fig, ax = plt.subplots(figsize=(10, 2.8))
ax.step(t, q, where="post", color=BLUE, lw=1.2)
for k, (lab, sel) in enumerate([("30 %", "00"), ("50 %", "01"), ("70 %", "10"), ("90 %", "11")]):
    ax.axvline(3 * k, color=GRAY, ls="--", lw=0.8)
    ax.text(3 * k + 1.5, 1.18, f"SW3 SW2 = {sel}  ->  duty {lab}", ha="center", fontsize=9)
ax.set_ylim(-0.15, 1.35); ax.set_yticks([0, 1]); ax.set_xlim(0, 12)
ax.set_xlabel("time (ms)"); ax.set_ylabel("q  (Q1 pin)")
ax.set_title("Board A: 1 kHz gate signal q for the four duty presets (RTL simulation)")
fig.tight_layout(); fig.savefig(OUT + "board_a_pwm_duty.png", dpi=150); plt.close(fig)

# ---------- 2. Board B: step response vs continuous-time RLC theory ----------
d = read("trace_step.csv")
t = [r[0] for r in d]; v = [code_to_v(r[1]) for r in d]
wn, z, A = 1000.0, 0.05, 1023 / 1024
wd = wn * math.sqrt(1 - z * z)
tt = [i * 0.05 for i in range(0, 2401)]
th = [A * (1 - math.exp(-z * wn * x / 1e3) * (math.cos(wd * x / 1e3) + z / math.sqrt(1 - z * z) * math.sin(wd * x / 1e3))) for x in tt]
fig, ax = plt.subplots(figsize=(10, 3.6))
ax.plot(tt, th, color=ORANGE, lw=2.2, alpha=0.6, label="continuous RLC, wn = 1000 rad/s, zeta = 0.05")
ax.plot(t, v, color=BLUE, lw=1.0, label="Board B RTL (Filter.v, 10 kHz, fixed point)")
ax.axhline(A, color=GRAY, ls="--", lw=0.8)
ax.set_xlim(0, 120); ax.set_xlabel("time (ms)"); ax.set_ylabel("output v")
ax.set_title("Board B: step response (q held at 1, V_in = 0.999)  -  peak %.2f, ringing at ~159 Hz" % max(v))
ax.legend(loc="lower right", fontsize=9)
fig.tight_layout(); fig.savefig(OUT + "board_b_step_vs_theory.png", dpi=150); plt.close(fig)

# ---------- 3. Two-board system: duty steps 50 -> 70 -> 30 % ----------
d = read("trace_system.csv")
t = [r[0] for r in d]; q = [r[1] for r in d]; v = [code_to_v(r[2]) for r in d]
fig, (a1, a2) = plt.subplots(2, 1, figsize=(10, 5.2), sharex=True, gridspec_kw={"height_ratios": [3, 1]})
a1.plot(t, v, color=BLUE, lw=0.9, label="Board B DAC1 output (RLC filter mode)")
for x0, x1, D in [(0, 80, 0.5), (80, 160, 0.7), (160, 240, 0.3)]:
    a1.hlines(D * A, x0, x1, colors=ORANGE, linestyles="--", lw=1.2)
    a1.text(x1 - 3, D * A + 0.13, f"duty {int(D*100)} %  ->  D x V_in = {D*A:.2f}", ha="right", fontsize=9, color=ORANGE,
            bbox=dict(facecolor="white", edgecolor="none", alpha=0.85, pad=1.5))
a1.set_ylabel("output v"); a1.set_ylim(-0.05, 1.05); a1.legend(loc="upper right", fontsize=9)
a1.set_title("Two-board simulation: real Board A drives real Board B over the Q1 wire (independent 100 MHz clocks)")
a2.step(t, q, where="post", color=GREEN, lw=0.4)
a2.set_ylabel("q"); a2.set_yticks([0, 1]); a2.set_xlabel("time (ms)"); a2.set_xlim(0, 240)
fig.tight_layout(); fig.savefig(OUT + "two_board_duty_steps.png", dpi=150); plt.close(fig)

# ---------- 4. Zoom: 1 kHz switching ripple in steady state ----------
sel = [(a, b, c) for a, b, c in zip(t, q, v) if 70 <= a <= 76]
fig, (a1, a2) = plt.subplots(2, 1, figsize=(10, 4), sharex=True, gridspec_kw={"height_ratios": [3, 1]})
a1.plot([s[0] for s in sel], [s[2] for s in sel], color=BLUE, lw=1.2)
a1.set_ylabel("output v"); a1.set_title("Zoom (50 % duty, steady state): the RLC averages the 1 kHz input, leaving a small ripple")
a2.step([s[0] for s in sel], [s[1] for s in sel], where="post", color=GREEN, lw=1.0)
a2.set_ylabel("q"); a2.set_yticks([0, 1]); a2.set_xlabel("time (ms)")
fig.tight_layout(); fig.savefig(OUT + "two_board_ripple_zoom.png", dpi=150); plt.close(fig)
print("figures written to", OUT)
