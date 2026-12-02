module sum_and_clamp
    import disk_pkg::*;
#(
) (
    input  logic                                           clk,
    input  logic                                           reset,
    input  logic signed [(POSITION_WIDTH+KP_WIDTH+2):0]    p_action,
    input  logic signed [(POSITION_WIDTH+KP_WIDTH+2):0]    i_action,
    output logic signed [COMMAND_WIDTH-1:0]                command,
    output logic                                           pos_exceed,
    output logic                                           neg_exceed
);

    localparam int LIMIT_HIGH = +255;
    localparam int LIMIT_LOW  = -256;

    logic signed [(POSITION_WIDTH+KP_WIDTH+2):0] sum;

    assign sum = p_action + i_action;

    always_ff @(posedge clk) begin
        if (reset) begin
            command    <= '0;
            pos_exceed <=  0;
            neg_exceed <=  0;
        end else begin
            if (sum >= LIMIT_HIGH) begin
                command    <= LIMIT_HIGH;
                pos_exceed <= 1;
                neg_exceed <= 0;
            end else if (sum <= LIMIT_LOW) begin
                command    <= LIMIT_LOW;
                pos_exceed <= 0;
                neg_exceed <= 1;
            end else begin
                command    <= sum;
                pos_exceed <= 0;
                neg_exceed <= 0;
            end
        end
    end

endmodule
