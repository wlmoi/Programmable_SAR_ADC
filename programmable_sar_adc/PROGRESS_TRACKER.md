# Progress Tracker — Programmable SAR ADC

Last updated: 2026-05-27

**Overall progress:** 65%

## Status by task

- **RTL Implementation:** Completed — `rtl/sar_core.sv`, `rtl/sar_channel.sv`, `rtl/rda_controller.sv`, `rtl/ti_pipelined_sar_adc.sv`
- **Unit testbench:** Completed — `tb/tb_sar_core.sv`
- **System testbench:** Completed — `tb/tb_ti_pipelined_sar_adc.sv`
- **Simulation scripts:** Completed — `scripts/run_iverilog.sh`, `scripts/run_iverilog.ps1`
- **DCOC (Digital offset calibration):** RTL implemented (refer to top-level in `Synthesize/` README)
- **Preliminary synthesis/test outputs:** Present in `Synthesize/` (`out_sar_core.vvp`, `out_ti.vvp`)
- **Pin list:** Present — see [Synthesize/pins.md](Synthesize/pins.md#L1-L200)
- **Analog AMS models:** Pending
- **Formal verification:** Pending
- **GDS / Physical backend:** Pending
- **Slides / Proposal / Documentation:** TBA

## Next action items

1. Integrate AMS analog models into testbenches (owner: Williiam)
2. Expand verification coverage across TI channels and corner cases
3. Run full synthesis/back-end flow toward GDS
4. Prepare proposal & slides for submission

