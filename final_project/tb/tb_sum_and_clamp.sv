`timescale 1ns / 1ps

module tb_sum_and_clamp;

    import disk_pkg::*;

    logic clk                    = '0;
    logic reset                  = '0;
    logic signed [31:0] p_action = '0;
    logic signed [31:0] i_action = '0;
    logic signed [31:0] command  = '0;

    int errors   = '0;
    int expected = '0;
    int sum      = '0;

    sum_and_clamp DUT (
        .clk(clk),
        .reset(reset),
        .p_action(p_action),
        .i_action(i_action),
        .command(command)
    );

    always #5 clk = ~clk;

    initial begin
        for (int i = -32768; i <= 32767; i++) begin
            p_action = i;
            i_action = i;
            sum = p_action + i_action;
            #13;
            if (sum > COMMAND_MAX) begin
                expected = COMMAND_MAX;
            end else if (sum < -COMMAND_MAX) begin
                expected = -COMMAND_MAX;
            end else begin
                expected = sum;
            end

            if (command !== expected) begin
                errors++;
                $display("FAIL p_action = %0d, i_action = %0d, sum = %0d, expected = %0d, command = %0d",
                         p_action, i_action, sum, expected, command);
            end
        end

        if (errors == 0) $display("PASS tb_sum_and_clamp");
        else             $display("FAIL tb_sum_and_clamp: %0d errors", errors);
        $finish;
    end

endmodule
