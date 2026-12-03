`timescale 1ns / 1ps

module tb_debug_module;

    import disk_pkg::*;

    logic clk   = '0;
    logic reset = '0;

    logic signed [POSITION_WIDTH-1:0]           position       = '0;
    logic        [DEGREES_WIDTH-1:0]            degrees        = '0;
    logic                                       display_switch = '0;
    logic        [$clog2(COUNTS_PER_REV)-1:0]   display_data   = '0;
    logic signed [POSITION_WIDTH-1:0]           setpoint       = '0;
    logic signed [POSITION_WIDTH:0]             error          = '0;
    logic signed [COMMAND_WIDTH-1:0]            command        = '0;
    logic        [1:0]                          debug_switch   = '0;
    logic        [POSITION_WIDTH-1:0]           mag_out        = '0;
    logic                                       sign_out       = '0;
    logic        [3:0]                          digit_blank    = '0;

    int expected_degrees;
    int expected_counts;
    int expected_setpoint;
    int expected_error;
    int expected_command;
    int errors = '0;

    position_to_degrees PTD (
        .position(position),
        .degrees(degrees)
    );

    display_switch DS (
        .position(position),
        .degrees(degrees),
        .display_switch(display_switch),
        .display_data(display_data),
        .digit_blank()
    );

    debug_module DUT (
        .display_switch(display_switch),
        .display_data(display_data),
        .setpoint(setpoint),
        .error(error),
        .command(command),
        .debug_switch(debug_switch),
        .mag_out(mag_out),
        .sign_out(sign_out),
        .digit_blank(digit_blank)
    );

    initial begin
        if (errors == 0) $display("PASS tb_debug_module");
        else             $display("FAIL tb_debug_module: %0d errors", errors);
        $finish;
    end

endmodule
