#!/usr/bin/env bash
# Runs both self-checking testbenches with Icarus Verilog (iverilog 11+).
# Usage:  ./sim/run_sim.sh        (from the repository root)
set -e
cd "$(dirname "$0")/.."
mkdir -p sim/build sim/results

echo "== Board A (top_source) =="
iverilog -g2005 -o sim/build/tb_a rtl/common/*.v rtl/board_a/*.v sim/tb_top_source.v
vvp -n sim/build/tb_a | tee sim/results/board_a.log

echo "== Board B (top_plant)  (simulates ~102 ms, takes about a minute) =="
iverilog -g2005 -o sim/build/tb_b rtl/common/*.v rtl/board_b/*.v sim/tb_top_plant.v
vvp -n sim/build/tb_b | tee sim/results/board_b.log
