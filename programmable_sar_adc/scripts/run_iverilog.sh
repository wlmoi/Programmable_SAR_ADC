#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"

iverilog -g2012 -s tb_sar_core -o "$ROOT/out_sar_core.vvp" \
  "$ROOT/rtl/sar_core.sv" \
  "$ROOT/tb/tb_sar_core.sv"

vvp "$ROOT/out_sar_core.vvp"

iverilog -g2012 -s tb_ti_pipelined_sar_adc -o "$ROOT/out_ti.vvp" \
  "$ROOT/rtl/sar_core.sv" \
  "$ROOT/rtl/rda_controller.sv" \
  "$ROOT/rtl/sar_channel.sv" \
  "$ROOT/rtl/ti_pipelined_sar_adc.sv" \
  "$ROOT/tb/tb_ti_pipelined_sar_adc.sv"

vvp "$ROOT/out_ti.vvp"
