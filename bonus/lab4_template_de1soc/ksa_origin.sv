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

    // SevenSegmentDisplayDecoder ssOut0(.ssOut(HEX0), .nIn(0));
    // SevenSegmentDisplayDecoder ssOut1(.ssOut(HEX1), .nIn(1));
    // SevenSegmentDisplayDecoder ssOut2(.ssOut(HEX2), .nIn(2));
    // SevenSegmentDisplayDecoder ssOut3(.ssOut(HEX3), .nIn(3));
    // SevenSegmentDisplayDecoder ssOut4(.ssOut(HEX4), .nIn(4));
    // SevenSegmentDisplayDecoder ssOut5(.ssOut(HEX5), .nIn(5));

    // clock and reset signals  
    logic clk, reset_n;										

    assign clk = CLOCK_50;
    assign reset_n = KEY[3];

// module DL_task1_task2_task3_Integration(
//     input   logic       in_clk,
//     input   logic       reset_n,
// 	input   logic [3:0] key_btn,
// 	output  logic [9:0] led,
//     output  logic [6:0] HEX0,
// 	output  logic [6:0] HEX1,
// 	output  logic [6:0] HEX2,
// 	output  logic [6:0] HEX3,
// 	output  logic [6:0] HEX4,
// 	output  logic [6:0] HEX5
// );

DL_task1_task2_task3_Integration DL_task1_task2_task3_Integration_inst(
    .in_clk                         (clk),
    .reset_n                        (reset_n),
    .key_btn                        (KEY[3:0]),
    .led                            (LEDR[9:0]),
    .HEX0                           (HEX0),
    .HEX1                           (HEX1),
    .HEX2                           (HEX2),
    .HEX3                           (HEX3),
    .HEX4                           (HEX4),
    .HEX5                           (HEX5)
);


// DL_task1_task2_Integration DL_task1_task2_Integration_inst(
//     .in_clk                         (clk),
//     .reset_n                        (reset_n),
//     .key_btn                        (KEY[3:0]),
//     .switch_secret_key              (SW[9:0]),
//     .led                            (LEDR[9:0])
// );

// DL_task1_task2_a_Integration DL_task1_task2_a_Integration_inst(
//     .in_clk                         (clk),
//     .key_btn                        (KEY[3:0]),
//     .switch_secret_key              (SW[9:0]),
//     .led                            (LEDR[1:0]),
//     .reset_n                        (reset_n)
// );

endmodule

