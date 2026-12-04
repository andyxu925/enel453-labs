module tb_setpoint_sequence;

    import disk_pkg::*;

    logic clk   = '0;
    logic reset = '0;

    logic                             sequence_button = '0;
    logic                             sequence_tick   = '0;
    logic signed [POSITION_WIDTH-1:0] setpoint;
    logic                             running;

    logic signed [POSITION_WIDTH-1:0] expected_setpoint = '0;
    logic                             expected_running  = '0;
    int                               errors            = '0;

    setpoint_sequence DUT (
        .clk                (clk),
        .reset              (reset),
        .sequence_button    (sequence_button),
        .sequence_tick      (sequence_tick),
        .setpoint           (setpoint),
        .running            (running)
    );

    initial begin
    end

endmodule
