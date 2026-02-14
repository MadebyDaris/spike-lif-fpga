#!/bin/bash
# =============================================================================
# Waveform Viewer Script
# Description: Opens the generated VCD file in GTKWave
# Usage: ./graphic.sh
# =============================================================================

VCD_FILE="sim/waveforms/dump.vcd"

if [ ! -f "$VCD_FILE" ]; then
    echo "=========================================="
    echo "Error: Waveform file not found!"
    echo "=========================================="
    echo "File: $VCD_FILE"
    echo ""
    echo "Please run a simulation first:"
    echo "  cd sim"
    echo "  make sim"
    echo "Or use: ./run_sim.sh"
    echo "=========================================="
    exit 1
fi

echo "=========================================="
echo "Opening GTKWave..."
echo "=========================================="
echo "File: $VCD_FILE"
echo ""

gtkwave "$VCD_FILE" &

echo "GTKWave launched in background"
echo "=========================================="


