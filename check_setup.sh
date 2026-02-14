#!/bin/bash
# Setup Check Script
# Description: Verifies that all required tools are installed
# Usage: ./check_setup.sh

echo "SystemVerilog Environment Setup Check"
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

check_command() {
    if command -v $1 &> /dev/null; then
        echo -e "${GREEN}✓${NC} $1 is installed"
        if [ "$2" = "version" ]; then
            echo "  Version: $($1 --version | head -n1)"
        fi
        return 0
    else
        echo -e "${RED}✗${NC} $1 is NOT installed"
        return 1
    fi
}

echo "Checking required tools..."
echo ""

all_good=true

# Check Verilator
if ! check_command verilator version; then
    all_good=false
    echo "  Install: https://verilator.org/guide/latest/install.html"
fi
echo ""

# Check Make
if ! check_command make version; then
    all_good=false
    echo "  Install: sudo apt-get install build-essential (Ubuntu/Debian)"
fi
echo ""

# Check GTKWave (optional)
if ! check_command gtkwave; then
    echo "  Note: GTKWave is optional but recommended for viewing waveforms"
    echo "  Install: sudo apt-get install gtkwave (Ubuntu/Debian)"
fi
echo ""

# Check g++
if ! check_command g++ version; then
    all_good=false
    echo "  Install: sudo apt-get install g++ (Ubuntu/Debian)"
fi
echo ""

echo "=========================================="
if [ "$all_good" = true ]; then
    echo -e "${GREEN}All required tools are installed!${NC}"
    echo "You're ready to start developing"
else
    echo -e "${RED}Some required tools are missing${NC}"
    echo "Please install them before proceeding"
fi
echo "=========================================="
