`default_nettype none

module DL_task1_task2_Integration(
    input   logic       in_clk,
    input   logic       reset_n,
	input   logic [3:0] key_btn,
	input   logic [9:0] switch_secret_key,
	output  logic [9:0] led
);
//Basic signals
    logic [7:0] s_memory_data_q;
    logic [7:0] s_memory_address;
    logic [7:0] s_memory_data;
    logic       s_memory_write_enable;
    logic [7:0] decrypted_memory_data;
    logic [4:0] decrypted_memory_address;
    logic       decrypted_memory_write_enable;
    logic [4:0] rom_mememory_address;
    logic [7:0] rom_mememory_q;
    logic [7:0] decrypted_memory_q;

//KEY and SECRET KEY
    logic [23:0] secret_key;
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

    logic       flag_ready_task1;
    logic       flag_ready_task2_a;
    logic       flag_ready_task2_b;

    logic       task3_signal = 1'b0; //not used

    task1_task2_Integration task1_task2_Integration_inst(
        .in_clk                         (in_clk),
        .reset_n                        (reset_n),
        .key_btn                        (key_btn),
        .flag_process_task1             (flag_process_task1),
        .flag_finish_task2_a            (flag_finish_task2_a),
        .flag_finish_task2_b            (flag_finish_task2_b),
        .flag_ready_task1               (flag_ready_task1),
        .flag_ready_task2_a             (flag_ready_task2_a),
        .flag_ready_task2_b             (flag_ready_task2_b),
        .s_memory_data_task1            (s_memory_data_task1),
        .s_memory_address_task1         (s_memory_address_task1),
        .s_memory_write_enable_task1    (s_memory_write_enable_task1),
        .s_memory_data_task2_a          (s_memory_data_task2_a),
        .s_memory_address_task2_a       (s_memory_address_task2_a),
        .s_memory_write_enable_task2_a  (s_memory_write_enable_task2_a),
        .s_memory_data_task2_b          (s_memory_data_task2_b),
        .s_memory_address_task2_b       (s_memory_address_task2_b),
        .s_memory_write_enable_task2_b  (s_memory_write_enable_task2_b),
        .decrypt_address_task2_b        (decrypted_address_task2_b),
        .decrypt_data_task2_b           (decrypted_data_task2_b),
        .decrypt_write_enable_task2_b   (decrypted_write_enable_task2_b),
        .switch_secret_key              (switch_secret_key),
        .led                            (led),
        .secret_key                     (secret_key),
        .s_memory_data                  (s_memory_data),
        .s_memory_address               (s_memory_address),
        .s_memory_write_enable          (s_memory_write_enable),
        .decrypted_memory_data          (decrypted_memory_data),
        .decrypted_memory_address       (decrypted_memory_address),
        .decrypted_memory_write_enable  (decrypted_memory_write_enable)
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
        .secret_key                     (secret_key),
        .s_memory_data_q                (s_memory_data_q),
        .s_memory_address               (s_memory_address_task2_a),
        .s_memory_data                  (s_memory_data_task2_a),
        .s_memory_write_enable          (s_memory_write_enable_task2_a),
        .flag_finish_task2_a            (flag_finish_task2_a),
        .task3_signal                   (task3_signal),
    );


    DL_fsm_task2_b DL_fsm_task2_b_inst(
        .in_clk                         (in_clk),
        .rst_n                          (reset_n),
        .flag_ready                     (flag_ready_task2_b),
        .s_memory_data_q                (s_memory_data_q),
        .s_memory_address               (s_memory_address_task2_b),
        .s_memory_data                  (s_memory_data_task2_b),
        .s_memory_write_enable          (s_memory_write_enable_task2_b),
        .flag_finish_task2_b            (flag_finish_task2_b),
        .encrypted_memory_q             (rom_mememory_q),
        .encrypted_memory_address       (rom_mememory_address),
        .decrypted_memory_data          (decrypted_data_task2_b),
        .decrypted_memory_address       (decrypted_address_task2_b),
        .decrypted_memory_write_enable  (decrypted_write_enable_task2_b),
        .task3_signal                   (task3_signal)
    );

    s_memory WORKING_memory(
        .clock                          (in_clk),
        .address                        (s_memory_address),
        .data                           (s_memory_data),
        .wren                           (s_memory_write_enable),
        .q                              (s_memory_data_q)
    );

    Decrypted_message_RAM decrypt_inst(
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

module task1_task2_Integration(
    input   logic       in_clk,
    input   logic       reset_n,
    input   logic [3:0] key_btn,
    input   logic       flag_process_task1,
    input   logic       flag_finish_task2_a,
    input   logic       flag_finish_task2_b,
    input   logic [7:0] s_memory_data_task1,
    input   logic [7:0] s_memory_address_task1,
    input   logic       s_memory_write_enable_task1,
    input   logic [7:0] s_memory_data_task2_a,
    input   logic [7:0] s_memory_address_task2_a,
    input   logic       s_memory_write_enable_task2_a,
    input   logic [7:0] s_memory_data_task2_b,
    input   logic [7:0] s_memory_address_task2_b,
    input   logic       s_memory_write_enable_task2_b,
    input   logic [4:0] decrypt_address_task2_b,
    input   logic [7:0] decrypt_data_task2_b,
    input   logic       decrypt_write_enable_task2_b,
    input   logic [9:0] switch_secret_key,
    output  logic [9:0] led,
    output  logic [23:0] secret_key,
    output  logic [7:0] s_memory_data,
    output  logic [7:0] s_memory_address,
    output  logic       s_memory_write_enable,
    output  logic [7:0] decrypted_memory_data,
    output  logic [7:0] decrypted_memory_address,
    output  logic       decrypted_memory_write_enable,
    output  logic       flag_ready_task1,
    output  logic       flag_ready_task2_a,
    output  logic       flag_ready_task2_b
); 
    parameter wait_count = 1;
    logic [7:0] count = 8'h00;

    assign secret_key = {{14{1'h0}},{switch_secret_key[9:0]}};
    assign led[0] = ~flag_process_task1; //  ~flag_process_task1 = flag_finish_task1;
    assign led[1] = flag_finish_task2_a;
    assign led[2] = flag_finish_task2_b;

    typedef enum logic [8:0] {
        IDLE                = 9'b000_000000,
        TASK1_BEGIN         = 9'b001_000001,
        TASK1_WAIT          = 9'b001_000010,
        TASK1_FINISH        = 9'b000_000011,
        TASK1_FINISH_WAIT   = 9'b000_000100,
        TASK2_A_BEGIN       = 9'b010_000101,
        TASK2_A_WAIT        = 9'b010_000110,
        TASK2_A_FINISH      = 9'b000_000111,
        TASK2_A_FINISH_WAIT = 9'b000_001000,
        TASK2_B_BEGIN       = 9'b100_001001,
        TASK2_B_WAIT        = 9'b100_001010,
        TASK2_B_FINISH      = 9'b000_001011,
        TASK2_B_FINISH_WAIT = 9'b000_001100,
        DELAY               = 9'b000_001101,
        FINISH              = 9'b000_001110
    } state_type;
    state_type state;
    assign flag_ready_task1 = state[6];
    assign flag_ready_task2_a = state[7];
    assign flag_ready_task2_b = state[8];
    
    always_ff @ (posedge in_clk or negedge reset_n) begin
        if (~reset_n) begin
            state <= IDLE;
        end
        else begin
            case(state)
            IDLE: begin
                if(~key_btn[0]) begin
                    state <= TASK1_BEGIN;
                end
                else if(~key_btn[1]) begin //Maybe unsed
                    state <= TASK2_A_BEGIN;
                end
                else if(~key_btn[2]) begin//Maybe unsed
                    state <= TASK2_B_BEGIN;
                end
                else begin
                    state <= IDLE;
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
                    state <= DELAY;
                end
                else begin
                    state <= TASK2_B_FINISH_WAIT;
                end
            end
            DELAY: begin
                state <= FINISH;
            end
            FINISH: begin
                if (~key_btn[3]) begin
                    state <= IDLE;
                end
                else begin
                    state <= FINISH;
                end
            end
            endcase
        end
    end

    always @(posedge in_clk) begin
        case(state)
            IDLE: begin
                count <= 8'h00;
                led[9:3] <= 7'b0000000;
            end
            TASK1_WAIT: begin
                count <= count + 1;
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
                count <= count + 1;
                s_memory_address <= s_memory_address_task1;
                s_memory_data <= s_memory_data_task1;
                s_memory_write_enable <= s_memory_write_enable_task1;
            end
            TASK2_A_BEGIN: begin
                count <= 8'h00;
            end
            TASK2_A_WAIT: begin
                count <= count + 1;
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
                count <= count + 1;
                s_memory_address <= s_memory_address_task2_a;
                s_memory_data <= s_memory_data_task2_a;
                s_memory_write_enable <= s_memory_write_enable_task2_a;
            end
            TASK2_B_BEGIN: begin
                count <= 8'h00;
            end
            TASK2_B_WAIT: begin
                count <= count + 1;
                s_memory_address <= s_memory_address_task2_b;
                s_memory_data <= s_memory_data_task2_b;
                s_memory_write_enable <= s_memory_write_enable_task2_b;
                decrypted_memory_address <= decrypt_address_task2_b;
                decrypted_memory_data <= decrypt_data_task2_b;
                decrypted_memory_write_enable <= decrypt_write_enable_task2_b;
            end
            TASK2_B_FINISH: begin
                count <= 8'h00;
                s_memory_address <= s_memory_address_task2_b;
                s_memory_data <= s_memory_data_task2_b;
                s_memory_write_enable <= s_memory_write_enable_task2_b;
                decrypted_memory_address <= decrypt_address_task2_b;
                decrypted_memory_data <= decrypt_data_task2_b;
                decrypted_memory_write_enable <= decrypt_write_enable_task2_b;
            end
            TASK2_B_FINISH_WAIT: begin
                count <= count + 1;
                s_memory_address <= s_memory_address_task2_b;
                s_memory_data <= s_memory_data_task2_b;
                s_memory_write_enable <= s_memory_write_enable_task2_b;
                decrypted_memory_address <= decrypt_address_task2_b;
                decrypted_memory_data <= decrypt_data_task2_b;
                decrypted_memory_write_enable <= decrypt_write_enable_task2_b;
            end
            DELAY: begin
                count <= 8'h00;
            end
            FINISH: begin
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
            end
        endcase
    end


endmodule