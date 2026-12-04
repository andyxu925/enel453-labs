module setpoint_mux
    import disk_pkg::*;
(
    input  logic                             clk,
    input  logic                             reset,
    input  logic signed [POSITION_WIDTH-1:0] s1,
    input  logic signed [POSITION_WIDTH-1:0] s2,
    input  logic                             sel,
    output logic signed [POSITION_WIDTH-1:0] sp_out
);

    always_ff @(posedge clk) begin
        if (reset) begin
            sp_out <= '0;
        end
        else begin
            case (sel)
                1'b0:    sp_out <= s1;
                1'b1:    sp_out <= s2;
                default: sp_out <= '0;
            endcase
        end
    end

endmodule
