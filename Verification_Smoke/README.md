# APB RAM smoke test

This small self-checking SystemVerilog testbench provides a simulator-friendly
functional check that does not require UVM.

It checks:

- Reset initialization and readback.
- Writes and reads across all 32 words.
- Correct SETUP and ACCESS response behavior.
- PREADY wait-state latency.
- PSLVERR behavior for unaligned and out-of-range addresses.
- Deassertion of response signals after a transfer.
- Protection of valid memory contents from invalid writes.

## Run locally

From the repository root, with Icarus Verilog installed:

```sh
iverilog -g2012 -s apb_ram_smoke_tb \
  -P apb_ram_smoke_tb.WAIT_STATES=2 \
  -o apb_ram_smoke.vvp \
  "Design Files/APB_RAM_DUT.sv" \
  Verification_Smoke/apb_ram_smoke_tb.sv
vvp apb_ram_smoke.vvp
```

Repeat with `WAIT_STATES=0` and `WAIT_STATES=1` to check the other
latencies. The GitHub Actions workflow runs all three settings automatically.

## Scope

This is a fast RTL smoke test, not a replacement for the UVM regression or
the SVA checker. The UVM environment and assertion suite still require a
simulator with compatible UVM and SystemVerilog Assertions support.
