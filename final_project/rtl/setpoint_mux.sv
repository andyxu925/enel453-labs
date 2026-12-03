module setpoint_mux
    import disk_pkg::*;
(
    input  logic signed [POSITION_WIDTH-1:0] s1,
    input  logic signed [POSITION_WIDTH-1:0] s2,
    input  logic                             sel,
    output logic signed [POSITION_WIDTH-1:0] sp_out
);

    always_comb begin
        case (sel)
            1'b0:    sp_out = s1;
            1'b1:    sp_out = s2;
            default: sp_out = '0;
        endcase
    end

endmodule
