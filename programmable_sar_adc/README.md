# Programmable SAR ADC (Digital Control RTL)

This folder contains synthesizable SystemVerilog for a programmable, two-stage pipelined SAR ADC controller with a background RDA loop, plus curated testbenches that model the analog behavior in a simplified way.

Key features
- Parameterized resolution (stage bits and redundancy)
- Two-way time-interleaved scheduling (TI_CHANNELS parameter)
- Background RDA loop with 8-bit SCC control code
- Synthesizable RTL (no real or integer types in RTL)

Files
- rtl/sar_core.sv: SAR bit-cycle controller
- rtl/rda_controller.sv: RDA update loop
- rtl/sar_channel.sv: two-stage pipelined SAR channel
- rtl/ti_pipelined_sar_adc.sv: top-level TI wrapper
- tb/tb_sar_core.sv: SAR core unit test
- tb/tb_ti_pipelined_sar_adc.sv: system test with simplified analog model
- scripts/run_iverilog.sh: run tests (Linux/macOS)
- scripts/run_iverilog.ps1: run tests (Windows PowerShell)

How to run (Icarus Verilog)
- Linux or Colab:
  - sudo apt-get update -y
  - sudo apt-get install -y iverilog
  - bash scripts/run_iverilog.sh
- Windows PowerShell:
  - scripts/run_iverilog.ps1

Notes
- Analog blocks are abstracted in the testbenches; replace with AMS models for mixed-signal verification.
- Digital combine logic is simplified and intended as a reusable template for further calibration work.
- Architecture inspiration is noted in the top-level RTL comments.

Reference:
[https://ieeexplore.ieee.org/document/11482589](https://ieeexplore.ieee.org/document/11482589)