`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/02/2026 03:04:41 PM
// Design Name: 
// Module Name: tb_integrator
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module tb_integrator;
    parameter int IN_WIDTH  = 16;
    parameter int KI_WIDTH  = 4;
    parameter int OUT_WIDTH = 16;
    parameter int I_SCALED  = 16;
    import disk_pkg::*; // POSITION_WIDTH, IN_WIDTH, KI_WIDTH, OUT_WIDTH, etc.

    // Fallback localparams in case any widths aren't defined inside disk_pkg
    // (Comment these out if disk_pkg already exports all of them)
    // localparam int IN_WIDTH  = 16;
    // localparam int KI_WIDTH  = 4;
    // localparam int OUT_WIDTH = 16;
    // localparam int I_SCALED  = 16;

    logic                        clk = 0;
    logic                        reset = 1;
    logic                        sample_tick = 1;
    logic        [KI_WIDTH-1:0]  ki_switches = '0;
    logic signed [IN_WIDTH:0]    error = '0;
    logic                        integral_switch = 1;
    logic                        anti_windup = 1;
    logic                        command = 1;
    logic                        pos_exceed = 0;
    logic                        neg_exceed = 0;
    logic signed [OUT_WIDTH-1:0] i_action;

    // Instantiate DUT
    integrator #(
        .IN_WIDTH  (IN_WIDTH),
        .KI_WIDTH  (KI_WIDTH),
        .OUT_WIDTH (OUT_WIDTH),
        .I_SCALED  (I_SCALED)
    ) DUT (
        .clk             (clk),
        .reset           (reset),
        .sample_tick     (sample_tick),
        .ki_switches     (ki_switches),
        .error           (error),
        .integral_switch (integral_switch),
        .anti_windup     (anti_windup),
        .command         (command),
        .pos_exceed      (pos_exceed),
        .neg_exceed      (neg_exceed),
        .i_action        (i_action)
    );

    // 100 MHz Clock (10 ns period)
    always #5 clk = ~clk;

    // Helper task to advance N sample ticks cleanly
    task automatic step_ticks(input int num_ticks);
        repeat (num_ticks) begin
            @(negedge clk);
            sample_tick = 1'b1;
            @(posedge clk);
        end
        @(negedge clk);
        sample_tick = 1'b0;
    endtask

    // Helper task to verify output
    task automatic expect_action(input logic signed [OUT_WIDTH-1:0] expected, input string msg);
        #1;
        assert (i_action === expected)
            $display("[PASS] %0t ns | %s | i_action = %0d", $time, msg, i_action);
        else
            $error("[FAIL] %0t ns | %s | Expected: %0d, Got: %0d", $time, msg, expected, i_action);
    endtask

    // Stimulus
    initial begin
        // 1. Hold in reset
        sample_tick = 1'b0;
        repeat (3) @(posedge clk);
        expect_action(0, "Reset holds i_action at 0");

        // Release reset
        @(negedge clk);
        reset = 1'b0;

        // 2. Positive integration
        // ki = 4, error = 16 -> ki_error = 64 per tick
        // i_action = accum >> 6 -> +1 per tick
        ki_switches = 4'd4;
        error       = 17'sd16;
        step_ticks(4); // accum = 256 -> i_action = 4
        expect_action(4, "Positive accumulation (4 ticks)");

        // 3. Anti-windup positive clamp (command = 1, pos_exceed = 1)
        pos_exceed = 1'b1;
        command    = 1'b1;
        step_ticks(3); // Should stay clamped at 4
        expect_action(4, "Anti-windup positive clamp");

        // Release pos_exceed -> should accumulate again
        @(negedge clk);
        pos_exceed = 1'b0;
        step_ticks(2); // accum = 256 + 128 = 384 -> i_action = 6
        expect_action(6, "Resume after pos_exceed cleared");

        // 4. Negative integration
        // ki = 4, error = -32 -> ki_error = -128 per tick (-2 on output)
        @(negedge clk);
        error = -17'sd32;
        step_ticks(3); // accum = 384 - 384 = 0 -> i_action = 0
        expect_action(0, "Integrate back down to 0");

        // 5. Anti-windup negative clamp (error < 0, neg_exceed = 1)
        @(negedge clk);
        neg_exceed = 1'b1;
        step_ticks(3); // Should stay clamped at 0
        expect_action(0, "Anti-windup negative clamp");

        // 6. Disarm integral_switch -> clears accumulator immediately on next clk
        @(negedge clk);
        neg_exceed = 1'b0;
        error      = 17'sd64;
        step_ticks(2); // accum = 512 -> i_action = 8
        expect_action(8, "Accumulate before disarming");

        @(negedge clk);
        integral_switch = 1'b0;
        @(posedge clk);
        expect_action(0, "integral_switch = 0 clears accumulator");

        $display("--- All tests finished ---");
        $finish;
    end

endmodule
