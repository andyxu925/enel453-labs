`timescale 1ns / 1ps

module tb_debug_module;

    import disk_pkg::*;

    localparam int REV_BITS  = $clog2(COUNTS_PER_REV);

    logic clk   = '0;
    logic reset = '0;

    logic signed [POSITION_WIDTH-1:0]           position       = '0;
    logic        [DEGREES_WIDTH-1:0]            degrees        = '0;
    logic                                       display_switch = '0;
    logic        [REV_BITS-1:0]                 display_data   = '0;
    logic signed [POSITION_WIDTH-1:0]           setpoint       = '0;
    logic signed [POSITION_WIDTH:0]             error          = '0;
    logic signed [COMMAND_WIDTH-1:0]            command        = '0;
    logic        [1:0]                          debug_switch   = '0;
    logic        [POSITION_WIDTH:0]             mag_out        = '0;
    logic                                       sign_out       = '0;
    logic        [3:0]                          digit_blank    = '0;

    int expected_degrees  = '0;
    int expected_counts   = '0;
    int expected_setpoint = '0;
    int expected_error    = '0;
    int expected_command  = '0;
    int errors            = '0;

    position_to_degrees PTD (
        .position(position),
        .degrees(degrees)
    );

    display_module DM (
        .position(position),
        .degrees(degrees),
        .display_switch(display_switch),
        .display_data(display_data),
        .digit_blank()
    );

    debug_module DUT (
        .clk(clk),
        .reset(reset),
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

    always #5 clk = ~clk;

    initial begin
        // Check degrees display
        for (int p = -32768; p <= 32767; p++) begin
            position = POSITION_WIDTH'(p);
            display_switch = 1'b0;
            debug_switch = 2'b00;
            repeat (3) @(posedge clk); #1;
            // Modulo that is always positive, even for negative positions.
            expected_degrees = ((p % COUNTS_PER_REV + COUNTS_PER_REV) % COUNTS_PER_REV)
                       * 360 / COUNTS_PER_REV;
            if (mag_out !== DEGREES_WIDTH'(expected_degrees)) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL position %0d: degrees = %0d, expected %0d",
                             p, mag_out, expected_degrees);
            end
            if (digit_blank !== 4'b1000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is not blanked for degrees");
            end
        end

        // Check counts display
        for (int p = -32768; p <= 32767; p++) begin
            position = POSITION_WIDTH'(p);
            display_switch = 1'b1;
            debug_switch = 2'b00;
            repeat (3) @(posedge clk); #1;
            // Modulo that is always positive, even for negative positions.
            expected_counts = p[$clog2(COUNTS_PER_REV)-1:0];
            if (mag_out !== $clog2(COUNTS_PER_REV)'(expected_counts)) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL position %0d: counts = %0d, expected %0d",
                             p, mag_out, expected_counts);
            end
            if (digit_blank !== 4'b0000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is blanked for counts");
            end
        end

        // Check setpoint display
        for (int s = -32768; s <= 32767; s++) begin
            setpoint = POSITION_WIDTH'(s);
            display_switch = 1'b0;
            debug_switch = 2'b01;
            repeat (3) @(posedge clk); #1;
            if (s > 0) begin
                expected_setpoint = (s * DEGREES_PER_REV) / COUNTS_PER_REV;
            end else begin
                expected_setpoint = (-s * DEGREES_PER_REV) / COUNTS_PER_REV;
            end

            if (expected_setpoint > 999) begin
                expected_setpoint = 999;
            end

            if (mag_out !== (POSITION_WIDTH+1)'(expected_setpoint)) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL setpoint %0d: mag_out = %0d, expected %0d",
                             s, mag_out, expected_setpoint);
            end

            if (s >= 0 && sign_out !== 1'b0) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL setpoint %0d: sign_out = %0d, expected %0d",
                             s, sign_out, 1'b0);
            end
            if (s < 0 && sign_out !== 1'b1) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL setpoint %0d: sign_out = %0d, expected %0d",
                             s, sign_out, 1'b1);
            end
            
            if (sign_out == 0 && digit_blank !== 4'b1000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is enabled for positive");
            end
            if (sign_out == 1 && digit_blank !== 4'b0000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is blanked for negative");
            end
        end

        // Check error display
        for (int e = -65536; e <= 65535; e++) begin
            error = (POSITION_WIDTH+1)'(e);
            display_switch = 1'b0;
            debug_switch = 2'b10;
            repeat (3) @(posedge clk); #1;
            if (e > 0) begin
                expected_error = (e * DEGREES_PER_REV) / COUNTS_PER_REV;
            end else begin
                expected_error = (-e * DEGREES_PER_REV) / COUNTS_PER_REV;
            end

            if (expected_error > 999) begin
                expected_error = 999;
            end

            if (mag_out !== (POSITION_WIDTH+1)'(expected_error)) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL error %0d: mag_out = %0d, expected %0d",
                             e, mag_out, expected_error);
            end

            if (e >= 0 && sign_out !== 1'b0) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL error %0d: sign_out = %0d, expected %0d",
                             e, sign_out, 1'b0);
            end
            if (e < 0 && sign_out !== 1'b1) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL error %0d: sign_out = %0d, expected %0d",
                             e, sign_out, 1'b1);
            end
            
            if (sign_out == 0 && digit_blank !== 4'b1000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is enabled for positive");
            end
            if (sign_out == 1 && digit_blank !== 4'b0000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is blanked for negative");
            end
        end

        // Check command display
        for (int c = -255; c <= 255; c++) begin
            command = COMMAND_WIDTH'(c);
            display_switch = 1'b0;
            debug_switch = 2'b11;
            repeat (3) @(posedge clk); #1;
            if (c > 0) begin
                expected_command = (c * 3213) / 8192;
            end else begin
                expected_command = (-c * 3213) / 8192;
            end
            
            if (mag_out !== (POSITION_WIDTH+1)'(expected_command)) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL command %0d: mag_out = %0d, expected %0d",
                             c, mag_out, expected_command);
            end

            if (c >= 0 && sign_out !== 1'b0) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL command %0d: sign_out = %0d, expected %0d",
                             c, sign_out, 1'b0);
            end
            if (c < 0 && sign_out !== 1'b1) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL command %0d: sign_out = %0d, expected %0d",
                             c, sign_out, 1'b1);
            end
            
            if (sign_out == 0 && digit_blank !== 4'b1000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is enabled for positive");
            end
            if (sign_out == 1 && digit_blank !== 4'b0000) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL digit is blanked for negative");
            end
        end

        if (errors == 0) $display("PASS tb_debug_module");
        else             $display("FAIL tb_debug_module: %0d errors", errors);
        $finish;
    end

endmodule
