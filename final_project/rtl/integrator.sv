module integrator
    import disk_pkg::*;
#(
    parameter int KI_WIDTH = 4
) (
    input  logic                        clk,
    input  logic                        reset,
    input  logic                        sample_tick,
    input  logic signed [31:0]          error,
    input  logic        [KI_WIDTH-1:0]  ki,
    output logic signed [31-1:0]        i_action
);

    logic signed [31:0] accum;
    logic signed [31:0] product;

    always_comb begin
        if (reset) begin
            product = '0;
        end else begin
            product = error * $signed({1'b0, ki});
        end
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            accum    <= '0;
            i_action <= '0;
        end else if (sample_tick) begin
            accum    <= accum + product;
            i_action <= accum >> 6;
        end
    end

endmodule
