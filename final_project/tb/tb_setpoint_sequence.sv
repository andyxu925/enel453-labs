`timescale 1ns / 1ps

module tb_setpoint_sequence;

    import disk_pkg::*;

    logic clk = '0;
    logic reset = '0;

    logic                             sequence_button = '0;
    logic                             sequence_tick   = '0;
    logic signed [POSITION_WIDTH-1:0] setpoint;
    logic                             running;

    logic signed [POSITION_WIDTH-1:0] expected_setpoint = '0;
    logic                             expected_running  = '0;
    int                               errors            = '0;

    setpoint_sequence DUT (
        .clk(clk),
        .reset(reset),
        .sequence_button(sequence_button),
        .sequence_tick(sequence_tick),
        .setpoint(setpoint),
        .running(running)
    );

    always #5 clk = ~clk;

    initial begin
        // Check synchronous reset clears running and setpoint to 0
        reset = 1'b1;
        sequence_button = 1'b0;
        sequence_tick = 1'b0;
        repeat (2) @(posedge clk); #1;
        expected_running  = 1'b0;
        expected_setpoint = 16'sd0;
        if (running !== expected_running) begin
            errors++;
            if (errors <= 10)
                $display("FAIL reset: running = %b, expected %b", running, expected_running);
        end
        if (setpoint !== expected_setpoint) begin
            errors++;
            if (errors <= 10)
                $display("FAIL reset: setpoint = %0d, expected %0d", setpoint, expected_setpoint);
        end

        // Release reset: sp is 0, setpoint updates from sp=0 to 512 on this clock edge
        reset = 1'b0;
        @(posedge clk); #1;
        expected_setpoint = 16'sd512;
        if (setpoint !== expected_setpoint) begin
            errors++;
            if (errors <= 10)
                $display("FAIL post-reset setpoint: setpoint = %0d, expected %0d", setpoint, expected_setpoint);
        end

        // Press sequence_button (rising edge -> running toggles to 1)
        sequence_button = 1'b1;
        @(posedge clk); #1;
        expected_running = 1'b1;
        if (running !== expected_running) begin
            errors++;
            if (errors <= 10)
                $display("FAIL start press: running = %b, expected %b", running, expected_running);
        end

        // Hold button high for another cycle: must NOT toggle again
        @(posedge clk); #1;
        if (running !== 1'b1) begin
            errors++;
            if (errors <= 10)
                $display("FAIL held button: running = %b, expected 1", running);
        end

        // Release button
        sequence_button = 1'b0;
        @(posedge clk); #1;

        // Step through 1024 -> 1536 -> 2048 -> 512 (wrap-around)
        // Edge 1 (tick=1): sp increments. Edge 2 (tick=0): setpoint registers new sp.
        for (int step = 1; step <= 4; step++) begin
            sequence_tick = 1'b1;
            @(posedge clk); #1;
            sequence_tick = 1'b0;
            @(posedge clk); #1;

            case (step)
                1: expected_setpoint = 16'sd1024;
                2: expected_setpoint = 16'sd1536;
                3: expected_setpoint = 16'sd2048;
                4: expected_setpoint = 16'sd512;
            endcase

            if (setpoint !== expected_setpoint) begin
                errors++;
                if (errors <= 10)
                    $display("FAIL step %0d: setpoint = %0d, expected %0d", step, setpoint, expected_setpoint);
            end
        end

        // Stop sequence with rising edge of sequence_button
        sequence_button = 1'b1;
        @(posedge clk); #1;
        sequence_button = 1'b0;
        @(posedge clk); #1;
        expected_running = 1'b0;
        if (running !== expected_running) begin
            errors++;
            if (errors <= 10)
                $display("FAIL stop press: running = %b, expected %b", running, expected_running);
        end

        // Tick while stopped should NOT advance setpoint
        sequence_tick = 1'b1;
        @(posedge clk); #1;
        sequence_tick = 1'b0;
        @(posedge clk); #1;
        if (setpoint !== expected_setpoint) begin
            errors++;
            if (errors <= 10)
                $display("FAIL tick while stopped: setpoint = %0d, expected %0d", setpoint, expected_setpoint);
        end

        // Mid-run synchronous reset check
        sequence_button = 1'b1;
        @(posedge clk); #1;
        sequence_button = 1'b0;
        @(posedge clk); #1;
        reset = 1'b1;
        @(posedge clk); #1;
        if (running !== 1'b0 || setpoint !== 16'sd0) begin
            errors++;
            if (errors <= 10)
                $display("FAIL mid-run reset: running = %b, setpoint = %0d", running, setpoint);
        end

        reset = 1'b0;
        @(posedge clk); #1;

        if (errors == 0) $display("PASS tb_setpoint_sequence");
        else             $display("FAIL tb_setpoint_sequence: %0d errors", errors);
        $finish;
    end

endmodule
