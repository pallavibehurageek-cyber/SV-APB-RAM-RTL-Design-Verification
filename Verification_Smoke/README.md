# APB RAM RTL Smoke Test

This directory contains a self-checking SystemVerilog testbench for a quick functional check of the APB RAM RTL. It has no UVM dependency and is run with Icarus Verilog in GitHub Actions.

## What it checks

- Reset initialization and readback of the cleared memory.
- Writes to and reads from all 32 RAM words.
- APB SETUP and ACCESS response behavior.
- Exact `PREADY` wait-state latency.
- `PSLVERR` for unaligned and out-of-range accesses.
- Response signals returning inactive after each transfer.
- Valid memory contents remaining unchanged after invalid writes.

The testbench checks the configured wait-state count on every transfer.

## Run locally

From the repository root, install Icarus Verilog and run:

```sh
iverilog -g2012 -s apb_ram_smoke_tb \
  -P apb_ram_smoke_tb.WAIT_STATES=2 \
  -o apb_ram_smoke.vvp \
  "Design Files/APB_RAM_DUT.sv" \
  Verification_Smoke/apb_ram_smoke_tb.sv

vvp apb_ram_smoke.vvp
```

The expected final line for a successful run is:

```text
PASS: APB RAM smoke test completed (WAIT_STATES=2)
```

To check the other supported settings, repeat the compile and run commands with `WAIT_STATES=0` and `WAIT_STATES=1`.

## GitHub Actions

The workflow at `.github/workflows/apb-rtl-smoke.yml` runs the same compile-and-run flow as a three-way matrix:

- `WAIT_STATES=0`
- `WAIT_STATES=1`
- `WAIT_STATES=2`

It runs on pushes, pull requests and manual dispatch.

## Scope and limitations

This is an RTL smoke test, not a complete verification signoff. It does not compile or run the UVM environment or the SystemVerilog Assertions checker. Those require a simulator with compatible UVM and SVA support, followed by review of the scoreboard, assertion and coverage results.
