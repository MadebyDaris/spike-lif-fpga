# =============================================================================
# Verilator Simulation Makefile
# Description: Build and simulate SystemVerilog modules with Verilator
# =============================================================================

# Project Settings
MODULE ?= top
HDL_DIR := ../hdl
SIM_DIR := .
OBJ_DIR := obj_dir
WAVE_DIR := waveforms

# Source files
HDL_SRC := $(HDL_DIR)/$(MODULE).sv
TB_SRC := $(SIM_DIR)/testbench_$(MODULE).cpp

# Verilator flags
VERILATOR_FLAGS := --cc --exe --build --trace -Wall -Wno-fatal
VERILATOR_FLAGS += -I$(HDL_DIR)

# Generated files
VERILATOR_BIN := $(OBJ_DIR)/V$(MODULE)
VCD_FILE := $(WAVE_DIR)/dump.vcd

# =============================================================================
# Targets
# =============================================================================

.PHONY: all build run sim view clean help list

# Default target
all: sim

# Help menu
help:
	@echo "=========================================="
	@echo "Verilator Simulation Makefile"
	@echo "=========================================="
	@echo "Available targets:"
	@echo "  make [MODULE=<name>]  - Build and run simulation (default: top)"
	@echo "  make build            - Compile only"
	@echo "  make run              - Run simulation only"
	@echo "  make sim              - Build and run (same as 'make')"
	@echo "  make view             - Open waveform in GTKWave"
	@echo "  make clean            - Remove build artifacts"
	@echo "  make list             - List available modules"
	@echo ""
	@echo "Examples:"
	@echo "  make                  - Simulate top module"
	@echo "  make MODULE=simple_alu - Simulate ALU module"
	@echo "  make view             - View waveforms"
	@echo "=========================================="

# List available modules
list:
	@echo "Available modules:"
	@cd $(HDL_DIR) && ls *.sv | sed 's/\.sv$$//'

# Build the simulation executable
build: $(VERILATOR_BIN)

$(VERILATOR_BIN): $(HDL_SRC) $(TB_SRC)
	@echo "=========================================="
	@echo "Building module: $(MODULE)"
	@echo "=========================================="
	@mkdir -p $(WAVE_DIR)
	verilator $(VERILATOR_FLAGS) $(TB_SRC) $(HDL_SRC)
	@echo "Build complete!"
	@echo ""

# Run the simulation
run: $(VERILATOR_BIN)
	@echo "=========================================="
	@echo "Running simulation: $(MODULE)"
	@echo "=========================================="
	./$(VERILATOR_BIN)
	@echo ""
	@echo "VCD file generated: $(VCD_FILE)"
	@echo "Run 'make view' to open in GTKWave"
	@echo ""

# Build and run simulation
sim: build run

# View waveform in GTKWave
view:
	@if [ -f $(VCD_FILE) ]; then \
		echo "Opening waveform viewer..."; \
		gtkwave $(VCD_FILE) & \
	else \
		echo "Error: $(VCD_FILE) not found."; \
		echo "Run 'make sim' first to generate waveforms."; \
	fi

# Clean all generated files
clean:
	@echo "Cleaning build artifacts..."
	rm -rf $(OBJ_DIR) $(WAVE_DIR)
	@echo "Clean complete!"
