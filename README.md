# APB RAM — SystemVerilog RTL & Verification

A 32 × 32-bit synchronous RAM with an APB3-style interface, supported by a class-based SystemVerilog testbench, a UVM verification environment, functional coverage and SystemVerilog Assertions.

## Features

- APB SETUP/ACCESS transfer handling with configurable `PREADY` wait states.
- 32 word locations, each 32 bits wide.
- Byte-addressed, word-aligned map: `0x00`–`0x7C` (4-byte stride).
- `PSLVERR` response for unaligned or out-of-range addresses.
- Mailbox-based testbench with driver, monitor and reference scoreboard.
- UVM agent, sequences, monitor, scoreboard and functional coverage.
- Assertions for APB protocol behavior and response stability.
- Automated RTL smoke test through GitHub Actions.

## Repository layout

| Directory | Contents |
|---|---|
| `Design Files/` | APB RAM RTL and interface |
| `Test_environment/` | Class-based SystemVerilog testbench |
| `UVM_Verification/` | UVM testbench, sequences and coverage |
| `Assertions/` | APB protocol and response assertions |
| `Verification_Smoke/` | Self-checking RTL smoke test |
| `Test_Results/` | Historical simulation logs and waveforms |
| `.github/workflows/` | Automated smoke-test workflow |

## Run the RTL smoke test

Requires Icarus Verilog. From the repository root:

```sh
iverilog -g2012 -s apb_ram_smoke_tb \
  -P apb_ram_smoke_tb.WAIT_STATES=2 \
  -o apb_ram_smoke.vvp \
  "Design Files/APB_RAM_DUT.sv" \
  Verification_Smoke/apb_ram_smoke_tb.sv
vvp apb_ram_smoke.vvp
```

The GitHub Actions workflow runs the smoke test with `WAIT_STATES=0`, `1` and `2`. All three configurations passed in [the latest completed run](https://github.com/pallavibehurageek-cyber/SV-APB-RAM-RTL-Design-Verification/actions/runs/47646727370).

## UVM and assertions

The UVM sources and compile file list are in `UVM_Verification/`; the assertion checker is in `Assertions/`. These require a simulator with compatible UVM and SystemVerilog Assertions support. The hosted Icarus workflow does **not** compile or run the UVM environment or SVA checker.

## Verification status

The automated RTL smoke test has passed for all three configured wait-state values. The UVM environment and assertion suite still require a full simulator run and review. Older logs in `Test_Results/` are historical and include mismatches; they are not evidence of a passing current regression.

## Tools

SystemVerilog · AMBA APB · UVM · SystemVerilog Assertions · Functional Coverage · Icarus Verilog · QuestaSim / Xcelium / Riviera-PRO
