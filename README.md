# APB RAM — SystemVerilog RTL & UVM Verification

A SystemVerilog implementation and verification project for a **32-word × 32-bit APB RAM peripheral**. The repository brings together APB RTL, a modular verification environment, protocol checks, functional coverage, and a lightweight simulation smoke-test workflow.

> **Verification status:** Source-level verification infrastructure is included. An Icarus Verilog smoke test is not equivalent to executing the UVM environment; UVM, assertions, and coverage results must be confirmed with a compatible simulator before claiming full regression sign-off. No unmeasured coverage percentage or passing UVM regression is claimed here.

## Project Overview

The design implements a memory-mapped RAM accessed through the AMBA Advanced Peripheral Bus (APB). The verification work focuses on checking legal APB transfers, memory read/write behavior, reset handling, and wait-state behavior.

### Design highlights

- 32 words × 32 bits of memory
- APB slave interface
- Configurable wait-state behavior
- Synchronous reset handling
- Read and write transaction support
- SystemVerilog RTL and verification sources

## APB Protocol

An APB transfer consists of a setup phase followed by an access phase.

| Phase | Key behavior |
|---|---|
| Setup | The master asserts `PSEL`; address, direction, and write data are presented |
| Access | The master asserts `PENABLE`; the transfer completes when `PREADY` is high |

For writes, the peripheral captures `PWDATA` at the completed access. For reads, the peripheral provides `PRDATA` for the selected address. Wait states are represented by the peripheral holding `PREADY` low during the access phase.

## Architecture

```text
                 APB Master / Testbench
                          |
                          v
                 APB Interface Signals
                          |
                          v
                 +------------------+
                 |    APB RAM DUT   |
                 |  32 × 32 memory  |
                 +------------------+
                          |
                          v
                  Read / Write Data

       Verification environment observes the interface,
       checks transactions, and records functional coverage.
```

## Verification Environment

The repository includes modular SystemVerilog verification components intended to separate stimulus, signal-level driving, observation, and checking.

| Component | Responsibility |
|---|---|
| Sequence / stimulus | Creates APB transaction scenarios |
| Driver | Drives APB signals according to the transfer protocol |
| Monitor | Observes completed bus transfers |
| Scoreboard | Compares observed behavior with the expected memory model |
| Assertions | Check protocol and interface properties |
| Functional coverage | Tracks exercised transaction and protocol scenarios |
| Tests | Organize directed and randomized verification scenarios |

The exact runtime support for UVM, SystemVerilog Assertions (SVA), and functional coverage depends on the simulator and license configuration. A basic Icarus Verilog smoke test should be treated separately from a full UVM/SVA regression.

## Verification Scenarios

The verification plan is intended to exercise:

- Reset and post-reset behavior
- APB write and read transfers
- Read-after-write data integrity
- Multiple memory addresses
- Boundary and address-handling cases
- Wait-state insertion and completion
- Back-to-back transfers
- Protocol phase sequencing
- Scoreboard detection of mismatches

## Simulation and Validation

The repository includes an Icarus Verilog smoke-test workflow for basic RTL-level checks. Use a simulator with UVM and SVA support to compile and execute the full class-based verification environment and collect functional coverage.

Before treating the project as fully verified, confirm all of the following in the target simulator:

1. RTL and testbench compile without errors.
2. Directed tests complete successfully.
3. Wait-state and back-to-back scenarios behave as expected.
4. Assertions are enabled and report no unexpected failures.
5. Scoreboard checks pass for the exercised transactions.
6. Functional coverage is collected and reviewed.

Do not interpret a successful smoke test as proof that the complete UVM environment has been compiled or run.

## Tools & Technologies

- **HDL:** SystemVerilog
- **Bus protocol:** AMBA APB
- **Verification:** SystemVerilog / UVM-oriented components
- **Protocol checking:** SystemVerilog Assertions
- **Smoke testing:** Icarus Verilog
- **Automation:** GitHub Actions CI

## Skills Demonstrated

- APB protocol implementation and transaction sequencing
- SystemVerilog RTL design
- Memory-mapped peripheral design
- Modular testbench architecture
- Transaction monitoring and scoreboard-based checking
- Protocol assertion development
- Functional coverage planning
- Simulation debugging and CI workflow integration

## Repository

This project is maintained as a standalone APB RAM design-and-verification repository. It is separate from the AXI4-Lite PWM peripheral project.

---

**Project:** APB RAM — RTL Design & Verification  
**Memory organization:** 32 × 32 bits  
**Interface:** AMBA APB  
**Primary HDL:** SystemVerilog
