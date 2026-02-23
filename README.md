# RISC32-SIMD: Custom 32-bit Processor & Median Filter

### Overview

This project is a hardware/software co-design involving a **32-bit RISC processor** implemented in Verilog and an associated **Median Filter** application written in custom RISC-V assembly.

The processor utilizes a **Harvard Architecture** (independent instruction and data memories) and features a specialized **SIMD (Single Instruction, Multiple Data)** extension. This extension allows for parallel byte-wise operations, significantly accelerating image and signal processing tasks like the included median filter.

---

### Hardware Architecture

#### **The ISA (Instruction Set Architecture)**

The processor supports a 14-instruction set, including standard RISC-V computational and control flow instructions, plus two custom SIMD instructions.

| Category | Instructions | Description |
| --- | --- | --- |
| **Arithmetic/Logic** | `add`, `addi`, `sub`, `and`, `xori`, `srl` | Standard 32-bit integer operations. |
| **Control Flow** | `beq`, `blt`, `jal`, `jalr` | Conditional branching and jump-and-link for subroutines. |
| **Memory** | `lw`, `sw` | Word-aligned load and store from/to data memory. |
| **SIMD Extensions** | `add_v`, `avg_v` | Parallel 8-bit addition and averaging across four bytes. |

---

###  Repository Structure

```text

- src/
    * cpu.v           # Processor implementation (Control Unit & Datapath)
    * computer.v      # Top-level: Integrates CPU with RAM/ROM
    * test.v          # Testbench for clock/reset and waveform generation
    * prog.asm        # Assembly source for the Median Filter
- resources/
    * memfile_inst.hex # Precompiled machine code (Instruction Memory)
    * memfile_data.hex # Initial measurements array (Data Memory)
- out/
    * test.vcd        # Execution waveform for GTKWave analysis
    * memfile_data_after_simulation.hex # Data memory post-execution
- bin/
    * run             # Compiled simulation binary
- Makefile            # Automated build and test system

```

---

### Getting Started

#### **Prerequisites**

* **Icarus Verilog**: For compiling and simulating Verilog modules.
* **GTKWave**: For visualizing signal transitions.

#### **Simulation Workflow**

To run the full simulation and verify the median filter results:

1. **Compile & Run**:
```bash
make test

```


2. **Analyze Waveforms**:
Check the timing of the Program Counter (PC) and Register File updates:
```bash
make waves

```


3. **Verify Data**:
Compare `resources/memfile_data.hex` with `out/memfile_data_after_simulation.hex` to confirm the noise was suppressed by the filter.

---

### Program S: Median Filter Logic

The assembly program implements a **1D Median Filter** to remove random noise from a signed 32-bit integer array.

* **Routine**: `median_of_three` calculates the median of a window of 3 elements .
* **Memory Map**:
* `0x00000004`: Stores the total number of items in the array.
* `0x00000008`: Pointer to the base address of the array.


* **Optimization**: The entire logic is optimized to fit within the **512B** instruction memory limit, strictly following the RISC-V calling convention for function calls (`jal`/`jalr`).

---

### Technical Specifications

* **Data Width**: 32-bit
* **Address Space**: 32-bit byte-addressed
* **Pipeline**: Single-cycle implementation (Instruction Memory  Decode  Execute  Data Memory  Writeback).
* **Endianness**: Little-endian.
