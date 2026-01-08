//Task 2a
//  Implement a finite state machine (FSM) that reads data from the memory, 
//  calculates the new data, and writes the new data back to the memory. 
//  Then the data is swapped and the process is repeated.

module DL_fsm_task2_a(
    input   logic           in_clk,
    input   logic           rst_n,
    input   logic           flag_ready,
    input   logic [23:0]    secret_key,
    input   logic [7:0]     s_memory_data_q,
    input   logic           task3_signal,
    output  logic [7:0]     s_memory_address,
    output  logic [7:0]     s_memory_data,
    output  logic           s_memory_write_enable,
    output  logic           flag_finish_task2_a
);

    parameter keylength = 3;
    parameter wait_count = 3;
    logic [7:0] cnt = 8'h00;
    logic [7:0] secret_key_byte [0:2];              // split the secret key into 3 bytes
    assign secret_key_byte[0] = secret_key[23:16]; // assign secret_key_byte[0] = secret_key[23:16];
    assign secret_key_byte[1] = secret_key[15:8];  // assign secret_key_byte[1] = secret_key[15:8];
    assign secret_key_byte[2] = secret_key[7:0];   

    logic [7:0] index               = 8'h00;    // index for the first data
    logic [7:0] index2              = 8'h00;    // index for the second data which will be calculated
    logic s_memory_finish_signal    = 1'b0;     // signal to indicate the memory operation is finished
    logic [7:0] s_memory_data_1     = 8'h00;    // data for the first data
    logic [7:0] s_memory_data_2     = 8'h00;    // data for the second data

    typedef enum logic [6:0] {
        IDLE                        = 7'b00_00000,
        MEMORY_FINISH_CHECK         = 7'b00_00001,      //01
        DATA_1_FIND                 = 7'b00_00010,      //02
        DATA_1_READ                 = 7'b00_00011,      //03
        DATA_2_CALCULATE            = 7'b00_00100,      //04
        DATA_2_FIND                 = 7'b00_00101,      //05
        DATA_2_READ                 = 7'b00_00110,      //06
        SWAP_DATA_1                 = 7'b00_00111,      //07
        SWAP_DATA_1_WRITE           = 7'b01_01000, //   28   This s_memory_write_enable = state[5],
        SWAP_DATA_2                 = 7'b00_01001,      //09
        SWAP_DATA_2_WRITE           = 7'b01_01010,      //0A
        INDEX_INCREMENT             = 7'b00_01011,      //0B
        DELAY                       = 7'b10_01100,      //4C
        FINISH                      = 7'b10_10101,      //4D
        DATA_1_FIND_WAIT            = 7'b00_01110,      //0E
        DATA_2_FIND_WAIT            = 7'b00_01111,      //0F
        SWAP_DATA_1_WAIT            = 7'b00_10000,      //10
        SWAP_DATA_2_WAIT            = 7'b00_10001,      //11
        SWAP_DATA_1_WRITE_WAIT      = 7'b01_10010,      //32    
        SWAP_DATA_2_WRITE_WAIT      = 7'b01_10011       //33
    } state_type;

    state_type state;

    assign flag_finish_task2_a = state[6];
    assign s_memory_write_enable = state[5];

    always_ff @ (posedge in_clk or negedge rst_n) begin
        if (~rst_n) begin
            state <= IDLE;
        end
        else begin
            case(state)
                IDLE: begin
                    if (flag_ready) begin
                        state <= MEMORY_FINISH_CHECK;
                    end
                    else begin
                        state <= IDLE;
                    end
                end
                MEMORY_FINISH_CHECK: begin
                    if (s_memory_finish_signal) begin
                        state <= DELAY;
                    end
                    else begin
                        state <= DATA_1_FIND;
                    end
                end
                DATA_1_FIND: begin
                    state <= DATA_1_FIND_WAIT;
                end
                DATA_1_FIND_WAIT: begin
                    if (cnt == wait_count) begin
                        state <= DATA_1_READ;
                    end
                    else begin
                        state <= DATA_1_FIND_WAIT;
                    end
                end
                DATA_1_READ: begin
                    state <= DATA_2_CALCULATE;
                end
                DATA_2_CALCULATE: begin
                    state <= DATA_2_FIND;
                end
                DATA_2_FIND: begin
                    state <= DATA_2_FIND_WAIT;
                end
                DATA_2_FIND_WAIT: begin
                    if (cnt == wait_count) begin
                        state <= DATA_2_READ;
                    end
                    else begin
                        state <= DATA_2_FIND_WAIT;
                    end
                end
                DATA_2_READ: begin
                    state <= SWAP_DATA_1;
                end
                SWAP_DATA_1: begin
                    state <= SWAP_DATA_1_WAIT;
                end
                SWAP_DATA_1_WAIT: begin
                    if (cnt == wait_count) begin
                        state <= SWAP_DATA_1_WRITE;
                    end
                    else begin
                        state <= SWAP_DATA_1_WAIT;
                    end
                end
                SWAP_DATA_1_WRITE: begin
                    state <= SWAP_DATA_1_WRITE_WAIT;
                end
                SWAP_DATA_1_WRITE_WAIT: begin
                    if (cnt == wait_count) begin
                        state <= SWAP_DATA_2;
                    end
                    else begin
                        state <= SWAP_DATA_1_WRITE_WAIT;
                    end
                end
                SWAP_DATA_2: begin
                    state <= SWAP_DATA_2_WAIT;
                end
                SWAP_DATA_2_WAIT: begin
                    if (cnt == wait_count) begin
                        state <= SWAP_DATA_2_WRITE;
                    end
                    else begin
                        state <= SWAP_DATA_2_WAIT;
                    end
                end
                SWAP_DATA_2_WRITE: begin
                    state <= SWAP_DATA_2_WRITE_WAIT;
                end
                SWAP_DATA_2_WRITE_WAIT: begin
                    if (cnt == wait_count) begin
                        state <= INDEX_INCREMENT;
                    end
                    else begin
                        state <= SWAP_DATA_2_WRITE_WAIT;
                    end
                end
                INDEX_INCREMENT: begin
                    state <= MEMORY_FINISH_CHECK;
                end
                DELAY: begin
                    state <= FINISH;
                end
                FINISH: begin
                    if(~rst_n || task3_signal) begin
                        state <= IDLE;
                    end
                    else begin
                        state <= FINISH;
                    end
                end
                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

    always_ff @(posedge in_clk) begin
        case(state)
            IDLE: begin
                index <= 8'h00;
                index2 <= 8'h00;
                s_memory_finish_signal <= 1'b0;
            end
            DATA_1_FIND: begin
                s_memory_address <= index; //output the address to memory
                if (index == 8'hFF) begin
                    s_memory_finish_signal <= 1'b1;
                end else begin
                    s_memory_finish_signal <= 1'b0;
                end
            end
            DATA_1_READ: begin
                s_memory_data_1 <= s_memory_data_q; // read data from memory
                cnt <= 8'h00;
            end
            DATA_2_CALCULATE: begin // calculate the address for the second data
            //The address for the second data is the sum of the address for the first data and the value of the first data plus the secret key
            //we do not need to mod 256 because the address is 8 bits, exceeding 256 will automatically wrap around
            //example: if the first data is 255, the second data will be 255 + 255 + secret_key_byte[0], which is 255 + 255 + 0 = 254, which is less than 255,same for the other two bytes, so the address will not exceed 255
                index2 <= (index2 + s_memory_data_1 + secret_key_byte[index % keylength]);
            end
            DATA_2_FIND: begin
                s_memory_address <= index2; //output the address to memory
            end
            DATA_2_READ: begin
                s_memory_data_2 <= s_memory_data_q; // read data from memory
                cnt <= 8'h00;
            end
            //The following two states are used to swap the data in memory
            SWAP_DATA_1: begin
                s_memory_address <= index2; //output the address to memory
                s_memory_data <= s_memory_data_1; //output the data to memory
            end
            SWAP_DATA_2: begin
                s_memory_address <= index; //output the address to memory
                s_memory_data <= s_memory_data_2; //output the data to memory
                cnt <= 8'h00;
            end
            SWAP_DATA_1_WRITE: begin
                cnt <= 8'h00;
            end
            SWAP_DATA_2_WRITE: begin
                cnt <= 8'h00;
            end
            INDEX_INCREMENT: begin
                index <= index + 1;
                cnt <= 8'h00;
            end
            DATA_1_FIND_WAIT: begin
                cnt <= cnt + 1;
            end
            DATA_2_FIND_WAIT: begin
                cnt <= cnt + 1;
            end
            SWAP_DATA_1_WAIT: begin
                cnt <= cnt + 1;
            end
            SWAP_DATA_2_WAIT: begin
                cnt <= cnt + 1;
            end
            SWAP_DATA_1_WRITE_WAIT: begin
                cnt <= cnt + 1;
            end
            SWAP_DATA_2_WRITE_WAIT: begin
                cnt <= cnt + 1;
            end

            default: begin // do nothing keep the same value
                s_memory_address <= s_memory_address;
                s_memory_data <= s_memory_data;
                s_memory_finish_signal <= s_memory_finish_signal;
            end
        endcase
    end


endmodule

