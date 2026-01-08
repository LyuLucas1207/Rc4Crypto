//Task 2b
//Decryption
`default_nettype none
module DL_fsm_task2_b(
    input   logic       in_clk,
    input   logic       rst_n,
    input   logic       flag_ready,
    input   logic       task3_signal,
    input   logic [7:0] s_memory_data_q,


    output  logic [7:0] s_memory_address,
    output  logic [7:0] s_memory_data,
    output  logic       s_memory_write_enable,
    output  logic       flag_finish_task2_b,

    input   logic [7:0] encrypted_memory_q,
    output  logic [4:0] encrypted_memory_address,
    
    output  logic [7:0] decrypted_memory_data,
    output  logic [4:0] decrypted_memory_address,
    output  logic       decrypted_memory_write_enable
);
    parameter wait_count = 3;

    logic [7:0] index = 8'h00;    //i
    logic [7:0] index2 = 8'h00;     //j
    logic [4:0] k = 5'b00000; // 5 bits for 32 addresses, k

    logic       s_memory_finish_signal = 1'b0;
    logic [7:0] cnt;
    logic [7:0] s_memory_data_1;     //s[i]
    logic [7:0] s_memory_data_2;      //s[j]
    logic [7:0] f;     //f

    logic [7:0] decrypted_data;
    logic [7:0] encrypted_data;

    typedef enum logic [8:0] {
        IDLE                    = 9'b000_000000,
        MEMORY_FINISH_CHECK     = 9'b000_000001,
        INDEX_INCREMENT         = 9'b000_000010,
        DATA_1_FIND             = 9'b000_000011,
        DATA_1_FIND_WAIT        = 9'b000_000100,
        DATA_1_READ             = 9'b000_000101,
        DATA_1_READ_WAIT        = 9'b000_000110,
        DATA_CALCULATE          = 9'b000_000111,
        DATA_2_FIND             = 9'b000_001000,
        DATA_2_FIND_WAIT        = 9'b000_001001,
        DATA_2_READ             = 9'b000_001010,
        DATA_2_READ_WAIT        = 9'b000_001011,
        SWAP_DATA_1             = 9'b000_001100,
        SWAP_DATA_1_WAIT        = 9'b001_001101,   //not used
        SWAP_DATA_1_WRITE       = 9'b001_001110,
        SWAP_DATA_1_WRITE_WAIT  = 9'b001_001111,
        SWAP_DATA_2             = 9'b000_010000,
        SWAP_DATA_2_WAIT        = 9'b001_010001,   //not used
        SWAP_DATA_2_WRITE       = 9'b001_010010,
        SWAP_DATA_2_WRITE_WAIT  = 9'b001_010011,
        ENCRY_DATA_FIND         = 9'b000_010100,
        ENCRY_DATA_WAIT         = 9'b000_010101,
        ENCRY_DATA_READ         = 9'b000_010110,
        DATA_3_READ_WAIT        = 9'b000_010111,  //not used
        DECRYPTION_CALCULATION  = 9'b000_011000,
        DECRYPTION_WRITE        = 9'b000_011001,
        DECRYPTION_WRITE_WAIT   = 9'b010_011010,
        INDEX3_INCREMENT        = 9'b000_011011,
        DELAY                   = 9'b100_011100,
        FINISH                  = 9'b100_011101,
        FIND_F                  = 9'b000_011110,
        FIND_F_WAIT             = 9'b000_011111,
        RECORD_F                = 9'b000_100000
    } state_type;
    state_type state;

    assign s_memory_write_enable = state[6];
    assign decrypted_memory_write_enable = state[7];
    assign flag_finish_task2_b = state[8];


    always_ff @ (posedge in_clk or negedge rst_n) begin
        if (~rst_n) begin
            state <= IDLE;
        end else begin
            case (state)
                IDLE: begin // Wait for flag_ready signal 
                    if (flag_ready) begin
                        state <= MEMORY_FINISH_CHECK;
                    end else begin
                        state <= IDLE;
                    end
                end
                MEMORY_FINISH_CHECK: begin // Check if memory is ready
                    if (s_memory_finish_signal) begin
                        state <= DELAY;
                    end else begin
                        state <= INDEX_INCREMENT;
                    end
                end
                INDEX_INCREMENT: begin // Increment index, look at the instruction, i = i + 1 at first
                    state <= DATA_1_FIND;
                end
                DATA_1_FIND: begin // Find data 1
                    state <= DATA_1_FIND_WAIT;
                end
                DATA_1_FIND_WAIT: begin // Wait for data 1
                    if (cnt == wait_count) begin
                        state <= DATA_1_READ;
                    end else begin
                        state <= DATA_1_FIND_WAIT;
                    end
                end
                DATA_1_READ: begin // Read data 1
                    state <= DATA_1_READ_WAIT;
                end
                DATA_1_READ_WAIT: begin // Wait for data 1
                    if (cnt == wait_count) begin
                        state <= DATA_CALCULATE;
                    end else begin
                        state <= DATA_1_READ_WAIT;
                    end
                end
                DATA_CALCULATE: begin // Calculate data
                    state <= DATA_2_FIND;
                end
                DATA_2_FIND: begin // Find data 2
                    state <= DATA_2_FIND_WAIT;
                end
                DATA_2_FIND_WAIT: begin // Wait for data 2
                    if (cnt == wait_count) begin
                        state <= DATA_2_READ;
                    end else begin
                        state <= DATA_2_FIND_WAIT;
                    end
                end
                DATA_2_READ: begin // Read data 2
                    state <= DATA_2_READ_WAIT;
                end
                DATA_2_READ_WAIT: begin // Wait for data 2
                    if (cnt == wait_count) begin
                        state <= SWAP_DATA_1;
                    end else begin
                        state <= DATA_2_READ_WAIT;
                    end
                end
                SWAP_DATA_1: begin // Swap data 1
                    state <= SWAP_DATA_1_WRITE;
                end
                // SWAP_DATA_1_WAIT: begin // Wait for swap data 1
                //     if (cnt == wait_count) begin
                //         state <= SWAP_DATA_1_WRITE;
                //     end else begin
                //         state <= SWAP_DATA_1_WAIT;
                //     end
                // end
                SWAP_DATA_1_WRITE: begin // Write data 1
                    state <= SWAP_DATA_1_WRITE_WAIT;
                end
                SWAP_DATA_1_WRITE_WAIT: begin // Wait for write data 1
                    if (cnt == wait_count) begin
                        state <= SWAP_DATA_2;
                    end else begin
                        state <= SWAP_DATA_1_WRITE_WAIT;
                    end
                end
                SWAP_DATA_2: begin // Swap data 2
                    state <= SWAP_DATA_2_WRITE;
                end
                // SWAP_DATA_2_WAIT: begin // Wait for swap data 2
                //     if (cnt == wait_count) begin
                //         state <= SWAP_DATA_2_WRITE;
                //     end else begin
                //         state <= SWAP_DATA_2_WAIT;
                //     end
                // end
                SWAP_DATA_2_WRITE: begin // Write data 2
                    state <= SWAP_DATA_2_WRITE_WAIT;
                end
                SWAP_DATA_2_WRITE_WAIT: begin // Wait for write data 2
                    if (cnt == wait_count) begin
                        state <= FIND_F;
                    end else begin
                        state <= SWAP_DATA_2_WRITE_WAIT;
                    end
                end
                FIND_F: begin // Find index 3
                    state <= FIND_F_WAIT;
                end
                FIND_F_WAIT: begin // Wait for index 3
                    if (cnt == wait_count) begin
                        state <= RECORD_F;
                    end else begin
                        state <= FIND_F_WAIT;
                    end
                end
                RECORD_F: begin // Record index 3
                    state <= ENCRY_DATA_FIND;
                end
                ENCRY_DATA_FIND: begin // Find data 3
                    state <= ENCRY_DATA_WAIT;
                end
                ENCRY_DATA_WAIT: begin // Wait for data 3
                    if (cnt == wait_count) begin
                        state <= ENCRY_DATA_READ;
                    end else begin
                        state <= ENCRY_DATA_WAIT;
                    end
                end
                ENCRY_DATA_READ: begin // Read data 3
                    state <= DECRYPTION_CALCULATION;
                end
                // DATA_3_READ_WAIT: begin // Wait for data 3
                //     if (cnt == wait_count) begin
                //         state <= DECRYPTION_CALCULATION;
                //     end else begin
                //         state <= DATA_3_READ_WAIT;
                //     end
                // end
                DECRYPTION_CALCULATION: begin // Calculate decryption
                    state <= DECRYPTION_WRITE;
                end
                DECRYPTION_WRITE: begin // Write decryption
                    state <= DECRYPTION_WRITE_WAIT;
                end
                DECRYPTION_WRITE_WAIT: begin // Wait for write decryption
                    if (cnt == wait_count) begin
                        state <= INDEX3_INCREMENT;
                    end else begin
                        state <= DECRYPTION_WRITE_WAIT;
                    end
                end
                INDEX3_INCREMENT: begin // Increment index 3
                    state <= MEMORY_FINISH_CHECK;
                end
                DELAY: begin // Delay
                    state <= FINISH;
                end
                FINISH: begin // Finish
                    if (~rst_n || task3_signal) begin
                        state <= IDLE;
                    end else begin
                        state <= FINISH;
                    end
                end

            endcase
        end
    end

    always_ff @ (posedge in_clk) begin
        case (state) 
            IDLE: begin
                index <= 8'h00;
                index2 <= 8'h00;
                k <= 5'b00000;
                s_memory_data_1 <= 8'h00;
                s_memory_data_2 <= 8'h00;
                f <= 8'h00;
                
                s_memory_finish_signal <= 1'b0;
                cnt <= 8'h00;
                decrypted_data <= 8'h00;
                encrypted_data <= 8'h00;
            end
            INDEX_INCREMENT: begin
                index <= index + 8'h01;
                if (k == 5'b11111) begin
                    s_memory_finish_signal <= 1'b1;
                end else begin
                    s_memory_finish_signal <= 1'b0;
                end
            end
            DATA_1_FIND: begin
                s_memory_address <= index;
            end
            DATA_1_FIND_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            DATA_1_READ: begin
                s_memory_data_1 <= s_memory_data_q;
                cnt <= 8'h00;
            end
            DATA_1_READ_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            DATA_CALCULATE: begin
                index2 <= index2 + s_memory_data_1;
                cnt <= 8'h00;
            end
            DATA_2_FIND: begin
                s_memory_address <= index2;
            end
            DATA_2_FIND_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            DATA_2_READ: begin
                s_memory_data_2 <= s_memory_data_q;
                cnt <= 8'h00;
            end
            DATA_2_READ_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            SWAP_DATA_1: begin
                s_memory_address <= index2;
                s_memory_data <= s_memory_data_1;
                cnt <= 8'h00;
            end
            // SWAP_DATA_1_WAIT: begin
            //     cnt <= cnt + 8'h01;
            // end
            SWAP_DATA_1_WRITE: begin
                cnt <= 8'h00;
            end
            SWAP_DATA_1_WRITE_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            SWAP_DATA_2: begin
                s_memory_address <= index;
                s_memory_data <= s_memory_data_2;
                cnt <= 8'h00;
            end
            // SWAP_DATA_2_WAIT: begin
            //     cnt <= cnt + 8'h01;
            // end
            SWAP_DATA_2_WRITE: begin
                cnt <= 8'h00;
            end
            SWAP_DATA_2_WRITE_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            FIND_F: begin
                s_memory_address <= s_memory_data_1 + s_memory_data_2;
                cnt <= 8'h00;
            end
            FIND_F_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            RECORD_F: begin
                f <= s_memory_data_q;
                cnt <= 8'h00;
            end
            ENCRY_DATA_FIND: begin
                encrypted_memory_address <= k;
                cnt <= 8'h00;
            end
            ENCRY_DATA_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            ENCRY_DATA_READ: begin
                encrypted_data <= encrypted_memory_q;
                cnt <= 8'h00;
            end
            // DATA_3_READ_WAIT: begin
            //     cnt <= cnt + 8'h01;
            // end
            DECRYPTION_CALCULATION: begin
                decrypted_data <= f ^ encrypted_data;
                cnt <= 8'h00;
            end
            DECRYPTION_WRITE: begin
                decrypted_memory_data <= decrypted_data;
                decrypted_memory_address <= k;
            end
            DECRYPTION_WRITE_WAIT: begin
                cnt <= cnt + 8'h01;
            end
            INDEX3_INCREMENT: begin
                k <= k + 5'b00001;
                cnt <= 8'h00;
            end
            default: begin /* Do nothing */
                index <= index;
                index2 <= index2;
                k <= k;

                s_memory_data_1 <= s_memory_data_1;
                s_memory_data_2 <= s_memory_data_2;
                f <= f;

                s_memory_finish_signal <= s_memory_finish_signal;
                cnt <= cnt;
                decrypted_data <= decrypted_data;
                encrypted_data <= encrypted_data;
            end

        endcase
    end



endmodule