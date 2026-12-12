# Round-Robin Bus Arbiter Verilog
A four-requester Round-Robin Bus Arbiter implemented and verified using Verilog HDL.

## Project Status
Completed

## Overview
This project implements a four requester Round-Robin Bus Arbiter using Verilog HDL. the arbiter manages multiple requesters competing for a shared resource by granting access to one requester at a time. A rotating priority pointer ensures that priority shifts between requesters, preventing a single requester from continuously receiving preference when all requests remain active.
The design was simulated using EDA Playground, and its functionality was verified through a testbench.

## Tools Used 
- Verilog HDL
- EDA Playground
- EPWave

## System Components
- Arbiter Module: Determines which requester receives access.
- Clock(clk): Controls synchronous priority updates.
- Reset(rst): Initializes the priority pointer.
- Request Inputs(req[3:0]): Receive requests from four requesters.
- Grant Outputs(grant[3:0]): Indicate the selected requester.
- Priority Pointer(priority_ptr): Tracks the starting position for arbitration.

## Working
The arbiter checks the request inputs in a circular order, starting from the requester indicated by the priority pointer. The first active requester receives the grant, while all other grant outputs remain inactive.

After a grant is issued, the priority pointer advances to the next requester. When multiple requesters remain active, the rotating priority allows them to receive grants in sequence. When no requests are active, the grant output remains zero.

Note: The grant selection is combinational, while the priority pointer updates synchronously with the clock.

## Simulation Result
The design was verified using a Verilog testbench covering the following scenarios:
- No active requests.
- A single active requester.
- Four simultaneous active requsts.
- Changing request patterns.

When all four requesters remained active, the arbiter produced the following grant sequence:

0001 -> 0010 -> 0100 -> 1000

The simulation is completed successfully, and all test cases passed.

### Simulation Result
![Round-Robin Simulation Result](round-robin-simulation-result.png)

### EPWave
![Round-Robin EPWave](round-robin-epwave.png)

## Files
The Verilog source files and testbench are included in this repository.

## Simulation
The design and testbench were simulated using EDA Playground. the resulting waveforms were inspected using EPWave to verify the grant outputs and priority pointer updates.

[View and run the simulation using EDA Playground](https://edaplayground.com/x/9_Bw)

## What I Learned
- Understanding round-robin arbitration and rotating priority.
- Implementing combinational logic using Verilog HDL.
- Using sequential logic to update the priority pointer.
- Writing testbenches to verify hardware functionality.
- Analyzing simulation waveforms using EPWave.
- Verifying arbitration behavior under different request conditions.
