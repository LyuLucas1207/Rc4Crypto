//Task 1
//Initialization
module DL_fsm_task1(
    input   logic in_clk,
    input   logic rst_n,
    input   logic flag_ready,
    output  logic [7:0] s_memory_address,
    output  logic [7:0] s_memory_data,
    output  logic s_memory_write_enable,
    output  logic flag_process_task1
);

    logic [7:0] index = 8'h00;
    logic       s_memory_finish_signal = 1'b0;
    // logic [1:0] cnt;

    typedef enum logic [4:0] {
        IDLE                = 5'b00_000,
        MEMORY_FINISH_CHECK = 5'b10_001,
        MEMORY_WRITE        = 5'b11_010,
        INDEX_INCREMENT     = 5'b10_011,
        DELAY               = 5'b10_100,
        FINISH              = 5'b00_101
    } state_type;

    state_type state;


    assign s_memory_write_enable = state[3];
    assign flag_process_task1 = state[4];


    always_ff @(posedge in_clk or negedge rst_n) begin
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
                        state <= MEMORY_WRITE;
                    end
                end
                MEMORY_WRITE: begin
                    state <= INDEX_INCREMENT;
                end

                INDEX_INCREMENT: begin
                    state <= MEMORY_FINISH_CHECK;
                end
                DELAY: begin
                    state <= FINISH;
                end
                FINISH: begin
                    state <= IDLE;
                end
            endcase
        end
    end

    always_ff @(posedge in_clk) begin
        case(state)
            IDLE: begin
                index <= 8'h00;
                s_memory_finish_signal <= 1'b0;
            end
            MEMORY_WRITE: begin
                s_memory_address <= index;
                s_memory_data <= index;
                if (index == 8'hFF) begin
                    s_memory_finish_signal <= 1'b1;
                end else begin
                    s_memory_finish_signal <= 1'b0;
                end
            end

            INDEX_INCREMENT: begin
                    index <= index + 1;
            end
            
            default: begin // do nothing keep the same value
                s_memory_address <= s_memory_address;
                s_memory_data <= s_memory_data;
                s_memory_finish_signal <= s_memory_finish_signal;
            end
        endcase
    end
endmodule