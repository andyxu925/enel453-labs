module setpoint_sequence
    import disk_pkg::*;
(
    input  logic                      clk,
    input  logic                      reset,
    input  logic                      sequence_button,
    output logic [POSITION_WIDTH-1:0] setpoint
);

    localparam sp1 = 'sd512;
    localparam sp2 = 'sd1024;
    localparam sp3 = 'sd1536;
    localparam sp4 = 'sd2048;

endmodule
