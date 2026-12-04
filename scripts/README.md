# Scripts

| File | Purpose |
|---|---|
| `trace/trace_pwm.v` | Board A: q for the four duty settings -> `trace_pwm.csv` |
| `trace/trace_step.v` | Board B: step response (q held at 1) -> `trace_step.csv` |
| `trace/trace_system.v` | Board A + Board B over the Q1 wire, duty 50 -> 70 -> 30 % -> `trace_system.csv` |
| `make_plots.py` | builds `images/simulation/*.png` from the CSV files |

```bash
cd scripts/trace
iverilog -g2005 -o tsys -s trace_system ../../rtl/common/*.v ../../rtl/board_a/*.v ../../rtl/board_b/*.v trace_system.v && vvp -n tsys
iverilog -g2005 -o ts   -s trace_step   ../../rtl/common/*.v ../../rtl/board_b/*.v trace_step.v && vvp -n ts
iverilog -g2005 -o tp   -s trace_pwm    ../../rtl/common/*.v ../../rtl/board_a/*.v trace_pwm.v && vvp -n tp
cd ../.. && python3 scripts/make_plots.py
```
