`default_nettype none
module ksa(
    input logic CLOCK_50,  // Clock pin
    input logic [3:0] KEY,  // push button switches
    input logic [9:0] SW,  // slider switches
    output logic [9:0] LEDR,  // red lights
    output logic [6:0] HEX0,
    output logic [6:0] HEX1,
    output logic [6:0] HEX2,
    output logic [6:0] HEX3,
    output logic [6:0] HEX4,
    output logic [6:0] HEX5
);

    // clock and reset signals  
    logic clk, reset_n;										

    assign clk = CLOCK_50;
    assign reset_n = KEY[3];


    SevenSegmentDisplayDecoder segment0(.ssOut(HEX0), .nIn(secret_key[3:0]));
    SevenSegmentDisplayDecoder segment1(.ssOut(HEX1), .nIn(secret_key[7:4]));
    SevenSegmentDisplayDecoder segment2(.ssOut(HEX2), .nIn(secret_key[11:8]));
    SevenSegmentDisplayDecoder segment3(.ssOut(HEX3), .nIn(secret_key[15:12]));
    SevenSegmentDisplayDecoder segment4(.ssOut(HEX4), .nIn(secret_key[19:16]));
    SevenSegmentDisplayDecoder segment5(.ssOut(HEX5), .nIn(secret_key[23:20]));

    //create 4 core
    parameter TOTAL_CORES   = 24'h000004;
    parameter CORE_NUMBER_1 = 24'h000001;
    parameter CORE_NUMBER_2 = 24'h000002;
    parameter CORE_NUMBER_3 = 24'h000003;
    parameter CORE_NUMBER_4 = 24'h000004;

    logic find_key_signal;

    logic fail_signal_core_1;
    logic fail_signal_core_2;
    logic fail_signal_core_3;
    logic fail_signal_core_4;

    logic success_signal_core_1;
    logic success_signal_core_2;
    logic success_signal_core_3;
    logic success_signal_core_4;

    logic [23:0] secret_key;
    logic [23:0] secret_key_core_1;
    logic [23:0] secret_key_core_2;
    logic [23:0] secret_key_core_3;
    logic [23:0] secret_key_core_4;

    logic [7:0] LEDR_1;
    logic [7:0] LEDR_2;
    logic [7:0] LEDR_3;
    logic [7:0] LEDR_4;

    always_ff @(posedge clk or negedge reset_n) begin
        if (~reset_n) begin
            secret_key <= 24'h000000;
        end else begin
            if (success_signal_core_1) begin
                secret_key <= secret_key_core_1;
            end else if (success_signal_core_2) begin
                secret_key <= secret_key_core_2;
            end else if (success_signal_core_3) begin
                secret_key <= secret_key_core_3;
            end else if (success_signal_core_4) begin
                secret_key <= secret_key_core_4;
            end else begin
                secret_key <= secret_key_core_1 | secret_key_core_2 | secret_key_core_3 | secret_key_core_4;
            end
            find_key_signal = success_signal_core_1 | success_signal_core_2 | success_signal_core_3 | success_signal_core_4;
            LEDR[9] = find_key_signal;
            LEDR[8] = fail_signal_core_1 & fail_signal_core_2 & fail_signal_core_3 & fail_signal_core_4;
            LEDR[7:0] = LEDR_1 | LEDR_2 | LEDR_3 | LEDR_4;
        end
    end


DL_bonus_Integration#(
    .TOTAL_CORES(TOTAL_CORES),
    .CORE_NUMBER(CORE_NUMBER_1)
) DL_bonus_core_1(
    .in_clk                         (clk),
    .reset_n                        (reset_n),
    .key_btn                        (KEY[3:0]),
    .led                            (LEDR_1),
    .find_key_signal                (find_key_signal),
    .fail_signal                    (fail_signal_core_1),
    .success_signal                 (success_signal_core_1),
    .secret_key                     (secret_key_core_1)
);

DL_bonus_Integration#(
    .TOTAL_CORES(TOTAL_CORES),
    .CORE_NUMBER(CORE_NUMBER_2)
) DL_bonus_core_2(
    .in_clk                         (clk),
    .reset_n                        (reset_n),
    .key_btn                        (KEY[3:0]),
    .led                            (LEDR_2),
    .find_key_signal                (find_key_signal),
    .fail_signal                    (fail_signal_core_2),
    .success_signal                 (success_signal_core_2),
    .secret_key                     (secret_key_core_2)
);

DL_bonus_Integration#(
    .TOTAL_CORES(TOTAL_CORES),
    .CORE_NUMBER(CORE_NUMBER_3)
) DL_bonus_core_3(
    .in_clk                         (clk),
    .reset_n                        (reset_n),
    .key_btn                        (KEY[3:0]),
    .led                            (LEDR_3),
    .find_key_signal                (find_key_signal),
    .fail_signal                    (fail_signal_core_3),
    .success_signal                 (success_signal_core_3),
    .secret_key                     (secret_key_core_3)
);

DL_bonus_Integration#(
    .TOTAL_CORES(TOTAL_CORES),
    .CORE_NUMBER(CORE_NUMBER_4)
) DL_bonus_core_4(
    .in_clk                         (clk),
    .reset_n                        (reset_n),
    .key_btn                        (KEY[3:0]),
    .led                            (LEDR_4),
    .find_key_signal                (find_key_signal),
    .fail_signal                    (fail_signal_core_4),
    .success_signal                 (success_signal_core_4),
    .secret_key                     (secret_key_core_4)
);


endmodule

