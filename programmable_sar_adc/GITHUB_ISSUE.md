Suggested title: Application: Programmable SAR ADC — Project Submission

## Overview

A synthesizable SystemVerilog implementation of a programmable, two-stage pipelined SAR ADC digital controller with time-interleaved channels, a background RDA calibration loop, and digital background offset calibration (DCOC). The repository includes parameterized RTL, testbenches, simulation scripts, and preliminary simulation outputs.

## Detailed Description

- Architecture: Modular RTL separated into `sar_core.sv` (SAR bit-cycle controller), `sar_channel.sv` (two-stage pipelined SAR channel), `rda_controller.sv` (background RDA loop), and `ti_pipelined_sar_adc.sv` (top-level time-interleaved wrapper with DCOC).
- Implementation: Parameterized for resolution and TI channels; synthesizable RTL (no `real`/`integer` in RTL). Testbenches model simplified analog behavior for verification.
- Deliverables so far: RTL sources, unit and system testbenches, simulation scripts, and preliminary simulation outputs in the repository. AMS analog models and the physical backend (GDS) are pending.

## Brief Description of Our Project

Programmable time-interleaved two-stage pipelined SAR ADC digital-control RTL optimized for high-throughput, energy-efficient mixed-signal systems.

## List of Team Members

- Williiam Anthony (Third Year Electrical Engineering Student, ITB) — RTL & verification

## Links

- Repository: https://github.com/wlmoi/Programmable_SAR_ADC

## Current Progress

- Estimated completion: **65%**
- Completed: parameterized RTL (`rtl/`), unit & system testbenches (`tb/`), simulation scripts (`scripts/`), preliminary simulation outputs (`Synthesize/out_*.vvp`), and pin list.
- Remaining: analog AMS models, formal verification, full synthesis/back-end flow to GDS, slides/proposal, and integration documentation.

## Link to GDS File

- TBA

## Pin Lists

- See repository link above.

---

**Requested action:** Please consider this issue our formal application submission. Reviewers: please confirm next steps and required artifacts (GDS, slides, formal verification results, etc.).

Last updated: 2026-05-27
