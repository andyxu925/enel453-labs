module integrator #(
    parameter int IN_WIDTH  = 16,
    parameter int KI_WIDTH  = 4
) (
    input  logic                        clk,
    input  logic                        reset,
    input  logic                        sample_tick,
    input  logic        [KI_WIDTH-1:0]  ki_switches,
    input  logic signed [IN_WIDTH:0]    error,
    output logic signed [OUT_WIDTH-1:0] i_action
);
parameter int N = 256; 
parameter int ACC_WIDTH  = (IN_WIDTH + KI_WIDTH + 1) + $clog2(N);
logic signed [ACC_WIDTH:0] accum;

always_ff @(posedge clk) begin
    if (reset) begin
        
    end
    else if 
end

endmodule
