
module lifmodule #(
    parameter WIDTH = 16,
    parameter FRAC_BITS = 8,
    
    // LIF Parameters (all in fixed-point format)
    parameter signed [WIDTH-1:0] V_REST      = 16'hF380,  // 50.5 (resting potential)
    parameter signed [WIDTH-1:0] V_THRESHOLD = 16'hFC00,  // 16.0 (spike threshold)
    parameter signed [WIDTH-1:0] V_RESET     = 16'hF000,  // 64.0 (reset potential)
    parameter signed [WIDTH-1:0] DECAY_ALPHA = 16'h00F0,  // 0.94 (decay factor)
    
    parameter RECOVERY_CYCLE = 4
)(
    input  logic                clk,        // Clock
    input  logic                rst_n,      // Active-low reset
    input  logic                enable,     // Enable neuron update
    input  logic signed [WIDTH-1:0] I_in,   // Input current (Q8.8)
    
    output logic                spike,      // Spike output (high for 1 cycle)
    output logic signed [WIDTH-1:0] v_mem,  // Membrane potential (Q8.8)
    output logic                recovery
);

    // Internal signals
    logic signed [WIDTH-1:0] v_mem_next;
    logic signed [2*WIDTH-1:0] decay_product;
    logic [3:0] recovery_counter;
    logic in_recovery;
    
    // recovery management
    assign in_recovery = (recovery_counter > 0);
    assign recovery = in_recovery;
    
    // Sequential logic UPDATE
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            v_mem <= V_REST;
            spike <= 1'b0;
            recovery_counter <= 4'h0;
        end else if (enable) begin
            // Default: no spike
            spike <= 1'b0;
            
            if (recovery_counter > 0) begin
                recovery_counter <= recovery_counter - 1'b1; // decrement for each cycle
                v_mem <= V_RESET;
            end

            // Spike detection
            else if (v_mem >= V_THRESHOLD) begin
                spike <= 1'b1;
                v_mem <= V_RESET;
                recovery_counter <= RECOVERY_CYCLE;
            end
            // Normal integration
            else begin
                v_mem <= v_mem_next;
            end
        end
    end
    
    // V[n+1] = (V[n] - V_rest) * α + V_rest + I_in
    always_comb begin
        decay_product = $signed(v_mem - V_REST) * $signed(DECAY_ALPHA);
        
        // Arithmetic Right Shift by FRAC_BITS to get back to Q8.8
        v_mem_next = (decay_product >>> FRAC_BITS) + $signed(V_REST) + $signed(I_in);
        
        // Saturation logic
        // if (v_mem_next > MAX_VAL) v_mem_next = MAX_VAL;
        // else if (v_mem_next < MIN_VAL) v_mem_next = MIN_VAL;
    end
endmodule
