$Root = Resolve-Path (Join-Path $PSScriptRoot "..")

iverilog -g2012 -s tb_sar_core -o (Join-Path $Root "out_sar_core.vvp") `
  (Join-Path $Root "rtl\sar_core.sv") `
  (Join-Path $Root "tb\tb_sar_core.sv")

vvp (Join-Path $Root "out_sar_core.vvp")

iverilog -g2012 -s tb_ti_pipelined_sar_adc -o (Join-Path $Root "out_ti.vvp") `
  (Join-Path $Root "rtl\sar_core.sv") `
  (Join-Path $Root "rtl\rda_controller.sv") `
  (Join-Path $Root "rtl\sar_channel.sv") `
  (Join-Path $Root "rtl\ti_pipelined_sar_adc.sv") `
  (Join-Path $Root "tb\tb_ti_pipelined_sar_adc.sv")

vvp (Join-Path $Root "out_ti.vvp")
