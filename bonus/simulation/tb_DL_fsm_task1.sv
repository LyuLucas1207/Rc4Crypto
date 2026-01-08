module tb_DL_fsm_task1;

    // Inputs
    logic in_clk;
    logic rst_n;
    logic flag_ready;

    // Outputs
    logic [7:0] s_memory_address;
    logic [7:0] s_memory_data;
    logic s_memory_write_enable;
    logic flag_process_task1;

    // Instantiate the Unit Under Test (UUT)
    DL_fsm_task1 uut (
        .in_clk(in_clk),
        .rst_n(rst_n),
        .flag_ready(flag_ready),
        .s_memory_address(s_memory_address),
        .s_memory_data(s_memory_data),
        .s_memory_write_enable(s_memory_write_enable),
        .flag_process_task1(flag_process_task1)
    );

    // Clock generation
    always #5 in_clk = ~in_clk; // Clock with a period of 10ns (100 MHz)

    // Initial Setup and Tests
    initial begin
        // Initialize Inputs
        in_clk = 0;
        rst_n = 1;
        flag_ready = 0;

        // Apply Reset
        #10;
        rst_n = 0;
        #10;
        rst_n = 1;
        // Test sequence
        // Step 1: Wait for the system to be ready
        #20; 
        flag_ready = 1; // Simulate ready signal
        #10000;
        // Finish the simulation
        $finish;
    end
endmodule
