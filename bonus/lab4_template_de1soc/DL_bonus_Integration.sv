
module DL_bonus_Integration #(parameter TOTAL_CORES = 1, CORE_NUMBER = 1)(
    input   logic        in_clk,
    input   logic        reset_n,
	input   logic [3:0]  key_btn,
	output  logic [7:0]  led,
    // output  logic [6:0] HEX0,
	// output  logic [6:0] HEX1,
	// output  logic [6:0] HEX2,
	// output  logic [6:0] HEX3,
	// output  logic [6:0] HEX4,
	// output  logic [6:0] HEX5
    input   logic        find_key_signal,
    output  logic        fail_signal,
    output  logic        success_signal,
    output  logic [23:0] secret_key
);
//Basic signals
    logic [7:0] s_memory_data_q;
    logic [7:0] s_memory_address;
    logic [7:0] s_memory_data;
    logic       s_memory_write_enable;
    logic [7:0] decrypted_memory_q;
    logic [7:0] decrypted_memory_data;
    logic [4:0] decrypted_memory_address;
    logic       decrypted_memory_write_enable;
    logic [4:0] rom_mememory_address;
    logic [7:0] rom_mememory_q;

//KEY and SECRET KEY
    
//SIGNALS FOR fsm_task2_a and DL_fsm_task1 nad DL_fsm_task2_b
    logic [7:0] s_memory_data_task1;
    logic [7:0] s_memory_address_task1;
    logic       s_memory_write_enable_task1;
    logic       flag_process_task1 = 1'b0;

    logic [7:0] s_memory_data_task2_a;
    logic [7:0] s_memory_address_task2_a;
    logic       s_memory_write_enable_task2_a;
    logic       flag_finish_task2_a = 1'b0;

    logic [7:0] s_memory_data_task2_b;
    logic [7:0] s_memory_address_task2_b;
    logic       s_memory_write_enable_task2_b;
    logic       flag_finish_task2_b = 1'b0;
    logic [4:0] decrypted_address_task2_b;
    logic [7:0] decrypted_data_task2_b;
    logic       decrypted_write_enable_task2_b;

    logic [4:0] decrypted_memory_address_task3;
    logic       flag_finish_task3;
    logic [5:0] Decrypted_message_RAM_count;

    logic       flag_ready_task1;
    logic       flag_ready_task2_a;
    logic       flag_ready_task2_b;
    logic       flag_ready_task3;
    logic       task3_signal; //Using for task_2_a and task_2_b for going back to IDLE state
    logic       task1_task2_signal; //Using for task_3 for going back to IDLE state

    bonus_Integration#(
        .TOTAL_CORES(TOTAL_CORES),
        .CORE_NUMBER(CORE_NUMBER)
    ) bonus_Integration_inst(
        .in_clk                         (in_clk),
        .reset_n                        (reset_n),
        .key_btn                        (key_btn),
        .flag_process_task1             (flag_process_task1),
        .flag_finish_task2_a            (flag_finish_task2_a),
        .flag_finish_task2_b            (flag_finish_task2_b),
        .flag_finish_task3              (flag_finish_task3),
        .flag_ready_task1               (flag_ready_task1),
        .flag_ready_task2_a             (flag_ready_task2_a),
        .flag_ready_task2_b             (flag_ready_task2_b),
        .flag_ready_task3               (flag_ready_task3),
        .s_memory_data_task1            (s_memory_data_task1),
        .s_memory_address_task1         (s_memory_address_task1),
        .s_memory_write_enable_task1    (s_memory_write_enable_task1),
        .s_memory_data_task2_a          (s_memory_data_task2_a),
        .s_memory_address_task2_a       (s_memory_address_task2_a),
        .s_memory_write_enable_task2_a  (s_memory_write_enable_task2_a),
        .s_memory_data_task2_b          (s_memory_data_task2_b),
        .s_memory_address_task2_b       (s_memory_address_task2_b),
        .s_memory_write_enable_task2_b  (s_memory_write_enable_task2_b),
        .decrypted_address_task2_b      (decrypted_address_task2_b),
        .decrypted_data_task2_b         (decrypted_data_task2_b),
        .decrypted_write_enable_task2_b (decrypted_write_enable_task2_b),
        .decrypted_memory_address_task3 (decrypted_memory_address_task3),
        .Decrypted_message_RAM_count    (Decrypted_message_RAM_count),
        .led                            (led),
        .secret_key                     (secret_key),
        .s_memory_data                  (s_memory_data),
        .s_memory_address               (s_memory_address),
        .s_memory_write_enable          (s_memory_write_enable),
        .decrypted_memory_data          (decrypted_memory_data),
        .decrypted_memory_address       (decrypted_memory_address),
        .decrypted_memory_write_enable  (decrypted_memory_write_enable),
        .task3_signal                   (task3_signal),
        .task1_task2_signal             (task1_task2_signal),
        .decrypted_memory_q             (decrypted_memory_q),
        .find_key_signal                (find_key_signal),
        .fail_signal                    (fail_signal),
        .success_signal                 (success_signal)
    );

    DL_fsm_task1 DL_fsm_task1_inst(
        .in_clk                         (in_clk),
        .rst_n                          (reset_n),
        .flag_ready                     (flag_ready_task1),
        .s_memory_address               (s_memory_address_task1),
        .s_memory_data                  (s_memory_data_task1),
        .s_memory_write_enable          (s_memory_write_enable_task1),
        .flag_process_task1             (flag_process_task1)
    );

    DL_fsm_task2_a DL_fsm_task2_a_inst(
        .in_clk                         (in_clk),
        .rst_n                          (reset_n),
        .flag_ready                     (flag_ready_task2_a),
        .task3_signal                   (task3_signal),
        .secret_key                     (secret_key),
        .s_memory_data_q                (s_memory_data_q),
        .s_memory_address               (s_memory_address_task2_a),
        .s_memory_data                  (s_memory_data_task2_a),
        .s_memory_write_enable          (s_memory_write_enable_task2_a),
        .flag_finish_task2_a            (flag_finish_task2_a)
    );


    DL_fsm_task2_b DL_fsm_task2_b_inst(
        .in_clk                         (in_clk),
        .rst_n                          (reset_n),
        .flag_ready                     (flag_ready_task2_b),
        .task3_signal                   (task3_signal),
        .s_memory_data_q                (s_memory_data_q),
        .s_memory_address               (s_memory_address_task2_b),
        .s_memory_data                  (s_memory_data_task2_b),
        .s_memory_write_enable          (s_memory_write_enable_task2_b),
        .flag_finish_task2_b            (flag_finish_task2_b),
        .encrypted_memory_q             (rom_mememory_q),
        .encrypted_memory_address       (rom_mememory_address),
        .decrypted_memory_data          (decrypted_data_task2_b),
        .decrypted_memory_address       (decrypted_address_task2_b),
        .decrypted_memory_write_enable  (decrypted_write_enable_task2_b)
    );


    DL_fsm_task3 DL_fsm_task3_inst(
        .in_clk                         (in_clk),
        .rst_n                          (reset_n),
        .flag_ready                     (flag_ready_task3),
        .decrypted_memory_q             (decrypted_memory_q),
        .decrypted_memory_address       (decrypted_memory_address_task3),
        .flag_finish_task3              (flag_finish_task3),
        .Decrypted_message_RAM_count    (Decrypted_message_RAM_count),
        .task1_task2_signal             (task1_task2_signal)
    );

    s_memory WORKING_memory(
        .clock                          (in_clk),
        .address                        (s_memory_address),
        .data                           (s_memory_data),
        .wren                           (s_memory_write_enable),
        .q                              (s_memory_data_q)
    );

    Decrypted_message_RAM decrypted_inst(
	    .clock                          (in_clk),
	    .address                        (decrypted_memory_address),
	    .data                           (decrypted_memory_data),
	    .wren                           (decrypted_memory_write_enable),
	    .q                              (decrypted_memory_q)
    );

    Encrypted_message_ROM encrypt_rom_inst(
        .clock                          (in_clk),
    	.address                        (rom_mememory_address),
    	.q                              (rom_mememory_q)
    );

