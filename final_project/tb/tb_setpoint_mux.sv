module tb_setpoint_mux;

    import disk_pkg::*;

    logic clk   = '0;
    logic reset = '0;

    logic signed [POSITION_WIDTH-1:0] s1     = '0;
    logic signed [POSITION_WIDTH-1:0] s2     = '0;
    logic                             sel    = '0;
    logic signed [POSITION_WIDTH-1:0] sp_out = '0;

    setpoint_mux DUT (
        .clk     (clk),
        .reset   (reset),
        .s1      (s1),
        .s2      (s2),
        .sel     (sel),
        .sp_out  (sp_out)
    );

endmodule
