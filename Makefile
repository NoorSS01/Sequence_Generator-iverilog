# ============================================================================
# Makefile for Sequence Generator iverilog Project
# ============================================================================
# This Makefile automates the compilation and simulation of the sequence
# generator project using iverilog (open-source Verilog compiler) and 
# vvp (Verilog simulation runtime).
# ============================================================================

# Compiler and simulator
IVERILOG = iverilog
VVP = vvp
GTKWAVE = gtkwave

# Project files
SOURCES = sequence_generator.v
TESTBENCH = sequence_generator_tb.v
EXECUTABLE = sequence_generator.o
VCD_FILE = sequence_generator.vcd

# Compiler flags
IVERILOG_FLAGS = -g2009

# Default target
.PHONY: all
all: compile

# ============================================================================
# Compile Verilog files to executable
# ============================================================================
.PHONY: compile
compile: $(EXECUTABLE)
	@echo "[✓] Compilation successful!"
	@echo "    Output file: $(EXECUTABLE)"

$(EXECUTABLE): $(SOURCES) $(TESTBENCH)
	@echo "[*] Compiling Verilog files..."
	$(IVERILOG) $(IVERILOG_FLAGS) -o $(EXECUTABLE) $(SOURCES) $(TESTBENCH)

# ============================================================================
# Run simulation without waveform
# ============================================================================
.PHONY: run
run: compile
	@echo "[*] Running simulation..."
	$(VVP) $(EXECUTABLE)

# ============================================================================
# Run simulation and generate waveform (VCD file)
# ============================================================================
.PHONY: sim
sim: compile
	@echo "[*] Running simulation with waveform generation..."
	$(VVP) $(EXECUTABLE)
	@if [ -f $(VCD_FILE) ]; then \
		echo "[✓] Waveform file generated: $(VCD_FILE)"; \
		echo "[+] To view waveform: make wave"; \
	fi

# ============================================================================
# View waveform in GTKWave
# ============================================================================
.PHONY: wave
wave:
	@if [ -f $(VCD_FILE) ]; then \
		echo "[*] Opening waveform in GTKWave..."; \
		$(GTKWAVE) $(VCD_FILE) &; \
	else \
		echo "[!] Error: $(VCD_FILE) not found. Run 'make sim' first."; \
		exit 1; \
	fi

# ============================================================================
# Full workflow: compile, run, and generate waveform
# ============================================================================
.PHONY: full
full: compile run
	@echo "[*] Full simulation complete!"

# ============================================================================
# Clean up generated files
# ============================================================================
.PHONY: clean
clean:
	@echo "[*] Cleaning up generated files..."
	rm -f $(EXECUTABLE)
	rm -f $(VCD_FILE)
	rm -f *.vvp
	@echo "[✓] Cleanup complete!"

# ============================================================================
# Help target
# ============================================================================
.PHONY: help
help:
	@echo "Sequence Generator - iverilog Makefile"
	@echo "========================================"
	@echo ""
	@echo "Available targets:"
	@echo ""
	@echo "  make compile   - Compile Verilog files to executable"
	@echo "  make run       - Compile and run simulation (console output)"
	@echo "  make sim       - Run simulation and generate waveform VCD"
	@echo "  make wave      - View waveform in GTKWave"
	@echo "  make full      - Compile and run (recommended for quick test)"
	@echo "  make clean     - Remove all generated files"
	@echo "  make help      - Show this help message"
	@echo ""
	@echo "Quick start:"
	@echo "  1. make compile   # First time compilation"
	@echo "  2. make run       # Run simulation"
	@echo "  3. make clean     # Clean up"
	@echo ""

# ============================================================================