endmodule

module bonus_Integration #(parameter TOTAL_CORES = 1, parameter CORE_NUMBER = 1)
(
    input   logic       in_clk,
    input   logic       reset_n,
    input   logic [3:0] key_btn,
    input   logic       flag_process_task1,
    input   logic       flag_finish_task2_a,
    input   logic       flag_finish_task2_b,
    input   logic       flag_finish_task3,
    input   logic [7:0] s_memory_data_task1,
    input   logic [7:0] s_memory_address_task1,
    input   logic       s_memory_write_enable_task1,
    input   logic [7:0] s_memory_data_task2_a,
    input   logic [7:0] s_memory_address_task2_a,
    input   logic       s_memory_write_enable_task2_a,
    input   logic [7:0] s_memory_data_task2_b,
    input   logic [7:0] s_memory_address_task2_b,
    input   logic       s_memory_write_enable_task2_b,
    input   logic [4:0] decrypted_address_task2_b,
    input   logic [7:0] decrypted_data_task2_b,
    input   logic       decrypted_write_enable_task2_b,
    input   logic [4:0] decrypted_memory_address_task3,
    input   logic [5:0] Decrypted_message_RAM_count,
    output  logic [7:0] led,
    output  logic [23:0]secret_key,
    output  logic [7:0] s_memory_data,
    output  logic [7:0] s_memory_address,
    output  logic       s_memory_write_enable,
    output  logic [7:0] decrypted_memory_data,
    output  logic [7:0] decrypted_memory_address,
    output  logic       decrypted_memory_write_enable,
    output  logic       flag_ready_task1,
    output  logic       flag_ready_task2_a,
    output  logic       flag_ready_task2_b,
    output  logic       flag_ready_task3,
    output  logic       task3_signal,
    output  logic       task1_task2_signal,
    input   logic       decrypted_memory_q,
    input   logic       find_key_signal,
    output  logic       fail_signal,
    output  logic       success_signal
); 
typedef enum logic [13:0] {
        //                          3 2a 2b 1
        IDLE                = 14'b0_0_0_00_0_0_0_000000, //tohex 000
        TASK1_BEGIN         = 14'b0_1_0_00_0_0_1_000001, //1041
        TASK1_WAIT          = 14'b0_1_0_00_0_0_1_000010, //1042
        TASK1_FINISH        = 14'b0_1_0_00_0_0_0_000011, //1003
        TASK1_FINISH_WAIT   = 14'b0_1_0_00_0_0_0_000100, //1004
        TASK2_A_BEGIN       = 14'b0_1_0_00_0_1_0_000101, //1085
        TASK2_A_WAIT        = 14'b0_1_0_00_0_1_0_000110, //1086
        TASK2_A_FINISH      = 14'b0_1_0_00_0_0_0_000111, //1007
        TASK2_A_FINISH_WAIT = 14'b0_1_0_00_0_0_0_001000, //1008
        TASK2_B_BEGIN       = 14'b0_1_0_00_1_0_0_001001, //1109
        TASK2_B_WAIT        = 14'b0_1_0_00_1_0_0_001010, //110A
        TASK2_B_FINISH      = 14'b0_1_0_00_0_0_0_001011,// 100B
        TASK2_B_FINISH_WAIT = 14'b0_1_0_00_0_0_0_001100, //100C
        TASK3_BEGIN         = 14'b0_0_0_01_0_0_0_001101,  //020D
        TASK3_WAIT          = 14'b0_0_0_01_0_0_0_001110,  //020E
        TASK3_FINISH        = 14'b0_0_0_10_0_0_0_001111, //040F
        TASK3_FINISH_WAIT   = 14'b0_0_0_10_0_0_0_010000, //0410
        CHECK_TASK3_VALID   = 14'b0_0_0_10_0_0_0_010001, //0411
        SECRET_KEY_UPDATE   = 14'b0_0_0_00_0_0_0_010010, //0012
        CHECK_SECRET_KEY    = 14'b0_0_0_00_0_0_0_010011, //0013
        FINSH               = 14'b1_0_0_00_0_0_0_010100,  //0014
        FAIL                = 14'b0_0_1_00_0_0_0_010101 //0815
    } state_type;
    state_type state;
    parameter wait_count = 1;
    logic [7:0] count = 8'h00;

    assign led[0] = ~flag_process_task1; //  ~flag_process_task1 = flag_finish_task1;
    assign led[1] = flag_finish_task2_a;
    assign led[2] = flag_finish_task2_b;
    assign led[3] = flag_finish_task3;


    assign flag_ready_task1     = state[6];
    assign flag_ready_task2_a   = state[7];
    assign flag_ready_task2_b   = state[8];
    assign flag_ready_task3     = state[9];
    assign task3_signal         = state[10];
    assign task1_task2_signal   = state[12];
    assign fail_signal          = state[11];
    assign success_signal       = state[13];
    
    always_ff @ (posedge in_clk or negedge reset_n) begin

        if (~reset_n) begin
            state <= IDLE;
        end
        else begin
            if(find_key_signal) begin
                state <= FINSH;
            end else begin
                
            case(state)
            IDLE: begin

                if(~key_btn[0]) begin
                    state <= CHECK_SECRET_KEY;
                end
                else begin
                    state <= IDLE;
                end
            end
            CHECK_SECRET_KEY:begin
                if(secret_key < 24'h400000) begin
                    state <= TASK1_BEGIN;
                end else begin
                    state <= FAIL;
                end
            end
            TASK1_BEGIN: begin

                state <= TASK1_WAIT;
            end
            TASK1_WAIT: begin

                if(count == wait_count) begin
                    state <= TASK1_FINISH;
                end
                else begin
                    state <= TASK1_WAIT;
                end
            end
            TASK1_FINISH: begin

                state <= TASK1_FINISH_WAIT;
            end
            TASK1_FINISH_WAIT: begin

                if(~flag_process_task1) begin
                    state <= TASK2_A_BEGIN;
                end
                else begin
                    state <= TASK1_FINISH_WAIT;
                end
            end
            TASK2_A_BEGIN: begin

                state <= TASK2_A_WAIT;
            end
            TASK2_A_WAIT: begin

                if(count == wait_count) begin
                    state <= TASK2_A_FINISH;
                end
                else begin
                    state <= TASK2_A_WAIT;
                end
            end
            TASK2_A_FINISH: begin

                state <= TASK2_A_FINISH_WAIT;
            end
            TASK2_A_FINISH_WAIT: begin

                if(flag_finish_task2_a) begin
                    state <= TASK2_B_BEGIN;
                end
                else begin
                    state <= TASK2_A_FINISH_WAIT;
                end
            end
            TASK2_B_BEGIN: begin

                state <= TASK2_B_WAIT;
            end
            TASK2_B_WAIT: begin

                if(count == wait_count) begin
                    state <= TASK2_B_FINISH;
                end
                else begin
                    state <= TASK2_B_WAIT;
                end
            end
            TASK2_B_FINISH: begin

                state <= TASK2_B_FINISH_WAIT;
            end
            TASK2_B_FINISH_WAIT: begin

                if(flag_finish_task2_b) begin
                    state <= TASK3_BEGIN;
                end
                else begin
                    state <= TASK2_B_FINISH_WAIT;
                end
            end
            TASK3_BEGIN: begin

                state <= TASK3_WAIT;
            end 
            TASK3_WAIT: begin

                if(count == wait_count) begin
                    state <= TASK3_FINISH;
                end
                else begin
                    state <= TASK3_WAIT;
                end
            end
            TASK3_FINISH: begin

                state <= TASK3_FINISH_WAIT;
            end
            TASK3_FINISH_WAIT: begin

                if(flag_finish_task3) begin
                    state <= CHECK_TASK3_VALID;
                end
                else begin
                    state <= TASK3_FINISH_WAIT;
                end
            end
            CHECK_TASK3_VALID: begin
                if(Decrypted_message_RAM_count >= 6'h20) begin
                    state <= FINSH;
                end else begin
                    if (find_key_signal) begin
                        state <= FINSH;
                    end else begin
                        state <= SECRET_KEY_UPDATE;
                    end
                end
            end
            SECRET_KEY_UPDATE: begin
                state <= CHECK_SECRET_KEY;
            end
            FAIL: begin
                if (~key_btn[3]) begin
                    state <= IDLE;
                end
                else begin
                    state <= FAIL;
                end
            end
            FINSH: begin
                if (~key_btn[3]) begin
                    state <= IDLE;
                end
                else begin
                    state <= FINSH;
                end
            end

            endcase
            end
        end
    end

    always @(posedge in_clk) begin
        case(state)
            IDLE: begin
                count <= 8'h00;
                secret_key <= CORE_NUMBER - 24'h000001;
            end
            TASK1_WAIT: begin
                count <= count + 8'h01;
                s_memory_address <= s_memory_address_task1;
                s_memory_data <= s_memory_data_task1;
                s_memory_write_enable <= s_memory_write_enable_task1;
            end
            TASK1_FINISH: begin
                count <= 8'h00;
                s_memory_address <= s_memory_address_task1;
                s_memory_data <= s_memory_data_task1;
                s_memory_write_enable <= s_memory_write_enable_task1;
            end
            TASK1_FINISH_WAIT: begin
                count <= count + 8'h01;
                s_memory_address <= s_memory_address_task1;
                s_memory_data <= s_memory_data_task1;
                s_memory_write_enable <= s_memory_write_enable_task1;
            end
            TASK2_A_BEGIN: begin
                count <= 8'h00;
            end
            TASK2_A_WAIT: begin
                count <= count + 8'h01;
                s_memory_address <= s_memory_address_task2_a;
                s_memory_data <= s_memory_data_task2_a;
                s_memory_write_enable <= s_memory_write_enable_task2_a;
            end
            TASK2_A_FINISH: begin
                count <= 8'h00;
                s_memory_address <= s_memory_address_task2_a;
                s_memory_data <= s_memory_data_task2_a;
                s_memory_write_enable <= s_memory_write_enable_task2_a;
            end
            TASK2_A_FINISH_WAIT: begin
                count <= count + 8'h01;
                s_memory_address <= s_memory_address_task2_a;
                s_memory_data <= s_memory_data_task2_a;
                s_memory_write_enable <= s_memory_write_enable_task2_a;
            end
            TASK2_B_BEGIN: begin
                count <= 8'h00;
            end
            TASK2_B_WAIT: begin
                count <= count + 8'h01;
                s_memory_address <= s_memory_address_task2_b;
                s_memory_data <= s_memory_data_task2_b;
                s_memory_write_enable <= s_memory_write_enable_task2_b;
                decrypted_memory_address <= decrypted_address_task2_b;
                decrypted_memory_data <= decrypted_data_task2_b;
                decrypted_memory_write_enable <= decrypted_write_enable_task2_b;
            end
            TASK2_B_FINISH: begin
                count <= 8'h00;
                s_memory_address <= s_memory_address_task2_b;
                s_memory_data <= s_memory_data_task2_b;
                s_memory_write_enable <= s_memory_write_enable_task2_b;
                decrypted_memory_address <= decrypted_address_task2_b;
                decrypted_memory_data <= decrypted_data_task2_b;
                decrypted_memory_write_enable <= decrypted_write_enable_task2_b;
            end
            TASK2_B_FINISH_WAIT: begin
                count <= count + 8'h01;
                s_memory_address <= s_memory_address_task2_b;
                s_memory_data <= s_memory_data_task2_b;
                s_memory_write_enable <= s_memory_write_enable_task2_b;
                decrypted_memory_address <= decrypted_address_task2_b;
                decrypted_memory_data <= decrypted_data_task2_b;
                decrypted_memory_write_enable <= decrypted_write_enable_task2_b;
            end
            TASK3_BEGIN: begin
                count <= 8'h00;
            end
            TASK3_WAIT: begin
                count <= count + 8'h01;
                decrypted_memory_address <= decrypted_memory_address_task3;
            end
            TASK3_FINISH: begin
                count <= 8'h00;
                decrypted_memory_address <= decrypted_memory_address_task3;
            end
            TASK3_FINISH_WAIT: begin
                count <= count + 8'h01;
                decrypted_memory_address <= decrypted_memory_address_task3;
            end
            SECRET_KEY_UPDATE: begin
                secret_key <= secret_key + TOTAL_CORES;
                count <= 8'h00;
            end
            default: begin // do nothing keep the same value
                count <= count;
                s_memory_address <= s_memory_address;
                s_memory_data <= s_memory_data;
                s_memory_write_enable <= s_memory_write_enable;
                decrypted_memory_address <= decrypted_memory_address;
                decrypted_memory_data <= decrypted_memory_data;
                decrypted_memory_write_enable <= decrypted_memory_write_enable;
                secret_key <= secret_key;
                count <= 8'h00;
            end
        endcase
    end


endmodule