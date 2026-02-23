# Sequence Generator using iverilog 🚀

A comprehensive **Digital Design** project demonstrating a **sequence generator** implemented in **Verilog** using the **iverilog** compiler. This project showcases fundamental concepts including finite state machines (FSM), sequential logic, and testbench development.

## 📋 Table of Contents

- [Overview](#overview)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Installation](#installation)
- [How to Run](#how-to-run)
- [Features](#features)
- [Technical Details](#technical-details)
- [Understanding the Design](#understanding-the-design)
- [Simulation Output](#simulation-output)
- [Waveform Viewing](#waveform-viewing)
- [Project Learning Outcomes](#project-learning-outcomes)
- [Troubleshooting](#troubleshooting)

---

## Overview

This project implements a **sequence generator** that produces a specific bit sequence (1, 0, 1, 1) that repeats continuously. The design demonstrates:

- **Finite State Machine (FSM)** implementation
- **Synchronous sequential logic** with clock-driven state transitions
- **Combinational logic** for output decoding
- **Comprehensive testbench** for verification

### Generated Sequence
```
1 → 0 → 1 → 1 → (repeat)
```

---

## Project Structure

```
Sequence_Generator-iverilog/
│
├── sequence_generator.v        # Main module - FSM implementation
├── sequence_generator_tb.v     # Testbench - Verification
├── Makefile                    # Build automation
├── README.md                   # This file
├── .gitignore                  # Git ignore patterns
└── sequence_generator.vcd      # Waveform output (generated)
```

### File Descriptions

| File | Purpose |
|------|---------|
| `sequence_generator.v` | Core module with FSM logic for sequence generation |
| `sequence_generator_tb.v` | Testbench with comprehensive test cases |
| `Makefile` | Automation for compilation and simulation |
| `.gitignore` | Excludes generated files from git |

---

## Prerequisites

Before running this project, ensure you have the following installed:

### Required
- **iverilog** - Open-source Verilog compiler
- **vvp** - Verilog simulation runtime (usually comes with iverilog)

### Optional
- **GTKWave** - Waveform viewer for VCD files

### Installation Instructions

#### Windows (Using Chocolatey or Direct Download)

**Option 1: Using Chocolatey**
```powershell
choco install iverilog
```

**Option 2: Manual Download**
1. Download from [iverilog sourceforge](https://sourceforge.net/projects/iverilog/files/)
2. Extract to a directory
3. Add to PATH environment variable

**Option 3: Using apt (Windows Subsystem for Linux)**
```bash
sudo apt-get update
sudo apt-get install iverilog gtkwave
```

#### Linux (Ubuntu/Debian)
```bash
sudo apt-get update
sudo apt-get install iverilog gtkwave
```

#### macOS (Using Homebrew)
```bash
brew install iverilog gtkwave
```

### Verify Installation

```bash
iverilog -v          # Check iverilog version
which vvp            # Verify vvp is installed
gtkwave --version    # Check GTKWave (optional)
```

---

## How to Run

### Quick Start (Recommended)

```bash
# Navigate to project directory
cd Sequence_Generator-iverilog

# Compile and run the simulation
make run
```

### Step-by-Step Instructions

#### Step 1: Compile the Verilog Files
```bash
make compile
```
This generates the executable `sequence_generator.o`

#### Step 2: Run Simulation (Option A - Console Output)
```bash
make run
```
Displays the simulation output directly in the console with formatted tables.

#### Step 3: Run Simulation (Option B - With Waveform)
```bash
make sim
```
Generates both console output and a VCD waveform file (`sequence_generator.vcd`)

#### Step 4: View Waveform (Optional)
```bash
make wave
```
Opens GTKWave to visualize the timing diagram. This helps you see:
- Clock transitions
- State changes
- Output transitions
- Enable/Reset signals

### Alternative: Manual Commands

```bash
# Compile
iverilog -g2009 -o sequence_generator.o sequence_generator.v sequence_generator_tb.v

# Run simulation
vvp sequence_generator.o

# Run with waveform
vvp sequence_generator.o sequence_generator.vcd

# View waveform
gtkwave sequence_generator.vcd
```

### Cleanup

```bash
make clean
```
Removes all generated files (`.o`, `.vcd`)

---

## Features

### Design Features
✅ **Finite State Machine (FSM)** Implementation  
✅ **Synchronous Design** with clock-driven state transitions  
✅ **Reset Functionality** to initialize FSM to known state  
✅ **Enable/Disable Control** to pause sequence generation  
✅ **Modular Architecture** for easy extension and modification  

### Testbench Features
✅ **Comprehensive Test Cases** covering all functionality  
✅ **Console Output** with formatted test results  
✅ **VCD Waveform Generation** for wave analysis  
✅ **Test Coverage** including:
   - Power-on reset behavior
   - Sequence generation
   - Enable/disable control
   - Reset during operation

---

## Technical Details

### Module Specification

#### Inputs
| Signal | Type | Description |
|--------|------|-------------|
| `clk` | input | System clock (active on rising edge) |
| `reset` | input | Asynchronous reset (active high) |
| `enable` | input | Sequence generation enable (active high) |

#### Outputs
| Signal | Type | Description |
|--------|------|-------------|
| `sequence_out` | output | Current sequence bit output |

#### Port Behavior
```verilog
module sequence_generator (
    input wire clk,           // Clock input
    input wire reset,         // Active-high reset
    input wire enable,        // Enable signal
    output reg sequence_out   // Sequence output
);
```

### Timing Specifications
- **Clock Frequency**: Configurable (testbench uses 100 MHz)
- **Clock Period**: 10 ns (testbench default)
- **State Transition**: On rising clock edge (when enabled)
- **Reset**: Asynchronous, active high

---

## Understanding the Design

### State Machine Diagram

```
┌─────────────────────────────────────────────┐
│  Sequence Generator FSM - Generates 1,0,1,1 │
└─────────────────────────────────────────────┘

STATE_1 (Output: 1)
    │
    ├─ [if enabled] ──> STATE_0 (Output: 0)
    │                        │
    │                        ├─ [if enabled] ──> STATE_1_2 (Output: 1)
    │                        │                        │
    │                        │                        ├─ [if enabled] ──> STATE_1_3 (Output: 1)
    │                        │                        │                        │
    │                        └──────────────────────────┴─ [if enabled] ──> STATE_1
    │
    └─ [if disabled] ──> (remain in STATE_1)

Reset: Forces FSM to STATE_1 (Output: 1)
```

### Key Concepts Demonstrated

#### 1. **Sequential Logic (State Register)**
```verilog
always @(posedge clk or posedge reset) begin
    if (reset)
        current_state <= STATE_1;
    else if (enable)
        current_state <= next_state;
```
- Updates state on clock rising edge
- Asynchronous reset to initial state

#### 2. **Combinational Logic (Next State & Output)**
```verilog
always @(*) begin  // Combinational always block
    case (current_state)
        STATE_1: next_state = STATE_0;
        STATE_0: next_state = STATE_1_2;
        ...
    endcase
end
```

#### 3. **FSM State Encoding**
- STATE_1: 3'b000 (generates 1)
- STATE_0: 3'b001 (generates 0)
- STATE_1_2: 3'b010 (generates 1)
- STATE_1_3: 3'b011 (generates 1)

---

## Simulation Output

### Expected Console Output

```
=================================================
   Sequence Generator Testbench - iverilog
=================================================
Expected Sequence: 1, 0, 1, 1 (repeating)
=================================================
Time(ns) | Reset | Enable | Output | Status
-------------------------------------------------
      10 |     0 |      0 |      1 | Reset released
      20 |     0 |      0 |      1 | Disabled (no change)
      30 |     0 |      0 |      1 | Still disabled
      40 |     0 |      1 |      1 | Enabled - Start sequence
      50 |     0 |      1 |      0 | Sequence running...
      60 |     0 |      1 |      1 | Clock cycle
...
```

The output confirms:
- ✅ Sequence pattern: 1 → 0 → 1 → 1 → repeat
- ✅ Enable control works (sequence pauses when disabled)
- ✅ Reset functionality (forces state to 1)

---

## Waveform Viewing

### Using GTKWave

1. Generate waveform:
   ```bash
   make sim
   ```

2. Open waveform:
   ```bash
   make wave
   ```

3. In GTKWave:
   - Left panel shows signals: `clk`, `reset`, `enable`, `sequence_out`
   - Center pane shows timing diagram
   - Use zoom controls to analyze specific transitions
   - Right-click signals to analyze relationships

### Interpreting the Waveform

```
Time: 0ns ─┬─ 10ns ─┬─ 20ns ─┬─ 30ns ─┬─ 40ns ─┬─ 50ns ─┬─ 60ns ──┐
           │        │        │        │        │        │         │
clk:    ───┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬──┴──┬───│
              
reset:  ──────────────────────────────┐
                                       └──────────────────────
                                       
enable: ──────────────────────────────┬────────────────────
                                      │
output: ─────────────────────────┬────┴─┬─────┬──────┬─────
        (1)          (0)    (1)   (1)        
```

---

## Project Learning Outcomes

By working with this project, you'll learn:

### Verilog Concepts
- ✅ Module definition and port specification
- ✅ Finite State Machines (Mealy/Moore designs)
- ✅ Sequential logic with flip-flops
- ✅ Combinational logic
- ✅ Synchronous design methodology
- ✅ Asynchronous reset implementation
- ✅ `always @(posedge)` and `always @(*)` blocks

### Test Methodology
- ✅ Testbench structure and organization
- ✅ Test case design and verification
- ✅ VCD generation and waveform analysis
- ✅ Formal verification approach

### Tools & Workflow
- ✅ iverilog compilation process
- ✅ vvp simulation runtime
- ✅ Makefile automation
- ✅ Debugging with waveforms

### Digital Design Principles
- ✅ FSM design patterns
- ✅ State encoding strategies
- ✅ Clock and reset design
- ✅ Timing and simulation

---

## Troubleshooting

### Issue: `iverilog` command not found

**Solution:**
1. Verify installation: `which iverilog`
2. Add to PATH if needed
3. Reinstall iverilog
4. For Windows: Restart PowerShell/Command Prompt after install

### Issue: Makefile doesn't work

**Windows Users:**
- Use PowerShell or install GNU Make
- Or run commands manually without make

**Alternative without make:**
```powershell
iverilog -g2009 -o sequence_generator.o sequence_generator.v sequence_generator_tb.v
vvp sequence_generator.o
```

### Issue: VCD file not generated

**Solution:**
1. Check if testbench includes: `$dumpvars(0, sequence_generator_tb);`
2. Verify vvp completed successfully
3. Try: `vvp sequence_generator.o` (vvp automatically generates VCD)

### Issue: GTKWave won't open

**Solution:**
```bash
# Install GTKWave
# Windows: choco install gtkwave
# Linux: sudo apt-get install gtkwave
# macOS: brew install gtkwave

# Or view VCD in text editor (starts with $date)
cat sequence_generator.vcd
```

### Issue: Simulation runs but shows unexpected output

**Solution:**
1. Check clock frequency and test timing
2. Verify reset is released before enabling
3. Use make wave to see waveform
4. Check FSM state definitions

---

## GitHub Repository Setup

To push this project to GitHub:

```bash
# Initialize git repository (if not already done)
git init

# Add all files
git add .

# Commit
git commit -m "Initial commit: Sequence Generator iverilog project

- FSM-based sequence generator (1, 0, 1, 1)
- Comprehensive testbench with full coverage
- VCD waveform generation support
- Makefile automation
- Detailed documentation"

# Add remote (replace with your GitHub repo URL)
git remote add origin https://github.com/yourusername/sequence-generator-iverilog.git

# Push to GitHub
git branch -M main
git push -u origin main
```

---

## Project Statistics

| Metric | Value |
|--------|-------|
| Main Module LOC | ~65 |
| Testbench LOC | ~95 |
| Total Code | ~160 |
| FSM States | 4 |
| Test Cases | 5+ |
| Documentation | ✅ Complete |

---

## Author Notes

This project demonstrates solid understanding of:
- ✅ Verilog syntax and semantics
- ✅ Digital design fundamentals
- ✅ Testing and verification
- ✅ Tool usage (iverilog, vvp, GTKWave)
- ✅ Professional project organization

Perfect for showcasing:
- Coursework in Digital Design/DDC
- Understanding of HDL
- Verification methodology
- Professional documentation

---

## License

This project is open source and available for educational purposes.

---

## Quick Reference

| Command | Purpose |
|---------|---------|
| `make` | Default target (compile) |
| `make compile` | Compile Verilog files |
| `make run` | Compile and simulate (console output) |
| `make sim` | Compile and create waveform |
| `make wave` | Open waveform in GTKWave |
| `make full` | Recommended quick workflow |
| `make clean` | Remove generated files |
| `make help` | Display help message |

---

## Support & Questions

For issues or questions:
1. Check the [Troubleshooting](#troubleshooting) section
2. Review the comments in the Verilog files
3. Consult iverilog documentation
4. Check GTKWave help for waveform viewing

---

**Happy Learning! 🎓**

*Last Updated: February 2026*
