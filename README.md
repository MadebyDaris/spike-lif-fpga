# Spike LIF-FPGA: Leaky Integrate-and-Fire Neuron Simulation

A comprehensive environment for learning SystemVerilog and exploring neuromorphic computing through Leaky Integrate-and-Fire (LIF) neuron models on FPGAs, with performance comparisons against Julia implementations, in other words comparaison to CPU.

## Project Structure

```
spike-lif-fpga/
├── hdl/                        # SystemVerilog source files
│   └── lifmodule.sv            # LIF Neuron (main focus)
├── sim/                        # Simulation files
│   ├── Makefile                # Build automation
│   └── testbench_lifmodule.cpp # LIF neuron testbench with metrics
├── notebooks/                  # Jupyter notebooks
│   └── main.ipynb              # Julia LIF implementation & analysis
├── docs/                     # Documentation
├── check_setup.sh            # Verify tool installation
├── run_sim.sh                # Quick simulation runner
└── graphic.sh                # Open waveform viewer
```


### Quick-Check

```bash
./check_setup.sh
```
To verify all required tools (Verilator, Make, g++) are installed.

### Running the LIF Neuron Simulation (FPGA)

```bash
./run_sim.sh lifmodule
# OR
cd sim && make MODULE=lifmodule
```

This runs the LIF neuron simulation with multiple test scenarios and performance metrics.

### To View the Waveforms

```bash
./graphic.sh
```

This opens GTKWave to visualize the membrane potential, spikes, and refractory periods.