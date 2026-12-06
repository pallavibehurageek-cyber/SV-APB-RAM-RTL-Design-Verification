# APB RAM — SystemVerilog RTL and Verification

## Project overview

This repository contains a 32 x 32-bit APB RAM, an original mailbox-based SystemVerilog testbench, a separate UVM verification environment with functional coverage, and a SystemVerilog Assertions checker.

The APB RAM uses byte-addressed 32-bit words at addresses 0x00, 0x04, ... 0x7C. Unaligned addresses and addresses outside the implemented RAM range return PSLVERR. The DUT supports configurable ACCESS wait states through the WAIT_STATES parameter.

## Repository structure

~~~text
Design Files/
  APB_RAM_DUT.sv          APB3 RAM RTL
  Interface.sv            Interface for the original class-based testbench
  APB_RAM_DATA_PATH.png
  FSM_AMBA_APB.png

Test_environment/
  transaction.sv          Mailbox testbench transaction
  Generator.sv            Constrained-random transaction generator
  Driver.sv               APB master driver with PREADY polling
  Monitor.sv              Completed-transfer monitor
  score_board.sv          32-word reference-memory scoreboard
  Environment.sv          Mailbox-based environment
  Top_testbench.sv        Original testbench top

Verification_Smoke/
  apb_ram_smoke_tb.sv     Self-checking RTL smoke test without UVM
  README.md               Local run instructions

UVM_Verification/
  apb_if.sv               UVM interface and clocking blocks
  apb_seq_item.sv         UVM sequence item
  apb_sequences.sv        Directed and random sequences
  apb_read_seq.sv         Read-after-reset sequence
  apb_driver.sv            APB master driver
  apb_monitor.sv           Passive monitor and reset reporting
  apb_agent.sv             UVM agent
  apb_scoreboard.sv        Reference-memory scoreboard
  apb_coverage.sv          Functional coverage and crosses
  apb_env.sv               UVM environment
  apb_test.sv              Full regression test
  apb_pkg.sv               UVM package
  apb_uvm_top.sv           Clock/reset/DUT/SVA integration
  filelist.f               Compile file list

Assertions/
  apb_ram_sva.sv            APB protocol and response assertions

.github/workflows/
  apb-rtl-smoke.yml         Automated RTL smoke test for WAIT_STATES=0,1,2

Test_Results/
  Historical simulation logs and waveform files
~~~

## Verification content

### Fast RTL smoke test

A self-checking testbench in `Verification_Smoke/` checks reset initialization, write/readback across all 32 words, APB SETUP/ACCESS response behavior, wait-state latency, invalid-address errors, and response deassertion. GitHub Actions runs it using Icarus Verilog for `WAIT_STATES=0`, `1`, and `2`.

Run locally from the repository root:

~~~sh
iverilog -g2012 -s apb_ram_smoke_tb -P apb_ram_smoke_tb.WAIT_STATES=2 -o apb_ram_smoke.vvp "Design Files/APB_RAM_DUT.sv" Verification_Smoke/apb_ram_smoke_tb.sv
vvp apb_ram_smoke.vvp
~~~

This smoke test is not a substitute for the UVM regression or SVA checks. The automated workflow does not compile UVM or the assertion checker.

### Original class-based testbench

The original mailbox-based environment is retained and corrected to:
- Generate legal aligned word addresses across all 32 words and invalid addresses for error testing.
- Drive SETUP and ACCESS phases.
- Wait for PREADY rather than using a fixed delay.
- Sample only completed APB transfers.
- Check all 32 memory words using an independent reference model.
- Count scoreboard passes and failures and fail the run when mismatches occur.

### UVM verification

The UVM environment adds:
- Sequence item, sequencer, driver, monitor, active agent and environment.
- Directed full-memory write/readback.
- Walking-one and walking-zero data patterns.
- All-zero, all-one and alternating data patterns.
- Invalid and unaligned address tests.
- Sequential transfer and constrained-random tests.
- Mid-test reset and read-after-reset checking.
- Reference-memory scoreboard and transaction counters.
- Functional coverage for word address, read/write, PSLVERR, wait states and selected crosses.

### SystemVerilog Assertions

The separate assertion checker verifies:
- PENABLE requires PSEL.
- SETUP is followed by ACCESS.
- Address and control stability during wait states.
- Write-data stability during write wait states.
- PREADY is asserted only during ACCESS.
- PSLVERR is asserted only on a completed transfer.
- Valid addresses do not return PSLVERR.
- Invalid addresses do return PSLVERR.
- PENABLE drops after transfer completion.

## Address map and protocol scope

| Property | Value |
|---|---|
| Protocol | APB3-style |
| RAM depth | 32 words |
| Data width | 32 bits |
| Address width | 32 bits |
| Valid byte addresses | 0x00 to 0x7C, word-aligned |
| Read/write | Supported |
| Wait states | Parameterized with WAIT_STATES |
| Error response | PSLVERR for unaligned/out-of-range accesses |
| PSTRB | Not implemented in this APB3 version |

## Running the original testbench

Compile the files in Design Files and Test_environment with your SystemVerilog simulator, ensuring Interface.sv and the RTL are compiled before Top_testbench.sv. The exact command depends on your simulator.

## Running the UVM testbench

The UVM compile order is provided in UVM_Verification/filelist.f. Compile from the repository root and enable the UVM library supplied with your simulator.

Example QuestaSim flow (adjust UVM_HOME and paths for your installation):

~~~tcl
vlib work
vlog -sv +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm_pkg.sv -f UVM_Verification/filelist.f
vsim -c apb_uvm_top -do "run -all; quit -f"
~~~

The UVM top currently instantiates the DUT with WAIT_STATES=2. Run additional elaborations with WAIT_STATES=0 and WAIT_STATES=1 to exercise the zero-wait and one-wait coverage bins as well.

## Simulation evidence and status

Files already present under Test_Results are retained as historical project artifacts. The older text log includes scoreboard mismatches and must not be interpreted as a passing verification result.

The smoke test and GitHub Actions workflow have been added, but their first hosted run has not yet been inspected. The UVM environment and SVA checker also still require a compatible simulator run. Do not treat the test plan or coverage model as a passing full verification regression until the resulting compile, simulation, assertion and coverage logs have been reviewed.

## Tools

- SystemVerilog
- AMBA APB
- UVM
- SystemVerilog Assertions
- Functional coverage
- Icarus Verilog (RTL smoke test)
- Aldec Riviera-PRO / QuestaSim / Xcelium (UVM/SVA, depending on available support)
- Git and GitHub
