module tb_DL_fsm_task3;

    // Inputs to the module
    logic       tb_in_clk;
    logic       tb_rst_n;
    logic       tb_flag_ready;
    logic [7:0] tb_decrypted_memory_q;
    logic       tb_task1_task2_signal;

    // Outputs from the module
    logic [4:0] tb_decrypted_memory_address;
    logic       tb_flag_finish_task3;
    logic [5:0] tb_Decrypted_message_RAM_count;

    // Instantiate the module
    DL_fsm_task3 DUT(
        .in_clk(tb_in_clk),
        .rst_n(tb_rst_n),
        .flag_ready(tb_flag_ready),
        .decrypted_memory_q(tb_decrypted_memory_q),
        .task1_task2_signal(tb_task1_task2_signal),
        .decrypted_memory_address(tb_decrypted_memory_address),
        .flag_finish_task3(tb_flag_finish_task3),
        .Decrypted_message_RAM_count(tb_Decrypted_message_RAM_count)
    );

    // Clock generation
    always #5 tb_in_clk = ~tb_in_clk; // 100MHz Clock

    // Test stimulus
    initial begin
        // Initialize inputs
        tb_in_clk = 0;
        tb_rst_n = 0;
        tb_flag_ready = 0;
        tb_decrypted_memory_q = 0;
        tb_task1_task2_signal = 0;

        // Reset the design
        #10;
        tb_rst_n = 1;

        // Test Case 1: Basic Functionality Check
        #10;
        tb_flag_ready = 1;  // Signal ready
        tb_decrypted_memory_q = 8'h61; // a valid small letter 'a'
        #100000;
        $finish;
    end
endmodule
