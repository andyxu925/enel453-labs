module integrator #(
    parameter int IN_WIDTH  = 16,
    parameter int KI_WIDTH  = 4,
    parameter int OUT_WIDTH = 16,
    parameter int I_SCALED  = 16
) (
    input  logic                        clk,
    input  logic                        reset,
    input  logic                        sample_tick,
    input  logic        [KI_WIDTH-1:0]  ki_switches,
    input  logic signed [IN_WIDTH:0]    error,
    input  logic                        integral_switch, // arm_switch
    input  logic                        anti_windup,
    input  logic                        command,
    input  logic                        pos_exceed,
    input  logic                        neg_exceed,
    output logic signed [OUT_WIDTH-1:0] i_action
);

    // N to calculate bit length
    localparam int N              = 256; 
    localparam int ACC_WIDTH      = (IN_WIDTH + KI_WIDTH + 1) + $clog2(N);
    localparam int KI_ERROR_WIDTH = IN_WIDTH + KI_WIDTH + 2;

    logic signed [ACC_WIDTH-1:0]      accum;
    logic signed [KI_ERROR_WIDTH-1:0] ki_error;

    always_comb begin
        ki_error = $signed({1'b0, ki_switches}) * error;
    end

    // TODO: add anti-windiup functionality
    always_ff @(posedge clk) begin
        if (reset || ki_switches == '0 || integral_switch == 0) begin
            accum <= '0;
        end else if (sample_tick) begin
            if (anti_windup) begin
                if (command > 0 && pos_exceed == 1) begin
                    accum <= accum;
                end else if (error < 0 && neg_exceed == 1) begin
                    accum <= accum;
                end else begin
                    accum <= accum + ACC_WIDTH'(ki_error);
                end
            end else begin
                accum <= accum + ACC_WIDTH'(ki_error);
            end
        end
    end

    assign i_action = accum >> 6;

endmodule
