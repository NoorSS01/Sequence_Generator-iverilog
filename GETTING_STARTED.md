# Getting Started with Sequence Generator

## 🚀 Quick Start (5 Minutes)

### 1. **Install iverilog** (First time only)

**Windows (PowerShell as Admin):**
```powershell
# Using Chocolatey
choco install iverilog

# OR download from: https://sourceforge.net/projects/iverilog/files/
# And add to PATH
```

**Linux:**
```bash
sudo apt-get install iverilog
```

**macOS:**
```bash
brew install iverilog
```

### 2. **Run the Project**

```bash
# Navigate to project
cd Sequence_Generator-iverilog

# Compile and run (simplest)
make run

# OR manually
iverilog -g2009 -o sequence_generator.o sequence_generator.v sequence_generator_tb.v
vvp sequence_generator.o
```

### 3. **View Results**

You should see output showing the sequence: **1 → 0 → 1 → 1 → repeat**

---

## 📚 Understanding the Code

### The Sequence Generator Module

**What it does:**
- Generates a repeating sequence: 1, 0, 1, 1
- Uses a state machine with 4 states
- Controlled by clock, reset, and enable signals

**Key parts:**

```verilog
// 1. State definitions (4 states for 4 bits of sequence)
parameter STATE_1 = 3'b000;     // Output 1
parameter STATE_0 = 3'b001;     // Output 0
parameter STATE_1_2 = 3'b010;   // Output 1
parameter STATE_1_3 = 3'b011;   // Output 1

// 2. Sequential Logic - Updates state on clock edge
always @(posedge clk or posedge reset) begin
    if (reset)
        current_state <= STATE_1;
    else if (enable)
        current_state <= next_state;
end

// 3. Combinational Logic - Determines next state
always @(*) begin
    case (current_state)
        STATE_1: next_state = STATE_0;      // 1 -> 0
        STATE_0: next_state = STATE_1_2;    // 0 -> 1
        STATE_1_2: next_state = STATE_1_3;  // 1 -> 1
        STATE_1_3: next_state = STATE_1;    // 1 -> 1 (loop)
    endcase
end

// 4. Output Logic - Generates output based on state
always @(*) begin
    case (current_state)
        STATE_1: sequence_out = 1'b1;
        STATE_0: sequence_out = 1'b0;
        STATE_1_2: sequence_out = 1'b1;
        STATE_1_3: sequence_out = 1'b1;
    endcase
end
```

---

## 🧪 Understanding the Testbench

**What it tests:**

1. **Reset Behavior** - Does FSM go to correct state?
2. **Enable/Disable** - Does enable control work?
3. **Sequence** - Is output correct sequence?
4. **Clock Synchronization** - Do state changes align with clock?

**Testbench structure:**

```verilog
// 1. Test signal declarations
reg clk, reset, enable;
wire sequence_out;

// 2. Module instantiation
sequence_generator uut (
    .clk(clk), .reset(reset), .enable(enable),
    .sequence_out(sequence_out)
);

// 3. Clock generation
initial begin
    clk = 0;
    forever #5 clk = ~clk;  // 10ns period = 100 MHz
end

// 4. Test scenarios
initial begin
    // Test case 1: Release reset
    reset = 1;
    #10 reset = 0;
    
    // Test case 2: Enable sequence
    #10 enable = 1;
    
    // Test case 3: Observe sequence
    repeat(12) @(posedge clk);
end
```

---

## 🎯 Common Tasks

### Task 1: Modify the Sequence
**Goal:** Change sequence to 1, 1, 0, 1 instead of 1, 0, 1, 1

**Steps:**
1. Open `sequence_generator.v`
2. Find the "Next State Calculation" section
3. Change the next_state assignments:
   ```verilog
   // Before
   STATE_1: next_state = STATE_0;      // 1 -> 0
   
   // After (for new sequence)
   STATE_1: next_state = STATE_1_2;    // 1 -> 1
   ```
4. Recompile and test: `make run`

### Task 2: Generate Different Length Sequence
**Goal:** Create 5-bit sequence: 1, 0, 0, 1, 0

