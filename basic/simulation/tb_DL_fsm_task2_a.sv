`default_nettype none

module tb_DL_fsm_task2_a;

    // Inputs
    reg in_clk;
    reg rst_n;
    reg flag_ready;
    reg [23:0] secret_key;
    reg [7:0] s_memory_data_q;

    // Outputs
    wire [7:0] s_memory_address;
    wire [7:0] s_memory_data;
    wire s_memory_write_enable;
    wire flag_finish_task2_a;

    // Instantiate the Unit Under Test (UUT)
    DL_fsm_task2_a uut (
        .in_clk(in_clk),
        .rst_n(rst_n),
        .flag_ready(flag_ready),
        .secret_key(secret_key),
        .s_memory_data_q(s_memory_data_q),
        .s_memory_address(s_memory_address),
        .s_memory_data(s_memory_data),
        .s_memory_write_enable(s_memory_write_enable),
        .flag_finish_task2_a(flag_finish_task2_a)
    );

    // Clock generation
    always #5 in_clk = ~in_clk; // Clock with period of 10ns

    // Stimulus here
    initial begin
        // Initialize Inputs
        in_clk = 0;
        rst_n = 1;
        flag_ready = 0;
        secret_key = 24'h000249; // Example secret key
        s_memory_data_q = 0;

        #10;
        rst_n = 0;
        #20;
        rst_n = 1;
        // Enable the FSM
        flag_ready = 1;
        #10;
        
        // Provide example memory data and observe the outputs
        s_memory_data_q = 8'hAA; // Example data
        #80;
        s_memory_data_q = 8'hBB; // Next data sample
        #100;
        s_memory_data_q = 8'hCC; // Another data sample
        #130;
        s_memory_data_q = 8'hDD; // Another data sample
        #80;
        s_memory_data_q = 8'hEE; // Another data sample
        #100;
        s_memory_data_q = 8'hFF; // Another data sample
        #130;
        s_memory_data_q = 8'h00; // Another data sample
        #80;
        s_memory_data_q = 8'h11; // Another data sample
        #100;
        s_memory_data_q = 8'h22; // Another data sample
        #130;
        #1000000;
        // End simulation
        $finish;
    end
      
endmodule
