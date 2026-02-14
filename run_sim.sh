#!/bin/bash
# Quick Simulation Script
# Description: Quick wrapper to run simulations
# Usage: ./run_sim.sh [module_name]

MODULE=${1:-top}

echo "=========================================="
echo "SystemVerilog Simulation Runner"
echo "=========================================="
echo "Module: $MODULE"
echo ""

# Check if we're in the right directory
if [ ! -d "sim" ]; then
    echo "Error: 'sim' directory not found!"
    echo "Please run this script from the project root directory"
    exit 1
fi

# Check if HDL file exists
if [ ! -f "hdl/${MODULE}.sv" ]; then
    echo "Error: Module 'hdl/${MODULE}.sv' not found!"
    echo ""
    echo "Available modules:"
    cd hdl && ls *.sv | sed 's/\.sv$//' | sed 's/^/  - /'
    exit 1
fi

# Check if testbench exists
if [ ! -f "sim/testbench_${MODULE}.cpp" ]; then
    echo "Error: Testbench 'sim/testbench_${MODULE}.cpp' not found!"
    exit 1
fi

# Run the simulation
cd sim
make clean
make MODULE=${MODULE}

echo ""
echo "=========================================="
echo "Simulation complete!"
echo "To view waveforms, run: ./graphic.sh"
echo "=========================================="
