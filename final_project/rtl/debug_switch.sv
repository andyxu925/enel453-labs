module debug_module
    import disk_pkg::*;
(
    input  logic                                        display_switch,
    input  logic        [$clog2(COUNTS_PER_REV)-1:0]    display_data,
    input  logic signed [POSITION_WIDTH-1:0]            setpoint,
    input  logic signed [POSITION_WIDTH:0]              error,
    input  logic signed [COMMAND_WIDTH-1:0]             command,
    input  logic        [1:0]                           debug_switch,
    output logic        [POSITION_WIDTH-1:0]            debug_out,
    output logic        [3:0]                           digit_blank
);

    localparam int REV_BITS  = $clog2(COUNTS_PER_REV);

    logic signed [POSITION_WIDTH-1:0]                   setpoint_internal;
    logic signed [POSITION_WIDTH-1:0]                   error_internal;
    logic signed [(COMMAND_WIDTH + $clog2(3213))-1:0]   command_internal;

    assign setpoint_internal = setpoint[REV_BITS-1:0]
                               * DEGREES_WIDTH'(DEGREES_PER_REV)
                               >> REV_BITS;
    // TODO: add math to calculate error_internal
    // assign error_internal = ;
    assign command_internal = (command * 13'sd3213) >>> 4'd13;

    always_comb begin
        if (display_switch == 1'b0 && debug_switch == 2'b00) begin
            digit_blank = 4'b1000;
        end
        else begin
            digit_blank = 4'b0000;
        end
    end

    always_comb begin
        case (debug_switch)
            2'b00:   debug_out = display_data;
            2'b01:   debug_out = setpoint_internal;
            2'b10:   debug_out = error_internal;
            2'b11:   debug_out = command_internal;
            default: debug_out = '0;
        endcase
    end

endmodule
