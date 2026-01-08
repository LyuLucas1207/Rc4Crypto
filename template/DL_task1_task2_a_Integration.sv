`default_nettype none

module DL_task1_task2_a_Integration(
    input   logic       in_clk,
    input   logic       reset_n,
	input   logic [3:0] key_btn,
	input   logic [9:0] switch_secret_key,
	output  logic [1:0] led
);
//Basic signals
    logic [7:0] s_memory_data_q;
    logic [7:0] s_memory_address;
    logic [7:0] s_memory_data;
    logic       s_memory_write_enable;
//KEY and SECRET KEY
    logic [23:0] secret_key;
//SIGNALS FOR fsm_task2_a and DL_fsm_task1
    logic [7:0] s_memory_data_task1;
    logic [7:0] s_memory_address_task1;
    logic       s_memory_write_enable_task1;
    logic       flag_process_task1 = 1'b0;
    logic [7:0] s_memory_data_task2_a;
    logic [7:0] s_memory_address_task2_a;
    logic       s_memory_write_enable_task2_a;
    logic       flag_finish_task2_a = 1'b0;
    logic       task3_signal; //not used
//always block for interating between fsm_task2_a and DL_fsm_task1
    Integration Integration_inst(
        .in_clk                         (in_clk),
        .flag_process_task1              (flag_process_task1),
        .s_memory_address_task1         (s_memory_address_task1),
        .s_memory_data_task1            (s_memory_data_task1),
        .s_memory_write_enable_task1    (s_memory_write_enable_task1),
        .flag_finish_task2_a            (flag_finish_task2_a),
        .s_memory_address_task2_a       (s_memory_address_task2_a),
        .s_memory_data_task2_a          (s_memory_data_task2_a),
        .s_memory_write_enable_task2_a  (s_memory_write_enable_task2_a),
        .switch                         (switch_secret_key),
        .s_memory_address               (s_memory_address),
        .s_memory_data                  (s_memory_data),
        .s_memory_write_enable          (s_memory_write_enable),
        .led                            (led),
        .secret_key                     (secret_key)
    );

//DL_fsm_task1 Task1
    DL_fsm_task1 DL_fsm_task1_inst(
        .in_clk                         (in_clk),
        .rst_n                          (reset_n),
        .flag_ready                     (~key_btn[0]),
        .s_memory_address               (s_memory_address_task1),
        .s_memory_data                  (s_memory_data_task1),
        .s_memory_write_enable          (s_memory_write_enable_task1),
        .flag_process_task1              (flag_process_task1)
    );
//DL_fsm_task2_a Task2
    DL_fsm_task2_a DL_fsm_task2_a_inst(
        .in_clk                         (in_clk),
        .rst_n                          (reset_n),
        .flag_ready                     (~key_btn[1]),//~key_btn[1]),
        .secret_key                     (secret_key),
        .s_memory_data_q                (s_memory_data_q),
        .s_memory_address               (s_memory_address_task2_a),
        .s_memory_data                  (s_memory_data_task2_a),
        .s_memory_write_enable          (s_memory_write_enable_task2_a),
        .flag_finish_task2_a            (flag_finish_task2_a),
        .task3_signal                   (task3_signal)
    );

    // DL_fsm_task2_a DL_fsm_task2_a_inst(
    //     .inclk                         (in_clk),
    //     .reset_n                          (reset_n),
    //     .flag_start                     (~key_btn[1]),//~key_btn[1]),
    //     .secret_key                     (secret_key),
    //     .s_mem_q                (s_memory_data_q),
    //     .s_mem_address               (s_memory_address_task2_a),
    //     .s_mem_data                  (s_memory_data_task2_a),
    //     .s_mem_wren          (s_memory_write_enable_task2_a),
    //     .flag_task2a_finish            (flag_finish_task2_a)
    // );

//Memory
    s_memory WORKING_memory(
        .clock                          (in_clk),
	    .address                        (s_memory_address),
	    .data                           (s_memory_data),
	    .wren                           (s_memory_write_enable),
	    .q                              (s_memory_data_q)
    );

endmodule


module Integration(
    input   logic       in_clk,
    input   logic       flag_process_task1,
    input   logic [7:0] s_memory_address_task1,
    input   logic [7:0] s_memory_data_task1,
    input   logic       s_memory_write_enable_task1,
    input   logic       flag_finish_task2_a,
    input   logic [7:0] s_memory_address_task2_a,
    input   logic [7:0] s_memory_data_task2_a,
    input   logic       s_memory_write_enable_task2_a,
    input   logic [9:0] switch,
    output  logic [7:0] s_memory_address,
    output  logic [7:0] s_memory_data,
    output  logic       s_memory_write_enable,
    output  logic [1:0] led,
    output  logic [23:0] secret_key
);
    assign secret_key = {{14{1'h0}},{switch[9:0]}}; // 24-bit secret key
    assign led[0] = flag_process_task1;
    assign led[1] = flag_finish_task2_a;

always_ff @(posedge in_clk) begin
    if (flag_process_task1) begin
        s_memory_address <= s_memory_address_task1;
        s_memory_data <= s_memory_data_task1;
        s_memory_write_enable <= s_memory_write_enable_task1;
    end
    else begin
        s_memory_address <= s_memory_address_task2_a;
        s_memory_data <= s_memory_data_task2_a;
        s_memory_write_enable <= s_memory_write_enable_task2_a;
    end
end
endmodule

