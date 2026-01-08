module tb_task1_task2_task3_Integration;

    // Inputs
    logic        tb_in_clk;
    logic        tb_reset_n;
    logic [3:0]  tb_key_btn;
    logic        tb_flag_process_task1;
    logic        tb_flag_finish_task2_a;
    logic        tb_flag_finish_task2_b;
    logic        tb_flag_finish_task3;
    logic [7:0]  tb_s_memory_data_task1;
    logic [7:0]  tb_s_memory_address_task1;
    logic        tb_s_memory_write_enable_task1;
    logic [7:0]  tb_s_memory_data_task2_a;
    logic [7:0]  tb_s_memory_address_task2_a;
    logic        tb_s_memory_write_enable_task2_a;
    logic [7:0]  tb_s_memory_data_task2_b;
    logic [7:0]  tb_s_memory_address_task2_b;
    logic        tb_s_memory_write_enable_task2_b;
    logic [4:0]  tb_decrypt_address_task2_b;
    logic [7:0]  tb_decrypt_data_task2_b;
    logic        tb_decrypt_write_enable_task2_b;
    logic [4:0]  tb_decrypted_memory_address_task3;
    logic [5:0]  tb_Decrypted_message_RAM_count;

    // Outputs
    logic [9:0]  tb_led;
    logic [23:0] tb_secret_key;
    logic [7:0]  tb_s_memory_data;
    logic [7:0]  tb_s_memory_address;
    logic        tb_s_memory_write_enable;
    logic [7:0]  tb_decrypted_memory_data;
    logic [7:0]  tb_decrypted_memory_address;
    logic        tb_decrypted_memory_write_enable;
    logic        tb_flag_ready_task1;
    logic        tb_flag_ready_task2_a;
    logic        tb_flag_ready_task2_b;
    logic        tb_flag_ready_task3;
    logic        tb_task3_signal;
    logic        tb_task1_task2_signal;

    // Instantiate the Unit Under Test (UUT)
    task1_task2_task3_Integration uut (
        .in_clk(tb_in_clk),
        .reset_n(tb_reset_n),
        .key_btn(tb_key_btn),
        .flag_process_task1(tb_flag_process_task1),
        .flag_finish_task2_a(tb_flag_finish_task2_a),
        .flag_finish_task2_b(tb_flag_finish_task2_b),
        .flag_finish_task3(tb_flag_finish_task3),
        .s_memory_data_task1(tb_s_memory_data_task1),
        .s_memory_address_task1(tb_s_memory_address_task1),
        .s_memory_write_enable_task1(tb_s_memory_write_enable_task1),
        .s_memory_data_task2_a(tb_s_memory_data_task2_a),
        .s_memory_address_task2_a(tb_s_memory_address_task2_a),
        .s_memory_write_enable_task2_a(tb_s_memory_write_enable_task2_a),
        .s_memory_data_task2_b(tb_s_memory_data_task2_b),
        .s_memory_address_task2_b(tb_s_memory_address_task2_b),
        .s_memory_write_enable_task2_b(tb_s_memory_write_enable_task2_b),
        .decrypt_address_task2_b(tb_decrypt_address_task2_b),
        .decrypt_data_task2_b(tb_decrypt_data_task2_b),
        .decrypt_write_enable_task2_b(tb_decrypt_write_enable_task2_b),
        .decrypted_memory_address_task3(tb_decrypted_memory_address_task3),
        .Decrypted_message_RAM_count(tb_Decrypted_message_RAM_count),
        .led(tb_led),
        .secret_key(tb_secret_key),
        .s_memory_data(tb_s_memory_data),
        .s_memory_address(tb_s_memory_address),
        .s_memory_write_enable(tb_s_memory_write_enable),
        .decrypted_memory_data(tb_decrypted_memory_data),
        .decrypted_memory_address(tb_decrypted_memory_address),
        .decrypted_memory_write_enable(tb_decrypted_memory_write_enable),
        .flag_ready_task1(tb_flag_ready_task1),
        .flag_ready_task2_a(tb_flag_ready_task2_a),
        .flag_ready_task2_b(tb_flag_ready_task2_b),
        .flag_ready_task3(tb_flag_ready_task3),
        .task3_signal(tb_task3_signal),
        .task1_task2_signal(tb_task1_task2_signal)
    );

    // Clock generation
    initial begin
        tb_in_clk = 0;
        forever #5 tb_in_clk = ~tb_in_clk;  // Generate a clock with a period of 10 ns
    end

    // Test stimulus
    initial begin
        // Initialize Inputs
        tb_reset_n = 1;
        tb_key_btn = 4'h0;
        tb_flag_process_task1 = 0;
        tb_flag_finish_task2_a = 0;
        tb_flag_finish_task2_b = 0;
        tb_flag_finish_task3 = 0;
        tb_s_memory_data_task1 = 8'h00;
        tb_s_memory_address_task1 = 8'h00;
        tb_s_memory_write_enable_task1 = 0;
        tb_s_memory_data_task2_a = 8'h00;
        tb_s_memory_address_task2_a = 8'h00;
        tb_s_memory_write_enable_task2_a = 0;
        tb_s_memory_data_task2_b = 8'h00;
        tb_s_memory_address_task2_b = 8'h00;
        tb_s_memory_write_enable_task2_b = 0;
        tb_decrypt_address_task2_b = 5'h00;
        tb_decrypt_data_task2_b = 8'h00;
        tb_decrypt_write_enable_task2_b = 0;
        tb_decrypted_memory_address_task3 = 5'h00;
        tb_Decrypted_message_RAM_count = 6'h00;

        // Wait 100 ns for global reset to finish
        #100;
        tb_reset_n = 0;
        #10;
        tb_reset_n = 1;
        // Start test sequence
        // Example: simulate a key press that triggers a transition in the FSM
        #10;
        tb_key_btn[0] = 0; // Press button
        tb_flag_finish_task2_a = 1;
        tb_flag_finish_task2_b = 1; 
        tb_flag_finish_task3 = 1;
        #10000;
        $finish; // End simulation
    end
endmodule
