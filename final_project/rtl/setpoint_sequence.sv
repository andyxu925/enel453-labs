module setpoint_sequence
    import disk_pkg::*;
(
    input  logic                             clk,
    input  logic                             reset,
    input  logic                             sequence_button,
    input  logic                             sequence_tick,
    output logic signed [POSITION_WIDTH-1:0] setpoint
);

    localparam int sp1 = 'sd512;
    localparam int sp2 = 'sd1024;
    localparam int sp3 = 'sd1536;
    localparam int sp4 = 'sd2048;

    logic sp;

    always_comb begin
        case (sp)
            2'b00: begin
                setpoint = sp1;
            end
            2'b01: begin
                setpoint = sp2;
            end
            2'b10: begin
                setpoint = sp3;
            end
            2'b11: begin
                setpoint = sp4;
            end
            default: begin
                setpoint = '0;
            end
        endcase
    end

endmodule
