module tb_DL_fsm_task2_b;
    // Inputs
    reg in_clk;
    reg rst_n;
    reg flag_ready;
    reg [7:0] s_memory_data_q;
    reg [7:0] encrypted_memory_q;
    reg [7:0] decrypted_memory_q;

    // Outputs
    wire [7:0] s_memory_address;
    wire [7:0] s_memory_data;
    wire s_memory_write_enable;
    wire flag_finish_task2_b;
    wire [4:0] encrypted_memory_address;
    wire [7:0] decrypted_memory_data;
    wire [4:0] decrypted_memory_address;
    wire decrypted_memory_write_enable;

    // Instantiate the Unit Under Test (UUT)
    DL_fsm_task2_b uut (
        .in_clk(in_clk), 
        .rst_n(rst_n), 
        .flag_ready(flag_ready), 
        .s_memory_data_q(s_memory_data_q),
        .s_memory_address(s_memory_address), 
        .s_memory_data(s_memory_data),
        .s_memory_write_enable(s_memory_write_enable),
        .flag_finish_task2_b(flag_finish_task2_b),
        .encrypted_memory_q(encrypted_memory_q),
        .encrypted_memory_address(encrypted_memory_address),
        .decrypted_memory_q(decrypted_memory_q),
        .decrypted_memory_data(decrypted_memory_data),
        .decrypted_memory_address(decrypted_memory_address),
        .decrypted_memory_write_enable(decrypted_memory_write_enable)
    );

    // Clock generation
    initial begin
        in_clk = 0;
        forever #5 in_clk = ~in_clk; // Toggle clock every 10 ns
    end

    // Initialize Inputs and apply test vectors
    initial begin
        // Initialize Inputs
        rst_n = 0;
        flag_ready = 0;
        s_memory_data_q = 0;
        encrypted_memory_q = 0;
        decrypted_memory_q = 0;

        // Reset
        #100;
        rst_n = 1; // Release reset

        // Test Case 1
        flag_ready = 1;
        s_memory_data_q = 8'hAA; // Some test value
        encrypted_memory_q = 8'h55; // Some test value
        
        #10000;
        $finish; // Finish the simulation
    end

endmodule
