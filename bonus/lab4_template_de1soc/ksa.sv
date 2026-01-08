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

    logic clk, reset_n;
    assign clk = CLOCK_50;
    assign reset_n = KEY[3];

    //The thing you need to change is here, if you want to use 6 cores, change the parameter TOTAL_CORES = 6;
    parameter TOTAL_CORES = 4;

    logic [TOTAL_CORES-1:0] fail_signal;                    // fail signal for each core
    logic [TOTAL_CORES-1:0] success_signal;                 // success signal for each core
    logic [23:0]            secret_key_core [TOTAL_CORES];  // secret key for each core
    logic [7:0]             LEDR_core       [TOTAL_CORES];
    logic [23:0]            secret_key;
    logic                   find_key_signal;

    assign find_key_signal = |success_signal;
    assign LEDR[0] = find_key_signal;
    assign LEDR[1] = &fail_signal;

    manager #(
        .TOTAL_CORES(TOTAL_CORES)
    ) manager_inst (
        .clk                (clk),
        .reset_n            (reset_n),
        .success_signal     (success_signal),
        .secret_key_core    (secret_key_core),
        .LEDR_core          (LEDR_core),
        .secret_key         (secret_key),
        .LEDR_COMBINE       (LEDR[9:2])
    );

    generation_core #(
        .TOTAL_CORES(TOTAL_CORES)
    ) generation_inst (
        .clk                (clk),
        .reset_n            (reset_n),
        .key_btn            (KEY[3:0]),
        .LEDR_core          (LEDR_core),
        .fail_signal        (fail_signal),
        .find_key_signal    (find_key_signal),
        .success_signal     (success_signal),
        .secret_key_core    (secret_key_core)
    );

    SevenSegmentDisplayDecoder segment0(.ssOut(HEX0), .nIn(secret_key[3:0]));
    SevenSegmentDisplayDecoder segment1(.ssOut(HEX1), .nIn(secret_key[7:4]));
    SevenSegmentDisplayDecoder segment2(.ssOut(HEX2), .nIn(secret_key[11:8]));
    SevenSegmentDisplayDecoder segment3(.ssOut(HEX3), .nIn(secret_key[15:12]));
    SevenSegmentDisplayDecoder segment4(.ssOut(HEX4), .nIn(secret_key[19:16]));
    SevenSegmentDisplayDecoder segment5(.ssOut(HEX5), .nIn(secret_key[23:20]));

endmodule




module manager #(
    parameter TOTAL_CORES = 4
)(
    input  logic                    clk,
    input  logic                    reset_n,
    input  logic [TOTAL_CORES-1:0]  success_signal,
    input  logic [23:0]             secret_key_core     [TOTAL_CORES],
    input  logic [7:0]              LEDR_core           [TOTAL_CORES],
    output logic [23:0]             secret_key,
    output logic [7:0]              LEDR_COMBINE
);

    always_ff @(posedge clk or negedge reset_n) begin
        if (~reset_n) begin
            secret_key <= 24'h000000;
        end else begin
            for (int i = 0; i < TOTAL_CORES; i++) begin
                if (success_signal[i]) begin
                    secret_key <= secret_key_core[i];
                end else begin
                    secret_key <= secret_key_core[0];
                end
            end
            for(int i = 0; i < TOTAL_CORES; i++) begin
                LEDR_COMBINE[7:0] <= LEDR_COMBINE[7:0] | LEDR_core[i];
            end
        end
    end
    
endmodule



module generation_core #( 
    parameter TOTAL_CORES = 4
)(
    input  logic                    clk,
    input  logic                    reset_n,
    input  logic [3:0]              key_btn,
    output logic [7:0]              LEDR_core       [TOTAL_CORES],
    output logic [TOTAL_CORES-1:0]  fail_signal,
    output logic [TOTAL_CORES-1:0]  success_signal,
    input  logic                    find_key_signal,
    output logic [23:0]             secret_key_core [TOTAL_CORES]
);

    generate // generate cores DL_bonus_Integration will be instantiated
        genvar i;
        for (i = 0; i < TOTAL_CORES; i++) begin : generate_cores
            DL_bonus_Integration #(
                .TOTAL_CORES(TOTAL_CORES),
                .CORE_NUMBER(i+1)
            ) core (
                .in_clk                         (clk),
                .reset_n                        (reset_n),
                .key_btn                        (key_btn),
                .led                            (LEDR_core[i]),
                .find_key_signal                (find_key_signal),
                .fail_signal                    (fail_signal[i]),
                .success_signal                 (success_signal[i]),
                .secret_key                     (secret_key_core[i])
            );
        end
    endgenerate
endmodule


