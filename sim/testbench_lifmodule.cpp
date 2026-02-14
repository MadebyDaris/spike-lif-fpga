// Testbench for LIF Module

#include "Vlifmodule.h"
#include "verilated.h"
#include "verilated_vcd_c.h"
#include <iostream>
#include <iomanip>
#include <vector>
#include <cmath>

// Convert Q8.8 fixed-point to double
double fixed_to_double(int16_t fixed_val) {
    return static_cast<double>(fixed_val) / 256.0;
}

// Convert double to Q8.8 fixed-point
int16_t double_to_fixed(double val) {
    return static_cast<int16_t>(val * 256.0);
}

int main(int argc, char** argv) {
    Verilated::commandArgs(argc, argv);
    
    // Create instance of LIF neuron
    Vlifmodule* neuron = new Vlifmodule;
    
    // Setup waveform tracing
    Verilated::traceEverOn(true);
    VerilatedVcdC* tfp = new VerilatedVcdC;
    neuron->trace(tfp, 99);
    tfp->open("waveforms/dump.vcd");
    
    std::cout << "    LIF Neuron FPGA Simulation & Performance Analysis" << std::endl;
    std::cout << std::endl;
    
    // Initialize signals
    neuron->clk = 0;
    neuron->rst_n = 0;
    neuron->enable = 0;
    neuron->I_in = 0;
    
    int time_counter = 0;
    const int CLOCK_PERIOD = 2;  // Clock period in time units
    
    // Test scenarios
    struct Scenario {
        std::string name;
        double current;      // Input current in real units
        int duration;
    };
    
    // Example scenarios fo simple simulations
    std::vector<Scenario> scenarios = {
        {"Subthreshold (no spikes)", 1.0, 500},
        {"Low current (slow firing)", 2.0, 1000},
        {"Medium current", 3.5, 1000},
        {"High current (fast firing)", 5.0, 1000},
        {"Very high current", 8.0, 1000},
        {"Step response", 0.0, 200}  // No current to show decay
    };
    
    // Reset phase
    std::cout << "Initializing neuron..." << std::endl;
    for (int i = 0; i < 10; i++) {
        neuron->clk = 0;
        neuron->eval();
        tfp->dump(time_counter++);
        
        neuron->clk = 1;
        neuron->eval();
        tfp->dump(time_counter++);
    }
    
    neuron->rst_n = 1;  // Release reset
    std::cout << "Reset released." << std::endl << std::endl;
    
    // Time Operations
    for (int i = 0; i < 20; i++) {
        neuron->clk = !neuron->clk;
        neuron->eval();
        tfp->dump(time_counter++);
    }
    
    neuron->enable = 1;  // Enable neuron
    
    std::cout << "Running Test Scenarios" << std::endl;
    std::cout << std::endl;
    
    // Run each scenario
    for (const auto& scenario : scenarios) {
        std::cout << "Scenario: " << scenario.name << std::endl;
        std::cout << "  Input Current: " << std::fixed << std::setprecision(2) << scenario.current << std::endl;
        std::cout << "  Duration: " << scenario.duration << " cycles" << std::endl;
        
        neuron->I_in = double_to_fixed(scenario.current);
        
        int spike_count = 0;
        int cycle_count = 0;
        int start_time = time_counter;
        double min_v_mem = 0.0;
        double max_v_mem = -1000.0;
        
        std::vector<int> spike_times;
        
        // Run simulation
        for (int i = 0; i < scenario.duration; i++) {
            // Clock low
            neuron->clk = 0;
            neuron->eval();
            tfp->dump(time_counter++);
            
            // Clock high
            neuron->clk = 1;
            neuron->eval();
            tfp->dump(time_counter++);
            
            cycle_count++;
            
            // Check for spike within neuron
            if (neuron->spike) {
                spike_count++;
                spike_times.push_back(i);
            }
            
            // Track voltage range
            double v_mem_val = fixed_to_double(neuron->v_mem);
            if (v_mem_val < min_v_mem) min_v_mem = v_mem_val;
            if (v_mem_val > max_v_mem) max_v_mem = v_mem_val;
            
            // Print sample values
            if (i % 100 == 0 && i > 0) {
                std::cout << "  Cycle " << std::setw(4) << i 
                          << " | V_mem: " << std::setw(7) << std::fixed << std::setprecision(3)
                          << v_mem_val
                          << " | Spikes so far: " << spike_count << std::endl;
            }
        }
        
        double firing_rate = 0.0;
        
        if (spike_count > 0) {
            firing_rate = (double)spike_count / (double)cycle_count;
            // Spikes per cycle
            
        }
        
        // Print results
        std::cout << std::endl;
        std::cout << "  Results:" << std::endl;
        std::cout << "    Total Spikes: " << spike_count << std::endl;
        std::cout << "    Firing Rate: " << std::fixed << std::setprecision(4) 
                  << (firing_rate * 100.0) << " % (spikes/cycle)" << std::endl;
        std::cout << "    V_mem Range: [" << std::fixed << std::setprecision(3)
                  << min_v_mem << ", " << max_v_mem << "]" << std::endl;
        std::cout << std::endl;
    }
    
    int total_cycles = time_counter / 2;  // we count both edges
    double sim_time_ms = total_cycles * 0.001;  // (1μs period)
    
    std::cout << "Simulation Statistics:" << std::endl;
    std::cout << "  Total Cycles Simulated: " << total_cycles << std::endl;
    std::cout << "  Total Time Units: " << time_counter << std::endl;
    std::cout << "  Est. Time @ 1MHz: " << std::fixed << std::setprecision(3) 
              << sim_time_ms << " ms" << std::endl;
    std::cout << "  Est. Time @ 100MHz: " << (sim_time_ms / 100.0) << " ms" << std::endl;
    std::cout << std::endl;
    
    std::cout << "Hardware Characteristics:" << std::endl;
    std::cout << "  Q8.8 fixed-point (8 integer part 8 for fractional part)" << std::endl;
    std::cout << "  Operations per cycle: 1 neuron update" << std::endl;
    std::cout << "  Parallelization: Can replicate for N neurons" << std::endl;
    std::cout << std::endl;
    
    std::cout << "VCD file: waveforms/dump.vcd" << std::endl;
    std::cout << "View with: make view  or  ../graphic.sh" << std::endl;
    std::cout << std::endl;
    
    // Cleanup
    tfp->close();
    delete neuron;
    delete tfp;
    
    return 0;
}
