# APB RAM UVM Verification

This directory contains a UVM environment for the repository's 32 x 32-bit APB RAM.

## DUT address map

The RAM uses byte addresses:

- 32-bit word 0: 0x00
- 32-bit word 1: 0x04
- ...
- 32-bit word 31: 0x7C

Addresses must be word-aligned. Unaligned addresses and addresses above 0x7C return PSLVERR. The DUT is APB3-style and supports PREADY wait states and PSLVERR. PSTRB is not part of this version of the interface.

The DUT parameter WAIT_STATES defaults to 2 in the UVM top. The scoreboard and monitor sample only completed transfers. Reset events are tracked separately from completed APB transactions.

## UVM architecture

- apb_if.sv: APB interface and clocking blocks
- apb_seq_item.sv: constrained-random APB transaction
- apb_sequences.sv: write/read, full-memory, data-pattern, invalid-address, sequential and random sequences
- apb_driver.sv: APB SETUP/ACCESS driver with PREADY polling, clocking-block-aligned outputs and timeout
- apb_monitor.sv: passive handshake-based transaction collection and reset event reporting
- apb_agent.sv: active UVM agent
- apb_scoreboard.sv: 32-word reference memory, PSLVERR and read-data checking
- apb_coverage.sv: address, operation, error, data-pattern, wait-state and cross coverage
- apb_env.sv: connects monitor analysis port to scoreboard and coverage
- apb_test.sv: full regression including a mid-test reset
- apb_uvm_top.sv: clock, reset, DUT and verification-top integration
- ../Assertions/apb_ram_sva.sv: APB protocol and address-response assertions

## Compile order

The file list is intended to be compiled from the repository root after enabling the simulator's UVM library. The SystemVerilog interface and assertion checker are compiled before the UVM package; the APB RAM RTL is compiled first.

Example QuestaSim flow (adjust the UVM library path for your installation):

~~~tcl
vlib work
vlog -sv +incdir+$env(UVM_HOME)/src $env(UVM_HOME)/src/uvm_pkg.sv -f UVM_Verification/filelist.f
vsim -c -do "run -all; quit -f" apb_uvm_top
~~~

For Xcelium, compile with the simulator's UVM support and the sources listed in filelist.f.

## Regression scenarios

1. Write/readback before reset.
2. Mid-test reset and read-after-reset check.
3. Write/read all 32 RAM words.
4. Walking-one and walking-zero data patterns.
5. All-zero, all-one and alternating data patterns.
6. Invalid and unaligned read/write accesses.
7. Sequential transfers over all RAM locations.
8. 250 constrained-random legal transactions.

The UVM top uses WAIT_STATES=2 to exercise wait-state handling. Run additional elaborations with WAIT_STATES=0 and WAIT_STATES=1 to close all wait-state coverage bins.

## Validation status

The separate Icarus Verilog smoke workflow exercises the RTL for WAIT_STATES=0, 1 and 2, but it does not compile UVM or the SVA checker. The UVM environment and assertion suite still require a simulator with compatible UVM and SystemVerilog Assertions support. Do not treat the UVM test plan or coverage model as a passing regression until those tools have compiled and run the test and the resulting logs have been reviewed.