**Steps:**
1. Add 5 states instead of 4
2. Update parameter definitions
3. Update next_state case statements
4. Update output logic

### Task 3: Add Sequence Counter
**Goal:** Display which bit we're on (0-3)

**Steps:**
1. Add output port: `output [1:0] bit_position`
2. Add logic in output section:
   ```verilog
   always @(*) begin
       case (current_state)
           STATE_1: bit_position = 2'b00;
           STATE_0: bit_position = 2'b01;
           STATE_1_2: bit_position = 2'b10;
           STATE_1_3: bit_position = 2'b11;
       endcase
   end
   ```

---

## 🔍 Debugging Tips

### Issue: Output seems wrong

**Solution:**
1. Check reset release timing
2. Verify enable is asserted
3. Use waveform: `make wave`
4. Add $display statements in testbench

### Issue: State not transitioning

**Check:**
- Is clock running? (`always forever #5 clk = ~clk`)
- Is enable=1?
- Is reset=0?
- Did compilation succeed?

### Issue: Can't compile

**Try:**
```bash
# Verbose compilation
iverilog -v

# Check Verilog syntax
iverilog -Wall -g2009 sequence_generator.v sequence_generator_tb.v
```

---

## 📊 How to View Waveform (GTKWave)

### Installation
```bash
# Windows (Chocolatey)
choco install gtkwave

# Linux
sudo apt-get install gtkwave

# macOS
brew install gtkwave
```

### View Waveform
```bash
# Generate waveform
make sim

# Open in GTKWave
make wave
```

### In GTKWave
1. **Left panel** - Shows all signals (clk, reset, enable, sequence_out)
2. **Click signals** - Adds them to waveform
3. **Center area** - Shows timing diagram
4. **Zoom** - Use + / - buttons or scroll
5. **Cursor** - Click on edges to see exact times

### Reading the Waves
```
Rising edge:  ↗ (low to high)
Falling edge: ↘ (high to low)
Steady:       ── (no change)
```

---

## 🎓 Learning Concepts

### FSM (Finite State Machine)
- A circuit with discrete states
- Transitions between states based on inputs
- Two types: Mealy (output depends on state+input) and Moore (output depends only on state)
- This project uses Moore FSM

### Synchronous vs Asynchronous
- **Synchronous:** Changes happen on clock edge
- **Asynchronous:** Changes happen immediately (like reset)

### Sequential vs Combinational
- **Sequential:** Output depends on current state AND past inputs (has memory)
- **Combinational:** Output depends only on current inputs (no memory)

### always @(*) vs always @(posedge clk)
- **always @(*):** Combinational (updates immediately when inputs change)
- **always @(posedge clk):** Sequential (updates only on clock edge)

---

## 📝 Tools Reference

| Tool | Purpose | Install |
|------|---------|---------|
| **iverilog** | Verilog compiler | `choco install iverilog` |
| **vvp** | Simulator (comes with iverilog) | Same as above |
| **GTKWave** | Waveform viewer | `choco install gtkwave` |
| **make** | Build automation | Usually pre-installed on Linux/Mac |

---

## 🚀 Next Steps

### Level 1: Beginner
- ✅ Run the project
- ✅ Read the console output
- ✅ Understand state transitions

### Level 2: Intermediate
- ✅ Modify the sequence
- ✅ View waveform in GTKWave
- ✅ Add debug output statements

### Level 3: Advanced
- ✅ Add new states/longer sequences
- ✅ Implement different FSM patterns
- ✅ Optimize state encoding

---

## 📚 Resources

### Verilog Learning
- John Donovan - Verilog Tutorial
- IEEE 1364 Standard
- Xilinx/Altera documentation

### FSM Design
- Design Patterns for FSM
- State Machine Optimization
- Digital Design textbooks

### Tools Documentation
- iverilog manual: `man iverilog`
- vvp manual: `man vvp`
- GTKWave documentation: [gtkwave.sourceforge.net](http://gtkwave.sourceforge.net)

---

**Happy Coding! Feel free to experiment and modify the design.** 🎉
