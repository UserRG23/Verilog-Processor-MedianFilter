# RISC32-SIMD Processor Design

### Project Overview

This repository contains the full design and implementation of a custom **32-bit RISC processor** built in Verilog. The project spans the entire stack of computer architecture: from designing the hardware datapath and control unit to writing a noise-reduction application in machine code.

The processor utilizes a **Harvard Architecture** (separate instruction and data memory) and supports a custom ISA that blends standard RISC-V instructions with specialized **SIMD (Single Instruction, Multiple Data)** extensions for vectorized byte processing.

### ISA Specification

The processor implements a 14-instruction set categorized into two tiers:

#### 1. Basic ISA

Supports standard arithmetic, logical, memory, and branching operations:

* **Arithmetic:** `add`, `addi`, `sub`
* **Logic:** `and`, `xori`, `srl`
* **Memory:** `lw` (Load Word), `sw` (Store Word)
* **Control Flow:** `beq`, `blt`, `jal`, `jalr`

#### 2. Extended SIMD ISA

Designed for parallel byte manipulation (ideal for image or signal processing):

* **`add_v`**: Parallel 8-bit addition across four segments of a 32-bit register.
* **`avg_v`**: Parallel 8-bit averaging of four segments.

---

### Program S: Median Filter

The primary application of this processor is a **Median Filter** designed to suppress noise in a 1D array of signed 32-bit integers.

**Logic Highlights:**

* **Routine:** `median_of_three` accepts a pointer and calculates the median of the current element and its two neighbors.
* **Constraint Handling:** The program reads array metadata (size and start address) from fixed memory locations:
* `0x00000004`: Array Size
* `0x00000008`: Array Starting Address


* **Optimization:** The solution is constrained to 128 words (512 B) of instruction memory, requiring highly efficient assembly coding.

---

### Repository Structure

| File        | Description                                                          |
| ----------- | -------------------------------------------------------------------- |
| `CPU.v`     | **Core Verilog Design**: Processor module and sub-components.        |
| `prog1.asm` | **Assembly Source**: The median filter implementation.               |
| `prog1.hex` | **Machine Code**: Hexadecimal representation for instruction memory. |

---

### Getting Started

#### Hardware Simulation

The CPU is designed to be compatible with standard Verilog simulators (like Icarus Verilog or Vivado). The top-level module is defined as:

```verilog
module processor( 
    input clk, reset,
    output [31:0] PC,
    input [31:0] instruction,
    output WE,
    output [31:0] address_to_mem,
    output [31:0] data_to_mem,
    input [31:0] data_from_mem
);

```

#### Software Execution

1. Load the `.hex` file into the instruction memory.
2. Populate the data memory at `0x04` and `0x08` with your test array metadata.
3. Set `reset` to high, then pulse the `clk` to begin execution from `0x00000000`.

---

### Tech Stack

* **Hardware:** Verilog HDL
* **Assembly:** RISC-V (Custom Subset)
* **Simulation:** RARS (RISC-V Assembler and Runtime Simulator)
