module sum_and_clamp
    import disk_pkg::*;
(
    input  logic clk,
    input  logic reset,
    input  logic signed [31:0] p_action,
    input  logic signed [31:0] i_action,
    output logic signed [31:0] command
);

    logic signed [31:0] sum;

    assign sum = p_action + i_action;

    always_ff @(posedge clk) begin
        if (reset) begin
            command <= '0;
        end else begin
            if (sum > COMMAND_MAX) begin
                command <= COMMAND_MAX;
            end else if (sum < -COMMAND_MAX) begin
                command <= -COMMAND_MAX;
            end else begin
                command <= sum;
            end
        end
    end

endmodule
