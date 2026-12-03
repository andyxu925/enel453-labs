module debug_module
    import disk_pkg::*;
(
    input  logic                                        display_switch,
    input  logic        [$clog2(COUNTS_PER_REV)-1:0]    display_data,
    input  logic signed [POSITION_WIDTH-1:0]            setpoint,
    input  logic signed [POSITION_WIDTH:0]              error,
    input  logic signed [COMMAND_WIDTH-1:0]             command,
    input  logic        [1:0]                           debug_switch,
    output logic        [POSITION_WIDTH-1:0]            mag_out,
    output logic                                        sign_out,
    output logic        [3:0]                           digit_blank
);

    localparam int REV_BITS  = $clog2(COUNTS_PER_REV);

    logic signed [31:0] setpoint_internal;
    logic signed [31:0] sp_intermediate;
    logic signed [31:0] error_internal;
    logic signed [31:0] e_intermediate;
    logic signed [31:0] command_internal;
    logic signed [31:0] cmd_intermediate;
    logic signed [31:0] value;

    always_comb begin
        sp_intermediate   = (setpoint < 0) ? 32'(-setpoint) : 32'(setpoint);
        sp_intermediate   = sp_intermediate * 32'(DEGREES_PER_REV)
                          + (32'd1 << (REV_BITS - 1))
                          >> REV_BITS;
        setpoint_internal = (setpoint < 0) ? -sp_intermediate
                                           :  sp_intermediate;

        e_intermediate = (error < 0) ? 32'(-error) : 32'(error);
        e_intermediate = e_intermediate * 32'(DEGREES_PER_REV)
                       + (32'd1 << (REV_BITS - 1))
                       >> REV_BITS;
        if (e_intermediate > 999) e_intermediate = 999;
        error_internal = (error < 0) ? -e_intermediate : e_intermediate;

        cmd_intermediate = (command < 0) ? 32'(-command) : 32'(command);
        cmd_intermediate = (cmd_intermediate * 32'sd3213 + 32'sd4096) >>> 4'd13;
        command_internal = (command < 0) ? -cmd_intermediate : cmd_intermediate;
    end

    always_comb begin
        case (debug_switch)
            2'b00:   value = 32'(display_data);
            2'b01:   value = (setpoint_internal);
            2'b10:   value = (error_internal);
            2'b11:   value = (command_internal);
            default: value = '0;
        endcase
    end

    always_comb begin
        if (debug_switch != 2'b00 && value < 0) begin
            mag_out  = POSITION_WIDTH'(-value);
            sign_out = 1'b1;
        end
        else begin
            mag_out  = POSITION_WIDTH'(value);
            sign_out = 1'b0;
        end
    end

    always_comb begin
        if (display_switch == 1'b0 && debug_switch == 2'b00) begin
            digit_blank = 4'b1000;
        end
        // If the selected mode value is positive
        // and we are not showing counts
        // blank the leftmost digit
        else if (sign_out == 0 && display_switch != 1'b1) begin
            digit_blank = 4'b1000;
        end
        else begin
            digit_blank = 4'b0000;
        end
    end

endmodule
