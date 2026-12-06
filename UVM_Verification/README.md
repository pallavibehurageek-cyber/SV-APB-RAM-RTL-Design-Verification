# APB RAM — UVM Verification

This directory contains a UVM testbench for the 32-word × 32-bit APB RAM in `Design Files/APB_RAM_DUT.sv`.

## DUT interface and address map

The RAM uses aligned byte addresses:

| Word | Address |
|---:|---:|
| 0 | `0x00` |
| 1 | `0x04` |
| … | … |
| 31 | `0x7C` |

Unaligned addresses and addresses above `0x7C` return `PSLVERR`. The APB3-style interface supports configurable `PREADY` wait states. `PSTRB` is not part of this design.

The UVM top defaults to `WAIT_STATES=2`. The driver waits for `PREADY` and reports a fatal timeout if a transfer does not complete within its configured limit.

## Testbench architecture

| File | Purpose |
|---|---|
| `apb_if.sv` | APB interface and driver/monitor clocking blocks |
| `apb_seq_item.sv` | Constrained-random APB transaction |
| `apb_sequences.sv`, `apb_read_seq.sv` | Directed and constrained-random sequences |
| `apb_driver.sv` | Drives SETUP and ACCESS phases; polls `PREADY` |
| `apb_monitor.sv` | Publishes completed transfers and reset events |
| `apb_agent.sv`, `apb_env.sv` | UVM agent and environment connections |
| `apb_scoreboard.sv` | 32-word reference model, read-data and error checks |
| `apb_coverage.sv` | Address, direction, error, wait-state and data-pattern coverage |
| `apb_test.sv` | Main regression test |
| `apb_uvm_top.sv` | Clock, reset, DUT and verification integration |
| `../Assertions/apb_ram_sva.sv` | APB protocol and response assertions |

## Test scenarios

The main test includes:
- Write/readback before and after a mid-test reset.
- Writes and reads across all 32 memory locations.
- Walking-one, walking-zero, all-zero, all-one and alternating data patterns.
- Invalid and unaligned read/write accesses.
- Sequential transfers across the address map.
- 250 constrained-random legal transactions.

The monitor reports only completed APB transfers to the scoreboard and coverage collector. Reset events are reported separately; the scoreboard clears its reference memory when reset is observed.

## Compile and run

Compile from the repository root with a simulator that supports SystemVerilog, UVM and SystemVerilog Assertions. The file list is `UVM_Verification/filelist.f`; it includes the DUT, interface, assertion checker, UVM package and top.

Example Questa-style flow when using a source-based UVM installation (set `UVM_HOME` to the UVM source directory first):

```tcl
vlib work
vlog -sv +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm_pkg.sv -f UVM_Verification/filelist.f
vsim -c apb_uvm_top -do "run -all; quit -f"
```

Adapt the UVM library and compile options to the simulator installation. To exercise other wait-state settings, override the top-level `WAIT_STATES` parameter to `0` and `1` in separate runs; the default is `2`.

## Validation status

The GitHub Actions Icarus smoke test checks the RTL at `WAIT_STATES=0`, `1` and `2`. It does **not** compile or run this UVM environment or the SVA checker. A simulator-based UVM/SVA run, including review of its scoreboard, assertion and coverage results, is still required before claiming a full verification pass.
