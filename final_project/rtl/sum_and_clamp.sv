module sum_and_clamp
    import disk_pkg::*;
#(
    parameter int IN_WIDTH  = 16,
    parameter int OUT_WIDTH = IN_WIDTH + KP_WIDTH + 2,
    parameter int OUT_MAX   =  (2**(OUT_WIDTH - 1)) - 1,
    parameter int OUT_MIN   = -(2**(OUT_WIDTH - 1))
) (
    input  logic clk,
    input  logic reset,
    input  logic signed [OUT_WIDTH-1:0]     p_action,
    input  logic signed [OUT_WIDTH-1:0]     i_action,
    output logic signed [COMMAND_WIDTH-1:0] command
);

    logic signed [OUT_WIDTH:0] sum;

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
