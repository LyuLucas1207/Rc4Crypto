//Task 3
//for loop to find correct value of key

module DL_fsm_task3(
    input   logic       in_clk,
    input   logic       rst_n,
    input   logic       flag_ready,
    input   logic [7:0] decrypted_memory_q,
    input   logic       task1_task2_signal,
    output  logic [4:0] decrypted_memory_address,
    output  logic       flag_finish_task3,
    output  logic [5:0] Decrypted_message_RAM_count
);
    parameter wait_count = 3;
    logic [7:0] cnt;
    logic [7:0] index;
    logic [7:0] decrypted_data;
    logic       Decrypted_message_RAM_finish_signal = 1'b0;
    logic       Decrypted_message_RAM_find = 1'b1;

    typedef enum logic [6:0] {
        IDLE                        = 7'b00_00000,   //h00
        COUNT_CHECK                 = 7'b00_00001,   //h01
        DECRYPTION_FIND_DATA        = 7'b00_00010,    //h02
        DECRYPTION_FIND_DATA_WAIT   = 7'b00_00011,    //h03
        DECRYPTION_READ_DATA        = 7'b00_00100,    //h04
        DECRYPTION_READ_DATA_WAIT   = 7'b00_00101,    //h05
        DECRYPTION_CHECK_DATA       = 7'b00_00110,    //h06 
        INDEX_INCREMENT             = 7'b00_00111,    //h07
        DELAY                       = 7'b10_01000,    //not used
        FINISH                      = 7'b10_01001     //h49
    } state_t;

    state_t state;

    assign flag_finish_task3 = state[6];

    always_ff @ (posedge in_clk, negedge rst_n) begin
        if (~rst_n) begin
            state <= IDLE;
        end else begin
            case(state)
                IDLE: begin
                    if (flag_ready) begin
                        state <= COUNT_CHECK;
                    end else begin
                        state <= IDLE;
                    end
                end
                COUNT_CHECK: begin
                    if(Decrypted_message_RAM_finish_signal || ~Decrypted_message_RAM_find) begin
                        state <= FINISH;
                    end else begin
                        state <= DECRYPTION_FIND_DATA;
                    end
                end
                DECRYPTION_FIND_DATA: begin
                    state <= DECRYPTION_FIND_DATA_WAIT;
                end
                DECRYPTION_FIND_DATA_WAIT: begin
                    if(cnt == wait_count) begin
                        state <= DECRYPTION_READ_DATA;
                    end else begin
                        state <= DECRYPTION_FIND_DATA_WAIT;
                    end
                end
                DECRYPTION_READ_DATA: begin
                    state <= DECRYPTION_READ_DATA_WAIT;
                end
                DECRYPTION_READ_DATA_WAIT: begin
                    if(cnt == wait_count) begin
                        state <= DECRYPTION_CHECK_DATA;
                    end else begin
                        state <= DECRYPTION_READ_DATA_WAIT;
                    end
                end
                DECRYPTION_CHECK_DATA: begin
                    state <= INDEX_INCREMENT;   
                end
                INDEX_INCREMENT: begin
                    state <= COUNT_CHECK;
                end
                DELAY: begin
                    state <= FINISH;
                end
                FINISH: begin
                    if(~rst_n || task1_task2_signal) begin
                        state <= IDLE;
                    end else begin
                        state <= FINISH;
                    end
                end
            endcase
        end
    end

    always_ff @(posedge in_clk) begin
        case(state)
            IDLE: begin
                cnt <= 8'h00;
                index <= 8'h00;
                decrypted_data <= 8'h00;
                Decrypted_message_RAM_finish_signal <= 1'b0;
                Decrypted_message_RAM_find <= 1'b1;
                Decrypted_message_RAM_count <= 6'b000000;
            end
            DECRYPTION_FIND_DATA: begin
                decrypted_memory_address <= index;
                if (index == 5'h1F) begin
                    Decrypted_message_RAM_finish_signal <= 1'b1;
                end else begin
                    Decrypted_message_RAM_finish_signal <= 1'b0;
                end
            end
            DECRYPTION_FIND_DATA_WAIT: begin
                cnt <= cnt + 1;
            end
            DECRYPTION_READ_DATA: begin
                decrypted_data <= decrypted_memory_q;
                cnt <= 8'h00;
            end
            DECRYPTION_READ_DATA_WAIT: begin
                cnt <= cnt + 1;
            end
            DECRYPTION_CHECK_DATA: begin
                //8'd97 is the key of a
                //8'd122 is the key of z
                //8'd32 is the key of space
                if(decrypted_data >= 8'd97 && decrypted_data <= 8'd122) begin
                    Decrypted_message_RAM_count <= Decrypted_message_RAM_count + 1;
                end else if(decrypted_data == 8'd32) begin
                    Decrypted_message_RAM_count <= Decrypted_message_RAM_count + 1;
                end else begin
                    Decrypted_message_RAM_find <= 1'b0;
                end
                cnt <= 8'h00;
            end
            INDEX_INCREMENT: begin
                index <= index + 1;
            end
            default: begin //do nothing keep the same value
                decrypted_memory_address <= decrypted_memory_address;
                decrypted_data <= decrypted_data;
                Decrypted_message_RAM_finish_signal <= Decrypted_message_RAM_finish_signal;
                Decrypted_message_RAM_find <= Decrypted_message_RAM_find;
                Decrypted_message_RAM_count <= Decrypted_message_RAM_count;
            end
        endcase
    end

endmodule
